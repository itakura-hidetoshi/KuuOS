"""R38 exact shared-scope readout, finite shadow candidate.

Reuse R37's fence, R36's group pin, R35's durable projection and R34's
terminal replay, without adding an authority or changing prior files.
Batch admission is NOT a global proof: each root gets its own decision.
"""
from contextlib import contextmanager
from dataclasses import dataclass
from pathlib import Path
import json,sqlite3,sys
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'r37'))
from coordinator_transfer import TermEvidence, CoordinatorRead
from witness_handover import GroupEvidence
from monotone_read import EpochEvidence, ReadBoundary, validate_history
from terminal_read import TerminalReadBoundary
from bound_archive import Point, ReadEvidence, Held, need, seal, sha

@dataclass(frozen=True)
class Scope:
    term: str
    membership: str
    checkpoint: str

@dataclass(frozen=True)
class Bundle:
    scope: Scope
    entries: tuple # ordered (root key, existing R33 ReadEvidence)

def hex64(x):
    return type(x) is str and len(x)==64 and all(c in '0123456789abcdef' for c in x)

def check_keys(keys):
    need(type(keys) is tuple and all(type(k) is str and k for k in keys),'root_key_schema')
    need(len(keys)==len(set(keys)),'duplicate_root_key')

def check_scope(s):
    need(type(s) is Scope and all(hex64(x) for x in (s.term,s.membership,s.checkpoint)),'scope_schema')

def check_bundle(b):
    need(type(b) is Bundle and type(b.entries) is tuple,'bundle_schema')
    check_scope(b.scope)
    need(all(type(x) is tuple and len(x)==2 for x in b.entries),'entry_schema')
    check_keys(tuple(k for k,_ in b.entries))
    for _,e in b.entries:
        need(type(e) is ReadEvidence and all(hex64(x) for x in
             (e.point,e.binding,e.content)) and type(e.authority) is bool,'read_evidence_schema')

def pack_legacy(entries):
    """Lossless structural sharing; not an issuer or admission operation."""
    need(type(entries) is tuple and bool(entries),'legacy_nonempty')
    check_keys(tuple(k for k,_ in entries))
    scope=None;out=[]
    for k,e in entries:
        need(type(e) is TermEvidence and type(e.inner) is GroupEvidence and
             type(e.inner.inner) is EpochEvidence,'legacy_schema')
        t=Scope(e.term,e.inner.membership,e.inner.inner.checkpoint)
        check_scope(t)
        if scope is None:scope=t
        need(t==scope,'mixed_scope')
        out.append((k,e.inner.inner.inner))
    b=Bundle(scope,tuple(out));check_bundle(b);return b

def expand(b):
    check_bundle(b);s=b.scope
    return tuple((k,TermEvidence(s.term,GroupEvidence(s.membership,
                 EpochEvidence(s.checkpoint,e)))) for k,e in b.entries)

def encode(b):
    check_bundle(b);s=b.scope
    return seal([s.term,s.membership,s.checkpoint,
                 [[k,e.point,e.binding,e.content,e.authority] for k,e in b.entries]])

def decode(raw):
    need(type(raw) is bytes,'bundle_bytes')
    x=json.loads(raw)
    need(type(x) is list and len(x)==4 and type(x[3]) is list,'wire_schema')
    need(all(type(e) is list and len(e)==5 for e in x[3]),'wire_entry')
    b=Bundle(Scope(*x[:3]),tuple((k,ReadEvidence(p,b,c,a)) for k,p,b,c,a in x[3]))
    check_bundle(b);need(encode(b)==raw,'noncanonical_wire')
    return b

def refusal(key,exc):
    # Preserve observed refusal type and reason, not just an aggregate count.
    return (key,type(exc).__name__,str(exc))

class SharedRead:
    """One common scope per batch; R34/R33 still check each requested root.

    Lock order unchanged: R37 fence -> R36 unanimous pin -> R35 SQLite
    projection -> R34 terminal ledger. All returned bytes remain read-only.
    No atomicity of delivery after the scope is released.
    """
    def __init__(self,auth,paths,projection,controller):
        self.auth=auth;self.paths=paths;self.projection=projection
        self._fence=controller._fence;self._token=controller._token
    @contextmanager
    def _scope(self,expected=None):
        f=self._fence
        with f.use(self._token) as group:
            # Reuse R35's existing domain and file-alias guards, without
            # re-running its per-root common scope construction.
            ReadBoundary(self.auth,self.paths,self.projection,group.reader)
            if expected is not None:
                if expected.term!=f.tip:raise Held('HOLD:stale_coordinator_evidence')
                if expected.membership!=group.membership_tip:raise Held('HOLD:stale_membership_evidence')
            with group.pin() as rows:
                q=validate_history(self.projection.domain,rows)
                with self.projection.tx() as c:
                    self.projection.exact(c,rows)
                    scope=Scope(f.tip,group.membership_tip,sha(rows[-1]))
                    if expected is not None and expected.checkpoint!=scope.checkpoint:
                        raise Held('HOLD:stale_checkpoint_evidence')
                    yield scope,q
    def _root(self,key,q):
        self.auth.archive.binding(key)
        label=key.split('/')[0]
        tip,succ,mem=self.auth.archive.terminal(label)
        point=Point(label,tip,'GRAVE',succ,mem,q['generation'],
                    q['contexts'][label],tuple(q['revoked']))
        boundary=TerminalReadBoundary(self.auth,self.paths,
                        lambda k:point if k==label else None)
        return point,boundary
    def revalidate(self,keys):
        check_keys(keys);entries=[];rejected=[]
        with self._scope() as (s,q):
            for k in keys:
                try:
                    point,b=self._root(k,q);entries.append((k,b.revalidate(point,k)))
                except (ValueError,sqlite3.DatabaseError) as ex:rejected.append(refusal(k,ex))
        return Bundle(s,tuple(entries)),tuple(rejected)
    def read(self,bundle):
        check_bundle(bundle);accepted=[];rejected=[]
        with self._scope(bundle.scope) as (_,q):
            for k,e in bundle.entries:
                try:
                    point,b=self._root(k,q);accepted.append((k,b.read(point,k,e)))
                except (ValueError,sqlite3.DatabaseError) as ex:rejected.append(refusal(k,ex))
        return tuple(accepted),tuple(rejected)

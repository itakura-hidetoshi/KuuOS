"""R15 derivative of certified R14 core dbf95f5394692e02ebdb24ecf36c8fd4a76f7f72.
Typed mission rows share the original source acceptance transaction. Both
branches retain their distinct evidence constructors. No production effect,
canonical replacement, live migration or retirement is claimed.
"""
from dataclasses import dataclass
from hashlib import sha256
import hmac
import json
import sqlite3
from contextlib import contextmanager
from pathlib import Path
from typing import Mapping, Callable
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'r3'))
from minimal_core import (Scope, Receipt, Core, Result, PASS, BLOCKED, NO_DATA,
                          ROLES, canonical, digest, exact, nonempty, textset, Missing, Conflict)
sys.path.append(str(Path(__file__).resolve().parent.parent/'r13'))
from native_anchor import SCHEMA as NATIVE_SCHEMA
sys.path.append(str(Path(__file__).resolve().parent.parent/'r14'))
from review_cycle import SCHEMA as REVIEW_SCHEMA
from typed_mission import TypedLedger,SCHEMA as TYPED_SCHEMA

POLICY = 'KuuOS-Minimal-Core-R15-typed-mission-research-v1'
# Include the policy implementation in the authentication domain; R1 stays byte-identical.
POLICY_HASH = digest([POLICY, sha256(Path(__file__).read_bytes()).hexdigest(),
                      sha256((Path(__file__).resolve().parent.parent/'r3'/'minimal_core.py').read_bytes()).hexdigest(),
                      sha256((Path(__file__).resolve().parent.parent/'r3'/'durable_core.py').read_bytes()).hexdigest(),
                      sha256((Path(__file__).resolve().parent.parent/'r13'/'native_anchor.py').read_bytes()).hexdigest(),
                      sha256((Path(__file__).resolve().parent.parent/'r14'/'review_cycle.py').read_bytes()).hexdigest(),
                      sha256(Path(__file__).with_name('typed_mission.py').read_bytes()).hexdigest(),
                      sha256((Path(__file__).resolve().parent.parent/'r14'/'durable_core_review.py').read_bytes()).hexdigest(),
                      sha256((Path(__file__).resolve().parent.parent/'r13'/'durable_core_native.py').read_bytes()).hexdigest(),
                      *[sha256((Path(__file__).resolve().parent.parent/p).read_bytes()).hexdigest() for p in (
                        'r3/typed_handoff_adapter.py','r5/store_replay.py','r6/upper_replay.py',
                        'r7_r2/closed_loop_replay.py','r8_r2/next_cycle_replay.py','r9/redeliberation.py',
                        'r10/generation.py','r11/generation_v11.py','r11/dissent_transport.py',
                        'r11/authenticated_admission.py','r11_scope/durable_core_successor.py')]])

@dataclass(frozen=True)
class Envelope:
    receipt: Receipt
    tag: str


def sign(receipt: Receipt, secret: bytes) -> Envelope:
    # Issuer-side helper only. The model must not possess these secrets.
    return Envelope(receipt, hmac.new(secret, canonical([POLICY_HASH, receipt.ref]), sha256).hexdigest())

@dataclass(frozen=True)
class View:
    tip: str
    history: tuple[str, ...]
    debts: frozenset[str]
    counterevidence: frozenset[str]
    terminal_no_effect: bool = False
    conflicting_host_refs: tuple[str, ...] = ()
    active: bool = True
    inherited_debts: tuple[tuple[str,str], ...] = ()
    inherited_counterevidence: tuple[tuple[str,str], ...] = ()
    succession_refs: tuple[str, ...] = ()
    local_debts: frozenset[str] = frozenset()

class IntegrityError(RuntimeError): pass

SCHEMA = '''
CREATE TABLE IF NOT EXISTS meta(k TEXT PRIMARY KEY, v TEXT NOT NULL);
CREATE TABLE IF NOT EXISTS scopes(id TEXT PRIMARY KEY, mission TEXT NOT NULL, body TEXT NOT NULL);
CREATE UNIQUE INDEX IF NOT EXISTS scope_mission_cycle ON scopes(mission,json_extract(body,'$[2]'));
CREATE TABLE IF NOT EXISTS receipts(ref TEXT PRIMARY KEY, scope TEXT NOT NULL REFERENCES scopes(id),
 kind TEXT NOT NULL, issuer TEXT NOT NULL, parent TEXT NOT NULL, body BLOB NOT NULL, tag TEXT NOT NULL);
CREATE TABLE IF NOT EXISTS revoked(issuer TEXT PRIMARY KEY, at_ms INTEGER NOT NULL);
CREATE TABLE IF NOT EXISTS accepted(seq INTEGER PRIMARY KEY, scope TEXT NOT NULL REFERENCES scopes(id),
 ref TEXT UNIQUE NOT NULL REFERENCES receipts(ref), parent TEXT NOT NULL, at_ms INTEGER NOT NULL,
 reason TEXT NOT NULL);
CREATE INDEX IF NOT EXISTS accepted_scope ON accepted(scope,seq);
CREATE TABLE IF NOT EXISTS reservations(nonce TEXT PRIMARY KEY, invocation TEXT UNIQUE NOT NULL,
 scope TEXT NOT NULL REFERENCES scopes(id), ref TEXT UNIQUE NOT NULL REFERENCES accepted(ref));
CREATE TABLE IF NOT EXISTS attempts(seq INTEGER PRIMARY KEY, scope TEXT NOT NULL REFERENCES scopes(id),
 expected_tip TEXT NOT NULL, ref TEXT NOT NULL, observed_tip TEXT NOT NULL,
 status TEXT NOT NULL, reason TEXT NOT NULL, at_ms INTEGER NOT NULL,
 prev_hash TEXT NOT NULL, entry_hash TEXT UNIQUE NOT NULL);
CREATE TABLE IF NOT EXISTS successions(source TEXT PRIMARY KEY REFERENCES scopes(id),
 target TEXT UNIQUE NOT NULL REFERENCES scopes(id), ref TEXT UNIQUE NOT NULL,
 basis TEXT UNIQUE NOT NULL, compiler TEXT UNIQUE NOT NULL, body BLOB NOT NULL, tag TEXT NOT NULL,
 at_ms INTEGER NOT NULL);
CREATE TABLE IF NOT EXISTS succession_attempts(seq INTEGER PRIMARY KEY, ref TEXT NOT NULL,
 status TEXT NOT NULL, reason TEXT NOT NULL, at_ms INTEGER NOT NULL,
 prev_hash TEXT NOT NULL, entry_hash TEXT UNIQUE NOT NULL);
'''


@dataclass(frozen=True)
class TransitionEnvelope:
    body: bytes
    tag: str

def successor_context(mission,cycle,basis,plan_event):
    return digest(['r2-successor-context-v1',mission,cycle,basis,plan_event])

def validate_transition(p):
    keys={'version','source','target','source_image','previous_succession_ref','inherited_debts',
        'inherited_counterevidence','native','issued_at_ms','expires_at_ms','future_only','memory_overwrite',
        'execution_permission','authority_granted'}
    if type(p) is not dict or set(p)!=keys or p['version']!='r2_successor_transition_v1':
        raise Conflict('transition_schema')
    for k,v in [('future_only',True),('memory_overwrite',False),('execution_permission',False),('authority_granted',False)]:
        exact(p,k,v)
    def scope(x):
        if type(x) is not list or len(x)!=3 or any(type(y) is not str or not y.strip() for y in x[:2]) or type(x[2]) is not int or x[2]<0:
            raise Conflict('transition_scope')
        return Scope(*x)
    src=scope(p['source']);dst=scope(p['target'])
    if src.mission!=dst.mission or dst.cycle!=src.cycle+1:raise Conflict('same_mission_adjacent_cycle_required')
    if type(p['issued_at_ms']) is not int or type(p['expires_at_ms']) is not int or not 0<=p['issued_at_ms']<p['expires_at_ms']:
        raise Conflict('transition_time')
    n=p['native']
    fields={'mission','source_context','source_cycle','target_cycle','source_completion_ref','source_completion_evidence',
        'replan_basis','mission_plan_event_digest','compiler_receipt_digest','dissent_history_digest','verification_witness_digest'}
    if type(n) is not dict or set(n)!=fields:raise Conflict('native_binding_schema')
    for k,v in [('mission',src.mission),('source_context',src.context),('source_cycle',src.cycle),('target_cycle',dst.cycle),
                ('source_completion_ref',p['source_image']['tip']),('source_completion_evidence',p['source_image']['completion_evidence'])]:
        exact(n,k,v)
    for k in ('replan_basis','mission_plan_event_digest','compiler_receipt_digest','dissent_history_digest','verification_witness_digest'):
        x=nonempty(n,k)
        if len(x)!=64 or any(z not in '0123456789abcdef' for z in x):raise Conflict('native_digest_shape:'+k)
    if dst.context!=successor_context(src.mission,dst.cycle,n['replan_basis'],n['mission_plan_event_digest']):
        raise Conflict('target_context_binding')
    return p

def transition_tag(body,key):
    return hmac.new(key,canonical([POLICY_HASH,'mission-succession',sha256(body).hexdigest()]),sha256).hexdigest()

def sign_transition(body,secret):
    """Issuer-side helper ONLY; caller must independently verify native claims.
    Tests use deterministic fixture keys, never production credentials.
    """
    if type(body) is not bytes:raise Conflict('transition_body_type')
    p=json.loads(body)
    if canonical(p)!=body:raise Conflict('transition_noncanonical')
    validate_transition(p)
    return TransitionEnvelope(body,transition_tag(body,secret))

def authenticate_transition(env,key):
    if type(env) is not TransitionEnvelope or type(env.body) is not bytes or type(env.tag) is not str:
        raise Conflict('transition_envelope_type')
    if not hmac.compare_digest(transition_tag(env.body,key),env.tag):raise Conflict('transition_authentication_failed')
    p=json.loads(env.body)
    if canonical(p)!=env.body:raise Conflict('transition_noncanonical')
    return validate_transition(p)

class DurableCore(TypedLedger):
    _native_policy=POLICY_HASH
    _native_integrity=IntegrityError
    def __init__(self, path, keys: Mapping[str, bytes], clock: Callable[[], int]):
        self.path = str(path)
        self._keys = dict(keys)
        if set(self._keys) != set(ROLES.values()) or any(type(k) is not bytes or len(k)<32 for k in self._keys.values()) or len(set(self._keys.values())) != len(self._keys):
            raise ValueError('distinct role keys of at least 32 bytes required')
        self._clock = clock
        # Test keyring identity only, not key rotation. No keys are stored in SQLite.
        identity = digest(sorted((r, sha256(k).hexdigest()) for r,k in self._keys.items()))
        with self._connection() as c:
            # Never alter an existing v1 database, even on a failed open.
            c.execute('BEGIN IMMEDIATE')
            if c.execute("SELECT 1 FROM sqlite_master WHERE type='table' AND name='meta'").fetchone():
                row=c.execute("SELECT v FROM meta WHERE k='policy'").fetchone()
                if row is None or row[0]!=POLICY_HASH: raise IntegrityError('policy_mismatch')
            elif c.execute("SELECT 1 FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'").fetchone():
                raise IntegrityError('unknown_store_schema')
            for statement in (SCHEMA+NATIVE_SCHEMA+REVIEW_SCHEMA+TYPED_SCHEMA).split(';'):
                if statement.strip():c.execute(statement)
            for table in ('meta','scopes','receipts','revoked','accepted','reservations','attempts','successions','succession_attempts','native_commits','native_attempts','review_commits','review_attempts','typed_mission_rows'):
                for verb in ('UPDATE','DELETE'):
                    c.execute(f"CREATE TRIGGER IF NOT EXISTS no_{verb.lower()}_{table} BEFORE {verb} ON {table} BEGIN SELECT RAISE(ABORT,'append_only'); END")
            for k,v in [('policy',POLICY_HASH),('keyring',identity)]:
                c.execute('INSERT OR IGNORE INTO meta VALUES (?,?)',(k,v))
                if c.execute('SELECT v FROM meta WHERE k=?',(k,)).fetchone()[0]!=v: raise IntegrityError(k+'_mismatch')
            c.commit()
            c.execute('PRAGMA journal_mode=WAL')

    @contextmanager
    def _connection(self):
        c=sqlite3.connect(self.path, timeout=30, isolation_level=None)
        c.row_factory=sqlite3.Row
        c.execute('PRAGMA foreign_keys=ON')
        c.execute('PRAGMA recursive_triggers=ON')
        c.execute('PRAGMA synchronous=FULL')
        try: yield c
        finally:
            if c.in_transaction: c.rollback()
            c.close()

    @contextmanager
    def _tx(self):
        with self._connection() as c:
            c.execute('BEGIN IMMEDIATE')
            self._typed_sync(c)
            yield c
            self._typed_sync(c,append=True)
            c.commit()

    @staticmethod
    def _scope_body(s):
        if not isinstance(s,Scope) or any(type(x) is not str or not x.strip() for x in (s.mission,s.context)) or type(s.cycle) is not int or s.cycle<0:
            raise ValueError('invalid_scope')
        return canonical([s.mission,s.context,s.cycle]).decode()

    def provision(self,s):
        """Trusted administrator only; not exposed to the generator. No automatic cycle transition."""
        body=self._scope_body(s); sid=digest(json.loads(body))
        with self._tx() as c:
            self._native_checked(c)
            if c.execute('SELECT 1 FROM native_commits WHERE mission=?',(s.mission,)).fetchone():
                raise Conflict('native_mission_not_abstract_provisionable')
            old=c.execute('SELECT id FROM scopes WHERE mission=?',(s.mission,)).fetchall()
            if old and sid not in {x[0] for x in old}: raise Conflict('mission_successor_requires_authenticated_transition')
            c.execute('INSERT OR IGNORE INTO scopes VALUES (?,?,?)',(sid,s.mission,body))
        return sid

    def _sid(self,c,s):
        body=self._scope_body(s); sid=digest(json.loads(body))
        row=c.execute('SELECT body FROM scopes WHERE id=?',(sid,)).fetchone()
        if row is None: raise Missing('unprovisioned_scope')
        if row[0]!=body: raise IntegrityError('scope_mismatch')
        return sid

    def _now(self):
        now=self._clock()
        if type(now) is not int or now<0: raise IntegrityError('clock_invalid')
        return now

    def _authenticate(self,e):
        r=e.receipt
        if ROLES.get(r.kind)!=r.issuer or r.issuer not in self._keys: raise Conflict('issuer_role')
        if not hmac.compare_digest(sign(r,self._keys[r.issuer]).tag,e.tag): raise Conflict('authentication_failed')
        b=json.loads(r.body)
        if not isinstance(b,dict) or canonical(b)!=r.body: raise Conflict('noncanonical_body')
        return b

    def register(self,e: Envelope):
        """Ingest signed data only; not a transition, not an authorization."""
        self._authenticate(e); r=e.receipt
        with self._tx() as c:
            self._native_checked(c)
            sid=self._sid(c,r.scope)
            c.execute('INSERT OR IGNORE INTO receipts VALUES (?,?,?,?,?,?,?)',(r.ref,sid,r.kind,r.issuer,r.parent,r.body,e.tag))
            if self._load(c,r.ref)!=e: raise IntegrityError('receipt_collision')
        return r.ref

    def revoke_role(self,issuer):
        """Trusted administration. All subsequent admissions for this role stop; history remains."""
        if issuer not in self._keys: raise ValueError('unknown_role')
        with self._tx() as c:
            self._native_checked(c)
            now=self._now()
            last=self._last_time(c)
            if last is not None and now<last: raise IntegrityError('clock_regression')
            c.execute('INSERT OR IGNORE INTO revoked VALUES (?,?)',(issuer,now))

    @staticmethod
    def _last_time(c):
        return c.execute('SELECT max(t) FROM (SELECT max(at_ms) AS t FROM accepted UNION ALL SELECT max(at_ms) FROM attempts UNION ALL SELECT max(at_ms) FROM revoked UNION ALL SELECT max(at_ms) FROM succession_attempts UNION ALL SELECT max(at_ms) FROM native_attempts UNION ALL SELECT max(at_ms) FROM review_attempts)').fetchone()[0]

    def _load(self,c,ref):
        row=c.execute('SELECT r.*,s.body AS scope_body FROM receipts r JOIN scopes s ON r.scope=s.id WHERE ref=?',(ref,)).fetchone()
        if row is None: return None
        scope=Scope(*json.loads(row['scope_body']))
        r=Receipt(row['kind'],row['issuer'],scope,row['parent'],row['body']); e=Envelope(r,row['tag'])
        if r.ref!=ref or digest(json.loads(row['scope_body']))!=row['scope']: raise IntegrityError('receipt_ref_mismatch')
        try: self._authenticate(e)
        except (Conflict,ValueError,TypeError) as exc: raise IntegrityError('stored_receipt_invalid') from exc
        return e

    @staticmethod
    def _no_effect(core,r,b):
        # R2 extension: trusted host adapter reports conclusive absence of an effect.
        # It MUST bind the original reservation. Not a proof of external reality.
        if not core.history or core.history[-1]!=core._ref('capability'): raise Conflict('no_effect_requires_reservation')
        cap=core._body('capability')
        exact(b,'capability_ref',core._ref('capability'))
        for k in ('invocation','operation','input_digest','criterion'): exact(b,k,cap[k])
        exact(b,'outcome','NO_EFFECT_CONFIRMED'); exact(b,'conclusive',True)
        nonempty(b,'reconciliation_evidence_digest')
        counter=core.counterevidence | (textset(b,'counterevidence') if 'counterevidence' in b else set())
        return View(r.ref,core.history+(r.ref,),frozenset({'replan'}),frozenset(counter),True)

    def _reconstruct(self,c,s,sid):
        now=[0]; records={}; core=Core(s,records.get,lambda:now[0]); terminal=None; last=-1
        for row in c.execute('SELECT * FROM accepted WHERE scope=? ORDER BY seq',(sid,)):
            e=self._load(c,row['ref'])
            if e is None or terminal is not None or row['parent']!=core.tip or row['at_ms']<last or e.receipt.scope!=s or e.receipt.parent!=row['parent']: raise IntegrityError('accepted_chain_invalid')
            r=e.receipt; b=json.loads(r.body); now[0]=row['at_ms']; last=now[0]; records[r.ref]=r
            if r.kind=='host' and b.get('outcome')=='NO_EFFECT_CONFIRMED':
                try: terminal=self._no_effect(core,r,b)
                except (Missing,Conflict,KeyError) as exc: raise IntegrityError('reconciliation_invalid') from exc
                expected='RECONCILED_NO_EFFECT'
            else:
                out=core.submit(row['parent'],r.ref)
                if out.status!=PASS or out.reason=='REPLAYED_NO_EFFECT': raise IntegrityError('accepted_replay_invalid:'+out.reason)
                expected=out.reason
            if expected!=row['reason']: raise IntegrityError('accepted_reason_mismatch')
            if r.kind=='capability':
                reserve=c.execute('SELECT nonce,invocation,scope FROM reservations WHERE ref=?',(r.ref,)).fetchone()
                if reserve is None or tuple(reserve)!=(b['nonce'],b['invocation'],sid): raise IntegrityError('reservation_missing_or_mismatch')
        # Detect an extra reservation pointing at a non-capability row in this scope.
        reserves=c.execute('SELECT count(*) FROM reservations WHERE scope=?',(sid,)).fetchone()[0]
        if reserves!=len(core.spent): raise IntegrityError('reservation_count_mismatch')
        return core,records,now,terminal,last

    @staticmethod
    def _view(core,terminal):
        return terminal or View(core.tip,core.history,core.debts,core.counterevidence)

    def _local_view(self,c,sid,core,terminal):
        view=self._view(core,terminal)
        attempts=self._checked_attempts(c)
        scope_attempts=[a for a in attempts if a['scope']==sid]
        accepted=[dict(row) for row in c.execute('SELECT * FROM accepted WHERE scope=? ORDER BY seq',(sid,))]
        admitted=[a for a in scope_attempts if a['status']==PASS and a['reason']!='REPLAYED_NO_EFFECT']
        if [(a['ref'],a['parent'],a['at_ms'],a['reason']) for a in accepted] != [(a['ref'],a['expected_tip'],a['at_ms'],a['reason']) for a in admitted] or any(a['observed_tip']!=a['ref'] for a in admitted):
            raise IntegrityError('admission_attempt_mismatch')
        refs=tuple(dict.fromkeys(a['ref'] for a in scope_attempts if a['reason']=='host_reconciliation_conflict'))
        for ref in refs:
            e=self._load(c,ref)
            if e is None or e.receipt.scope!=core.scope or not self._host_conflicts(c,core,terminal,e.receipt,json.loads(e.receipt.body)):
                raise IntegrityError('conflict_receipt_invalid')
        if not refs: return view
        return View(view.tip,view.history,view.debts|{'effect_resolution','observation','verification'},
                    view.counterevidence|frozenset(refs),view.terminal_no_effect,refs)

    def _host_conflicts(self,c,core,terminal,r,b):
        # Compare only authenticated, conclusive reports bound to the SAME reservation.
        # A historical terminal finding is retained, not rewritten.
        if r.kind!='host' or ('host' not in core._records and terminal is None): return False
        cap=core._body('capability'); ref=core._ref('capability')
        if r.parent!=ref: return False
        try:
            exact(b,'capability_ref',ref)
            for k in ('invocation','operation','input_digest','criterion'): exact(b,k,cap[k])
            outcome=nonempty(b,'outcome')
            if outcome=='NO_EFFECT_CONFIRMED':
                exact(b,'conclusive',True); nonempty(b,'reconciliation_evidence_digest')
            elif outcome=='EFFECT_RECORDED': nonempty(b,'effect_digest')
            else: return False
        except (Missing,Conflict,KeyError): return False
        old=json.loads(self._load(c,terminal.tip).receipt.body) if terminal else core._body('host')
        return old['outcome']!=outcome or (outcome=='EFFECT_RECORDED' and old['effect_digest']!=b['effect_digest'])

    def _source_image(self,c,sid,core,terminal):
        # Immutable accepted-history view. Late contradictory host reports are
        # tracked separately by _local_view and inherited by descendants.
        v=self._view(core,terminal)
        completion=self._load(c,v.tip)
        if completion is None: raise Missing('source_completion_receipt_missing')
        r=completion.receipt;b=json.loads(r.body)
        if r.kind=='learn':
            kind='learn';evidence=nonempty(b,'delta_digest')
        elif r.kind=='host' and v.terminal_no_effect:
            kind='reconciled_no_effect';evidence=nonempty(b,'reconciliation_evidence_digest')
        else: raise Conflict('source_cycle_not_closed')
        if 'replan' not in v.debts or 'effect_resolution' in v.debts:
            raise Conflict('source_completion_debt_invalid')
        return dict(tip=v.tip,history_sha256=digest(list(v.history)),completion_kind=kind,completion_evidence=evidence,
            local_debts=sorted(v.debts),counterevidence=sorted(v.counterevidence),
            terminal_no_effect=v.terminal_no_effect,
            reservations=[list(x) for x in c.execute('SELECT nonce,invocation,ref FROM reservations WHERE scope=? ORDER BY nonce',(sid,))])

    def _scope_by_id(self,c,sid):
        row=c.execute('SELECT body FROM scopes WHERE id=?',(sid,)).fetchone()
        if row is None:raise IntegrityError('succession_scope_missing')
        s=Scope(*json.loads(row[0]))
        if self._sid(c,s)!=sid:raise IntegrityError('succession_scope_identity')
        return s

    def _checked_successions(self,c):
        accepted={}
        for row in c.execute('SELECT * FROM successions'):
            try:
                p=authenticate_transition(TransitionEnvelope(row['body'],row['tag']),self._keys['mission'])
                src=Scope(*p['source']);dst=Scope(*p['target'])
                if row['source']!=self._sid(c,src) or row['target']!=self._sid(c,dst) or row['ref']!=digest(p) or \
                    row['basis']!=p['native']['replan_basis'] or row['compiler']!=p['native']['compiler_receipt_digest'] or \
                    not p['issued_at_ms']<=row['at_ms']<p['expires_at_ms']:
                    raise IntegrityError('succession_index_mismatch')
                accepted[row['ref']]=row
            except (Conflict,Missing,ValueError,TypeError,KeyError) as e:raise IntegrityError('stored_succession_invalid') from e
        prev='genesis';last=-1;logged=set()
        for i,row in enumerate(c.execute('SELECT * FROM succession_attempts ORDER BY seq'),1):
            fields=[row[k] for k in ('ref','status','reason','at_ms','prev_hash')]
            if row['seq']!=i or row['prev_hash']!=prev or row['entry_hash']!=digest(fields) or row['at_ms']<last:
                raise IntegrityError('succession_attempt_chain_invalid')
            if row['status']==PASS and row['reason']=='SUCCESSOR_COMMITTED_NO_DISPATCH':
                ref=row['ref']
                if ref not in accepted or ref in logged or accepted[ref]['at_ms']!=row['at_ms']:
                    raise IntegrityError('succession_attempt_binding')
                logged.add(ref)
            prev=row['entry_hash'];last=row['at_ms']
        if set(accepted)!=logged:raise IntegrityError('unlogged_succession')
        return accepted,prev

    def _obstructed_view(self,c,sid,core,terminal):
        self._native_checked(c)
        accepted,_=self._checked_successions(c)
        scope=core.scope
        ids={x[0] for x in c.execute('SELECT id FROM scopes WHERE mission=?',(scope.mission,))}
        edges={x['source']:x for x in accepted.values() if x['source'] in ids or x['target'] in ids}
        if any(x['source'] not in ids or x['target'] not in ids for x in edges.values()):
            raise IntegrityError('cross_mission_succession')
        targets={x['target'] for x in edges.values()}
        roots=ids-targets
        if len(roots)!=1:raise IntegrityError('mission_lineage_root')
        ordered=[];node=next(iter(roots));incoming=''
        frozen_debts=set();frozen_counter=set()
        while node not in ordered:
            ordered.append(node)
            if node not in edges:break
            row=edges[node];p=json.loads(row['body'])
            src=self._scope_by_id(c,node);dst=self._scope_by_id(c,row['target'])
            cc,_,_,tt,_=self._reconstruct(c,src,node)
            if p['source_image']!=self._source_image(c,node,cc,tt) or p['previous_succession_ref']!=incoming:
                raise IntegrityError('succession_source_history_mismatch')
            if p['inherited_debts']!=[list(x) for x in sorted(frozen_debts)] or p['inherited_counterevidence']!=[list(x) for x in sorted(frozen_counter)]:
                raise IntegrityError('succession_ancestral_image_mismatch')
            frozen_debts.update((node,k) for k in p['source_image']['local_debts'])
            frozen_counter.update((node,k) for k in p['source_image']['counterevidence'])
            if dst.cycle!=src.cycle+1 or dst.mission!=src.mission:
                raise IntegrityError('succession_not_adjacent')
            # No accepted receipt of the retired source can appear after transfer.
            if c.execute('SELECT 1 FROM accepted WHERE scope=? AND at_ms>?',(node,row['at_ms'])).fetchone():
                raise IntegrityError('historical_source_changed')
            incoming=row['ref'];node=row['target']
        if set(ordered)!=ids or len(edges)!=len(ids)-1 or sid not in ordered:
            raise IntegrityError('mission_lineage_not_linear')
        local=self._local_view(c,sid,core,terminal);past=ordered[:ordered.index(sid)]
        inherited=set();counter=set();conflicts=list(local.conflicting_host_refs);refs=[]
        for ancestor in past:
            r=edges[ancestor];refs.append(r['ref'])
            sc=self._scope_by_id(c,ancestor)
            cc,_,_,tt,_=self._reconstruct(c,sc,ancestor)
            av=self._local_view(c,ancestor,cc,tt)
            inherited.update((ancestor,k) for k in av.debts)
            counter.update((ancestor,k) for k in av.counterevidence)
            conflicts.extend(av.conflicting_host_refs)
        return View(local.tip,local.history,local.debts|frozenset(x[1] for x in inherited),
            local.counterevidence|frozenset(x[1] for x in counter),local.terminal_no_effect,
            tuple(dict.fromkeys(conflicts)),sid not in edges,tuple(sorted(inherited)),tuple(sorted(counter)),tuple(refs),local.debts)

    def transition_claim(self,source,target,native,issued_at_ms,expires_at_ms):
        """Read-only unsigned request for a separate trusted mission verifier.
        Native digests here are claims, not proof of native semantic validity.
        """
        with self._connection() as c:
            c.execute('BEGIN')
            sid=self._sid(c,source)
            core,_,_,terminal,_=self._reconstruct(c,source,sid)
            view=self._obstructed_view(c,sid,core,terminal)
            if not view.active:raise Conflict('historical_scope_no_successor')
            if view.conflicting_host_refs:raise Conflict('unresolved_host_reconciliation_conflict')
            p=dict(version='r2_successor_transition_v1',source=[source.mission,source.context,source.cycle],
                target=[target.mission,target.context,target.cycle],source_image=self._source_image(c,sid,core,terminal),
                previous_succession_ref=view.succession_refs[-1] if view.succession_refs else '',
                inherited_debts=[list(x) for x in view.inherited_debts],inherited_counterevidence=[list(x) for x in view.inherited_counterevidence],
                native=native,issued_at_ms=issued_at_ms,expires_at_ms=expires_at_ms,
                future_only=True,memory_overwrite=False,execution_permission=False,authority_granted=False)
            validate_transition(p)
            return canonical(p)

    def advance(self,envelope):
        """Single transaction: authenticate, compare source, create adjacent
        successor, freeze source selection and reserve basis/compiler identity.
        Exact replays have no new effect. No dispatch.
        """
        with self._tx() as c:
            self._native_checked(c)
            accepted,prev=self._checked_successions(c)
            now=self._now();last=self._last_time(c)
            if last is not None and now<last:raise IntegrityError('clock_regression')
            ref=digest(['invalid_transition'])
            try:
                if type(envelope) is TransitionEnvelope and type(envelope.body) is bytes:
                    ref=sha256(envelope.body).hexdigest()
                p=authenticate_transition(envelope,self._keys['mission'])
                ref=digest(p);source=Scope(*p['source']);target=Scope(*p['target'])
                if ref in accepted:
                    row=accepted[ref]
                    if row['body']!=envelope.body or row['tag']!=envelope.tag:raise Conflict('transition_collision')
                    sid=self._sid(c,source);cc,_,_,tt,_=self._reconstruct(c,source,sid)
                    self._obstructed_view(c,sid,cc,tt)
                    tid=self._sid(c,target);cc,_,_,tt,_=self._reconstruct(c,target,tid)
                    self._obstructed_view(c,tid,cc,tt)
                    status,reason=PASS,'REPLAYED_NO_EFFECT'
                else:
                    if c.execute("SELECT 1 FROM revoked WHERE issuer='mission'").fetchone():raise Conflict('issuer_revoked')
                    if not p['issued_at_ms']<=now<p['expires_at_ms']:raise Conflict('transition_not_current')
                    sid=self._sid(c,source);core,_,_,terminal,_=self._reconstruct(c,source,sid)
                    v=self._obstructed_view(c,sid,core,terminal)
                    if not v.active:raise Conflict('historical_scope_no_successor')
                    if v.conflicting_host_refs:raise Conflict('unresolved_host_reconciliation_conflict')
                    if p['source_image']!=self._source_image(c,sid,core,terminal):raise Conflict('source_image_changed')
                    if p['previous_succession_ref']!=(v.succession_refs[-1] if v.succession_refs else '') or \
                        p['inherited_debts']!=[list(x) for x in v.inherited_debts] or \
                        p['inherited_counterevidence']!=[list(x) for x in v.inherited_counterevidence]:
                        raise Conflict('ancestral_obligations_changed')
                    body=self._scope_body(target);tid=digest(json.loads(body))
                    if c.execute("SELECT 1 FROM scopes WHERE mission=? AND json_extract(body,'$[2]')=?",(target.mission,target.cycle)).fetchone():
                        raise Conflict('successor_cycle_already_exists')
                    n=p['native']
                    if c.execute('SELECT 1 FROM native_commits WHERE basis=? OR compiler=?',(n['replan_basis'],n['compiler_receipt_digest'])).fetchone():
                        raise Conflict('native_successor_receipt_already_consumed')
                    if c.execute('SELECT 1 FROM successions WHERE basis=? OR compiler=?',(n['replan_basis'],n['compiler_receipt_digest'])).fetchone():
                        raise Conflict('successor_receipt_already_consumed')
                    c.execute('INSERT INTO scopes VALUES (?,?,?)',(tid,target.mission,body))
                    c.execute('INSERT INTO successions VALUES (?,?,?,?,?,?,?,?)',
                        (sid,tid,ref,n['replan_basis'],n['compiler_receipt_digest'],envelope.body,envelope.tag,now))
                    status,reason=PASS,'SUCCESSOR_COMMITTED_NO_DISPATCH'
            except Missing as e:status,reason=NO_DATA,str(e)
            except (Conflict,ValueError,TypeError,KeyError,UnicodeError) as e:status,reason=BLOCKED,str(e)
            fields=[ref,status,reason,now,prev]
            c.execute('INSERT INTO succession_attempts(ref,status,reason,at_ms,prev_hash,entry_hash) VALUES(?,?,?,?,?,?)',(*fields,digest(fields)))
            return Result(status,reason,ref,'R2 successor research scope; no execution permission')

    def view(self,s):
        with self._connection() as c:
            c.execute('BEGIN'); sid=self._sid(c,s)
            core,_,_,terminal,_=self._reconstruct(c,s,sid)
            return self._obstructed_view(c,sid,core,terminal)

    def _log(self,c,sid,tip,ref,view,status,reason,now):
        row=c.execute('SELECT entry_hash FROM attempts ORDER BY seq DESC LIMIT 1').fetchone(); prev=row[0] if row else 'genesis'
        fields=[sid,tip,ref,view.tip,status,reason,now,prev]
        c.execute('INSERT INTO attempts(scope,expected_tip,ref,observed_tip,status,reason,at_ms,prev_hash,entry_hash) VALUES (?,?,?,?,?,?,?,?,?)',(*fields,digest(fields)))
        return Result(status,reason,view.tip,'R2 isolated durable reference model; no dispatch or authority')

    def submit(self,s,expected_tip,receipt_ref):
        """Single transaction: admission, append, reservation, and audit attempt.
        An unavailable store raises, never grants permission. No external dispatch.
        """
        if not isinstance(expected_tip,str) or not isinstance(receipt_ref,str): raise ValueError('invalid_reference')
        with self._tx() as c:
            sid=self._sid(c,s); core,records,clock,terminal,last=self._reconstruct(c,s,sid)
            view=self._obstructed_view(c,sid,core,terminal); now=self._now(); clock[0]=now
            last_attempt=self._last_time(c)
            if now<last or (last_attempt is not None and now<last_attempt): raise IntegrityError('clock_regression')
            try:
                if receipt_ref in view.history:
                    e=self._load(c,receipt_ref)
                    if e.receipt.parent!=expected_tip: raise Conflict('replay_parent')
                    return self._log(c,sid,expected_tip,receipt_ref,view,PASS,'REPLAYED_NO_EFFECT',now)
                e=self._load(c,receipt_ref)
                if e is None:
                    if expected_tip!=view.tip: raise Conflict('stale_tip')
                    raise Missing('receipt_not_in_trusted_store')
                r=e.receipt; b=json.loads(r.body)
                if r.scope!=s: raise Conflict('scope')
                if c.execute('SELECT 1 FROM revoked WHERE issuer=?',(r.issuer,)).fetchone(): raise Conflict('issuer_revoked')
                if expected_tip==r.parent and self._host_conflicts(c,core,terminal,r,b):
                    raise Conflict('host_reconciliation_conflict')
                if not view.active: raise Conflict('historical_scope_no_new_admission')
                if expected_tip!=view.tip: raise Conflict('stale_tip')
                if r.parent!=view.tip: raise Conflict('parent')
                if view.conflicting_host_refs: raise Conflict('unresolved_host_reconciliation_conflict')
                if terminal is not None: raise Conflict('cycle_closed_no_effect')
                records[r.ref]=r
                if r.kind=='capability':
                    if any(kind!='replan' for _,kind in view.inherited_debts):
                        raise Conflict('inherited_obligations_unresolved')
                    nonce=nonempty(b,'nonce'); invocation=nonempty(b,'invocation')
                    if c.execute('SELECT 1 FROM native_commits WHERE authorization_id=? OR authorization_digest=? OR invocation_id=? OR invocation_digest=?',(nonce,nonce,invocation,invocation)).fetchone():
                        raise Conflict('native_reservation_identity_already_spent')
                    if c.execute('SELECT 1 FROM reservations WHERE nonce=? OR invocation=?',(nonce,invocation)).fetchone(): raise Conflict('global_reservation_already_spent')
                if r.kind=='host' and b.get('outcome')=='NO_EFFECT_CONFIRMED':
                    terminal=self._no_effect(core,r,b); reason='RECONCILED_NO_EFFECT'
                else:
                    result=core.submit(expected_tip,r.ref)
                    if result.status!=PASS:
                        return self._log(c,sid,expected_tip,receipt_ref,view,result.status,result.reason,now)
                    reason=result.reason
                c.execute('INSERT INTO accepted(scope,ref,parent,at_ms,reason) VALUES (?,?,?,?,?)',(sid,r.ref,r.parent,now,reason))
                if r.kind=='capability':
                    c.execute('INSERT INTO reservations VALUES (?,?,?,?)',(nonce,invocation,sid,r.ref))
                return self._log(c,sid,expected_tip,receipt_ref,self._view(core,terminal),PASS,reason,now)
            except Missing as exc: status,reason=NO_DATA,str(exc)
            except (Conflict,KeyError,TypeError,ValueError) as exc: status,reason=BLOCKED,str(exc)
            return self._log(c,sid,expected_tip,receipt_ref,view,status,reason,now)

    @staticmethod
    def _checked_attempts(c):
        rows=[dict(r) for r in c.execute('SELECT * FROM attempts ORDER BY seq')]
        prev='genesis'
        for i,r in enumerate(rows,1):
            fields=[r[k] for k in ('scope','expected_tip','ref','observed_tip','status','reason','at_ms','prev_hash')]
            if r['seq']!=i or r['prev_hash']!=prev or digest(fields)!=r['entry_hash']: raise IntegrityError('attempt_chain_invalid')
            prev=r['entry_hash']
        return tuple(rows)

    def attempts(self):
        with self._connection() as c:
            c.execute('BEGIN'); return self._checked_attempts(c)

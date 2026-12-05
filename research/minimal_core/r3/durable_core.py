"""R2 reference monitor: authenticated envelopes, SQLite CAS and recovery.
No host dispatch. HMAC keys, clock, DB access and adapter judgments are trusted.
R1 policy is unchanged; single-cycle per scope, shared nonce/invocation registry.
"""
from dataclasses import dataclass
from hashlib import sha256
import hmac
import json
import sqlite3
from contextlib import contextmanager
from pathlib import Path
from typing import Mapping, Callable
from minimal_core import (Scope, Receipt, Core, Result, PASS, BLOCKED, NO_DATA,
                          ROLES, canonical, digest, exact, nonempty, textset, Missing, Conflict)

POLICY = 'KuuOS-Minimal-Core-R2-v1'
# Include the policy implementation in the authentication domain; R1 stays byte-identical.
POLICY_HASH = digest([POLICY, sha256(Path(__file__).read_bytes()).hexdigest(),
                      sha256(Path(__file__).with_name('minimal_core.py').read_bytes()).hexdigest()])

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

class IntegrityError(RuntimeError): pass

SCHEMA = '''
CREATE TABLE IF NOT EXISTS meta(k TEXT PRIMARY KEY, v TEXT NOT NULL);
CREATE TABLE IF NOT EXISTS scopes(id TEXT PRIMARY KEY, mission TEXT UNIQUE NOT NULL, body TEXT NOT NULL);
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
'''

class DurableCore:
    def __init__(self, path, keys: Mapping[str, bytes], clock: Callable[[], int]):
        self.path = str(path)
        self._keys = dict(keys)
        if set(self._keys) != set(ROLES.values()) or any(type(k) is not bytes or len(k)<32 for k in self._keys.values()) or len(set(self._keys.values())) != len(self._keys):
            raise ValueError('distinct role keys of at least 32 bytes required')
        self._clock = clock
        # Test keyring identity only, not key rotation. No keys are stored in SQLite.
        identity = digest(sorted((r, sha256(k).hexdigest()) for r,k in self._keys.items()))
        with self._connection() as c:
            c.execute('PRAGMA journal_mode=WAL')
            c.executescript(SCHEMA)
            for table in ('meta','scopes','receipts','revoked','accepted','reservations','attempts'):
                for verb in ('UPDATE','DELETE'):
                    c.execute(f"CREATE TRIGGER IF NOT EXISTS no_{verb.lower()}_{table} BEFORE {verb} ON {table} BEGIN SELECT RAISE(ABORT,'append_only'); END")
            c.execute('BEGIN IMMEDIATE')
            for k,v in [('policy',POLICY_HASH),('keyring',identity)]:
                c.execute('INSERT OR IGNORE INTO meta VALUES (?,?)',(k,v))
                if c.execute('SELECT v FROM meta WHERE k=?',(k,)).fetchone()[0]!=v: raise IntegrityError(k+'_mismatch')
            c.commit()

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
            yield c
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
            old=c.execute('SELECT id FROM scopes WHERE mission=?',(s.mission,)).fetchone()
            if old is not None and old[0]!=sid: raise Conflict('mission_replan_not_implemented')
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
            sid=self._sid(c,r.scope)
            c.execute('INSERT OR IGNORE INTO receipts VALUES (?,?,?,?,?,?,?)',(r.ref,sid,r.kind,r.issuer,r.parent,r.body,e.tag))
            if self._load(c,r.ref)!=e: raise IntegrityError('receipt_collision')
        return r.ref

    def revoke_role(self,issuer):
        """Trusted administration. All subsequent admissions for this role stop; history remains."""
        if issuer not in self._keys: raise ValueError('unknown_role')
        with self._tx() as c:
            now=self._now()
            last=self._last_time(c)
            if last is not None and now<last: raise IntegrityError('clock_regression')
            c.execute('INSERT OR IGNORE INTO revoked VALUES (?,?)',(issuer,now))

    @staticmethod
    def _last_time(c):
        return c.execute('SELECT max(t) FROM (SELECT max(at_ms) AS t FROM accepted UNION ALL SELECT max(at_ms) FROM attempts UNION ALL SELECT max(at_ms) FROM revoked)').fetchone()[0]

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

    def _obstructed_view(self,c,sid,core,terminal):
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
                if expected_tip!=view.tip: raise Conflict('stale_tip')
                if r.parent!=view.tip: raise Conflict('parent')
                if view.conflicting_host_refs: raise Conflict('unresolved_host_reconciliation_conflict')
                if terminal is not None: raise Conflict('cycle_closed_no_effect')
                records[r.ref]=r
                if r.kind=='capability':
                    nonce=nonempty(b,'nonce'); invocation=nonempty(b,'invocation')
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

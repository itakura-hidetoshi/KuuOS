"""R13 native anchor admission: exact native replay, never invent R2 receipts.
A separate policy generation of R2 may retain both abstract and native missions.
Native fixture history is admitted once as a Learn->Plan anchor, not as a host
dispatch or a proof of production authority. Trusted keys and source registry
are fixture assumptions. No migration of an already occupied abstract mission.
"""
from __future__ import annotations
from dataclasses import dataclass,fields
from hashlib import sha256
from pathlib import Path
import hmac,json,sys
ROOT=Path(__file__).resolve().parent.parent
sys.path.insert(0,str(ROOT/'r11'))
sys.path.insert(0,str(ROOT/'r3'))
from minimal_core import Scope,digest as r2_digest,Conflict,Missing,PASS,BLOCKED,NO_DATA
from dissent_transport import audit_successor,seal,unpack,digest
from authenticated_admission import mission_receipt,project_r2
from closed_loop_replay import LoopWitness,MissionTail,audit_loop
from upper_replay import Stage,ReplanWitness
from store_replay import StoreTrace
from typed_handoff_adapter import InitRequest,Missing as NativeMissing,Conflict as NativeConflict

PIN='20bff292bf132a629ebcb754409552e14dbb9aa6'
TREE='5a2ece3fc3c556c5e0387e015ef69db4539d5d07'
TYPES={x.__name__:x for x in (LoopWitness,MissionTail,Stage,ReplanWitness,StoreTrace,InitRequest)}

def require(ok,label):
    if not ok:raise Conflict(label)

def wire(x):
    """Reversible type-tagged encoding of the exact dataclass witness.
    No pickle, arbitrary constructor name, or implicit bytes-to-text conversion."""
    if type(x) in (str,int,bool,type(None)):return x
    if type(x) is bytes:return {'bytes':x.hex()}
    if type(x) is tuple:return {'tuple':[wire(a) for a in x]}
    if type(x) in TYPES.values():
        return {'type':type(x).__name__,'fields':{f.name:wire(getattr(x,f.name)) for f in fields(x)}}
    raise Conflict('unsupported_witness_wire_type')

def unwire(x,depth=0):
    require(depth<32,'witness_wire_depth')
    if type(x) in (str,int,bool,type(None)):return x
    require(type(x) is dict,'witness_wire_shape')
    if set(x)=={'bytes'}:
        require(type(x['bytes']) is str,'witness_wire_bytes')
        try:z=bytes.fromhex(x['bytes'])
        except ValueError as exc:raise Conflict('witness_wire_hex') from exc
        require(z.hex()==x['bytes'],'witness_wire_hex_canonical');return z
    if set(x)=={'tuple'}:
        require(type(x['tuple']) is list,'witness_wire_tuple')
        return tuple(unwire(a,depth+1) for a in x['tuple'])
    require(set(x)=={'type','fields'} and type(x['type']) is str and x['type'] in TYPES,'witness_wire_record')
    t=TYPES[x['type']]
    require(type(x['fields']) is dict and set(x['fields'])=={f.name for f in fields(t)},'witness_wire_fields')
    return t(**{k:unwire(v,depth+1) for k,v in x['fields'].items()})

def hexbytes(x):
    require(type(x) is str,'archive_hex')
    try:z=bytes.fromhex(x)
    except ValueError as exc:raise Conflict('archive_hex') from exc
    require(z.hex()==x,'archive_hex_canonical')
    return z

def source_checkpoint(loop):
    require(type(loop) is LoopWitness,'loop_witness_type')
    return digest(seal(wire(loop)))

def build_packet(loop,prior_spec,prior_raw,assessment,raw,expected_source,policy):
    """Reconstruct all original transition images before issuing the anchor.
    expected_source is pinned by a separately trusted source registry.
    """
    if expected_source is None:raise Missing('trusted_source_checkpoint_missing')
    if prior_raw is None or raw is None:raise Missing('native_witness_missing')
    require(source_checkpoint(loop)==expected_source,'trusted_source_checkpoint_mismatch')
    z=audit_successor(loop,prior_spec,prior_raw,assessment,raw)
    if z['status']==NO_DATA:raise Missing('native_replay_incomplete:'+repr(z['missing']))
    require(z['status']==PASS,'native_replay_rejected:'+repr(z['errors']))
    w=z['witness'];g=w['generation'];r=g['receipt'];t=w['transport']
    b=mission_receipt(loop,w)
    c=unpack(loop.first_cycle.contract,'mission_contract')
    l=unpack(loop.lower[-1].snapshot,'learn')
    a=unpack(loop.act.snapshot,'act')
    debt=unpack(loop.debt,'debt')
    p=g['plan']['snapshot'];rp=g['replan']['snapshot']
    require(debt==g['historical_debt'] and r['open_debts']==debt['open_debts'] and
        r['source_counterevidence_digests']==debt['source_counterevidence_digests'],'native_debt_image')
    require(c['mission_id']==b['mission_id'] and c['lineage_id']==b['lineage_id']==debt['lineage_id'] and
        c['mission_contract_digest']==b['contract_digest']==debt['mission_contract_digest'],'native_root_identity')
    require(b['cycle']==debt['active_from_cycle']==debt['current_cycle_index']+1 and
        rp['source_learning_delta_digest']==l['learning_delta_digest'],'native_adjacent_cycle')
    rows=g['mission_commits'];history=rows[:-2]
    require(len(history)==11 and history[-1]['event']['to_phase']=='learn' and
        history[-1]['result_state_digest']==b['learn_prefix_digest'] and
        history[-1]['event']['artifact_digest']==l['learning_delta_digest'],'native_learn_prefix')
    require([unpack(x,'prefix_commit') for x in loop.first_cycle.commits+loop.mission.commits[:-1]]==history,'native_prefix_exact_image')
    auth=a['step_authorization'];host=a['host_receipt']
    require(a['effect_recorded'] is True and auth['operation_id']=='fixture.success' and
        auth['step_authorization_digest']==a['step_authorization_digest'] and
        host['host_receipt_digest']==a['host_receipt_digest']==debt['host_receipt_digest'] and
        host['invocation_digest']==a['host_invocation_digest'],'native_historical_reservation')
    # These are actual native identifiers, not invented abstract R2 nonces.
    spent=dict(authorization_id=auth['authorization_id'],invocation_id=auth['invocation_id'],
        authorization_digest=a['step_authorization_digest'],invocation_digest=a['host_invocation_digest'],
        host_receipt_digest=a['host_receipt_digest'],host_license_digest=a['host_license_digest'])
    require(all(type(x) is str and x for x in spent.values()),'native_reservation_identity')
    src=[c['mission_id'],b['learn_prefix_digest'],debt['current_cycle_index']]
    dst=[c['mission_id'],r2_digest(['r2-successor-context-v1',c['mission_id'],b['cycle'],
        b['committed_replan_basis'],b['mission_plan_event_digest']]),b['cycle']]
    source=dict(scope=src,checkpoint=expected_source,phase='learn',state_digest=b['learn_prefix_digest'],
        native_learn_state_digest=l['learn_state_digest'],learning_delta_digest=l['learning_delta_digest'],
        mission_event_digests=[x['event_digest'] for x in history],mission_history_sha256=digest(seal(history)),
        debt=debt,spent=spent,active=False)
    target=dict(scope=dst,phase='plan',plan=p,mission_binding=b,compiler_receipt=g['receipt'],
        compiler_receipt_sha256=g['receipt_sha256'],transport=t,prior_dissent=t['source_rows'],
        current_veto_records=r['veto_records'],current_appeal_history=r['appeal_history'],
        minority_digests=r['minority_stakeholder_digests'],dissent_digests=r['dissent_evidence_digests'],
        inherited_debts=[dict(source_checkpoint=expected_source,kind=x) for x in debt['open_debts']],
        inherited_counterevidence=[dict(source_checkpoint=expected_source,digest=x) for x in debt['source_counterevidence_digests']],
        active_planning=True,execution_permission=False,authority_granted=False)
    # Preserve exact old-domain representability obstacle, but do not depend on
    # it for native admission or use any fabricated abstract receipt.
    try:project_r2(w,b)
    except (NativeMissing,Missing) as exc:projection={'status':NO_DATA,'reason':str(exc)}
    except (NativeConflict,Conflict) as exc:projection={'status':BLOCKED,'reason':str(exc)}
    else:projection={'status':'REPRESENTABLE_ONLY','reason':'no_abstract_receipts_issued'}
    return dict(version='r13_native_anchor_v1',policy=policy,fixed_reference=PIN,fixed_tree=TREE,
        mission_id=c['mission_id'],lineage_id=c['lineage_id'],contract_digest=c['mission_contract_digest'],
        source=source,target=target,old_r2_projection=projection,
        archive=dict(loop=wire(loop),prior_spec=prior_spec,prior_raw=prior_raw.hex(),
            assessment=assessment,successor_raw=raw.hex()),
        issued_at_ms=b['issued_at_ms'],expires_at_ms=b['expires_at_ms'],
        future_only=True,source_history_unchanged=True,execution_permission=False,authority_granted=False,
        scope='synthetic native Learn-to-Plan anchor only')

@dataclass(frozen=True)
class NativeEnvelope:
    body:bytes
    tag:str

def mac(key,policy,body):
    return hmac.new(key,seal(['r13-native-anchor',policy,digest(body)]),sha256).hexdigest()

class NativeIssuer:
    """Separate privileged fixture issuer. No arbitrary-body signing method."""
    def __init__(self,policy,mission_key,trusted_sources):
        require(type(mission_key) is bytes and len(mission_key)>=32,'trusted_issuer_key')
        self._policy=policy;self._key=mission_key;self._sources=dict(trusted_sources)
    def issue(self,loop,prior_spec,prior_raw,assessment,raw):
        if loop is None:raise Missing('native_loop_missing')
        c=unpack(loop.first_cycle.contract,'contract')
        p=build_packet(loop,prior_spec,prior_raw,assessment,raw,self._sources.get(c['mission_id']),self._policy)
        body=seal(p);return NativeEnvelope(body,mac(self._key,self._policy,body))

def authenticate(env,key,policy,*,deep=False):
    require(type(env) is NativeEnvelope and type(env.body) is bytes and type(env.tag) is str,'native_envelope')
    require(hmac.compare_digest(mac(key,policy,env.body),env.tag),'native_signature')
    p=unpack(env.body,'native_anchor')
    require(p['version']=='r13_native_anchor_v1' and p['policy']==policy and
        p['fixed_reference']==PIN and p['fixed_tree']==TREE and p['future_only'] is True and
        p['source_history_unchanged'] is True and p['execution_permission'] is False and p['authority_granted'] is False,
        'native_anchor_domain')
    require(type(p['issued_at_ms']) is int and type(p['expires_at_ms']) is int and
        0<=p['issued_at_ms']<p['expires_at_ms'],'native_anchor_time')
    if deep:
        a=p['archive'];loop=unwire(a['loop'])
        require(type(loop) is LoopWitness and wire(loop)==a['loop'],'archive_roundtrip')
        expected=build_packet(loop,a['prior_spec'],hexbytes(a['prior_raw']),a['assessment'],
            hexbytes(a['successor_raw']),p['source']['checkpoint'],policy)
        require(seal(expected)==env.body,'native_anchor_replay_image')
    return p

INDEX=('mission','lineage','checkpoint','basis','compiler','replan_receipt','activation',
    'authorization_id','invocation_id','authorization_digest','invocation_digest','host_receipt')
def index(p):
    s=p['source'];t=p['target'];b=t['mission_binding'];sp=s['spent'];a=b['native_plan_activation']
    return (p['mission_id'],p['lineage_id'],s['checkpoint'],b['committed_replan_basis'],
        b['compiler_receipt_sha256'],b['replan_receipt_digest'],None if a is None else a['plan_activation_receipt_digest'],
        sp['authorization_id'],sp['invocation_id'],sp['authorization_digest'],sp['invocation_digest'],sp['host_receipt_digest'])

SCHEMA="""
CREATE TABLE IF NOT EXISTS native_commits(
 mission TEXT PRIMARY KEY, lineage TEXT UNIQUE NOT NULL, checkpoint TEXT UNIQUE NOT NULL,
 basis TEXT UNIQUE NOT NULL, compiler TEXT UNIQUE NOT NULL, replan_receipt TEXT UNIQUE NOT NULL,
 activation TEXT UNIQUE, authorization_id TEXT UNIQUE NOT NULL, invocation_id TEXT UNIQUE NOT NULL,
 authorization_digest TEXT UNIQUE NOT NULL, invocation_digest TEXT UNIQUE NOT NULL, host_receipt TEXT UNIQUE NOT NULL,
 ref TEXT UNIQUE NOT NULL, body BLOB NOT NULL, tag TEXT NOT NULL, at_ms INTEGER NOT NULL);
CREATE TABLE IF NOT EXISTS native_attempts(seq INTEGER PRIMARY KEY,ref TEXT NOT NULL,status TEXT NOT NULL,
 reason TEXT NOT NULL,at_ms INTEGER NOT NULL,prev_hash TEXT NOT NULL,entry_hash TEXT UNIQUE NOT NULL);
"""

class NativeLedger:
    """Mixin inside one new R2 SQLite policy domain, same transaction lock.
    The abstract and native representations are disjoint per mission.
    """
    def _native_checked(self,c):
        rows={}
        for x in c.execute('SELECT * FROM native_commits'):
            try:
                p=authenticate(NativeEnvelope(x['body'],x['tag']),self._keys['mission'],self._native_policy)
                require(tuple(x[k] for k in INDEX)==index(p) and x['ref']==digest(x['body']) and
                    p['issued_at_ms']<=x['at_ms']<p['expires_at_ms'],'native_index_or_time')
                require(not c.execute('SELECT 1 FROM scopes WHERE mission=?',(p['mission_id'],)).fetchone(),'native_abstract_mission_overlap')
                b=p['target']['mission_binding'];s=p['source']['spent']
                require(not c.execute('SELECT 1 FROM successions WHERE basis=? OR compiler=?',
                    (b['committed_replan_basis'],b['compiler_receipt_sha256'])).fetchone(),'native_abstract_basis_overlap')
                require(not c.execute('SELECT 1 FROM reservations WHERE nonce IN (?,?) OR invocation IN (?,?)',
                    (s['authorization_id'],s['authorization_digest'],s['invocation_id'],s['invocation_digest'])).fetchone(),'native_abstract_reservation_overlap')
                rows[x['ref']]=x
            except (Conflict,Missing,NativeConflict,NativeMissing,ValueError,TypeError,KeyError,UnicodeError) as exc:
                raise self._native_integrity('stored_native_anchor_invalid:'+str(exc)) from exc
        prev='genesis';last=-1;logged=set()
        for i,x in enumerate(c.execute('SELECT * FROM native_attempts ORDER BY seq'),1):
            values=[x[k] for k in ('ref','status','reason','at_ms','prev_hash')]
            if x['seq']!=i or x['prev_hash']!=prev or x['at_ms']<last or x['entry_hash']!=r2_digest(values):
                raise self._native_integrity('native_attempt_chain_invalid')
            if x['status']=='COMMITTED':
                if x['ref'] not in rows or x['ref'] in logged or rows[x['ref']]['at_ms']!=x['at_ms']:
                    raise self._native_integrity('native_attempt_binding')
                logged.add(x['ref'])
            prev=x['entry_hash'];last=x['at_ms']
        if logged!=set(rows):raise self._native_integrity('native_unlogged_commit')
        return rows,prev

    def native_commit(self,env):
        with self._tx() as c:
            accepted,prev=self._native_checked(c)
            ref=digest(env.body) if type(env) is NativeEnvelope and type(env.body) is bytes else 'invalid-envelope'
            now=None
            try:
                p=authenticate(env,self._keys['mission'],self._native_policy,deep=True)
                # Reconstruct existing abstract histories before trusting their
                # reservation/basis indices. No partial native admission.
                for row in c.execute('SELECT id,body FROM scopes').fetchall():
                    sc=Scope(*json.loads(row['body']))
                    cc,_,_,term,_=self._reconstruct(c,sc,row['id'])
                    self._obstructed_view(c,row['id'],cc,term)
                now=self._now();last=self._last_time(c)
                if last is not None and now<last:raise self._native_integrity('clock_regression')
                if ref in accepted:
                    require(accepted[ref]['body']==env.body and accepted[ref]['tag']==env.tag,'native_receipt_collision')
                    status,reason='REPLAYED','REPLAYED_NO_EFFECT'
                else:
                    require(not c.execute("SELECT 1 FROM revoked WHERE issuer='mission'").fetchone(),'issuer_revoked')
                    require(p['issued_at_ms']<=now<p['expires_at_ms'],'native_receipt_not_current')
                    require(not c.execute('SELECT 1 FROM scopes WHERE mission=?',(p['mission_id'],)).fetchone(),
                        'abstract_mission_anchor_required')
                    idx=index(p)
                    for k,v in zip(INDEX,idx):
                        if v is not None and c.execute('SELECT 1 FROM native_commits WHERE '+k+'=?',(v,)).fetchone():
                            raise Conflict('native_already_consumed:'+k)
                    b=p['target']['mission_binding'];s=p['source']['spent']
                    require(not c.execute('SELECT 1 FROM successions WHERE basis=? OR compiler=?',
                        (b['committed_replan_basis'],b['compiler_receipt_sha256'])).fetchone(),'abstract_basis_already_consumed')
                    require(not c.execute('SELECT 1 FROM reservations WHERE nonce IN (?,?) OR invocation IN (?,?)',
                        (s['authorization_id'],s['authorization_digest'],s['invocation_id'],s['invocation_digest'])).fetchone(),'abstract_reservation_already_spent')
                    c.execute('INSERT INTO native_commits VALUES('+','.join('?' for _ in range(len(INDEX)+4))+')',
                        (*idx,ref,env.body,env.tag,now))
                    status,reason='COMMITTED','NATIVE_SUCCESSOR_COMMITTED_NO_DISPATCH'
            except (Missing,NativeMissing) as exc:status,reason=NO_DATA,str(exc)
            except (Conflict,NativeConflict,ValueError,TypeError,KeyError,UnicodeError) as exc:status,reason=BLOCKED,str(exc)
            if now is None:now=self._now()
            last=self._last_time(c)
            if last is not None and now<last:raise self._native_integrity('clock_regression')
            values=[ref,status,reason,now,prev]
            c.execute('INSERT INTO native_attempts(ref,status,reason,at_ms,prev_hash,entry_hash) VALUES(?,?,?,?,?,?)',
                (*values,r2_digest(values)))
            return dict(status=status,reason=reason,ref=ref,execution_permission=False,authority_granted=False)

    def native_view(self,mission):
        with self._connection() as c:
            c.execute('BEGIN');rows,_=self._native_checked(c)
            x=next((a for a in rows.values() if a['mission']==mission),None)
            if x is None:raise Missing('native_mission_not_admitted')
            p=authenticate(NativeEnvelope(x['body'],x['tag']),self._keys['mission'],self._native_policy,deep=True)
            return dict(ref=x['ref'],packet=p,abstract_receipts_issued=0,execution_permission=False,authority_granted=False)

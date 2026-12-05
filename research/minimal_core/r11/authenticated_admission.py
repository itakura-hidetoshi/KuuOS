"""R11 local research issuer and single-database consumption boundary.
Keys and clock are trusted fixture inputs, not model-controlled production keys.
No host invocation. No cross-database atomicity or privileged rollback guarantee.
"""
from __future__ import annotations
from contextlib import contextmanager
from dataclasses import dataclass
from decimal import Decimal
from hashlib import sha256
from pathlib import Path
import hmac,sqlite3
from dissent_transport import audit_successor,seal,unpack,digest,require,Missing,Conflict,PASS,BLOCKED,NO_DATA
import minimal_core as m
import durable_core as d

ROOT=Path(__file__).resolve().parent
POLICY=digest(seal(['r11-compiler-issuer-v1',*(sha256((ROOT/p).read_bytes()).hexdigest() for p in
    ('authenticated_admission.py','dissent_transport.py','generation_v11.py')),d.POLICY_HASH]))
PIN='20bff292bf132a629ebcb754409552e14dbb9aa6'

def mission_receipt(loop,w):
    from runtime.kuuos_plan_os_kernel_v0_1 import build_plan_phase_activation_receipt
    g=w['generation'];r=g['receipt'];p=g['plan']['snapshot'];rp=g['replan']['snapshot'];ms=g['mission_snapshot']
    c=unpack(loop.first_cycle.contract,'mission_contract')
    re,pe=[x['event'] for x in g['mission_commits'][-2:]]
    b=r['replan_basis_digest']
    require(re['to_phase']=='replan' and pe['from_phase']=='replan' and pe['to_phase']=='plan' and
        re['artifact_digest']==re['metadata']['next_plan_basis_digest']==pe['artifact_digest']==rp['next_plan_basis_digest']==b and
        re['mission_cycle_event_digest']==r['mission_replan_event_digest'] and pe['mission_cycle_event_digest']==r['mission_plan_event_digest'] and
        pe['cycle_index']==ms['cycle_index']==rp['active_from_cycle']==rp['current_cycle_index']+1 and
        ms['current_phase']=='plan' and ms['mission_cycle_state_digest']==r['mission_plan_state_digest'],'native_mission_binding')
    rec=g['phase_receipt'];wa=g['wa_activation']
    require(rec['replan_phase_event_digest']==re['mission_cycle_event_digest'] and rec['next_plan_basis_digest']==b and
        rec['replan_phase_receipt_digest']==r['replan_phase_receipt_digest']==wa['replan_receipt_digest']==p['replan_receipt_digest'] and
        p['plan_state_digest']==r['new_plan_state_digest'] and p['next_plan_basis_digest']==b and
        p['source_wa_state_digest']==r['new_wa_state_digest'],'native_receipt_binding')
    ts=max(p['updated_at_ms'],ms['updated_at_ms'])+1
    require(c['valid_from_ms']<=ts<c['expires_at_ms'],'mission_receipt_expired')
    activation=None;obstruction=None
    try:
        activation=build_plan_phase_activation_receipt(state=p,mission_cycle_phase=ms['current_phase'],
            mission_cycle_state_digest=ms['mission_cycle_state_digest'],plan_phase_receipt_digest=pe['mission_cycle_event_digest'],now_ms=ts)
    except ValueError as exc:
        require(p['route']=='HOLD' and str(exc)=='plan_not_pending_activation','native_activation_rejected:'+str(exc))
        obstruction=str(exc)
    else:
        require(p['route']!='HOLD' and activation['plan_state_digest']==p['plan_state_digest'] and
            activation['next_plan_basis_digest']==b and activation['plan_phase_receipt_digest']==pe['mission_cycle_event_digest'] and
            activation['host_license_granted'] is False,'native_activation_image')
    require(all(not x['effectful'] and x['step_class']!='act_candidate' for x in p['steps']),'restricted_effect')
    return dict(version='r11_native_mission_receipt_binding_v1',mission_id=c['mission_id'],lineage_id=c['lineage_id'],
        contract_digest=c['mission_contract_digest'],cycle=ms['cycle_index'],learn_prefix_digest=r['mission_learn_state_digest'],
        committed_replan_basis=b,replan_receipt_digest=rec['replan_phase_receipt_digest'],
        mission_replan_event_digest=re['mission_cycle_event_digest'],mission_plan_event_digest=pe['mission_cycle_event_digest'],
        mission_plan_state_digest=ms['mission_cycle_state_digest'],compiler_receipt_sha256=g['receipt_sha256'],
        native_plan_activation=activation,activation_obstruction=obstruction,issued_at_ms=ts,expires_at_ms=c['expires_at_ms'],
        plan_event_artifact_role='committed_replan_basis_not_compiled_plan_digest',
        canonical_full_mission_semantics_proved=False,execution_permission=False,authority_granted=False)

@dataclass(frozen=True)
class Envelope:
    body:bytes
    tag:str

def mac(key,body):
    return hmac.new(key,seal([POLICY,digest(body)]),sha256).hexdigest()

def key_check(key):
    require(type(key) is bytes and len(key)>=32,'trusted_key_required')

def authenticate(key,env):
    key_check(key)
    require(type(env) is Envelope and type(env.body) is bytes and type(env.tag) is str,'envelope_type')
    require(hmac.compare_digest(mac(key,env.body),env.tag),'issuer_authentication_failed')
    p=unpack(env.body,'issuer_body')
    require(p['policy']==POLICY and p['fixed_runtime']==PIN and p['version']=='r11_fixture_issuer_v1' and
        p['execution_permission'] is False and p['authority_granted'] is False,'issuer_scope')
    return p

def slot_of(b):
    # Stable mission-cycle identity, independent of an alternative plan/basis.
    return digest(seal([b['mission_id'],b['lineage_id'],b['cycle']]))

def indices(p):
    b=p['mission'];a=b['native_plan_activation']
    return (slot_of(b),b['replan_receipt_digest'],b['committed_replan_basis'],b['compiler_receipt_sha256'],
        None if a is None else a['plan_activation_receipt_digest'])

class FixtureIssuer:
    """Privileged fixture-only boundary. No signing arbitrary body API."""
    def __init__(self,key):
        key_check(key);self._key=key
    def issue(self,loop,prior_spec,prior_raw,assessment,raw):
        checked=audit_successor(loop,prior_spec,prior_raw,assessment,raw)
        if checked['status']==NO_DATA:raise Missing('issuer_evidence_missing:'+repr(checked['missing']))
        require(checked['status']==PASS,'issuer_evidence_rejected:'+repr(checked['errors']))
        w=checked['witness'];b=mission_receipt(loop,w)
        packet=dict(version='r11_fixture_issuer_v1',policy=POLICY,fixed_runtime=PIN,
            successor_witness_sha256=digest(raw),transport_sha256=digest(seal(w['transport'])),mission=b,
            open_debts=w['generation']['receipt']['open_debts'],counterevidence=w['generation']['receipt']['source_counterevidence_digests'],
            execution_permission=False,authority_granted=False,scope='fixture-only trusted process')
        body=seal(packet);return Envelope(body,mac(self._key,body))

class ConsumeStore:
    def __init__(self,path,key,clock):
        key_check(key);self.path=str(path);self._key=key;self._clock=clock
        with self.tx() as c:
            c.execute('CREATE TABLE IF NOT EXISTS meta(k TEXT PRIMARY KEY,v TEXT NOT NULL)')
            c.execute('CREATE TABLE IF NOT EXISTS consumed(slot TEXT PRIMARY KEY,replan TEXT UNIQUE NOT NULL,basis TEXT UNIQUE NOT NULL,compiler TEXT UNIQUE NOT NULL,activation TEXT UNIQUE,ref TEXT UNIQUE NOT NULL,body BLOB NOT NULL,tag TEXT NOT NULL,at_ms INTEGER NOT NULL)')
            c.execute('CREATE TABLE IF NOT EXISTS attempts(seq INTEGER PRIMARY KEY,ref TEXT NOT NULL,status TEXT NOT NULL,reason TEXT NOT NULL,at_ms INTEGER NOT NULL,prev TEXT NOT NULL,hash TEXT UNIQUE NOT NULL)')
            for table in ('meta','consumed','attempts'):
                for verb in ('UPDATE','DELETE'):
                    c.execute(f"CREATE TRIGGER IF NOT EXISTS no_{verb.lower()}_{table} BEFORE {verb} ON {table} BEGIN SELECT RAISE(ABORT,'append_only'); END")
            for k,v in [('policy',POLICY),('keyring',sha256(key).hexdigest())]:
                c.execute('INSERT OR IGNORE INTO meta VALUES(?,?)',(k,v))
                require(c.execute('SELECT v FROM meta WHERE k=?',(k,)).fetchone()[0]==v,'store_identity_mismatch')
    @contextmanager
    def tx(self):
        c=sqlite3.connect(self.path,timeout=30,isolation_level=None)
        try:
            c.execute('PRAGMA recursive_triggers=ON');c.execute('PRAGMA synchronous=FULL')
            c.execute('BEGIN IMMEDIATE')
            yield c
            c.commit()
        finally:
            if c.in_transaction:c.rollback()
            c.close()
    def _recover(self,c):
        accepted={}
        for row in c.execute('SELECT slot,replan,basis,compiler,activation,ref,body,tag,at_ms FROM consumed'):
            p=authenticate(self._key,Envelope(row[6],row[7]))
            require(tuple(row[:5])==indices(p) and row[5]==digest(row[6]) and p['mission']['issued_at_ms']<=row[8]<p['mission']['expires_at_ms'],'consumption_index_or_time_corrupt')
            accepted[row[5]]=row
        prev='genesis';last=-1;logged=set()
        for i,row in enumerate(c.execute('SELECT seq,ref,status,reason,at_ms,prev,hash FROM attempts ORDER BY seq'),1):
            seq,ref,status,reason,ts,pr,h=row
            require(seq==i and pr==prev and ts>=last and h==digest(seal([ref,status,reason,ts,pr])),'attempt_chain_invalid')
            if status=='COMMITTED':
                require(ref in accepted and accepted[ref][8]==ts and ref not in logged,'accepted_attempt_mismatch')
                logged.add(ref)
            prev=h;last=ts
        require(set(accepted)==logged,'unlogged_consumption')
        return accepted,prev,last
    def consume(self,env):
        with self.tx() as c:
            accepted,prev,last=self._recover(c);now=self._clock()
            require(type(now) is int and now>=0 and now>=last,'trusted_clock_regression')
            ref=digest(env.body) if type(env) is Envelope and type(env.body) is bytes else 'invalid-envelope'
            try:
                p=authenticate(self._key,env);b=p['mission'];idx=indices(p)
                if ref in accepted:
                    require(accepted[ref][6:8]==(env.body,env.tag),'receipt_collision')
                    status,reason='REPLAYED','REPLAYED_NO_EFFECT'
                else:
                    require(b['issued_at_ms']<=now<b['expires_at_ms'],'receipt_not_current')
                    for column,value in zip(('slot','replan','basis','compiler','activation'),idx):
                        if value is not None and c.execute('SELECT 1 FROM consumed WHERE '+column+'=?',(value,)).fetchone():
                            raise Conflict('already_consumed:'+column)
                    c.execute('INSERT INTO consumed VALUES(?,?,?,?,?,?,?,?,?)',(*idx,ref,env.body,env.tag,now))
                    status,reason='COMMITTED','CONSUMED_NO_DISPATCH'
            except (Conflict,ValueError,TypeError,KeyError) as exc:
                status,reason=BLOCKED,str(exc)
            h=digest(seal([ref,status,reason,now,prev]))
            c.execute('INSERT INTO attempts(ref,status,reason,at_ms,prev,hash) VALUES(?,?,?,?,?,?)',(ref,status,reason,now,prev,h))
            return dict(status=status,reason=reason,ref=ref,execution_permission=False,authority_granted=False)
    def view(self):
        with self.tx() as c:
            a,tip,_=self._recover(c)
            return dict(consumed=len(a),refs=sorted(a),attempt_tip=tip,authority_granted=False)

def percent_exact(x):
    if type(x) not in (int,float):raise Missing('r2_numeric_domain')
    q=Decimal(str(x))*100
    if not q.is_finite() or q<0 or q>100 or q!=q.to_integral_value():
        raise Missing('r2_nonrepresentable_wa_percentage')
    return int(q)

def project_r2(w,b):
    """Strict exact-domain projection, no rounding or forced selected ID."""
    g=w['generation'];r=g['receipt'];dec=g['decision']['snapshot'];pl=g['plural']['snapshot'];wa=g['wa']['snapshot'];p=g['plan']['snapshot']
    sid=r['selected_candidate_id']
    if not (dec['route']=='SELECT_CANDIDATE' and pl['route']=='CONSENSUS_CANDIDATE' and
        dec['selected_option_id']==pl['selected_option_id']==wa['source_selected_option_id']==sid):
        raise Missing('r2_selected_identity_or_route_not_representable')
    options=sorted(x['option_id'] for x in dec['options'])
    if set(options)!=set(dec['admissible_option_ids']) or set(options)!=set(pl['source_option_ids']) or set(options)!=set(wa['source_option_ids']):
        raise Missing('r2_option_domain_not_representable')
    rec=next(x for x in wa['wa_records'] if x['option_id']==sid)
    false=next(x for x in wa['false_harmony_records'] if x['option_id']==sid)
    flags=wa['plurality'];stake=pl['stakeholder_registry_digest']
    va=digest(seal([pl['veto_records'],pl['appeal_history']]))
    retained=sorted(pl['retained_alternative_ids'])
    base=dict(compiler_receipt_sha256=g['receipt_sha256'],transport_sha256=digest(seal(w['transport'])),
        carried_open_debts=r['open_debts'],counterevidence=sorted(set(r['source_counterevidence_digests']+r['dissent_evidence_digests'])),
        native_mission_binding_sha256=digest(seal(b)),authority_granted=False)
    fields=[
        ('decision',dict(selected=sid,options=options,native_state_digest=dec['decision_state_digest'])),
        ('plural',dict(selected=sid,options=options,retained_options=retained,stakeholder_digest=stake,veto_appeal_digest=va,route=pl['route'],native_state_digest=pl['plural_state_digest'])),
        ('wa',dict(selected=sid,upstream_route=pl['route'],stakeholder_digest=stake,veto_appeal_digest=va,
            profiled_options=sorted(x['option_id'] for x in wa['profiles']),retained_options=retained,route=wa['route'],
            all_profiled=flags['all_source_options_profiled'],retained=flags['retained_alternatives_preserved'],identity=flags['selected_identity_preserved'],
            stakeholders=flags['stakeholder_sections_preserved'],veto_appeal=flags['veto_and_appeal_history_preserved'],silent_substitution=flags['silent_substitution_detected'],
            confirmed=false['confirmed_false_harmony'],suspected=false['suspected_false_harmony'],
            minority=rec['minority_preserved'],dissent=rec['dissent_considered'],
            wa_lower=percent_exact(rec['wa_interval']['lower']),weakest_lower=percent_exact(rec['weakest_interval']['lower']),
            wa_floor=percent_exact(wa['thresholds']['minimum_wa_floor']),weakest_floor=percent_exact(wa['thresholds']['minimum_dimension_floor']),
            native_state_digest=wa['wa_state_digest'])),
        ('replan',dict(phase='replan',future_only=True,memory_overwrite=False,host_license_granted=False,native_state_digest=g['replan']['snapshot']['replan_state_digest'])),
        ('plan',dict(route=p['route'],selected=sid,local_effect=any(x['effectful'] for x in p['steps']),native_state_digest=p['plan_state_digest']))]
    require(m.wa_gate(fields[2][1])==wa['route'],'r2_wa_projection_mismatch')
    require(not fields[-1][1]['local_effect'],'r2_no_effect_only')
    return [(k,dict(base,**x)) for k,x in fields]

def connect_r2(core,keys,issuer,loop,prior_spec,prior_raw,assessment,raw,env,store):
    """Only after authenticated source reconstruction and local consumption.
    Existing R2 single-mission/cycle scope constraint is deliberately unchanged.
    No automatic scope provisioning, no R2 debt-discharge or cross-DB atomicity.
    """
    expected=issuer.issue(loop,prior_spec,prior_raw,assessment,raw)
    require(expected==env,'r2_issuer_envelope_mismatch')
    if digest(env.body) not in store.view()['refs']:raise Missing('r2_compiler_not_consumed')
    packet=unpack(env.body,'r2_source')
    w=unpack(raw,'r2_witness');b=packet['mission']
    try:fields=project_r2(w,b)
    except Missing as exc:return dict(status=NO_DATA,reason=str(exc),signed_receipts=0,authority_granted=False)
    scope=m.Scope(b['mission_id'],b['learn_prefix_digest'],b['cycle'])
    # Dry-run original R1 semantics before any signing/registration.
    rs={};dry=m.Core(scope,rs.get,lambda:b['issued_at_ms']);receipts=[];wa_ref=None
    for kind,body in fields:
        if kind in ('replan','plan'):body=dict(body,wa_ref=wa_ref)
        r=m.Receipt(kind,m.ROLES[kind],scope,dry.tip,m.canonical(body));rs[r.ref]=r
        q=dry.submit(dry.tip,r.ref)
        require(q.status==m.PASS,'r2_dry_projection_rejected:'+q.reason)
        receipts.append(r)
        if kind=='wa':wa_ref=r.ref
    # The admin has to provision the exact scope out of band. No alias/new-cycle bypass.
    view=core.view(scope)
    require(view.history==tuple(x.ref for x in receipts[:len(view.history)]),'r2_existing_history_conflict')
    results=[]
    for r in receipts:
        ref=core.register(d.sign(r,keys[r.issuer]))
        q=core.submit(scope,r.parent,ref)
        results.append(dict(kind=r.kind,ref=ref,status=q.status,reason=q.reason))
        if q.status!=m.PASS:break
    final=core.view(scope)
    ok=len(results)==5 and all(x['status']==m.PASS for x in results) and final.history==tuple(x.ref for x in receipts)
    return dict(status=PASS if ok else BLOCKED,signed_receipts=len(results),results=results,history=list(final.history),
        scope=dict(mission=scope.mission,context=scope.context,cycle=scope.cycle),
        retained_counterevidence=sorted(final.counterevidence),r2_internal_debts=sorted(final.debts),
        carried_debts_are_authenticated_metadata_not_r2_state=True,authority_granted=False)

"""R14 non-effect review cycle, a NEW typed research path, not native ActOS.
Review observes exact plan snapshot bytes; verification never claims a real
effect or resolution of the original PlanOS observation/correction obligations.
The fixture observer, verifier and mission roles are separately authenticated.
No network, host dispatch, canonical Mission Cycle v0.21 or LearnOS receipt.
"""
from __future__ import annotations
from copy import deepcopy
from dataclasses import dataclass
from hashlib import sha256
from pathlib import Path
import hmac,json,sys
ROOT=Path(__file__).resolve().parent.parent
sys.path.append(str(ROOT/'r13'))
import native_anchor as na
from native_anchor import seal,unpack,digest,require,Conflict,Missing,NativeConflict,NativeMissing
from minimal_core import digest as r2_digest, PASS,BLOCKED,NO_DATA

CRITERION='exact_plan_snapshot_bytes_v1'
CAPTURE_ROLES={'observation':'fixture-observer','verification':'fixture-independent-reviewer'}
ALLOWED={
    'MATCHED':('HOLD',),
    'DIVERGENT':('REPAIR_REVIEW','HOLD'),
    'INCONCLUSIVE':('REOBSERVE_REVIEW','HOLD'),
    'CONFLICTED':('REOBSERVE_REVIEW','HOLD'),
}
NATIVE_ROUTES={'REPAIR_PLAN','OBSERVATION_PLAN','HOLD'}

@dataclass(frozen=True)
class Signed:
    body:bytes
    tag:str

def mac(key,policy,domain,body):
    require(type(key) is bytes and len(key)>=32,'review_key')
    return hmac.new(key,seal(['r14-review',policy,domain,digest(body)]),sha256).hexdigest()

def checked(env,key,policy,domain):
    require(type(env) is Signed and type(env.body) is bytes and type(env.tag) is str,'review_envelope')
    require(hmac.compare_digest(mac(key,policy,domain,env.body),env.tag),'review_signature:'+domain)
    return unpack(env.body,domain)

def encoded(env):
    require(type(env) is Signed,'review_envelope')
    return {'body_hex':env.body.hex(),'tag':env.tag}

def decoded(x):
    require(type(x) is dict and set(x)=={'body_hex','tag'} and type(x['tag']) is str,'capture_archive_shape')
    return Signed(na.hexbytes(x['body_hex']),x['tag'])

def request_for(anchor,anchor_ref,prior=None,prior_ref=None,admitted_at=None):
    require(type(admitted_at) is int and admitted_at>=anchor['issued_at_ms'],'review_admission_time')
    if prior is None:
        plan=anchor['target']['plan'];cycle=anchor['target']['scope'][2];parent=anchor_ref
        require(plan['route'] in NATIVE_ROUTES and plan['current_phase']=='commit','review_native_plan_route')
        require(all(x['effectful'] is False and x['step_class']!='act_candidate' for x in plan['steps']),'review_effectful_plan')
        source_kind='native_plan_snapshot'
    else:
        plan=prior['next_plan'];cycle=prior['target_cycle'];parent=prior_ref
        require(plan['version']=='r14_review_plan_v1' and plan['cycle']==cycle and
            plan['execution_permission'] is False and plan['authority_granted'] is False,'review_plan_identity')
        source_kind='research_review_plan'
    require(type(parent) is str and len(parent)==64,'review_parent')
    q=dict(version='r14_review_request_v1',mission=anchor['mission_id'],lineage=anchor['lineage_id'],
        contract_digest=anchor['contract_digest'],anchor_ref=anchor_ref,parent_ref=parent,
        source_cycle=cycle,target_cycle=cycle+1,source_kind=source_kind,source_route=plan['route'],
        expected_snapshot_sha256=digest(seal(plan)),criterion=CRITERION,not_before_ms=admitted_at+1,
        expires_at_ms=anchor['expires_at_ms'],effect_allowed=False)
    return q,plan

def capture(policy,key,role,request,observed_raw,observed_at_ms):
    """Fixture role signs the captured bytes, including explicit unavailability.
    A None capture is not a successful observation and cannot prove absence.
    Real deployment would need an independently authenticated collector.
    """
    require(role in CAPTURE_ROLES,'capture_role')
    if observed_raw is not None:unpack(observed_raw,'captured_snapshot')
    require(type(observed_at_ms) is int,'capture_timestamp')
    p=dict(version='r14_snapshot_capture_v1',role=role,collector=CAPTURE_ROLES[role],
        request_sha256=digest(seal(request)),mission=request['mission'],lineage=request['lineage'],
        source_cycle=request['source_cycle'],criterion=CRITERION,observed_at_ms=observed_at_ms,
        availability='UNAVAILABLE' if observed_raw is None else 'CAPTURED',
        snapshot_hex=None if observed_raw is None else observed_raw.hex(),
        snapshot_sha256=None if observed_raw is None else digest(observed_raw),
        fixture_only=True,execution_permission=False)
    b=seal(p);return Signed(b,mac(key,policy,role,b))

def verify_capture(env,keys,policy,role,request,issued_at):
    if env is None:raise Missing('signed_capture_missing:'+role)
    p=checked(env,keys[role],policy,role)
    require(type(p['observed_at_ms']) is int and request['not_before_ms']<=p['observed_at_ms']<=issued_at<request['expires_at_ms'],'capture_time_or_expiry')
    if p['availability']=='UNAVAILABLE':
        require(p['snapshot_hex'] is None and p['snapshot_sha256'] is None,'unavailable_capture_content')
        raw=None
    else:
        require(p['availability']=='CAPTURED','capture_availability')
        raw=na.hexbytes(p['snapshot_hex']);unpack(raw,'captured_snapshot')
    expected=capture(policy,keys[role],role,request,raw,p['observed_at_ms'])
    require(expected==env,'capture_scope_or_content')
    return raw,p

def original_obstructions(anchor,now_ms):
    """Actually attempt only constructors, never an effect. Preserve the exact
    native failures instead of rewriting the original phase map or metadata."""
    from runtime.kuuos_autonomous_mission_cycle_kernel_v0_21 import build_mission_cycle_event
    from runtime.kuuos_act_os_kernel_v0_1 import build_initial_act_state
    loop=na.unwire(anchor['archive']['loop'])
    g=unpack(na.hexbytes(anchor['archive']['successor_raw']),'native_successor')['generation']
    c=unpack(loop.first_cycle.contract,'contract')
    ms=unpack(loop.first_cycle.mission_state,'mission_state')
    plan=anchor['target']['plan'];binding=anchor['target']['mission_binding']
    require(seal(plan)==seal(g['plan']['snapshot']),'review_native_anchor_plan')
    try:
        build_mission_cycle_event(contract=c,mission_state=ms,cycle_state=g['mission_snapshot'],
            artifact_digest=plan['plan_state_digest'],actor_id='r14-fixture-review',actor_role='worker',
            issued_at_ms=now_ms,cost=0.0,metadata={'licensed_effect_applied':False})
    except ValueError as exc:
        error=str(exc)
        require(set(error.split(';'))=={'act_action_receipt_digest_missing','act_lower_authority_receipt_digest_missing',
            'act_licensed_effect_receipt_required'},'unexpected_mission_obstruction:'+error)
    else:raise Conflict('native_mission_unlicensed_effect_accepted')
    try:
        build_initial_act_state(act_id='r14-fixture-forbidden-act',plan_state=plan,
            plan_activation_receipt=binding['native_plan_activation'] or {},now_ms=now_ms)
    except ValueError as exc:
        act_error=str(exc);require(act_error=='source_plan_not_effect_candidate','unexpected_act_obstruction:'+act_error)
    else:raise Conflict('native_act_restricted_plan_accepted')
    return {'mission_v021':error,'act_v01':act_error,'original_phase_map_unchanged':True}

def classify(expected,observed,corroborated):
    if observed is None or corroborated is None:return 'INCONCLUSIVE','INDETERMINATE'
    if observed!=corroborated:return 'CONFLICTED','INDETERMINATE'
    if observed==expected:return 'MATCHED','PASSED'
    return 'DIVERGENT','FAILED'

def build_cycle(anchor,anchor_ref,prior,prior_ref,admitted_at,request,observer,verifier,choice,issued_at,keys,policy):
    q,plan=request_for(anchor,anchor_ref,prior,prior_ref,admitted_at)
    require(seal(q)==seal(request),'review_request_stale_or_substituted')
    require(type(issued_at) is int and q['not_before_ms']<=issued_at<q['expires_at_ms'],'review_issued_at')
    observed,o=verify_capture(observer,keys,policy,'observation',q,issued_at)
    confirmed,v=verify_capture(verifier,keys,policy,'verification',q,issued_at)
    require(o['collector']!=v['collector'] and digest(observer.body)!=digest(verifier.body),'review_distinct_roles')
    expected=seal(plan);result,verdict=classify(expected,observed,confirmed)
    if q['source_route']=='HOLD' and all(x is None or x==expected for x in (observed,confirmed)):
        raise Missing('hold_requires_new_observation')
    require(type(choice) is str and choice in ALLOWED[result],'review_route_incompatible_with_evidence')
    # These are new research obligations, not the original effect-grounded debt.
    # Original obligations remain unchanged even on structural MATCHED/PASSED.
    inherited=deepcopy(anchor['target']['inherited_debts'])
    counter=deepcopy(anchor['target']['inherited_counterevidence'])
    review_debts=[] if prior is None else deepcopy(prior['next_plan']['review_debts'])
    review_counter=[] if prior is None else deepcopy(prior['next_plan']['review_counterevidence'])
    rd=digest(seal(q))
    if result!='MATCHED':
        kind={'DIVERGENT':'snapshot_repair_review','INCONCLUSIVE':'snapshot_reobservation','CONFLICTED':'snapshot_conflict'}[result]
        review_debts.append(dict(source_cycle=q['source_cycle'],request_sha256=rd,kind=kind))
        for record in (o,v):
            h=record['snapshot_sha256']
            if h is not None and h!=q['expected_snapshot_sha256']:
                review_counter.append(dict(source_cycle=q['source_cycle'],request_sha256=rd,role=record['role'],digest=h))
    dissent=dict(transport_sha256=digest(seal(anchor['target']['transport'])),
        prior_dissent=anchor['target']['prior_dissent'],veto_records=anchor['target']['current_veto_records'],
        appeal_history=anchor['target']['current_appeal_history'],minority_digests=anchor['target']['minority_digests'],
        dissent_digests=anchor['target']['dissent_digests'])
    obs=dict(version='r14_non_effect_observation_v1',request_sha256=rd,criterion=CRITERION,
        observer_capture_sha256=digest(observer.body),observer_snapshot_sha256=o['snapshot_sha256'],
        availability=o['availability'],comparison='UNAVAILABLE' if observed is None else 'MATCHED' if observed==expected else 'DIVERGENT',
        effect_grounded=False,original_obligations_discharged=False)
    ver=dict(version='r14_non_effect_verification_v1',observation_sha256=digest(seal(obs)),criterion=CRITERION,
        corroboration_capture_sha256=digest(verifier.body),corroboration_snapshot_sha256=v['snapshot_sha256'],
        combined_observation=result,verdict=verdict,scope='exact_snapshot_bytes_only',
        distinct_authenticated_roles=True,external_independence_proved=False,truth_authority=False)
    learn=dict(version='r14_non_effect_learning_v1',verification_sha256=digest(seal(ver)),
        update_scope='future_review_policy_only',
        kind={'MATCHED':'hold','DIVERGENT':'repair_review','INCONCLUSIVE':'reobservation','CONFLICTED':'reobservation'}[result],
        future_only=True,active_from_cycle=q['target_cycle'],memory_overwrite=False,
        original_debts_discharged=False,review_debts_discharged=False)
    replan=dict(version='r14_non_effect_replan_v1',learning_sha256=digest(seal(learn)),
        admissible_routes=list(ALLOWED[result]),selected_route=choice,source_plan_sha256=q['expected_snapshot_sha256'],
        future_only=True,active_from_cycle=q['target_cycle'],execution_permission=False)
    steps=[] if choice=='HOLD' else [
        {'step_id':'inspect-plan-snapshot','step_class':'inspect_only','effectful':False,'criterion':CRITERION},
        {'step_id':'independent-review','step_class':'verify_only','effectful':False,'criterion':CRITERION}]
    next_plan=dict(version='r14_review_plan_v1',mission=q['mission'],lineage=q['lineage'],cycle=q['target_cycle'],
        route=choice,source_plan_sha256=q['expected_snapshot_sha256'],replan_sha256=digest(seal(replan)),
        native_anchor_ref=anchor_ref,source_checkpoint=anchor['source']['checkpoint'],
        steps=steps,inherited_debts=inherited,inherited_counterevidence=counter,review_debts=review_debts,
        review_counterevidence=review_counter,dissent=dissent,spent_native_identifiers=anchor['source']['spent'],
        planning_only=True,activated=False,execution_permission=False,authority_granted=False)
    next_plan['review_plan_basis_sha256']=digest(seal(next_plan))
    return dict(version='r14_non_effect_cycle_receipt_v1',policy=policy,mission=q['mission'],lineage=q['lineage'],
        anchor_ref=anchor_ref,parent_ref=q['parent_ref'],source_cycle=q['source_cycle'],target_cycle=q['target_cycle'],
        request=q,observer=encoded(observer),verifier=encoded(verifier),observation=obs,verification=ver,learning=learn,
        replan=replan,next_plan=next_plan,issued_at_ms=issued_at,
        original_obstructions=original_obstructions(anchor,issued_at),
        canonical_mission_cycle_advanced=False,native_act_or_host_receipt_issued=False,
        original_observe_verify_learn_receipts_issued=False,
        execution_permission=False,authority_granted=False)

SCHEMA="""
CREATE TABLE IF NOT EXISTS review_commits(
 mission TEXT NOT NULL REFERENCES native_commits(mission), source_cycle INTEGER NOT NULL,
 target_cycle INTEGER NOT NULL, parent TEXT UNIQUE NOT NULL, observer TEXT UNIQUE NOT NULL,
 verifier TEXT UNIQUE NOT NULL, basis TEXT UNIQUE NOT NULL, ref TEXT UNIQUE NOT NULL,
 body BLOB NOT NULL, tag TEXT NOT NULL, at_ms INTEGER NOT NULL,
 PRIMARY KEY(mission,source_cycle),UNIQUE(mission,target_cycle));
CREATE TABLE IF NOT EXISTS review_attempts(
 seq INTEGER PRIMARY KEY,ref TEXT NOT NULL,status TEXT NOT NULL,reason TEXT NOT NULL,
 at_ms INTEGER NOT NULL,prev_hash TEXT NOT NULL,entry_hash TEXT UNIQUE NOT NULL);
"""

def index(p):
    return (p['mission'],p['source_cycle'],p['target_cycle'],p['parent_ref'],
        digest(decoded(p['observer']).body),digest(decoded(p['verifier']).body),p['next_plan']['review_plan_basis_sha256'])

class ReviewLedger(na.NativeLedger):
    """Single SQLite policy domain. Old native anchor stays immutable and
    cannot be reactivated by replay. Research review cycles are separate."""
    def _review_checked(self,c,anchors):
        by_mission={x['mission']:x for x in anchors.values()}
        accepted={};latest={}
        for row in c.execute('SELECT * FROM review_commits ORDER BY mission,source_cycle'):
            try:
                p=checked(Signed(row['body'],row['tag']),self._keys['mission'],self._native_policy,'mission')
                mission=row['mission'];a=by_mission.get(mission)
                require(a is not None,'review_anchor_missing')
                anchor=na.authenticate(na.NativeEnvelope(a['body'],a['tag']),self._keys['mission'],self._native_policy)
                prev=latest.get(mission)
                last=None if prev is None else prev[0]
                ref=None if prev is None else prev[1]['ref']
                at=a['at_ms'] if prev is None else prev[1]['at_ms']
                expected=build_cycle(anchor,a['ref'],last,ref,at,p['request'],decoded(p['observer']),
                    decoded(p['verifier']),p['replan']['selected_route'],p['issued_at_ms'],self._keys,self._native_policy)
                require(seal(expected)==row['body'] and row['ref']==digest(row['body']) and
                    tuple(row[k] for k in ('mission','source_cycle','target_cycle','parent','observer','verifier','basis'))==index(p)
                    and p['issued_at_ms']<=row['at_ms']<anchor['expires_at_ms'],'review_replay_image')
                accepted[row['ref']]=row;latest[mission]=(p,row)
            except (Conflict,Missing,NativeConflict,NativeMissing,ValueError,TypeError,KeyError,UnicodeError,AttributeError) as exc:
                raise self._native_integrity('stored_review_invalid:'+str(exc)) from exc
        prev='genesis';last=-1;logged=set()
        for i,row in enumerate(c.execute('SELECT * FROM review_attempts ORDER BY seq'),1):
            fields=[row[k] for k in ('ref','status','reason','at_ms','prev_hash')]
            if row['seq']!=i or row['prev_hash']!=prev or row['at_ms']<last or row['entry_hash']!=r2_digest(fields):
                raise self._native_integrity('review_attempt_chain')
            if row['status']=='COMMITTED':
                if row['ref'] not in accepted or row['ref'] in logged or accepted[row['ref']]['at_ms']!=row['at_ms']:
                    raise self._native_integrity('review_attempt_binding')
                logged.add(row['ref'])
            prev=row['entry_hash'];last=row['at_ms']
        if logged!=set(accepted):raise self._native_integrity('review_unlogged_commit')
        return accepted,latest,prev

    def _native_checked(self,c):
        anchors,tip=super()._native_checked(c)
        self._review_checked(c,anchors)
        return anchors,tip

    def _review_context(self,c,mission):
        anchors,_=super()._native_checked(c)
        accepted,latest,log_tip=self._review_checked(c,anchors)
        row=next((r for r in anchors.values() if r['mission']==mission),None)
        if row is None:raise Missing('review_native_anchor_missing')
        anchor=na.authenticate(na.NativeEnvelope(row['body'],row['tag']),self._keys['mission'],self._native_policy,deep=True)
        last=latest.get(mission)
        return anchor,row['ref'],None if last is None else last[0],None if last is None else last[1]['ref'],row['at_ms'] if last is None else last[1]['at_ms']

    def review_request(self,mission):
        with self._connection() as c:
            c.execute('BEGIN');context=self._review_context(c,mission)
            q,plan=request_for(*context)
            return dict(request=q,expected_snapshot=plan,authority_granted=False)

    def prepare_review(self,request,observer,verifier,choice,issued_at):
        """Trusted fixture issuer entry; validates current accepted context.
        No caller-supplied arbitrary body signing or host invocation."""
        with self._connection() as c:
            c.execute('BEGIN')
            context=self._review_context(c,request['mission'])
            p=build_cycle(*context,request,observer,verifier,choice,issued_at,self._keys,self._native_policy)
            for role in ('mission','observation','verification'):
                require(not c.execute('SELECT 1 FROM revoked WHERE issuer=?',(role,)).fetchone(),'review_issuer_revoked:'+role)
            b=seal(p);return Signed(b,mac(self._keys['mission'],self._native_policy,'mission',b))

    def review_commit(self,env):
        with self._tx() as c:
            anchors,_=super()._native_checked(c)
            accepted,latest,prev=self._review_checked(c,anchors)
            now=self._now();last=self._last_time(c)
            if last is not None and now<last:raise self._native_integrity('clock_regression')
            ref=digest(env.body) if type(env) is Signed and type(env.body) is bytes else 'invalid-envelope'
            try:
                p=checked(env,self._keys['mission'],self._native_policy,'mission')
                if ref in accepted:
                    row=accepted[ref]
                    require(row['body']==env.body and row['tag']==env.tag,'review_receipt_collision')
                    status,reason='REPLAYED','REPLAYED_NO_EFFECT'
                else:
                    for role in ('mission','observation','verification'):
                        require(not c.execute('SELECT 1 FROM revoked WHERE issuer=?',(role,)).fetchone(),'review_issuer_revoked:'+role)
                    context=self._review_context(c,p['mission'])
                    q,_=request_for(*context)
                    require(p['parent_ref']==q['parent_ref'],'review_stale_parent')
                    expected=build_cycle(*context,p['request'],decoded(p['observer']),decoded(p['verifier']),
                        p['replan']['selected_route'],p['issued_at_ms'],self._keys,self._native_policy)
                    require(seal(expected)==env.body,'review_exact_cycle_image')
                    require(p['issued_at_ms']<=now<q['expires_at_ms'],'review_not_current')
                    idx=index(p)
                    require(not c.execute('SELECT 1 FROM review_commits WHERE parent=? OR observer=? OR verifier=? OR basis=?',
                        idx[3:]).fetchone(),'review_already_consumed')
                    c.execute('INSERT INTO review_commits VALUES(?,?,?,?,?,?,?,?,?,?,?)',(*idx,ref,env.body,env.tag,now))
                    status,reason='COMMITTED','REVIEW_SUCCESSOR_COMMITTED_NO_DISPATCH'
            except (Missing,NativeMissing) as exc:status,reason=NO_DATA,str(exc)
            except (Conflict,NativeConflict,ValueError,TypeError,KeyError,UnicodeError,AttributeError) as exc:status,reason=BLOCKED,str(exc)
            fields=[ref,status,reason,now,prev]
            c.execute('INSERT INTO review_attempts(ref,status,reason,at_ms,prev_hash,entry_hash) VALUES(?,?,?,?,?,?)',
                (*fields,r2_digest(fields)))
            return dict(status=status,reason=reason,ref=ref,execution_permission=False,authority_granted=False)

    def review_view(self,mission):
        with self._connection() as c:
            c.execute('BEGIN')
            context=self._review_context(c,mission);anchor,ref,prior,prior_ref,at=context
            q,plan=request_for(*context)
            history=[r[0] for r in c.execute('SELECT ref FROM review_commits WHERE mission=? ORDER BY source_cycle',(mission,))]
            return dict(mission=mission,anchor_ref=ref,native_anchor=anchor,
                native_anchor_current=prior is None,active_research_cycle=q['source_cycle'],
                active_plan=plan,tip=q['parent_ref'],review_history=history,last_review=prior,
                canonical_mission_cycle=anchor['target']['scope'][2],abstract_receipts_issued=0,
                execution_permission=False,authority_granted=False)

    def native_view(self,mission):
        v=self.review_view(mission)
        return dict(ref=v['anchor_ref'],packet=v['native_anchor'],abstract_receipts_issued=0,
            native_anchor_current=v['native_anchor_current'],active_research_cycle=v['active_research_cycle'],
            execution_permission=False,authority_granted=False)

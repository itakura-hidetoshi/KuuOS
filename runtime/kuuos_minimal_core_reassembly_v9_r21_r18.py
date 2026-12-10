"""R21 R18 non-effect observation cycle, scoped research candidate.
The native effectful mission graph is unchanged. A separate, append-only
research ledger binds a real historical plan to non-effect observations,
verification, future-only learning and a successor observation plan.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from copy import deepcopy
from contextlib import contextmanager
from hashlib import sha256
import fcntl
import json
import os

from runtime.kuuos_minimal_core_reassembly_v9_r21_r16 import sources
from runtime.kuuos_minimal_core_reassembly_v9_r21_r17 import (
    bind_learning, recover_strict, generate)
from runtime.kuuos_autonomous_mission_cycle_kernel_v0_21 import (
    validate_mission_cycle_state, build_mission_cycle_event)
from runtime.kuuos_observation_belief_state_kernel_v0_21 import (
    build_observation, apply_observation, validate_belief_state)
from runtime.kuuos_plan_os_next_cycle_store_v0_3 import (
    NextCycleAdapterStoreError)

SCHEMA='r21-r18-non-effect-research-cycle-v1'
PHASES={'plan':'observe','observe':'verify','verify':'learn','learn':'replan','replan':'plan'}
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,
           native_mission_event=False,production_activation=False)

def need(ok,label):
    if not ok:raise ValueError(label)

def raw(v):
    return (json.dumps(v,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)+'\n').encode()

def h(b):return sha256(b).hexdigest()
def pin(v):return h(raw(v))

def make_genesis(parent,prior,adapter,contract,mission,data,audit,independent,sandbox):
    plan,rc,ad,act,m=sources(parent,prior,adapter,contract,mission)
    ctx=bind_learning(data,audit)
    sel=sandbox['selection']
    need(ctx==independent['context']==sandbox['context'] and
         ctx['binding']==audit['manifest'] and
         sel['candidate']==independent['selected_candidate'] and
         pin(sel['organization'])==independent['organization_sha256'] and
         sel['candidate'] in generate(ctx) and sel['candidate']['mode']=='strict' and
         sel['research_only'] is True and
         all(sel[k] is False for k in ('authority','execution_permission','active_now')),
         'r18_certified_repair_binding')
    need(not validate_mission_cycle_state(m,contract,mission) and
         m['current_phase']=='plan' and m['cycle_index']==2 and
         m['mission_cycle_state_digest']==json.loads(data['observation'])['mission_cycle_digest'],
         'r18_native_cycle_anchor')
    # Do not manufacture action or lower-authority receipts.
    try:
        build_mission_cycle_event(contract=contract,mission_state=mission,cycle_state=m,
            artifact_digest=plan['plan_state_digest'],actor_id='r18-research',
            actor_role='read-only-observer',issued_at_ms=m['updated_at_ms']+1,
            metadata={})
    except ValueError as exc:
        obstruction=str(exc)
        need('act_licensed_effect_receipt_required' in obstruction and
             'act_lower_authority_receipt_digest_missing' in obstruction,'r18_native_obstruction')
    else:raise ValueError('r18_native_act_boundary_lost')
    return dict(schema=SCHEMA,mode=ctx['mode'],binding=ctx['binding'],
        source_mission_state_digest=mission['mission_state_digest'],
        source_contract_digest=contract['mission_contract_digest'],
        source_native_cycle_digest=m['mission_cycle_state_digest'],
        source_native_cycle_index=2,source_plan_digest=plan['plan_state_digest'],
        source_compiler_digest=rc['next_cycle_compiler_receipt_digest'],
        source_native_obstruction=obstruction,
        source_roots={k:h(v) for k,v in data.items()},context=ctx,selection=sel,
        observation_targets=json.loads(data['observation'])['observation_targets'],
        route='OBSERVATION_PLAN',**FLAGS)

def observation_payload(store,genesis,state,case):
    # Read-only actual store recovery; no host action is substituted.
    context=genesis['context'];cycle=state['cycle_index']
    need(state['phase']=='plan' and cycle in (2,3),'r18_observation_phase')
    parts=tuple(p.read_bytes() for p in (store.genesis_path,store.ledger_path,store.snapshot_path))
    mode='native' if cycle==2 else 'strict'
    if cycle==3:
        need(state['active_learning_pin']==context['learning_pin'] and
             state['active_candidate']==genesis['selection']['candidate']['candidate_id'],
             'r18_future_learning_inactive')
    try:
        recovered=(store.recover(require_snapshot_match=True) if cycle==2 else
                   recover_strict(store,context,genesis['selection']))
    except NextCycleAdapterStoreError as exc:
        result=dict(accepted=False,reason=str(exc),recovered_bytes=None)
    else:
        result=dict(accepted=True,reason='',recovered_bytes=raw(recovered).decode())
    need(tuple(p.read_bytes() for p in (store.genesis_path,store.ledger_path,store.snapshot_path))==parts,
         'r18_observation_mutated_source')
    return dict(case=case,mode=mode,genesis_bytes=parts[0].decode(),ledger_bytes=parts[1].decode(),
        snapshot_bytes=parts[2].decode(),**result,**FLAGS)

def verify_observations(genesis,cycle,samples):
    ctx=genesis['context']
    need([q['case'] for q in samples]==['clean','changed'] and cycle in (2,3),
         'r18_observation_domain')
    output=[]
    for q in samples:
        need(all(q[k] is False for k in FLAGS) and q['mode']==('native' if cycle==2 else 'strict'),
             'r18_observation_scope')
        gb,lb,sb=(q[k].encode() for k in ('genesis_bytes','ledger_bytes','snapshot_bytes'))
        need(h(gb)==ctx['genesis_sha256'] and h(lb)==ctx['ledger_sha256'],'r18_observed_ledger_pin')
        expected=ctx['expected_state_sha256'] if q['case']=='clean' else ctx['counterevidence_sha256']
        need(h(sb)==expected,'r18_observed_snapshot_pin')
        exact=h(sb)==ctx['expected_state_sha256']
        expected_accept=cycle==2 or exact
        need(q['accepted'] is expected_accept and
             (h(q['recovered_bytes'].encode())==ctx['expected_state_sha256'] if expected_accept else
              q['recovered_bytes'] is None and q['reason']=='r17_snapshot_digest'),
             'r18_recovery_result')
        output.append(dict(case=q['case'],snapshot_sha256=h(sb),recovered_state_correct=expected_accept,
            snapshot_exact=exact,gate_accepted=q['accepted'],verification_passed=q['accepted']==exact))
    return dict(cycle_index=cycle,observation_pin=pin(samples),results=output,
                verdict='failed' if cycle==2 else 'passed',counterevidence_retained=True,**FLAGS)

def learning_payload(genesis,cycle,verification,data):
    need(verification['cycle_index']==cycle,'r18_learning_cycle')
    if cycle==2:
        old=json.loads(data['learning'])
        need(h(data['learning'])==genesis['context']['learning_pin'] and
             verification['verdict']=='failed' and old['active_from_cycle']==3 and
             old['future_only'] is True and old['active_now'] is False,'r18_learned_source')
        condition='strict_recovery_required'
    else:
        need(verification['verdict']=='passed','r18_new_verification')
        condition='retain_strict_gate_with_fixed_ledger_anchors'
    extra={}
    if cycle==3:
        contract=json.loads(data['contract']);mission=json.loads(data['mission'])
        need(contract['mission_contract_digest']==genesis['source_contract_digest'] and
             mission['mission_state_digest']==genesis['source_mission_state_digest'] and
             h(data['belief'])==genesis['source_roots']['belief'],'r18_epistemic_learning_source')
        extra['epistemic']=epistemic_update(genesis,contract,mission,json.loads(data['belief']),verification)
    return dict(cycle_index=cycle,source_verification_pin=pin(verification),
        source_learning_pin=genesis['context']['learning_pin'],condition=condition,**extra,
        active_from_cycle=cycle+1,future_only=True,active_now=False,
        past_records_changed=False,counterevidence_retained=True,**FLAGS)

def initial(genesis):
    return dict(genesis_pin=pin(genesis),cycle_index=2,phase='plan',event_count=0,
                active_learning_pin=None,active_candidate=None,last_event=None,artifacts={},**FLAGS)

def transition(genesis,state,event,data):
    need(set(event)=={'schema','genesis_pin','previous','cycle_index','from_phase','to_phase','payload','event_pin'},
         'r18_event_shape')
    payload=event['payload'];target=PHASES[state['phase']]
    need(event['schema']==SCHEMA and event['genesis_pin']==state['genesis_pin']==pin(genesis) and
         event['previous']==state['last_event'] and event['cycle_index']==state['cycle_index'] and
         event['from_phase']==state['phase'] and event['to_phase']==target and
         event['event_pin']==pin({k:v for k,v in event.items() if k!='event_pin'}),
         'r18_event_binding')
    s=deepcopy(state);cycle=s['cycle_index'];a=s['artifacts']
    if target=='observe':
        need(set(payload)=={'samples'} and cycle in (2,3),'r18_observe_payload')
        if cycle==3:
            need(state['active_learning_pin']==genesis['context']['learning_pin'] and
                 state['active_candidate']==genesis['selection']['candidate']['candidate_id'],'r18_active_learning_binding')
        verify_observations(genesis,cycle,payload['samples'])
    elif target=='verify':
        need(payload==verify_observations(genesis,cycle,a['observe']['samples']),'r18_verify_payload')
    elif target=='learn':
        need(payload==learning_payload(genesis,cycle,a['verify'],data),'r18_learn_payload')
    elif target=='replan':
        expected=dict(active_from_cycle=cycle+1,learning_event_pin=state['last_event'],
            learning_pin=genesis['context']['learning_pin'] if cycle==2 else pin(a['learn']),
            selected_candidate=genesis['selection']['candidate']['candidate_id'],
            route='OBSERVATION_PLAN',**FLAGS)
        need(payload==expected,'r18_replan_payload')
    elif target=='plan':
        expected=dict(replan_pin=pin(a['replan']),cycle_index=cycle+1,route='OBSERVATION_PLAN',**FLAGS)
        need(payload==expected and cycle==2,'r18_successor_plan_scope')
        s['cycle_index']+=1;s['active_learning_pin']=a['replan']['learning_pin']
        s['active_candidate']=a['replan']['selected_candidate']
        a.clear()
    else:raise ValueError('r18_phase')
    a[target]=deepcopy(payload)
    s['event_count']+=1;s['last_event']=event['event_pin'];s['phase']=target
    return s

def make_event(genesis,state,payload):
    event=dict(schema=SCHEMA,genesis_pin=pin(genesis),previous=state['last_event'],
               cycle_index=state['cycle_index'],from_phase=state['phase'],
               to_phase=PHASES[state['phase']],payload=deepcopy(payload))
    return dict(**event,event_pin=pin(event))

class NonEffectCycleStore:
    """Ledger is the sole durable authority for this research state.
    All reads, validation and append share one flock. No mutable snapshot.
    """
    def __init__(self,root,genesis,data):
        self.root=Path(root);self.genesis=deepcopy(genesis);self.data=dict(data)
        self.g=self.root/'genesis.json';self.l=self.root/'events.jsonl';self.lock=self.root/'cycle.lock'

    @contextmanager
    def locked(self):
        with self.lock.open('a+') as fd:
            fcntl.flock(fd.fileno(),fcntl.LOCK_EX)
            try:yield
            finally:fcntl.flock(fd.fileno(),fcntl.LOCK_UN)

    def initialize(self):
        self.root.mkdir(parents=True,exist_ok=False)
        with self.locked():
            for p,b in ((self.g,raw(self.genesis)),(self.l,b'')):
                with p.open('xb') as f:f.write(b);f.flush();os.fsync(f.fileno())

    def _fold(self):
        need(self.g.read_bytes()==raw(self.genesis),'r18_genesis_bytes')
        b=self.l.read_bytes()
        state=initial(self.genesis);events=[]
        for line in b.splitlines(keepends=True):
            event=json.loads(line);need(raw(event)==line,'r18_ledger_bytes')
            state=transition(self.genesis,state,event,self.data);events.append(event)
        return state,events

    def recover(self):
        with self.locked():return self._fold()[0]

    def append(self,event):
        with self.locked():
            state,events=self._fold()
            same=[q for q in events if q['event_pin']==event['event_pin']]
            if same:
                need(same==[event],'r18_replay_mismatch')
                return 'REPLAYED',state
            result=transition(self.genesis,state,event,self.data)
            with self.l.open('ab') as f:f.write(raw(event));f.flush();os.fsync(f.fileno())
            return 'COMMITTED',result

def epistemic_update(genesis,contract,mission,belief,verification):
    """Actual native epistemic updates; separate from the research cycle ledger."""
    state=deepcopy(belief['snapshot']);chart=state['chart_id']
    need(not validate_belief_state(state,contract,mission),'r18_belief_anchor')
    events=[]
    for i,q in enumerate(verification['results'],1):
        p=build_observation(contract=contract,mission_state=mission,chart_id=chart,
            observation_id=chart+'/r18-strict/'+q['case'],claim_id='r18-strict-'+q['case'],
            proposition='Strict recovery accepts this isolated snapshot exactly when it matches the fixed ledger',
            relation='supports' if q['verification_passed'] else 'opposes',
            source_id=chart+'/r18-actual-recovery',source_kind='isolated_runtime',
            raw_artifact_digest=q['snapshot_sha256'],
            provenance_digests=[pin(verification),genesis['context']['learning_pin']],
            observed_at_ms=400000+i,valid_until_ms=410000,confidence=1.0,
            inference_rule_digest=pin(verification))
        result=apply_observation(contract=contract,mission_state=mission,belief_state=state,observation=p)
        need(result['status']=='APPLIED','r18_native_belief_update')
        state=result['result_state'];events.append(dict(observation=p,result=result))
    need(not validate_belief_state(state,contract,mission) and
         state['revision']==belief['snapshot']['revision']+2 and
         not any(state['non_authority'].values()),'r18_native_belief_result')
    replay=apply_observation(contract=contract,mission_state=mission,belief_state=state,
        observation=events[-1]['observation'])
    need(replay['status']=='REPLAYED' and replay['result_state']==state and
         state['observation_history'][:len(belief['snapshot']['observation_history'])]==belief['snapshot']['observation_history'],
         'r18_epistemic_replay_and_history')
    return dict(source_belief_pin=pin(belief),events=events,snapshot=state,replay_exact=True,**FLAGS)

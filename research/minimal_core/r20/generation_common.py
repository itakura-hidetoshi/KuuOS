"""R20 recovered common generator implementation. Exact source-bound declarations.
Candidate-field and audit callbacks stay explicit per generation. Research only.
"""
from __future__ import annotations
from copy import deepcopy
from pathlib import Path
import sys
ROOT=Path(__file__).resolve().parent.parent
sys.path.insert(0,str(ROOT/'r8_r2'))
from plan_payload import plan_payload as r9_payload
from next_cycle_replay import (PHASES, material_steps, compiler_kernel, label_digest,
    seal, unpack, digest, require, Missing, Conflict, PASS, BLOCKED, NO_DATA)
from closed_loop_replay import (LoopWitness, api as lower_api, mission_api, mission_commit,
    history_for, audit_loop, replay_stage, attempt, outcome)
from upper_replay import api, stage_audit, capture

def unique(xs):
    return list(dict.fromkeys(xs))

def select_candidate(rp, decision, plural, wa):
    """Selection is an output of replay, not an input to candidate generation."""
    require(rp['current_phase']=='constrain' and not rp['selected_candidate_id'],
            'requires_preselection_state')
    candidates={x['candidate_id']:x for x in rp['candidates']}
    ids=set(candidates)
    admissible=set(rp['admissible_candidate_ids'])
    require({x['option_id'] for x in decision['options']}==ids and
        len(decision['options'])==len(ids),'candidate_field_mismatch')
    require(all(x['description_digest']==candidates[x['option_id']]['candidate_digest']
        for x in decision['options']),'candidate_option_identity')
    require(set(decision['admissible_option_ids'])<=admissible,'decision_constraint_escalation')
    require(set(plural['source_option_ids'])==set(decision['admissible_option_ids'])==
            set(wa['source_option_ids']),'plural_wa_option_field')
    viable=admissible & set(wa['source_option_ids'])-set(plural['veto_excluded_option_ids'])
    route=wa['route']
    if route in ('REJECT','QUARANTINE'):
        raise Conflict('wa_refuses_selection:'+route)
    if route not in ('REPAIR','REOBSERVE','HOLD'):
        raise Missing('wa_route_outside_restricted_compiler:'+route)
    kind={'REPAIR':'repair','REOBSERVE':'reobserve','HOLD':'hold'}[route]
    if route=='REPAIR':
        viable &= set(wa['review_option_ids']) & {plural['selected_option_id']}
    elif route=='REOBSERVE':
        viable &= set(wa['review_option_ids'])
    else:
        viable &= set(plural['retained_alternative_ids'])
    eligible=[x for x in rp['candidates'] if x['candidate_id'] in viable and x['candidate_type']==kind]
    if len(eligible)!=1:
        raise Missing('no_unique_wa_compatible_candidate')
    return eligible[0]

def old_sources(loop):
    require(type(loop) is LoopWitness,'loop_witness_type')
    prior=audit_loop(loop)
    require(prior['status']==PASS,'historical_fixture_not_certified:'+repr(prior['errors']+prior['missing']))
    p=unpack(loop.upper[-1].snapshot,'old_plan')
    old_wa=unpack(loop.upper[2].snapshot,'old_wa')
    old_plural=unpack(loop.upper[1].snapshot,'old_plural')
    a=unpack(loop.act.snapshot,'act')
    o,v,l=[unpack(q.snapshot,n) for q,n in zip(loop.lower,('observe','verify','learn'),strict=True)]
    debt=unpack(loop.debt,'debt')
    contract=unpack(loop.first_cycle.contract,'contract')
    ms=unpack(loop.first_cycle.mission_state,'mission_state')
    if old_plural['veto_records'] or old_plural['appeal_history'] or any(x['veto'] for x in old_plural['stakeholders']):
        raise Missing('historical_dissent_retargeting_not_certified')
    return p,old_wa,old_plural,a,o,v,l,debt,contract,ms

class Mission:
    def __init__(self,loop,c,ms,root):
        self.c=c;self.ms=ms;self.root=root;self.k,self.t=mission_api()
        self.s=unpack(loop.first_cycle.initial,'mission_genesis')
        self.rows=[]
        if root is not None:
            from runtime.kuuos_autonomous_mission_cycle_store_v0_21 import initialize_mission_cycle_store
            initialize_mission_cycle_store(store_dir=root,contract=c,mission_state=ms,initial_cycle_state=self.s)
        # Construct a new temporary lineage of events sharing the exact learn prefix.
        # The R7 final synthetic replan event is NOT copied into the new branch.
        for raw in loop.first_cycle.commits+loop.mission.commits[:-1]:
            row=unpack(raw,'mission_prefix_row')
            self.apply(row['event'])
            require(seal(self.rows[-1])==seal(row),'learn_prefix_commit_image')
        require(self.s['current_phase']=='learn' and self.s['event_count']==11,'learn_prefix_boundary')
    def apply(self,e):
        r=self.k.apply_mission_cycle_event(contract=self.c,mission_state=self.ms,cycle_state=self.s,event=e)
        require(r['status']=='APPLIED','mission_event_rejected')
        row=mission_commit(self.c,self.ms,self.s,e,r,self.t)
        if self.root is not None:
            from runtime.kuuos_autonomous_mission_cycle_store_v0_21 import apply_mission_cycle_event_persisted,recover_mission_cycle_store
            rr=apply_mission_cycle_event_persisted(store_dir=self.root,contract=self.c,mission_state=self.ms,event=e)
            require(seal(rr)==seal(r) and seal(recover_mission_cycle_store(store_dir=self.root,contract=self.c))==seal(r['result_state']),
                'mission_store_replay')
            actual=(self.root/'cycle-ledger.jsonl').read_bytes().splitlines()
            require(len(actual)==len(self.rows)+1 and seal(unpack(actual[-1],'mission_store_row'))==seal(row),'mission_store_commit_image')
        self.s=r['result_state'];self.rows.append(row)
    def advance(self,artifact,metadata,ts,refs):
        e=self.k.build_mission_cycle_event(contract=self.c,mission_state=self.ms,cycle_state=self.s,
            artifact_digest=artifact,actor_id='r10-synthetic-agent',actor_role='worker',issued_at_ms=ts,
            cost=0.0,artifact_refs=refs,metadata=metadata)
        self.apply(e);return e

class Driver:
    def __init__(self,stem,args,initial,root):
        self.stem=stem;self.args=args;self.initial=initial;self.s=initial;self.events=[]
        self.a=lower_api(stem) if stem=='replan' else api(stem)
        self.store=None
        if root is not None:
            from runtime.kuuos_plan_os_replan_store_v0_2 import ReplanStore
            from runtime.kuuos_decision_os_store_v0_1 import DecisionStore
            from runtime.kuuos_decision_os_plural_store_v0_2 import PluralDecisionStore
            from runtime.kuuos_decision_os_wa_store_v0_3 import WaDecisionStore
            from runtime.kuuos_plan_os_store_v0_1 import PlanStore
            cls={'replan':ReplanStore,'decision':DecisionStore,'plural':PluralDecisionStore,'wa':WaDecisionStore,'plan':PlanStore}[stem]
            self.store=cls(root/stem)
            require(seal(self.store.initialize(initial))==seal(initial),'store_genesis:'+stem)
    def advance(self,phase,payload,ts,artifact=None):
        e=self.a.build(state=self.s,target_phase=phase,artifact_digest=artifact or digest(seal(payload)),payload=payload,now_ms=ts)
        r=self.a.apply(self.s,e)
        require(r['status']=='APPLIED' and not r['errors'],'native_'+self.stem+'_'+phase+':'+repr(r['errors']))
        if self.store is not None:
            rr=self.store.apply(e)
            require(seal(rr)==seal(r),'native_store_result:'+self.stem)
            require(seal(self.store.recover(require_snapshot_match=True))==seal(r['state']),'native_store_recovery:'+self.stem)
        self.s=r['state'];self.events.append(e)
    def finish(self):
        if self.store is not None:
            trace=capture(self.stem,self.store,self.args)
            require(trace.genesis==seal(self.initial) and trace.snapshot==seal(self.s),'native_trace_image:'+self.stem)
            require([unpack(x,'commit')['event'] for x in trace.commits]==self.events,'native_trace_events:'+self.stem)
            if self.stem=='replan':
                def payload(s,e):
                    require(seal(e)==seal(self.events[e['event_index']-1]),'exact_replan_event')
                audit=replay_stage(trace,'replan',seal(self.initial),PHASES,payload)
            else:
                audit=stage_audit(trace,self.a)
            require(audit['status']==PASS,'native_trace_audit:'+self.stem+':'+repr(audit['errors']+audit['missing']))
        return dict(genesis=self.initial,events=self.events,snapshot=self.s)

def candidate_field_for(RESTRICTED,debt,rp):
    from runtime.kuuos_plan_os_replan_fixture_v0_2 import candidate
    ds=set(debt['open_debts'])
    kinds=['hold']
    if 'correction' in ds:kinds.insert(0,'repair')
    elif ds&{'observation','reobservation'}:kinds.insert(0,'reobserve')
    out=[]
    for k in kinds:
        q=candidate('r10-'+k,k,target_scope=RESTRICTED[k][1],cost=0.0 if k=='hold' else .5,
            risk=0.0 if k=='hold' else .25,transition_distance=0.0 if k=='hold' else .3,
            switch_benefit=0.0 if k=='hold' else .75)
        h=lambda *xs:label_digest(rp['source_learning_delta_digest'],rp['source_plan_basis_digest'],k,*xs)
        q.update(goal_digest=h('goal'),step_template_digests=[h('template',i) for i in range(1 if k=='hold' else 2)],
            expected_observation_digest=h('observation'),verification_criterion_digest=h('verification'),
            stop_condition_digests=[h('stop')],rollback_point_digest=h('rollback'),stakeholder_scope_digests=[h('stakeholder')])
        out.append(q)
    return out

def audit_for(construct,loop,spec,raw):
    errors=[];missing=[]
    def check():
        if raw is None:raise Missing('generation_witness_missing')
        if spec is None:raise Missing('assessment_missing')
        supplied=unpack(raw,'generation')
        expected=construct(loop,spec)
        require(seal(supplied)==seal(expected),'generation_exact_native_image')
        return expected['receipt']
    result=attempt(check,errors,missing,'generation')
    return dict(status=outcome(errors,missing),errors=errors,missing=missing,receipt=result,
        authority_granted=False,execution_permission=False,admission_status=NO_DATA)

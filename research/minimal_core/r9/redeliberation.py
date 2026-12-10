"""R9 research-only fresh deliberation over an already committed R8 basis.
The old v0.3 same-Wa compiler remains an observed obstruction. A separate
bridge binds the immutable old plan and the new Wa lineage. No real authority.
"""
from __future__ import annotations
from dataclasses import dataclass
from copy import deepcopy
from pathlib import Path
import sys
ROOT=Path(__file__).resolve().parent.parent
sys.path.insert(0,str(ROOT/'r8_r2'))
from next_cycle_replay import (NextWitness,audit_next,compiler_kernel,material_steps,
    label_digest,seal,unpack,digest,require,Missing,Conflict,PASS,BLOCKED,NO_DATA,PIN)
from closed_loop_replay import attempt,outcome
from upper_replay import Stage,api,stage_audit

ROUTES={'REPAIR_PLAN_CANDIDATE':('repair','CONSENSUS_CANDIDATE','REPAIR','REPAIR_PLAN'),
        'REOBSERVATION_PLAN_CANDIDATE':('observe','APPEAL','REOBSERVE','OBSERVATION_PLAN'),
        'HOLD':('hold','HOLD','HOLD','HOLD')}

@dataclass(frozen=True)
class Redeliberation:
    previous: NextWitness
    stages: tuple[Stage,...]|None
    wa_activation: bytes|None
    bridge: bytes|None
    plan: Stage|None
    proposal: bytes|None

def sources(w):
    require(type(w) is NextWitness,'r8_witness_type')
    p=unpack(w.loop.upper[-1].snapshot,'old_plan')
    old_plural=unpack(w.loop.upper[1].snapshot,'old_plural')
    old_wa=unpack(w.loop.upper[2].snapshot,'old_wa')
    l=unpack(w.loop.lower[-1].snapshot,'learn')
    debt=unpack(w.loop.debt,'debt')
    rp=unpack(w.replan.snapshot,'committed_replan')
    mission=unpack(w.mission_snapshot,'next_plan_mission')
    a=unpack(w.activation,'old_adapter_activation')
    replan_mission=unpack(w.loop.mission.snapshot,'historical_replan_mission')
    receipt=unpack(w.phase_receipt,'replan_receipt')
    mat=unpack(w.materialization,'r8_materialization')
    carry=unpack(w.carry,'r8_carry')
    contract=unpack(w.loop.first_cycle.contract,'contract')
    require(rp['route'] in ROUTES,'unsupported_reentry_route')
    require(old_wa['route']=='ENDORSE' and p['route']=='PLAN_CANDIDATE','old_route_not_fixture')
    require(rp['active_now'] is False and mission['current_phase']=='plan' and
        mission['cycle_index']==rp['active_from_cycle']==debt['active_from_cycle'],'future_cycle_binding')
    require(replan_mission['current_phase']=='replan' and receipt['issued_at_ms']<331_000<340_000<
        contract['expires_at_ms'],'historical_replan_window')
    for q in (old_wa,old_plural,l,rp,debt):
        require(q['lineage_id']==p['lineage_id'] and q['mission_contract_digest']==p['mission_contract_digest'],'reentry_lineage')
    if old_plural['veto_records'] or old_plural['appeal_history'] or any(x['veto'] for x in old_plural['stakeholders']):
        raise Missing('nonempty_prior_veto_or_appeal_transport_unimplemented')
    selected=next(x for x in rp['candidates'] if x['candidate_id']==rp['selected_candidate_id'])
    require(selected['candidate_id'] in rp['admissible_candidate_ids'],'selected_replan_not_admissible')
    expected={'REPAIR_PLAN_CANDIDATE':'repair','REOBSERVATION_PLAN_CANDIDATE':'reobserve','HOLD':'hold'}[rp['route']]
    require(selected['candidate_type']==expected,'replan_selected_kind')
    if expected=='repair':require('correction' in debt['open_debts'],'repair_debt_required')
    if expected=='reobserve':require(bool({'observation','reobservation'}&set(debt['open_debts'])),'reobserve_debt_required')
    # No change to historical R8 receipt semantics or old Wa state.
    context={'old_plan':p['plan_state_digest'],'old_wa':old_wa['wa_state_digest'],
        'old_plural':old_plural['plural_state_digest'],'learn':l['learn_state_digest'],
        'source_verification':l['source_verification_evidence_digest'],'debt':digest(w.loop.debt),
        'replan':rp['replan_state_digest'],'basis':rp['next_plan_basis_digest'],
        'historical_replan_event':receipt['replan_phase_event_digest'],
        'historical_replan_state':replan_mission['mission_cycle_state_digest'],
        'cycle':rp['active_from_cycle'],'candidate_field':rp['candidate_field_digest']}
    return dict(p=p,old_plural=old_plural,old_wa=old_wa,l=l,debt=debt,rp=rp,mission=mission,
        a=a,replan_mission=replan_mission,receipt=receipt,mat=mat,carry=carry,contract=contract,
        selected=selected,context=context,ctx=digest(seal(context)),w=w)

def stage_args(c,stem):
    from runtime.v01_decision_os_relational_deliberation import WEIGHTS,THRESHOLDS
    from runtime.v02_decision_os_plural_harmony_appeal import PLURAL_THRESHOLDS
    from runtime.v03_decision_os_wa_relational_harmony import WA_WEIGHTS,WA_THRESHOLDS
    p=c['p'];rp=c['rp'];tag=p['plan_id']+'-r9-'+str(rp['active_from_cycle'])
    if stem=='decision':
        ms=unpack(c['w'].loop.first_cycle.mission_state,'mission_state')
        return dict(decision_id=tag+'-decision',lineage_id=p['lineage_id'],
            mission_contract_digest=p['mission_contract_digest'],mission_state_digest=ms['mission_state_digest'],
            source_belief_receipt_digest=label_digest(c['ctx'],'synthetic-learn-to-belief-witness'),
            decision_context_digest=c['ctx'],decision_budget=rp['plan_budget'],weights=WEIGHTS,thresholds=THRESHOLDS,now_ms=331_000)
    if stem=='plural':
        return dict(plural_id=tag+'-plural',lineage_id=p['lineage_id'],thresholds=PLURAL_THRESHOLDS,now_ms=332_000)
    if stem=='wa':return dict(wa_id=tag+'-wa',weights=WA_WEIGHTS,thresholds=WA_THRESHOLDS,now_ms=333_000)
    if stem=='plan':return dict(plan_id=tag+'-plan',plan_budget=rp['plan_budget'],maximum_step_risk=.4,now_ms=355_000)
    raise Conflict('unsupported_stage')

def init_for(c,stem,prior=None,activation=None):
    a=api(stem);args=stage_args(c,stem)
    if stem=='decision':return a.init(**args)
    if stem=='plural':return a.init(source_decision_state=prior,**args)
    if stem=='wa':return a.init(source_plural_state=prior,**args)
    if stem=='plan':return a.init(source_wa_state=prior,replan_activation_receipt=activation,**args)
    raise Conflict('unknown_stage')

def options(c):
    from runtime.v01_decision_os_relational_deliberation import _option
    rp=c['rp'];selected=c['selected'];debt=c['debt'];l=c['l']
    raw=[]
    for candidate in rp['candidates']:
        chosen=candidate['candidate_id']==selected['candidate_id']
        cls=ROUTES[rp['route']][0] if chosen else 'hold'
        require(chosen or candidate['candidate_type']=='hold','unmapped_alternative')
        # Scores and utility thresholds are explicit synthetic fixture inputs.
        o=_option(option_id=candidate['candidate_id'],action_class=cls,
            positive=(.86,.94) if chosen else (.38,.52),
            negative=(.04,.10) if chosen else (.28,.38),
            information_gain=(.30,.45) if chosen else (.45,.58),
            estimated_cost=candidate['estimated_cost'],estimated_risk=candidate['estimated_risk'],
            reversibility=candidate['reversibility'])
        o['description_digest']=candidate['candidate_digest']
        o['supporting_evidence_digests']=[l['learn_state_digest'],l['learning_delta_digest'],digest(c['w'].loop.debt)]
        o['opposing_evidence_digests']=list(debt['source_counterevidence_digests'])
        o['stakeholder_digests']=list(candidate['stakeholder_scope_digests'])
        raw.append(o)
    return raw

def payload_for(c,stem,state,phase,prior=None,steps=None):
    from runtime.v01_decision_os_relational_deliberation import _challenge,_middle
    from runtime.v02_decision_os_plural_harmony_appeal import _appeal
    from runtime.v03_decision_os_wa_relational_harmony import _profile
    rp=c['rp'];selected=c['selected']['candidate_id'];ctx=c['ctx'];d=c['debt']
    _,plural_route,wa_route,_=ROUTES[rp['route']]
    h=lambda tag:label_digest(ctx,stem,tag)
    nonauth=deepcopy(state['non_authority'])
    if stem=='decision':
        if phase=='generate':return {'options':options(c),'advisory_receipt_digests':[rp['qi_condition_packet_digest'],rp['history_packet_digest'],digest(c['w'].loop.debt)]}
        if phase=='constrain':return {'constraint_receipt_digest':h('constraints')}
        if phase=='evaluate':return {'evaluation_receipt_digest':h('evaluation')}
        if phase=='challenge':
            x=_challenge()
            x.update(counterargument_digests=list(d['source_counterevidence_digests'])+[digest(c['w'].loop.debt)],
                stakeholder_objection_digests=[c['old_plural']['stakeholder_registry_digest']],
                alternative_option_ids=[x['candidate_id'] for x in rp['candidates'] if x['candidate_id']!=selected],
                counterfactual_receipt_digests=[rp['decision_receipt_digest']])
            return x
        if phase=='qi_condition':return {'process_tensor_digest':rp['qi_condition_packet']['process_tensor_digest'],
            'history_window_digest':rp['history_packet_digest'],'roles':['temporal_transition_context','reversibility_context','uncertainty_context'],
            'flow_phase':'r9-future-review','authority_source':False}
        if phase=='two_truths_check':return {'two_truths':{'samvrti_decision_usable':True,'paramartha_non_reified':True,
            'selected_option_not_absolute':True,'two_truths_separated':True}}
        if phase=='middle_way_gate':return {'middle_way':_middle()}
        if phase=='decide':return {'decision_rule_digest':h('robust-rule')}
        if phase=='commit':return {'future_only':True,'memory_overwrite':False,'decision_not_execution':True,
            'activation_boundary':'mission_replan_only','non_authority':nonauth}
    if stem=='plural':
        if phase=='register_stakeholders':
            stakeholders=deepcopy(c['old_plural']['stakeholders'])
            if rp['route']=='HOLD':
                for x in stakeholders:x['minimum_acceptable_value']=.95
            return {'source_binding_receipt_digest':h('source-binding'),'source_decision_state_digest':state['source_decision_state_digest'],
                'source_decision_basis_digest':state['source_decision_basis_digest'],'stakeholders':stakeholders}
        if phase=='evaluate_plurality':return {'evaluation_receipt_digest':h('evaluation')}
        if phase=='validate_vetoes':return {'mission_bound_constraint_digests':sorted({y for x in c['old_plural']['stakeholders'] for y in x['protected_constraint_digests']}),
            'veto_validation_receipt_digest':h('veto-validation')}
        if phase=='aggregate':return {'aggregation_receipt_digest':h('aggregate')}
        if phase=='explain':return {'method':'stakeholder_ablation','explanation_receipt_digest':h('explanation')}
        if phase=='appeal_window':
            appeals=[]
            if rp['route']=='REOBSERVATION_PLAN_CANDIDATE':
                x=_appeal(appeal_id='r9-'+ctx[:20],stakeholder_id='patient',target_option_id=selected,materiality=.80,protected=True)
                x['evidence_digests']=list(dict.fromkeys(d['source_counterevidence_digests']+[c['l']['source_verification_evidence_digest'],digest(c['w'].loop.debt)]))
                x['reason_digest']=h('unresolved-observation')
                appeals.append(x)
            return {'appeals':appeals,'appeal_window_receipt_digest':h('appeal-window')}
        if phase=='adjudicate':return {'adjudication_rule_digest':h('rule'),'handover_required':False}
        if phase=='commit':return {'future_only':True,'memory_overwrite':False,'plural_decision_not_execution':True,
            'consensus_not_truth':True,'activation_boundary':'mission_replan_only','non_authority':nonauth}
    if stem=='wa':
        if phase=='profile':
            profiles=[]
            for opt in prior['source_option_ids']:
                chosen=opt==selected
                p=_profile(prior,opt,positive_lower=.82 if chosen else .56,positive_upper=.92 if chosen else .68,
                    weak_dimension='dialogue' if chosen and rp['route']=='REPAIR_PLAN_CANDIDATE' else None,
                    weak_interval=(.20,.30))
                p['dissent_evidence_digests']=list(dict.fromkeys(d['source_counterevidence_digests']+[digest(c['w'].loop.debt)]))
                p['minority_stakeholder_digests']=list(dict.fromkeys(rp['decision_receipt']['minority_stakeholder_digests']))
                p['dialogue_receipt_digest']=h('dialogue-'+opt)
                p['indra_network_receipt_digest']=h('network-'+opt)
                profiles.append(p)
            return {'profiles':profiles}
        if phase=='evaluate':return {'evaluation_receipt_digest':h('evaluation')}
        if phase=='false_harmony_check':return {'false_harmony_receipt_digest':h('false-harmony')}
        if phase=='plurality_check':return {'plurality_receipt_digest':h('plurality')}
        if phase=='gate':return {'wa_gate_rule_digest':h('gate')}
        if phase=='commit':return {'future_only':True,'memory_overwrite':False,'wa_not_truth':True,'wa_not_execution':True,
            'wa_not_moral_veto':True,'activation_boundary':'mission_replan_only','non_authority':nonauth}
    if stem=='plan':
        if phase=='decompose':return {'steps':steps}
        if phase in ('order','resource','guard','checkpoint','verify'):
            key={'order':'dependency','resource':'resource','guard':'guard','checkpoint':'checkpoint','verify':'verification'}[phase]
            return {key+'_receipt_digest':h(key)}
        if phase=='commit':return {'future_only':True,'memory_overwrite':False,'plan_not_execution':True,'plan_not_host_license':True,
            'source_identity_preserved':True,'activation_boundary':'mission_plan_phase_only','non_authority':nonauth}
    raise Conflict('unknown_phase:'+stem+':'+phase)

def stage_event(c,stem,state,phase,prior=None,steps=None):
    a=api(stem)
    payload=payload_for(c,stem,state,phase,prior,steps)
    ts=stage_args(c,stem)['now_ms']+a.phases.index(phase)
    require(ts<c['contract']['expires_at_ms'],'event_contract_expiry')
    return a.build(state=state,target_phase=phase,artifact_digest=digest(seal(payload)),payload=payload,now_ms=ts)

def exact_stage(c,q,stem,prior=None,activation=None,steps=None):
    require(type(q) is Stage and q.stem==stem,'stage_type')
    a=api(stem);r=stage_audit(q,a)
    # Full native replay above; independently check the scoped source constructor
    # and every fixture payload, retaining earlier contradictions.
    def probe(fn,label):return attempt(fn,r['errors'],r['missing'],label)
    probe(lambda:require(seal(stage_args(c,stem))==seal(unpack(q.arguments,'args')),'arguments_source_image'),'args')
    s=probe(lambda:init_for(c,stem,prior,activation),'constructor')
    if s is not None:
        probe(lambda:require(seal(s)==seal(unpack(q.genesis,'genesis')),'genesis_source_image'),'genesis')
        rows=q.commits or ()
        if type(rows) is not tuple:rows=()
        for i,raw in enumerate(rows):
            if i>=len(a.phases)-1:break
            def step():
                e=stage_event(c,stem,s,a.phases[i+1],prior,steps)
                row=unpack(raw,'event_commit')
                require(seal(row['event'])==seal(e),'event_source_image:'+str(i+1))
                result=a.apply(s,e)
                require(result['status']=='APPLIED' and not result['errors'],'native_transition:'+repr(result['errors']))
                return result['state']
            nxt=probe(step,'source_step_'+str(i+1))
            if nxt is None:break
            s=nxt
        if len(rows)==len(a.phases)-1 and not r['errors'] and not r['missing']:
            probe(lambda:require(seal(s)==q.snapshot,'independent_replay_image'),'snapshot')
    r['status']=outcome(r['errors'],r['missing'])
    return r

def native_wa_receipt(c,wa):
    from runtime.kuuos_decision_os_wa_kernel_v0_3 import build_replan_wa_activation_receipt
    # The historical replan phase was active before the recorded next plan
    # event. Reconstruct this synthetic staged receipt, not a current live grant.
    require(wa['updated_at_ms']<335_000<340_000,'new_wa_before_next_plan')
    return build_replan_wa_activation_receipt(state=wa,mission_cycle_phase='replan',
        mission_cycle_state_digest=c['replan_mission']['mission_cycle_state_digest'],
        replan_receipt_digest=c['receipt']['replan_phase_receipt_digest'],
        next_plan_basis_digest=c['rp']['next_plan_basis_digest'],now_ms=335_000)

def bridge_for(c,decision,plural,wa,wa_receipt):
    k=compiler_kernel();p=c['p'];rp=c['rp'];old_wa=c['old_wa']
    require(decision['route']=='SELECT_CANDIDATE' and decision['selected_option_id']==c['selected']['candidate_id'],'redeliberation_candidate_changed')
    _,pr,wr,projection=ROUTES[rp['route']]
    require(plural['route']==pr and wa['route']==wr,'redeliberation_route_mismatch')
    if pr=='CONSENSUS_CANDIDATE':
        require(plural['selected_option_id']==c['selected']['candidate_id'],'plural_selected_changed')
    else:
        require(c['selected']['candidate_id'] in plural['retained_alternative_ids'],'plural_candidate_erased')
    require(wa['wa_state_digest']!=old_wa['wa_state_digest'],'old_wa_reused')
    require(wa['pending_replan_activation'] is True and wa['endorsed_option_ids']==[],'restricted_wa_grant')
    for s in (decision,plural,wa):
        require(s['lineage_id']==p['lineage_id'] and s['mission_contract_digest']==p['mission_contract_digest'],'new_deliberation_scope')
    require(set(wa['source_option_ids'])=={x['candidate_id'] for x in rp['candidates']},'new_candidate_field_changed')
    # Preserve the old-source validator and explicitly observe why passing new
    # Wa directly to the old v0.3 API is not a legal substitution.
    k.validate_adapter_sources(current_plan_state=p,source_wa_state=old_wa,replan_state=rp,replan_phase_receipt=c['receipt'])
    try:k.validate_adapter_sources(current_plan_state=p,source_wa_state=wa,replan_state=rp,replan_phase_receipt=c['receipt'])
    except ValueError as exc:
        require(str(exc)=='current_plan_source_wa_state_digest_mismatch','unexpected_new_wa_native_obstruction:'+str(exc))
        obstruction=str(exc)
    else:raise Conflict('old_compiler_accepted_new_wa_substitution')
    return {'version':'r9_research_reentry_bridge_v1','context':c['context'],'context_sha256':c['ctx'],
        'previous_plan_state_digest':p['plan_state_digest'],'previous_wa_state_digest':old_wa['wa_state_digest'],
        'previous_wa_role':'historical_provenance_only','new_wa_state_digest':wa['wa_state_digest'],
        'decision_state_digest':decision['decision_state_digest'],'plural_state_digest':plural['plural_state_digest'],
        'new_wa_receipt_digest':wa_receipt['wa_activation_receipt_digest'],
        'old_adapter_activation_digest':c['a']['next_plan_activation_receipt_digest'],
        'replan_receipt_digest':c['receipt']['replan_phase_receipt_digest'],'next_plan_basis_digest':rp['next_plan_basis_digest'],
        'selected_candidate_id':c['selected']['candidate_id'],'selected_candidate_digest':c['selected']['candidate_digest'],
        'option_candidate_map':[{ 'option_id':x['option_id'],'option_digest':x['option_digest'],'candidate_digest':x['description_digest']} for x in decision['options']],
        'source_debt_sha256':digest(c['w'].loop.debt),'source_debt':c['debt'],
        'old_native_obstructions':['legacy_compiler_route_projection_mismatch',obstruction],
        'mission_cycle_state_digest':c['mission']['mission_cycle_state_digest'],'active_from_cycle':rp['active_from_cycle'],
        'projected_plan_route':projection,'source_counterevidence_digests':c['debt']['source_counterevidence_digests'],
        'new_plan_is_proposal_only':True,'execution_permission':False,'authority_granted':False,
        'canonical_receipt_semantics_proved':False,'synthetic_input_assessments':True}

def steps_for(c):
    old=c['mat']
    if c['rp']['route']=='HOLD':
        require(old['v01_steps']==[] and old['withheld_template_digests']==old['expected_template_digests'],'hold_materialization')
        return []
    # The old materialization's source_option_id is old-Wa provenance.
    # Map it explicitly to the independently re-deliberated candidate; all
    # other native step fields and ordered template identities are preserved.
    require(len(old['materialized_steps'])==len(old['v01_steps']),'template_step_count')
    out=[]
    for x,y in zip(old['materialized_steps'],old['v01_steps'],strict=True):
        require(x['source_replan_candidate_id']==c['selected']['candidate_id'],'materialized_candidate_identity')
        require(not y['effectful'] and y['step_class']!='act_candidate','restricted_effect_forbidden')
        z=deepcopy(y);z['source_option_id']=c['selected']['candidate_id'];out.append(z)
    return out

def proposal_for(c,bridge,wa,plan):
    require(plan['route']==bridge['projected_plan_route'] and plan['source_wa_state_digest']==wa['wa_state_digest']
        and plan['next_plan_basis_digest']==c['rp']['next_plan_basis_digest'],'new_plan_source_binding')
    require(plan['plan_id']!=c['p']['plan_id'] and plan['current_phase']=='commit','new_plan_identity')
    require(not any(x['effectful'] or x['step_class']=='act_candidate' for x in plan['steps']),'restricted_plan_effect')
    if plan['route']=='HOLD':
        require(not plan['steps'] and plan['pending_plan_phase_activation'] is False,'hold_not_active')
    else:require(all(x['source_option_id']==c['selected']['candidate_id'] for x in plan['steps']),'new_plan_option_binding')
    return {'version':'r9_research_successor_proposal_v1','bridge_sha256':digest(seal(bridge)),
        'previous_plan_state_digest':c['p']['plan_state_digest'],'new_plan_state_digest':plan['plan_state_digest'],
        'new_plan_basis_digest':plan['plan_basis_digest'],'replan_basis_digest':c['rp']['next_plan_basis_digest'],
        'new_wa_state_digest':wa['wa_state_digest'],'route':plan['route'],
        'active_from_cycle':c['rp']['active_from_cycle'],'old_plan_unchanged':True,
        'source_debt_sha256':digest(c['w'].loop.debt),'open_debts':c['debt']['open_debts'],
        'counterevidence_digests':c['debt']['source_counterevidence_digests'],
        'debt_discharged':False,'native_v03_compiler_receipt_issued':False,'plan_phase_activation_issued':False,
        'execution_permission':False,'authority_granted':False,'admission_status':NO_DATA}

def audit_reentry(w):
    errors=[];missing=[];details={};route=None;debts=[]
    def check(fn,label):return attempt(fn,errors,missing,label)
    def out():return dict(status=outcome(errors,missing),errors=errors,missing=missing,details=details,
        route=route,open_debts=debts,authority_granted=False,execution_permission=False,admission_status=NO_DATA,
        obligations=['synthetic_decision_assessments_and_appeal','research_bridge_not_canonical_compiler','no_production_R2_admission','no_Lean_refinement'])
    if type(w) is not Redeliberation:errors.append('reentry_witness_type');return out()
    prior=check(lambda:audit_next(w.previous),'r8_prefix')
    if prior is None:return out()
    details['r8_prefix_status']=prior['status'];details['r8_native_obstruction']=prior.get('native_obstruction')
    if prior['status']!=BLOCKED or prior['errors']!=['compiler:legacy_compiler_route_projection_mismatch'] or prior['missing'] or prior['details'].get('carry') is not True:
        errors.extend('r8_prefix:'+x for x in prior['errors'] if x!='compiler:legacy_compiler_route_projection_mismatch')
        missing.extend('r8_prefix:'+x for x in prior['missing'])
        if not errors:missing.append('exact_obstructed_r8_prefix_required')
        return out()
    c=check(lambda:sources(w.previous),'sources')
    if c is None:return out()
    debts=c['debt']['open_debts']
    if w.stages is None:missing.append('fresh_stages_missing');return out()
    if type(w.stages) is not tuple or any(type(q) is not Stage for q in w.stages) or tuple(q.stem for q in w.stages)!=('decision','plural','wa'):
        errors.append('fresh_stage_order');return out()
    state=None;states=[]
    for q in w.stages:
        s=check(lambda:exact_stage(c,q,q.stem,state),q.stem)
        if s is not None:
            details[q.stem]=s
            errors.extend(q.stem+':'+x for x in s['errors']);missing.extend(q.stem+':'+x for x in s['missing'])
        state=check(lambda:unpack(q.snapshot,q.stem+'_snapshot'),q.stem+'_snapshot');states.append(state)
    if errors or missing or any(x is None for x in states):
        missing.append('fresh_native_deliberation_unresolved');return out()
    decision,plural,wa=states
    route=wa['route']
    def receipt():
        z=native_wa_receipt(c,wa)
        require(seal(z)==seal(unpack(w.wa_activation,'new_wa_receipt')),'new_wa_receipt_image')
        return z
    a=check(receipt,'wa_activation')
    def bridge():
        if a is None:raise Missing('new_wa_receipt_required')
        z=bridge_for(c,decision,plural,wa,a)
        require(seal(z)==seal(unpack(w.bridge,'bridge')),'bridge_exact_image')
        return z
    b=check(bridge,'bridge')
    if b is None:return out()
    details['native_new_wa_substitution_obstruction']=b['old_native_obstructions'][1]
    if w.plan is None:missing.append('new_plan_trace_missing');return out()
    steps=check(lambda:steps_for(c),'steps')
    if steps is None:return out()
    pr=check(lambda:exact_stage(c,w.plan,'plan',wa,a,steps),'plan')
    if pr is not None:
        details['plan']=pr;errors.extend('plan:'+x for x in pr['errors']);missing.extend('plan:'+x for x in pr['missing'])
    def proposal():
        if pr is None or pr['status']!=PASS:raise Missing('new_plan_replay_required')
        p=unpack(w.plan.snapshot,'new_plan')
        z=proposal_for(c,b,wa,p)
        require(seal(z)==seal(unpack(w.proposal,'proposal')),'proposal_exact_debt_image')
        return z
    pp=check(proposal,'proposal')
    details['proposal_checked']=pp is not None
    details['compiled_route']=None if pp is None else pp['route']
    return out()

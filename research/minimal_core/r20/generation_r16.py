"""R11 R1: derivative of R10 generation.py (blob c7e618712dc1c924e1499277ccb99bb4739c9b4d).
Adds explicit generation-parent binding and an exact synthetic Wa profile for the R2 representability probe.
Learn-prefix fork, native pre-selection deliberation and successor
compiler research receipt. Synthetic inputs; no production authority.
Original historical R7/R8/R9 records are never edited.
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

RESTRICTED={'repair':('repair','plan_assumption','REPAIR','REPAIR_PLAN'),
            'reobserve':('observe','observation_policy','REOBSERVE','OBSERVATION_PLAN'),
            'hold':('hold','no_change','HOLD','HOLD')}

from generation_common import unique,select_candidate,old_sources,Mission,Driver,candidate_field_for,audit_for

def candidate_field(debt,rp):
    return candidate_field_for(RESTRICTED,debt,rp)

def validate_assessment(spec,ids):
    require(type(spec) is dict and set(spec)=={'scores','weak_dialogue_ids','minimum_override','appeals','vetoes','generation_parent','wa_zero_profile','historical_dissent_digests','historical_minority_digests'},
        'assessment_schema')
    require(set(spec['scores'])==set(ids) and set(spec['weak_dialogue_ids'])<=set(ids),'assessment_candidate_scope')
    for row in spec['scores'].values():
        require(type(row) is list and len(row)==4 and all(type(x) in (float,int) and 0<=x<=1 for x in row)
            and row[0]<=row[1] and row[2]<=row[3],'assessment_interval')
    require(spec['minimum_override'] is None or (type(spec['minimum_override']) in (float,int) and 0<=spec['minimum_override']<=1),'assessment_floor')
    require(type(spec['appeals']) is list and type(spec['vetoes']) is list,'assessment_dissent_schema')
    g=spec['generation_parent']
    require(type(g) is str and len(g)==64 and all(x in '0123456789abcdef' for x in g),'generation_parent_digest')
    require(type(spec['wa_zero_profile']) is bool and (not spec['wa_zero_profile'] or not spec['weak_dialogue_ids']),'wa_exact_fixture_profile')
    for k in ('historical_dissent_digests','historical_minority_digests'):
        q=spec[k]
        require(type(q) is list and all(type(x) is str and x for x in q) and len(q)==len(set(q)),'historical_evidence_schema')

def construct(loop,spec,root=None):
    from runtime.v01_decision_os_relational_deliberation import WEIGHTS,THRESHOLDS,_option,_challenge,_middle
    from runtime.v02_decision_os_plural_harmony_appeal import PLURAL_THRESHOLDS
    from runtime.v03_decision_os_wa_relational_harmony import WA_WEIGHTS,WA_THRESHOLDS,_profile
    from runtime.kuuos_plan_os_replan_fixture_v0_2 import standard_checks
    from runtime.kuuos_decision_os_wa_kernel_v0_3 import build_replan_wa_activation_receipt
    p,oldwa,oldplural,a,o,v,l,debt,c,ms=old_sources(loop)
    before=seal([p,oldwa,oldplural,l,debt])
    mission=Mission(loop,c,ms,None if root is None else root/'mission')
    learn_mission=deepcopy(mission.s)
    budget=min(2.0,float(c['resource_envelope']['max_cycle_cost']),
        float(c['resource_envelope']['max_total_cost'])-float(c['resource_envelope']['reserve_floor'])-float(mission.s['cumulative_cost']))
    require(budget>=0,'future_resource_envelope')
    require(c['valid_from_ms']<=300000<390000<c['expires_at_ms'],'fixture_time_window')
    rk=lower_api('replan').k
    args=dict(replan_id=p['plan_id']+'-r10-replan',current_cycle_index=mission.s['cycle_index'],
        plan_budget=budget,maximum_candidate_risk=.5,base_switch_threshold=.1,now_ms=300000)
    r=Driver('replan',args,rk.build_initial_replan_state(current_plan_state=p,learn_state=l,**args),root)
    hist=history_for(r.s,p,a,o,v,l,learn_mission,debt)
    r.advance('history',{'history_packet':hist},310001,hist['history_packet_digest'])
    h=lambda *xs:label_digest(r.s['replan_id'],r.s['source_learning_delta_digest'],*xs)
    qi=rk.build_qi_condition_packet(state=r.s,process_tensor_digest=h('synthetic-qi'),
        process_history_digest=r.s['history_packet_digest'],activation=.55,stagnation=.30,tension=.35,
        recovery=.25,coherence=.70,coupling=.60,transition_readiness=.80,local_global_balance=.65,
        observation_debt=1.0 if set(debt['open_debts'])&{'observation','reobservation'} else 0.0,
        hysteresis=.05,memory_horizon=16,intervention_history_digest=h('intervention'))
    r.advance('qi_condition',{'qi_condition_packet':qi},310002)
    r.advance('generate',{'candidates':candidate_field(debt,r.s)},310003)
    r.advance('constrain',{'candidate_checks':standard_checks([x['candidate_id'] for x in r.s['candidates']]),
        'mission_invariant_receipt_digest':h('synthetic-invariants'),'authority_boundary_receipt_digest':h('non-authority'),
        'resource_envelope_digest':digest(seal(c['resource_envelope'])),'scope_compatibility_digest':h('synthetic-scope')},310004)
    constrained=deepcopy(r.s)
    ids=[x['candidate_id'] for x in constrained['candidates']]
    validate_assessment(spec,ids)
    ctx=digest(seal({'learn_mission':learn_mission['mission_cycle_state_digest'],'constrained':constrained['replan_state_digest'],
        'debt':digest(loop.debt),'assessment':spec,'old_wa':oldwa['wa_state_digest']}))
    tag=p['plan_id']+'-r11-'+ctx[:20]
    def drive(stem,args,initial,payload):
        d=Driver(stem,args,initial,root)
        for i,phase in enumerate(api(stem).phases[1:],1):
            d.advance(phase,payload(d.s,phase),args['now_ms']+i)
        return d.finish()
    def h2(*xs):return label_digest(ctx,*xs)
    opts=[]
    for x in constrained['candidates']:
        oid=x['candidate_id'];q=spec['scores'][oid]
        raw=_option(option_id=oid,action_class=RESTRICTED[x['candidate_type']][0],
            positive=(q[0],q[1]),negative=(q[2],q[3]),estimated_cost=x['estimated_cost'],
            estimated_risk=x['estimated_risk'],reversibility=x['reversibility'],
            mission_allowed=oid in constrained['admissible_candidate_ids'])
        raw.update(description_digest=x['candidate_digest'],supporting_evidence_digests=[l['learn_state_digest'],digest(loop.debt)],
            opposing_evidence_digests=list(debt['source_counterevidence_digests']),stakeholder_digests=x['stakeholder_scope_digests'])
        opts.append(raw)
    da=dict(decision_id=tag+'-decision',lineage_id=p['lineage_id'],mission_contract_digest=p['mission_contract_digest'],
        mission_state_digest=ms['mission_state_digest'],source_belief_receipt_digest=h2('synthetic-learn-belief'),
        decision_context_digest=ctx,decision_budget=budget,weights=WEIGHTS,thresholds=THRESHOLDS,now_ms=320000)
    def dp(s,phase):
        if phase=='generate':return {'options':opts,'advisory_receipt_digests':[constrained['candidate_field_digest'],constrained['constraint_field_digest'],digest(loop.debt)]}
        if phase=='constrain':return {'constraint_receipt_digest':constrained['constraint_field_digest']}
        if phase=='evaluate':return {'evaluation_receipt_digest':h2('evaluation')}
        if phase=='challenge':
            x=_challenge();x.update(counterargument_digests=unique(debt['source_counterevidence_digests']+[digest(loop.debt)]+spec['historical_dissent_digests']),
                stakeholder_objection_digests=[oldplural['stakeholder_registry_digest']],alternative_option_ids=ids,
                counterfactual_receipt_digests=[constrained['constraint_field_digest']]);return x
        if phase=='qi_condition':return {'process_tensor_digest':qi['process_tensor_digest'],'history_window_digest':constrained['history_packet_digest'],
            'roles':['temporal_transition_context','reversibility_context','uncertainty_context'],'flow_phase':'r10-future-review','authority_source':False}
        if phase=='two_truths_check':return {'two_truths':{'samvrti_decision_usable':True,'paramartha_non_reified':True,'selected_option_not_absolute':True,'two_truths_separated':True}}
        if phase=='middle_way_gate':return {'middle_way':_middle()}
        if phase=='decide':return {'decision_rule_digest':h2('decision-rule')}
        if phase=='commit':return {'future_only':True,'memory_overwrite':False,'decision_not_execution':True,'activation_boundary':'mission_replan_only','non_authority':s['non_authority']}
        raise Conflict('unknown_decision_phase')
    dt=drive('decision',da,api('decision').init(**da),dp);d=dt['snapshot']
    pa=dict(plural_id=tag+'-plural',lineage_id=p['lineage_id'],thresholds=PLURAL_THRESHOLDS,now_ms=321000)
    stakeholders=deepcopy(oldplural['stakeholders'])
    for x in stakeholders:
        if spec['minimum_override'] is not None:x['minimum_acceptable_value']=spec['minimum_override']
        x['veto']=[deepcopy(z['claim']) for z in spec['vetoes'] if z['stakeholder_id']==x['stakeholder_id']]
    require(all(z['stakeholder_id'] in {x['stakeholder_id'] for x in stakeholders} for z in spec['vetoes']),'veto_stakeholder_scope')
    def pp(s,phase):
        if phase=='register_stakeholders':return {'source_binding_receipt_digest':h2('source-binding'),'source_decision_state_digest':d['decision_state_digest'],
            'source_decision_basis_digest':d['decision_basis_digest'],'stakeholders':stakeholders}
        if phase=='evaluate_plurality':return {'evaluation_receipt_digest':h2('plural-evaluation')}
        if phase=='validate_vetoes':return {'mission_bound_constraint_digests':sorted({q for x in oldplural['stakeholders'] for q in x['protected_constraint_digests']}),
            'veto_validation_receipt_digest':h2('veto-validation')}
        if phase=='aggregate':return {'aggregation_receipt_digest':h2('aggregate')}
        if phase=='explain':return {'method':'stakeholder_ablation','explanation_receipt_digest':h2('explain')}
        if phase=='appeal_window':return {'appeals':spec['appeals'],'appeal_window_receipt_digest':h2('appeal-window')}
        if phase=='adjudicate':return {'adjudication_rule_digest':h2('adjudicate'),'handover_required':False}
        if phase=='commit':return {'future_only':True,'memory_overwrite':False,'plural_decision_not_execution':True,'consensus_not_truth':True,
            'activation_boundary':'mission_replan_only','non_authority':s['non_authority']}
        raise Conflict('unknown_plural_phase')
    pt=drive('plural',pa,api('plural').init(source_decision_state=d,**pa),pp);pl=pt['snapshot']
    dissent=unique(debt['source_counterevidence_digests']+[digest(loop.debt)]+spec['historical_dissent_digests']+
        [x['evidence_digest'] for x in pl['veto_records']]+[q for x in pl['appeal_history'] for q in x['evidence_digests']])
    minority=unique(spec['historical_minority_digests']+[digest(seal(x)) for x in pl['utility_records'] if x['stance']!='support']+
        [digest(seal(x)) for x in pl['veto_records']+pl['appeal_history']])
    wa_args=dict(wa_id=tag+'-wa',weights=WA_WEIGHTS,thresholds=WA_THRESHOLDS,now_ms=322000)
    def wp(s,phase):
        if phase=='profile':
            profiles=[]
            for oid in pl['source_option_ids']:
                z=_profile(pl,oid,positive_lower=0.0 if spec['wa_zero_profile'] else .82,positive_upper=0.0 if spec['wa_zero_profile'] else .92,
                    weak_dimension='dialogue' if oid in spec['weak_dialogue_ids'] else None,weak_interval=(.20,.30))
                z.update(dissent_evidence_digests=dissent,minority_stakeholder_digests=minority,
                    dialogue_receipt_digest=h2('dialogue',oid),indra_network_receipt_digest=h2('network',oid))
                profiles.append(z)
            return {'profiles':profiles}
        keys={'evaluate':'evaluation_receipt_digest','false_harmony_check':'false_harmony_receipt_digest',
            'plurality_check':'plurality_receipt_digest','gate':'wa_gate_rule_digest'}
        if phase in keys:return {keys[phase]:h2(phase)}
        if phase=='commit':return {'future_only':True,'memory_overwrite':False,'wa_not_truth':True,'wa_not_execution':True,
            'wa_not_moral_veto':True,'activation_boundary':'mission_replan_only','non_authority':s['non_authority']}
        raise Conflict('unknown_wa_phase')
    wt=drive('wa',wa_args,api('wa').init(source_plural_state=pl,**wa_args),wp);wa=wt['snapshot']
    selected=select_candidate(constrained,d,pl,wa);sid=selected['candidate_id']
    require(d['updated_at_ms']<pl['updated_at_ms']<wa['updated_at_ms']<323000,'deliberation_temporal_order')
    decision_receipt=rk.build_decision_receipt(state=r.s,decision_os_state_digest=d['decision_state_digest'],
        decision_basis_digest=d['decision_basis_digest'],wa_relational_harmony_digest=wa['wa_state_digest'],
        selected_candidate_id=sid,retained_candidate_ids=[x for x in ids if x!=sid],
        dissent_evidence_digests=dissent,minority_stakeholder_digests=minority,decided_at_ms=323000)
    r.advance('deliberate',{'decision_receipt':decision_receipt},323001)
    require(r.s['selected_candidate_id']==sid,'selection_changed')
    synth=rk.build_synthesis_packet(state=r.s,next_plan_goal_digest=selected['goal_digest'],
        next_plan_step_template_digests=selected['step_template_digests'],next_observation_point_digests=[selected['expected_observation_digest']],
        next_verification_criterion_digests=[selected['verification_criterion_digest']],next_stop_condition_digests=selected['stop_condition_digests'],
        next_rollback_point_digests=[selected['rollback_point_digest']],resource_envelope_digest=digest(seal(c['resource_envelope'])),
        authority_boundary_digest=h2('non-authority',digest(loop.debt),wa['wa_state_digest']))
    r.advance('synthesize',{'synthesis_packet':synth},323002)
    r.advance('commit_next',{'next_plan_basis_committed':True,'next_plan_phase_required':True,'future_only':True,
        'active_now':False,'current_cycle_unchanged':True,'past_plan_unchanged':True,'memory_overwrite':False,
        'plan_not_execution':True,'decision_not_execution':True,'qi_context_only':True,'host_license_granted':False,
        'non_authority':lower_api('replan').t.copy_non_authority()},323003)
    rt=r.finish();rp=r.s;basis=rp['next_plan_basis_digest']
    require(basis!=digest(loop.debt) and rp['active_from_cycle']==debt['active_from_cycle'],'genuine_basis_identity')
    e=mission.advance(basis,{'next_plan_basis_digest':basis},330000,[digest(loop.debt),decision_receipt['decision_receipt_digest']])
    require(e['to_phase']=='replan' and e['cycle_index']==rp['current_cycle_index'] and mission.s['cycle_index']==rp['active_from_cycle'],'replan_mission_scope')
    replan_mission=deepcopy(mission.s)
    rec=rk.build_replan_phase_receipt(state=rp,mission_cycle_state_digest=replan_mission['mission_cycle_state_digest'],
        replan_phase_event_digest=e['mission_cycle_event_digest'],now_ms=330001)
    ck=compiler_kernel()
    ck.validate_adapter_sources(current_plan_state=p,source_wa_state=oldwa,replan_state=rp,replan_phase_receipt=rec)
    def reject(fn,expected):
        try:fn()
        except ValueError as exc:require(str(exc)==expected,'native_obstruction_changed:'+str(exc));return str(exc)
        raise Conflict('native_obstruction_missing:'+expected)
    ob1=reject(lambda:ck.validate_adapter_sources(current_plan_state=p,source_wa_state=wa,replan_state=rp,replan_phase_receipt=rec),
        'current_plan_source_wa_state_digest_mismatch')
    activation=build_replan_wa_activation_receipt(state=wa,mission_cycle_phase='replan',
        mission_cycle_state_digest=replan_mission['mission_cycle_state_digest'],replan_receipt_digest=rec['replan_phase_receipt_digest'],
        next_plan_basis_digest=basis,now_ms=330002)
    pe=mission.advance(basis,{},340000,[rec['replan_phase_receipt_digest'],activation['wa_activation_receipt_digest']])
    require(pe['from_phase']=='replan' and pe['to_phase']=='plan' and mission.s['cycle_index']==rp['active_from_cycle'],'future_plan_window')
    old_activation=ck.build_next_plan_activation_receipt(current_plan_state=p,source_wa_state=oldwa,replan_state=rp,
        replan_phase_receipt=rec,mission_cycle_phase='plan',mission_cycle_cycle_index=mission.s['cycle_index'],
        mission_cycle_state_digest=mission.s['mission_cycle_state_digest'],mission_plan_phase_event_digest=pe['mission_cycle_event_digest'],now_ms=340001)
    old_legacy=ck.build_legacy_compat_activation_receipt(source_wa_state=oldwa,replan_phase_receipt=rec,
        next_plan_activation_receipt=old_activation,now_ms=340002)
    plan_args=dict(plan_id=tag+'-plan',plan_budget=budget,maximum_step_risk=.4,now_ms=350000)
    ob2=reject(lambda:ck.build_next_cycle_initial_plan_state(source_wa_state=oldwa,legacy_compat_activation_receipt=old_legacy,
        replan_state=rp,next_plan_activation_receipt=old_activation,**plan_args),'legacy_compiler_route_projection_mismatch')
    raw,withheld=material_steps(rp)
    templates=synth['next_plan_step_template_digests']
    steps=[]
    require((not raw and withheld==templates) if selected['candidate_type']=='hold' else
        (not withheld and len(raw)==len(templates)),'materialization_template_count')
    for x,t in zip(raw,templates if raw else [],strict=True):
        require(x['template_digest']==t and x['source_replan_candidate_id']==sid and not x['effectful'] and x['step_class']!='act_candidate',
            'restricted_materialization_identity')
        z={k:deepcopy(val) for k,val in x.items() if k not in ('template_digest','source_replan_candidate_id','rollback_point_digest')}
        z.update(source_option_id=sid,stakeholder_scope_digests=selected['stakeholder_scope_digests'])
        steps.append(z)
    if steps:
        require(set(synth['next_observation_point_digests'])<={x['expected_observation_digest'] for x in steps}
            and set(synth['next_verification_criterion_digests'])<={x['verification_criterion_digest'] for x in steps}
            and set(synth['next_stop_condition_digests'])<={q for x in steps for q in x['stop_condition_digests']}
            and set(synth['next_rollback_point_digests'])<={x['rollback_point_digest'] for x in raw},'materialization_coverage')
        require(sum(x['estimated_cost'] for x in steps)<=selected['estimated_cost'] and
            max(x['estimated_risk'] for x in steps)<=selected['estimated_risk'],'selected_resource_ceiling')
    initial=api('plan').init(source_wa_state=wa,replan_activation_receipt=activation,**plan_args)
    require(initial['route']==RESTRICTED[selected['candidate_type']][3],'new_wa_route_projection')
    plant=drive('plan',plan_args,initial,lambda s,phase:r9_payload({'rp':rp,'selected':selected,'ctx':ctx,'debt':debt},'plan',s,phase,wa,steps))
    plan=plant['snapshot']
    require(plan['source_wa_state_digest']==wa['wa_state_digest'] and plan['next_plan_basis_digest']==basis and
        plan['replan_receipt_digest']==rec['replan_phase_receipt_digest'] and plan['plan_id']!=p['plan_id'] and
        all(x['source_option_id']==sid and not x['effectful'] for x in plan['steps']),'compiled_plan_identity')
    require(seal([p,oldwa,oldplural,l,debt])==before,'historical_source_mutation')
    receipt={'version':'r11_research_compiler_receipt_v1','generation_parent_sha256':spec['generation_parent'],'previous_plan_state_digest':p['plan_state_digest'],
        'previous_wa_state_digest':oldwa['wa_state_digest'],'previous_wa_role':'historical_provenance_only',
        'new_wa_state_digest':wa['wa_state_digest'],'new_wa_basis_digest':wa['wa_basis_digest'],
        'new_wa_role':'successor_plan_source','new_plan_state_digest':plan['plan_state_digest'],
        'new_plan_basis_digest':plan['plan_basis_digest'],'selected_candidate_id':sid,'selected_candidate_digest':selected['candidate_digest'],
        'constrained_replan_state_digest':constrained['replan_state_digest'],'decision_receipt_digest':decision_receipt['decision_receipt_digest'],
        'plural_state_digest':pl['plural_state_digest'],'replan_state_digest':rp['replan_state_digest'],
        'replan_phase_receipt_digest':rec['replan_phase_receipt_digest'],'replan_basis_digest':basis,
        'mission_learn_state_digest':learn_mission['mission_cycle_state_digest'],'mission_replan_event_digest':e['mission_cycle_event_digest'],
        'mission_plan_event_digest':pe['mission_cycle_event_digest'],'mission_plan_state_digest':mission.s['mission_cycle_state_digest'],
        'new_wa_activation_receipt_digest':activation['wa_activation_receipt_digest'],'active_from_cycle':rp['active_from_cycle'],
        'source_debt_sha256':digest(loop.debt),'open_debts':debt['open_debts'],'source_counterevidence_digests':debt['source_counterevidence_digests'],
        'veto_records':pl['veto_records'],'appeal_history':pl['appeal_history'],'dissent_evidence_digests':dissent,
        'minority_stakeholder_digests':minority,'old_native_obstructions':[ob1,ob2],
        'materialized_templates':templates,'withheld_templates':withheld,'route':plan['route'],
        'debt_discharged':False,'canonical_compiler_receipt_issued':False,'plan_phase_activation_issued':False,
        'single_use_consumption_certified':False,'execution_permission':False,'authority_granted':False,'admission_status':NO_DATA}
    return {'receipt':receipt,'receipt_sha256':digest(seal(receipt)),'constrained':constrained,
        'decision':dt,'plural':pt,'wa':wt,'replan':rt,'plan':plant,'mission_commits':mission.rows,'mission_snapshot':mission.s,
        'learn_mission_snapshot':learn_mission,'decision_receipt':decision_receipt,'phase_receipt':rec,
        'wa_activation':activation,'raw_materialized_steps':raw,'historical_debt':debt}

def audit_generation(loop,spec,raw):
    return audit_for(construct,loop,spec,raw)

"""Finite dual-Wa compatibility compiler candidate (research only).
Old Wa validates the historical plan. New Wa is the native successor source.
No canonical adapter-store consumption, plan activation or execution grant.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from copy import deepcopy
from pathlib import Path
import json
from runtime import kuuos_plan_os_next_cycle_kernel_v0_3 as ck
from runtime.kuuos_decision_os_wa_state_v0_3 import validate_wa_state
from runtime.kuuos_plan_os_state_v0_1 import validate_plan_state
from bound_archive import need,seal,sha

def dg(x):return sha(seal(x))
def compile_candidate(parent,previous,oldwa,root):
    from generation import Driver,select_candidate,r9_payload,api
    from next_cycle_replay import material_steps
    from unittest.mock import patch
    w=json.loads(parent['witness']);ld=json.loads(parent['learn'])['snapshot']
    rp=w['replan']['snapshot'];rec=w['phase_receipt'];wa=w['wa']['snapshot']
    g=w['plan']['genesis'];mission=w['mission_snapshot'];e=w['mission_commits'][-1]['event']
    original=seal([previous,oldwa,w,ld])
    ck.validate_adapter_sources(current_plan_state=previous,source_wa_state=oldwa,
                                replan_state=rp,replan_phase_receipt=rec)
    selected=select_candidate(w['constrained'],w['decision']['snapshot'],w['plural']['snapshot'],wa)
    need(not validate_wa_state(wa) and wa['current_phase']=='commit' and
         wa['wa_state_digest']!=oldwa['wa_state_digest'] and
         wa['lineage_id']==previous['lineage_id']==rp['lineage_id'] and
         wa['mission_contract_digest']==previous['mission_contract_digest']==rp['mission_contract_digest'] and
         selected['candidate_id']==rp['selected_candidate_id'] and
         selected['candidate_digest']==rp['selected_candidate_digest'] and
         w['decision_receipt']==rp['decision_receipt'] and
         rp['source_learning_delta']==ld['learning_delta'] and
         rp['source_learn_state_digest']==ld['learn_state_digest'] and
         w['receipt']['new_wa_state_digest']==wa['wa_state_digest'] and
         w['receipt']['previous_wa_state_digest']==oldwa['wa_state_digest'] and
         w['receipt']['previous_plan_state_digest']==previous['plan_state_digest'] and
         mission['current_phase']=='plan' and mission['cycle_index']==rp['active_from_cycle']==2 and
         e['to_phase']=='plan' and e['artifact_digest']==rp['next_plan_basis_digest'] and
         not w['receipt']['authority_granted'] and not w['receipt']['execution_permission'],
         'dual_wa_source_binding')
    need(rp['route']=='REOBSERVATION_PLAN_CANDIDATE' and wa['route']=='REOBSERVE' and
         selected['candidate_type']=='reobserve','dual_wa_finite_scope')
    with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('dual_wa_no_host')) as forbidden:
        historical=ck.build_next_plan_activation_receipt(
            current_plan_state=previous,source_wa_state=oldwa,replan_state=rp,replan_phase_receipt=rec,
            mission_cycle_phase='plan',mission_cycle_cycle_index=mission['cycle_index'],
            mission_cycle_state_digest=mission['mission_cycle_state_digest'],
            mission_plan_phase_event_digest=e['mission_cycle_event_digest'],now_ms=340001)
        # Only the new Wa is used in the successor constructor. The historical
        # receipt remains intact, and the new activation is tied to its digest.
        successor=ck.build_legacy_compat_activation_receipt(source_wa_state=wa,
            replan_phase_receipt=rec,next_plan_activation_receipt=historical,now_ms=340002)
        args=dict(plan_id=g['plan_id']+'-dual-wa-r13',plan_budget=g['plan_budget'],
                  maximum_step_risk=g['maximum_step_risk'],now_ms=g['updated_at_ms'])
        initial=ck.build_next_cycle_initial_plan_state(source_wa_state=wa,
            legacy_compat_activation_receipt=successor,replan_state=rp,
            next_plan_activation_receipt=historical,**args)
        need(not validate_plan_state(initial) and initial['route']==ck.project_replan_route(rp['route']) and
             initial['source_wa_state_digest']==wa['wa_state_digest'] and
             initial['replan_receipt_digest']==historical['next_plan_activation_receipt_digest'] and
             initial['next_plan_basis_digest']==rp['next_plan_basis_digest'],'dual_wa_genesis')
        material,withheld=material_steps(rp)
        sy=rp['synthesis_packet'];sid=selected['candidate_id']
        need(not withheld and material==w['raw_materialized_steps'] and
             [x['template_digest'] for x in material]==sy['next_plan_step_template_digests'] and
             all(x['source_replan_candidate_id']==sid and not x['effectful'] and
                 x['step_class'] in ('observe','verify') for x in material),'dual_wa_materialization')
        need(set(sy['next_observation_point_digests'])<={x['expected_observation_digest'] for x in material} and
             set(sy['next_verification_criterion_digests'])<={x['verification_criterion_digest'] for x in material} and
             set(sy['next_stop_condition_digests'])<={a for x in material for a in x['stop_condition_digests']} and
             set(sy['next_rollback_point_digests'])<={x['rollback_point_digest'] for x in material} and
             sum(x['estimated_cost'] for x in material)<=selected['estimated_cost'] and
             max(x['estimated_risk'] for x in material)<=selected['estimated_risk'],'dual_wa_coverage')
        steps=[]
        for x in material:
            y={k:deepcopy(v) for k,v in x.items() if k not in ('template_digest','source_replan_candidate_id','rollback_point_digest')}
            y.update(source_option_id=sid,stakeholder_scope_digests=selected['stakeholder_scope_digests'])
            steps.append(y)
        ctx=dg([historical['next_plan_activation_receipt_digest'],successor['wa_activation_receipt_digest'],
                rp['replan_state_digest'],dg(material)])
        driver=Driver('plan',args,initial,Path(root))
        for i,phase in enumerate(api('plan').phases[1:],1):
            payload=r9_payload(dict(rp=rp,selected=selected,ctx=ctx,debt=w['historical_debt']),
                'plan',driver.s,phase,wa,steps)
            driver.advance(phase,payload,args['now_ms']+i)
        trace=driver.finish()
        forbidden.assert_not_called()
    plan=trace['snapshot']
    need(not validate_plan_state(plan) and plan['current_phase']=='commit' and
         plan['route']=='OBSERVATION_PLAN' and plan['source_wa_state_digest']==wa['wa_state_digest'] and
         plan['next_plan_basis_digest']==rp['next_plan_basis_digest'] and
         plan['replan_receipt_digest']==historical['next_plan_activation_receipt_digest'] and
         plan['source_wa_state_digest']!=previous['source_wa_state_digest'] and
         plan['steps']==w['plan']['snapshot']['steps'] and all(not x['effectful'] for x in plan['steps']) and
         seal([previous,oldwa,w,ld])==original,'dual_wa_committed_plan')
    return dict(schema='r13-dual-wa-compiler-candidate-v1',
        historical_activation=historical,successor_wa_activation=successor,materialization=material,
        plan_trace=trace,previous_plan_digest=previous['plan_state_digest'],
        old_wa_digest=oldwa['wa_state_digest'],new_wa_digest=wa['wa_state_digest'],
        replan_digest=rp['replan_state_digest'],selected_candidate_id=sid,
        route_projection_compatible=True,canonical_compiler_receipt_issued=False,
        single_use_consumption_certified=False,plan_phase_activation_issued=False,
        execution_permission=False,authority=False)

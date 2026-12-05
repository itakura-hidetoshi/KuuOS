"""R7 synthetic upper source, derived from the certified R6 fixture runner.
Only the mission fixture is replaced: a fresh mission/lineage per case and a
longer validity window covering the original lower fixtures. R6 remains intact.
"""
from run_original_upper_replay import mission_witness, insist
from upper_replay import api, capture, seal, unpack

def long_fixture(label):
    from runtime.v021_autonomous_mission_cycle_kernel import _fixture
    from runtime.kuuos_mission_contract_types_v0_20 import build_mission_contract
    from runtime.kuuos_mission_state_v0_20 import build_initial_mission_state
    c,_=_fixture()
    args={k:v for k,v in c.items() if k not in ('version','non_authority','boundary','mission_contract_digest')}
    args.update(mission_id='r7-'+label+'-mission',lineage_id='r7-'+label+'-lineage',expires_at_ms=1_000_000)
    c=build_mission_contract(**args)
    return c,build_initial_mission_state(c,now_ms=1)

def build_long_chain(root,label,plural_route,wa_route,*,veto=False,distinct_lineage=False,
                suspected=False,minority=False,force_quarantine=False):
    from runtime.v021_autonomous_mission_cycle_kernel import _fixture
    from runtime.v01_decision_os_relational_deliberation import (
        WEIGHTS,THRESHOLDS,_option,_challenge,_middle,_complete_cycle,sha)
    from runtime.v02_decision_os_plural_harmony_appeal import (
        PLURAL_THRESHOLDS,MISSION_SAFETY,_stakeholders,_veto,_appeal,_complete_plural_cycle)
    from runtime.v03_decision_os_wa_relational_harmony import (
        WA_WEIGHTS,WA_THRESHOLDS,_standard_profiles,_profile,_complete_wa_cycle)
    from runtime.v01_plan_os_replan_bound_synthesis import _step,_candidate_steps,_complete_plan
    from runtime.kuuos_decision_os_store_v0_1 import DecisionStore
    from runtime.kuuos_decision_os_plural_store_v0_2 import PluralDecisionStore
    from runtime.kuuos_decision_os_wa_store_v0_3 import WaDecisionStore
    from runtime.kuuos_plan_os_store_v0_1 import PlanStore
    from runtime.kuuos_decision_os_wa_kernel_v0_3 import build_replan_wa_activation_receipt
    c,ms=long_fixture(label)
    d_args=dict(decision_id=label+'-decision',lineage_id=c['lineage_id'],
        mission_contract_digest=c['mission_contract_digest'],mission_state_digest=ms['mission_state_digest'],
        source_belief_receipt_digest=sha('r6-synthetic-belief'),
        decision_context_digest=sha({'context':'r6-local-deliberation'}),
        decision_budget=1.0,weights=WEIGHTS,thresholds=THRESHOLDS,now_ms=1_000)
    ds=DecisionStore(root/'decision')
    d=ds.initialize(api('decision').init(**d_args))
    evidence=sha('required-evidence-v02')
    options=[
        _option(option_id='option-a',action_class='exploit',positive=(.86,.94),negative=(.04,.10),
                information_gain=(.30,.45),required_evidence=[evidence],available_evidence=[evidence]),
        _option(option_id='option-b',action_class='observe',positive=(.38,.52),negative=(.28,.38),
                information_gain=(.45,.58)),
        _option(option_id='option-c',action_class='local_action',positive=(.90,.96),negative=(.02,.06),prohibited=True)]
    d,_=_complete_cycle(ds,d,options=options,challenge=_challenge(),middle_way=_middle(),
        tick_base=10,requested_route='SELECT_CANDIDATE')
    insist(d['selected_option_id']=='option-a','original_decision_option')
    p_args=dict(plural_id=label+'-plural',lineage_id='separate-r6-lineage' if distinct_lineage else c['lineage_id'],
                thresholds=PLURAL_THRESHOLDS,now_ms=10_000)
    ps=PluralDecisionStore(root/'plural')
    p=ps.initialize(api('plural').init(source_decision_state=d,**p_args))
    appeals=[];stakeholders=_stakeholders()
    if plural_route=='APPEAL':
        appeals=[_appeal(appeal_id=label+'-appeal',stakeholder_id='patient',target_option_id='option-a',
                         materiality=.80,protected=True)]
    if plural_route=='HOLD':
        stakeholders=_stakeholders(minimum_override=.95)
    if plural_route=='REJECT':
        stakeholders=_stakeholders(patient_veto=[_veto('option-a',MISSION_SAFETY,label+'-a'),
                                                _veto('option-b',MISSION_SAFETY,label+'-b')])
    if veto:
        stakeholders=_stakeholders(patient_veto=[_veto('option-a',MISSION_SAFETY,label+'-veto')])
    p,_=_complete_plural_cycle(store=ps,state=p,stakeholders=stakeholders,appeals=appeals,
        handover_required=plural_route=='HANDOVER',requested_route=plural_route,tick_base=10)
    insist(p['route']==plural_route,'native_plural_route')
    if veto:
        insist(p['selected_option_id']=='option-b' and p['veto_excluded_option_ids']==['option-a'],
            'native_validated_veto_reselection')
    w_args=dict(wa_id=label+'-wa',weights=WA_WEIGHTS,thresholds=WA_THRESHOLDS,now_ms=30_000)
    ws=WaDecisionStore(root/'wa')
    w=ws.initialize(api('wa').init(source_plural_state=p,**w_args))
    profiles=_standard_profiles(p)
    if veto:
        profiles[1]=_profile(p,'option-b',positive_lower=.82,positive_upper=.92)
    if wa_route=='REPAIR':
        profiles[0]=_profile(p,'option-a',positive_lower=.82,positive_upper=.92,
                             weak_dimension='dialogue',weak_interval=(.20,.30))
    if suspected:
        profiles[0]=_profile(p,'option-a',positive_lower=.82,positive_upper=.92,
                             suspected_dimension='false_stability',suspected_interval=(.20,.52))
    if minority:
        profiles[0]=_profile(p,'option-a',positive_lower=.82,positive_upper=.92,minority_preserved=False)
    if force_quarantine:
        try:
            _complete_wa_cycle(ws,w,profiles=profiles,requested_route='QUARANTINE',tick_base=20)
        except AssertionError as exc:
            insist('wa_requested_route_mismatch' in str(exc),'unexpected_quarantine_probe:'+str(exc))
            state=ws.recover(require_snapshot_match=True)
            insist(state['current_phase']=='plurality_check' and ws.ledger_commit_count()==4,
                   'quarantine_rejected_gate_committed')
            return {'native_quarantine_request_rejected':True,'commits':4,'scope':'requested-route probe, not global impossibility'}
        raise AssertionError('unjustified_quarantine_request_accepted')
    w,_=_complete_wa_cycle(ws,w,profiles=profiles,requested_route=wa_route,tick_base=20)
    insist(w['route']==wa_route,'native_wa_route')
    stages=(capture('decision',ds,d_args),capture('plural',ps,p_args),capture('wa',ws,w_args))
    for q,store,state in zip(stages,(ds,ps,ws),(d,p,w)):
        insist(q.snapshot==seal(state)==seal(store.recover(require_snapshot_match=True)),
               'native_upper_snapshot:'+q.stem)
    if wa_route in ('REJECT','QUARANTINE'):
        insist(w['pending_replan_activation'] is False,'terminal_pending')
        try:
            build_replan_wa_activation_receipt(state=w,mission_cycle_phase='replan',
                mission_cycle_state_digest='fixture-cycle',replan_receipt_digest='fixture-replan',
                next_plan_basis_digest='fixture-plan',now_ms=50_000)
        except ValueError as exc:
            insist(str(exc)=='wa_not_pending_activation','terminal_activation_wrong_error')
        else:
            raise AssertionError('terminal_activation_accepted')
        return stages,None,None,{'decision_selected':d['selected_option_id'],'plural_selected':p['selected_option_id']}
    m,evidence=mission_witness(root/'mission',c,ms,label)
    final=unpack(m.final,'mission_final')
    event=unpack(m.events[-1],'replan_event')
    activation=build_replan_wa_activation_receipt(state=w,mission_cycle_phase='replan',
        mission_cycle_state_digest=final['mission_cycle_state_digest'],
        replan_receipt_digest=event['artifact_digest'],
        next_plan_basis_digest=event['metadata']['next_plan_basis_digest'],now_ms=50_000)
    plan_args=dict(plan_id=label+'-plan',plan_budget=2.0,maximum_step_risk=.40,now_ms=60_000)
    plan_store=PlanStore(root/'plan')
    plan=plan_store.initialize(api('plan').init(source_wa_state=w,replan_activation_receipt=activation,**plan_args))
    if wa_route=='ENDORSE':
        steps=_candidate_steps()
        if veto:
            steps=[dict(x,source_option_id='option-b') for x in steps]
    elif wa_route=='REOBSERVE':
        steps=[_step('collect','observe',0),_step('verify-observation','verify',1,depends_on=['collect'])]
    elif wa_route=='REPAIR':
        steps=[_step('repair-dialogue','repair',0),_step('observe-repair','observe',1,depends_on=['repair-dialogue'])]
    elif wa_route=='ESCALATE':
        steps=[_step('prepare-handover','prepare',0),_step('handover','handover',1,depends_on=['prepare-handover'])]
    elif wa_route=='HOLD':
        steps=[]
    else:
        raise AssertionError('unexpected_route:'+wa_route)
    plan,_=_complete_plan(plan_store,plan,steps,10)
    q=capture('plan',plan_store,plan_args)
    insist(q.snapshot==seal(plan)==seal(plan_store.recover(require_snapshot_match=True)),'native_plan_snapshot')
    return stages+(q,),seal(activation),m,dict(evidence,decision_selected=d['selected_option_id'],
            plural_selected=p['selected_option_id'],plan_route=plan['route'])

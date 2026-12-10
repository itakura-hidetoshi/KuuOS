"""R8: original v0.2 replan continuation and v0.3 compiler boundary.
Read-only audit; only the runner constructs temporary synthetic stores.
A native basis or compiler receipt is not permission to execute.
"""
from __future__ import annotations
from dataclasses import dataclass
from pathlib import Path
import sys
ROOT=Path(__file__).resolve().parent.parent
sys.path.insert(0,str(ROOT/'r7_r2'))
from closed_loop_replay import (LoopWitness,Stage,api,mission_api,mission_commit,
    replay_stage,audit_loop,attempt,outcome,require,seal,unpack,digest,nat,
    Missing,Conflict,PASS,BLOCKED,NO_DATA,PIN)
from upper_replay import api as upper_api,stage_audit

PHASES=('bind','history','qi_condition','generate','constrain','deliberate','synthesize','commit_next')
ROUTES={'strengthen':'NEXT_PLAN_CANDIDATE','continue':'NEXT_PLAN_CANDIDATE',
        'repair':'REPAIR_PLAN_CANDIDATE','reobserve':'REOBSERVATION_PLAN_CANDIDATE','hold':'HOLD'}
SCOPE={'strengthen':'belief_candidate','continue':'belief_candidate',
       'repair':'plan_assumption','reobserve':'observation_policy','hold':'no_change'}
TEMPLATES={'strengthen':5,'continue':5,'repair':2,'reobserve':2,'hold':1}

@dataclass(frozen=True)
class NextWitness:
    loop: LoopWitness
    request: bytes|None
    replan: Stage|None
    phase_receipt: bytes|None
    mission_commit: bytes|None
    mission_snapshot: bytes|None
    activation: bytes|None
    materialization: bytes|None
    legacy: bytes|None
    plan: Stage|None
    compiler: bytes|None
    adapter: Stage|None
    carry: bytes|None

def label_digest(*values):
    return digest(seal(list(values)))

def route_guard(kind,debt):
    require(kind in ROUTES,'fixture_candidate_kind')
    open_debts=set(debt['open_debts'])
    require('replan' in open_debts,'source_replan_debt_missing')
    if open_debts & {'correction','reobservation','observation'}:
        require(kind in {'repair','reobserve','hold'},'unresolved_debt_effect_candidate')
    return ROUTES[kind]

def request_for(loop,kind):
    p=unpack(loop.upper[-1].snapshot,'source_plan')
    l=unpack(loop.lower[-1].snapshot,'source_learn')
    d=unpack(loop.debt,'source_debt')
    route_guard(kind,d)
    return {'version':'r8_synthetic_choice_request_v1','kind':kind,
        'source_plan_state_digest':p['plan_state_digest'],'source_learn_state_digest':l['learn_state_digest'],
        'source_debt_digest':digest(loop.debt),'current_cycle_index':d['current_cycle_index'],
        'active_from_cycle':d['active_from_cycle'],'lineage_id':p['lineage_id'],
        'mission_contract_digest':p['mission_contract_digest'],
        'synthetic_selection_only':True,'execution_permission':False}

def candidate_list(request):
    from runtime.kuuos_plan_os_replan_fixture_v0_2 import candidate
    kind=request['kind'];basis=digest(seal(request))
    def one(k):
        q=candidate('r8-'+k,k,target_scope=SCOPE[k],cost=0.0 if k=='hold' else .5,
            risk=0.0 if k=='hold' else .25,transition_distance=0.0 if k=='hold' else .30,
            switch_benefit=0.0 if k=='hold' else .75)
        q['goal_digest']=label_digest(basis,k,'goal')
        q['step_template_digests']=[label_digest(basis,k,'template',i) for i in range(TEMPLATES[k])]
        q['expected_observation_digest']=label_digest(basis,k,'observation')
        q['verification_criterion_digest']=label_digest(basis,k,'verification')
        q['stop_condition_digests']=[label_digest(basis,k,'stop')]
        q['rollback_point_digest']=label_digest(basis,k,'rollback')
        q['stakeholder_scope_digests']=[label_digest(basis,k,'stakeholder')]
        return q
    return [one(kind)] if kind=='hold' else [one(kind),one('hold')]

def expected_payload(state,phase,request,loop):
    """Synthetic inputs are scoped to the request, NOT evidence of a new Wa deliberation."""
    k=api('replan').k
    basis=digest(seal(request));d=unpack(loop.debt,'debt')
    if phase=='qi_condition':
        qi=k.build_qi_condition_packet(state=state,process_tensor_digest=label_digest(basis,'synthetic-qi'),
            process_history_digest=state['history_packet_digest'],activation=.55,stagnation=.30,
            tension=.35,recovery=.25,coherence=.70,coupling=.60,transition_readiness=.80,
            local_global_balance=.65,observation_debt=1.0 if set(d['open_debts'])&{'observation','reobservation'} else 0.0,
            hysteresis=.05,memory_horizon=16,intervention_history_digest=label_digest(basis,'intervention'))
        return {'qi_condition_packet':qi}
    if phase=='generate':return {'candidates':candidate_list(request)}
    if phase=='constrain':
        from runtime.kuuos_plan_os_replan_fixture_v0_2 import standard_checks
        checks=standard_checks([x['candidate_id'] for x in state['candidates']])
        return {'candidate_checks':checks,'mission_invariant_receipt_digest':label_digest(basis,'synthetic-invariant'),
            'authority_boundary_receipt_digest':label_digest(basis,'non-authority'),
            'resource_envelope_digest':label_digest(basis,'resource'),
            'scope_compatibility_digest':label_digest(basis,'scope')}
    if phase=='deliberate':
        selected='r8-'+request['kind']
        receipt=k.build_decision_receipt(state=state,
            decision_os_state_digest=label_digest(basis,'synthetic-decision-state'),
            decision_basis_digest=label_digest(basis,'synthetic-decision-basis'),
            wa_relational_harmony_digest=label_digest(basis,'synthetic-wa-decision'),
            selected_candidate_id=selected,
            retained_candidate_ids=[x['candidate_id'] for x in state['candidates'] if x['candidate_id']!=selected],
            dissent_evidence_digests=d['source_counterevidence_digests'],
            minority_stakeholder_digests=[label_digest(basis,'synthetic-minority')],
            decided_at_ms=320_004)
        return {'decision_receipt':receipt}
    if phase=='synthesize':
        x=next(y for y in state['candidates'] if y['candidate_id']==state['selected_candidate_id'])
        s=k.build_synthesis_packet(state=state,next_plan_goal_digest=x['goal_digest'],
            next_plan_step_template_digests=x['step_template_digests'],
            next_observation_point_digests=[x['expected_observation_digest']],
            next_verification_criterion_digests=[x['verification_criterion_digest']],
            next_stop_condition_digests=x['stop_condition_digests'],
            next_rollback_point_digests=[x['rollback_point_digest']],
            resource_envelope_digest=label_digest(basis,'next-resource'),
            authority_boundary_digest=label_digest(basis,'next-boundary',digest(loop.debt)))
        return {'synthesis_packet':s}
    if phase=='commit_next':
        return {'next_plan_basis_committed':True,'next_plan_phase_required':True,'future_only':True,
            'active_now':False,'current_cycle_unchanged':True,'past_plan_unchanged':True,'memory_overwrite':False,
            'plan_not_execution':True,'decision_not_execution':True,'qi_context_only':True,
            'host_license_granted':False,'non_authority':api('replan').t.copy_non_authority()}
    raise Conflict('unknown_r8_phase')

def material_steps(replan):
    from runtime.v01_plan_os_replan_bound_synthesis import _step,_candidate_steps
    x=next(y for y in replan['candidates'] if y['candidate_id']==replan['selected_candidate_id'])
    templates=replan['synthesis_packet']['next_plan_step_template_digests']
    kind=x['candidate_type']
    if kind=='hold':return [],templates
    if kind in ('strengthen','continue'):
        steps=_candidate_steps()
    elif kind=='repair':
        steps=[_step('repair','repair',0),_step('observe','observe',1,depends_on=['repair'])]
    elif kind=='reobserve':
        steps=[_step('observe','observe',0),_step('verify','verify',1,depends_on=['observe'])]
    else:raise Conflict('unsupported_materialization_kind')
    for s,template in zip(steps,templates,strict=True):
        s.update(template_digest=template,source_replan_candidate_id=x['candidate_id'],rollback_point_digest='')
    observation=next((s for s in steps if s['step_class']=='observe'),steps[-1])
    verification=next((s for s in steps if s['step_class']=='verify'),steps[-1])
    observation['expected_observation_digest']=x['expected_observation_digest']
    verification['verification_criterion_digest']=x['verification_criterion_digest']
    effect=next((s for s in steps if s['effectful']),None)
    if effect is not None:
        effect['stop_condition_digests']=list(x['stop_condition_digests'])
        effect['expected_observation_digest']=x['expected_observation_digest']
        effect['verification_criterion_digest']=x['verification_criterion_digest']
    else:steps[0]['stop_condition_digests']=list(x['stop_condition_digests'])
    rollback=next((s for s in steps if s['step_class']=='repair'),steps[0])
    rollback['rollback_point_digest']=x['rollback_point_digest']
    return steps,[]

def compiler_kernel():
    from runtime import kuuos_plan_os_next_cycle_kernel_v0_3 as k
    return k

def phase_receipt(loop,rp):
    k=api('replan').k
    m=unpack(loop.mission.snapshot,'mission_replan')
    e=unpack(loop.mission.commits[-1],'mission_commit')['event']
    require(e['artifact_digest']==digest(loop.debt) and e['metadata']['next_plan_basis_digest']==digest(loop.debt),
        'r7_debt_boundary_mismatch')
    require(m['current_phase']=='replan' and m['cycle_index']==rp['active_from_cycle'] and e['cycle_index']==rp['current_cycle_index'],
        'replan_phase_cycle_binding')
    # R7 historical replan event contains the debt sidecar digest, not the new basis.
    # Bind both without changing history. This is explicitly a fixture convention.
    require(rp['updated_at_ms']<=330_000,'replan_receipt_time')
    return k.build_replan_phase_receipt(state=rp,mission_cycle_state_digest=m['mission_cycle_state_digest'],
        replan_phase_event_digest=e['mission_cycle_event_digest'],now_ms=330_000)

def next_mission_event(loop,rp):
    c=unpack(loop.first_cycle.contract,'contract');ms=unpack(loop.first_cycle.mission_state,'mission_state')
    prev=unpack(loop.mission.snapshot,'mission_replan')
    k,t=mission_api()
    require(c['valid_from_ms']<=340_000<c['expires_at_ms'],'next_mission_contract_expired')
    e=k.build_mission_cycle_event(contract=c,mission_state=ms,cycle_state=prev,
        artifact_digest=rp['next_plan_basis_digest'],actor_id='r8-synthetic-agent',actor_role='worker',
        issued_at_ms=340_000,cost=0.0,artifact_refs=[digest(loop.debt)],metadata={})
    require(e['from_phase']=='replan' and e['to_phase']=='plan' and e['cycle_index']==rp['active_from_cycle'],
        'next_mission_phase')
    return e

def activation_for(p,wa,rp,receipt,mission,e):
    return compiler_kernel().build_next_plan_activation_receipt(current_plan_state=p,source_wa_state=wa,
        replan_state=rp,replan_phase_receipt=receipt,mission_cycle_phase=mission['current_phase'],
        mission_cycle_cycle_index=mission['cycle_index'],mission_cycle_state_digest=mission['mission_cycle_state_digest'],
        mission_plan_phase_event_digest=e['mission_cycle_event_digest'],now_ms=340_001)

def carry_for(loop,rp,activation,materialization,compiler):
    d=unpack(loop.debt,'source_debt')
    require(rp['active_from_cycle']==d['active_from_cycle'] and rp['active_now'] is False,'carry_future_boundary')
    return {'version':'r8_research_debt_carry_v1','source_debt_sha256':digest(loop.debt),
        'source_debt':d,'replan_state_digest':rp['replan_state_digest'],'next_plan_basis_digest':rp['next_plan_basis_digest'],
        'activation_digest':activation['next_plan_activation_receipt_digest'],
        'materialization_digest':materialization['materialization_packet_digest'],
        'compiler_digest':None if compiler is None else compiler['next_cycle_compiler_receipt_digest'],
        'open_debts':d['open_debts'],'source_counterevidence_digests':d['source_counterevidence_digests'],
        'active_from_cycle':rp['active_from_cycle'],'debt_discharged_by_compilation':False,
        'execution_permission':False,'authority_granted':False,
        'canonical_receipt_semantics_proved':False,'new_decision_wa_authority_proved':False}

def audit_carry(loop,rp,activation,materialization,raw,compiler,compiler_raw,native_obstruction):
    """Exact debt image is independent of whether the compiler is observed.
    None is a valid compiler digest only on a positively observed native obstruction.
    Unknown compiler evidence is never converted to a negative existence claim.
    """
    expected=carry_for(loop,rp,activation,materialization,compiler)
    supplied=unpack(raw,'carry')
    if compiler is not None or native_obstruction is not None:
        require(seal(expected)==seal(supplied),'carry_exact_debt_image')
        return True
    require(set(supplied)==set(expected) and
        {k:v for k,v in supplied.items() if k!='compiler_digest'}==
        {k:v for k,v in expected.items() if k!='compiler_digest'},'carry_exact_debt_image')
    claimed=supplied['compiler_digest']
    require(claimed is None or (type(claimed) is str and len(claimed)==64 and
        all(x in '0123456789abcdef' for x in claimed)),'carry_compiler_digest_shape')
    if compiler_raw is not None:
        from runtime import kuuos_plan_os_next_cycle_types_v0_3 as t
        local=unpack(compiler_raw,'unverified_compiler')
        require(local.get('version')==t.COMPILER_RECEIPT_VERSION and
            local.get('next_cycle_compiler_receipt_digest')==t.next_cycle_compiler_receipt_digest(local),
            'carry_unverified_compiler_local_digest')
        require(claimed==local['next_cycle_compiler_receipt_digest'],'carry_compiler_digest_conflict')
        require(local['replan_state_digest']==rp['replan_state_digest'] and
            local['next_plan_basis_digest']==rp['next_plan_basis_digest'] and
            local['next_plan_activation_receipt_digest']==activation['next_plan_activation_receipt_digest'] and
            local['materialization_packet_digest']==materialization['materialization_packet_digest'],
            'carry_unverified_compiler_scope')
    raise Missing('carry_compiler_unresolved')

def adapter_audit(q,compiler):
    if q is None:raise Missing('adapter_trace_missing')
    from runtime.kuuos_plan_os_next_cycle_store_v0_3 import (
        NextCycleAdapterStore,build_initial_adapter_store_state,validate_adapter_store_state)
    from runtime import kuuos_plan_os_next_cycle_types_v0_3 as t
    require(type(q) is Stage and q.stem=='adapter','adapter_trace_type')
    args=unpack(q.arguments,'adapter_args')
    require(set(args)=={'adapter_id','now_ms'},'adapter_args_schema')
    s=build_initial_adapter_store_state(**args)
    require(seal(s)==q.genesis and not validate_adapter_store_state(s),'adapter_genesis_image')
    if q.commits is None or len(q.commits)==0:raise Missing('adapter_commit_missing')
    require(type(q.commits) is tuple and len(q.commits)==1,'adapter_single_use_count')
    row=unpack(q.commits[0],'adapter_commit')
    require(compiler['issued_at_ms']>=s['updated_at_ms'],'adapter_time_regression')
    z=NextCycleAdapterStore._apply_to_state(s,compiler)
    expected={'version':t.STORE_COMMIT_VERSION,'commit_index':1,'predecessor_commit_digest':'',
        'predecessor_state_digest':s['adapter_store_state_digest'],'result_state_digest':z['adapter_store_state_digest'],
        'compiler_receipt':compiler,'adapter_store_commit_digest':''}
    expected['adapter_store_commit_digest']=t.adapter_store_commit_digest(expected)
    require(row==expected and seal(row)==q.commits[0],'adapter_full_commit_image')
    final=unpack(q.snapshot,'adapter_snapshot')
    require(seal(z)==q.snapshot and final==z and not validate_adapter_store_state(final),'adapter_full_snapshot_image')
    require(z['committed_records']==1,'adapter_consumption_count')
    return True

def audit_next(w):
    errors=[];missing=[];detail={};debt=[];route=None;projection=None;native_obstruction=None
    def check(fn,label):return attempt(fn,errors,missing,label)
    def collect(name,result):
        if result is None:return
        detail[name]=result
        errors.extend(name+':'+str(x) for x in result['errors'])
        missing.extend(name+':'+str(x) for x in result['missing'])
    def out():
        return dict(status=outcome(errors,missing),errors=errors,missing=missing,details=detail,
            replan_route=route,projected_route=projection,native_obstruction=native_obstruction,open_debts=debt,
            authority_granted=False,admission_status=NO_DATA,execution_permission=False,
            obligations=['synthetic_decision_and_qi_witnesses','canonical_mission_receipt_semantics_unproved',
                'no_next_act_or_real_effect','no_production_R2_admission','no_Lean_refinement'])
    if type(w) is not NextWitness:errors.append('next_witness_type');return out()
    base=check(lambda:audit_loop(w.loop),'r7_prefix');collect('r7_prefix',base)
    if base is None or base['status']!=PASS:
        missing.append('certified_prefix_required');return out()
    loop=w.loop
    d=unpack(loop.debt,'debt');debt=d['open_debts']
    p=unpack(loop.upper[-1].snapshot,'plan');wa=unpack(loop.upper[2].snapshot,'wa')
    def req():
        x=unpack(w.request,'request')
        require(seal(request_for(loop,x['kind']))==w.request,'request_source_binding')
        return x
    request=check(req,'request')
    def replan_check():
        if w.replan is None:raise Missing('extended_replan_missing')
        if request is None:raise Missing('independent_request_missing')
        q=w.replan
        require(type(q) is Stage and q.stem=='replan','replan_type')
        def inspect(state,e):
            if e['target_phase']=='history':
                require(loop.replan.commits is not None and q.commits[0]==loop.replan.commits[0],'history_prefix_changed')
            else:
                payload=expected_payload(state,e['target_phase'],request,loop)
                require(e['created_at_ms']==320_000+PHASES.index(e['target_phase'])-1,'replan_fixture_time')
                require(e['payload']==payload and e['artifact_digest']==digest(seal(payload)),'replan_payload_source_image')
        result=replay_stage(q,'replan',loop.replan.genesis,PHASES,inspect)
        def boundary():
            require(q.arguments==loop.replan.arguments and q.genesis==loop.replan.genesis,'replan_prefix_genesis_changed')
            final=unpack(q.snapshot,'replan_final')
            require(final['route']==route_guard(request['kind'],d) and final['current_phase']=='commit_next'
                and final['active_now'] is False and final['next_plan_basis_committed'] is True
                and final['next_plan_phase_required'] is True and final['active_from_cycle']==d['active_from_cycle']
                and final['host_license_granted'] is False,'replan_commit_future_boundary')
            require(final['decision_receipt']['dissent_evidence_digests']==d['source_counterevidence_digests'],'replan_counterevidence_not_preserved')
        from closed_loop_replay import append_check
        return append_check(result,boundary,'boundary')
    rr=check(replan_check,'replan');collect('replan',rr)
    if rr is None or rr['status']!=PASS:
        missing.append('committed_replan_required');return out()
    rp=unpack(w.replan.snapshot,'replan_final');route=rp['route']
    k=compiler_kernel();projection=k.project_replan_route(route)
    def receipt_check():
        expected=phase_receipt(loop,rp)
        require(seal(expected)==seal(unpack(w.phase_receipt,'phase_receipt')),'replan_phase_receipt_image')
        return expected
    receipt=check(receipt_check,'phase_receipt')
    def mission_check():
        c=unpack(loop.first_cycle.contract,'contract');ms=unpack(loop.first_cycle.mission_state,'mission_state')
        prev=unpack(loop.mission.snapshot,'prior_mission');mk,mt=mission_api()
        e=next_mission_event(loop,rp)
        result=mk.apply_mission_cycle_event(contract=c,mission_state=ms,cycle_state=prev,event=e)
        require(result['status']=='APPLIED' and result['mission_cycle_apply_result_digest']==mt.apply_result_digest(result),'next_mission_apply')
        expected=mission_commit(c,ms,prev,e,result,mt)
        row=unpack(w.mission_commit,'next_mission_commit')
        require(seal(expected)==seal(row),'next_mission_commit_image')
        m=result['result_state'];snap=unpack(w.mission_snapshot,'next_mission_snapshot')
        require(seal(m)==seal(snap) and not mk.validate_mission_cycle_state(m,c,ms)
            and m['event_count']==prev['event_count']+1 and m['cycle_summaries']==prev['cycle_summaries'],'next_mission_snapshot_image')
        return m,e
    me=check(mission_check,'mission')
    def act_check():
        if receipt is None or me is None:raise Missing('activation_inputs_missing')
        a=activation_for(p,wa,rp,receipt,*me)
        require(seal(a)==seal(unpack(w.activation,'activation')),'next_activation_constructor_image')
        require(a['basis_eligible_now'] is True and a['plan_active_now'] is False and a['execution_granted'] is False
            and a['compilation_required'] is True and a['host_license_granted'] is False,'activation_non_authority')
        return a
    a=check(act_check,'activation')
    def mat_check():
        if a is None:raise Missing('materialization_activation_missing')
        steps,withheld=material_steps(rp)
        mat=k.build_materialization_packet(current_plan_state=p,replan_state=rp,next_plan_activation_receipt=a,
            steps=steps,withheld_template_digests=withheld)
        require(seal(mat)==seal(unpack(w.materialization,'materialization')),'materialization_constructor_image')
        if route=='HOLD':require(mat['v01_steps']==[] and mat['withheld_template_digests']==mat['expected_template_digests'],'hold_materialized_steps')
        if projection!='PLAN_CANDIDATE':require(not any(x['effectful'] for x in mat['v01_steps']),'restricted_route_effect')
        return mat
    mat=check(mat_check,'materialization')
    def legacy_check():
        if a is None or receipt is None:raise Missing('legacy_inputs_missing')
        legacy=k.build_legacy_compat_activation_receipt(source_wa_state=wa,replan_phase_receipt=receipt,
            next_plan_activation_receipt=a,now_ms=350_000)
        require(seal(legacy)==seal(unpack(w.legacy,'legacy')),'legacy_activation_constructor_image')
        return legacy
    legacy=check(legacy_check,'legacy')
    compiler=None
    if legacy is None or mat is None:
        missing.append('compiler_inputs_missing')
    else:
        def initial_plan():
            # Same source Wa is required by the native adapter. Do not fabricate a new route.
            return k.build_next_cycle_initial_plan_state(plan_id=p['plan_id']+'-next',source_wa_state=wa,
                legacy_compat_activation_receipt=legacy,replan_state=rp,next_plan_activation_receipt=a,
                plan_budget=2.0,maximum_step_risk=.4,now_ms=355_000)
        try:
            init=initial_plan()
        except ValueError as exc:
            if str(exc)=='legacy_compiler_route_projection_mismatch':
                native_obstruction=str(exc);errors.append('compiler:'+native_obstruction)
                detail['route_obstruction']={'old_wa_route':wa['route'],'old_plan_route':p['route'],'projected_route':projection}
                if any(x is not None for x in (w.plan,w.compiler,w.adapter)):
                    errors.append('compiler:obstructed_route_cannot_have_compiler')
                init=None
            else:
                errors.append('compiler:'+str(exc));init=None
        if init is not None:
            def plan_check():
                if w.plan is None:raise Missing('compiled_plan_trace_missing')
                q=w.plan
                require(type(q) is Stage and q.stem=='plan','compiled_plan_trace_type')
                r=stage_audit(q,upper_api('plan'))
                from closed_loop_replay import append_check
                def arguments():
                    args=unpack(q.arguments,'compiled_plan_arguments')
                    require(args==dict(plan_id=p['plan_id']+'-next',plan_budget=2.0,maximum_step_risk=.4,now_ms=355_000),'compiled_plan_arguments')
                def genesis():
                    require(seal(unpack(q.genesis,'compiled_plan_genesis'))==seal(init),'compiled_plan_genesis_image')
                def decompose():
                    if not q.commits:raise Missing('decompose_event_missing')
                    e=unpack(q.commits[0],'decompose_commit')['event']
                    require(e['payload']=={'steps':mat['v01_steps']},'compiled_materialization_steps_mismatch')
                def identity():
                    final=unpack(q.snapshot,'compiled_plan_final')
                    require(final['plan_id']!=p['plan_id'] and final['next_plan_basis_digest']==rp['next_plan_basis_digest'],'compiled_plan_identity')
                for label,fn in (('arguments',arguments),('genesis',genesis),('decompose',decompose),('identity',identity)):
                    append_check(r,fn,label)
                return r
            pr=check(plan_check,'plan');collect('plan',pr)
            if pr is not None and pr['status']==PASS:
                def compiler_check():
                    final=unpack(w.plan.snapshot,'compiled_plan_final')
                    cr=k.build_next_cycle_compiler_receipt(previous_plan_state=p,replan_state=rp,next_plan_activation_receipt=a,
                        materialization_packet=mat,compiled_plan_state=final,now_ms=380_000)
                    require(seal(cr)==seal(unpack(w.compiler,'compiler')),'compiler_receipt_constructor_image')
                    require(cr['plan_not_execution'] is True and cr['host_license_granted'] is False and cr['previous_plan_unchanged'] is True,'compiler_non_authority')
                    return cr
                compiler=check(compiler_check,'compiler')
                if compiler is not None:detail['adapter']=check(lambda:adapter_audit(w.adapter,compiler),'adapter')
            else:missing.append('compiled_plan_required')
    def carry_check():
        if a is None or mat is None:raise Missing('carry_inputs_missing')
        return audit_carry(loop,rp,a,mat,w.carry,compiler,w.compiler,native_obstruction)
    detail['carry']=check(carry_check,'carry')
    detail['next_mission_checked']=me is not None
    detail['basis_eligible']=a is not None
    detail['compiler_receipt_checked']=compiler is not None
    detail['historical_mission_replan_artifact_is_debt_not_basis']=True
    return out()

"""R7: read-only, evidence-bound closed-loop replay at the pinned runtime.
The one native fixture invocation is outside this auditor. No production receipt,
execution permission, theorem, or canonical mission-receipt semantics is issued.
"""
from __future__ import annotations
from dataclasses import dataclass, asdict
from pathlib import Path
from importlib import import_module
from types import SimpleNamespace
import sys
ROOT=Path(__file__).resolve().parent.parent
for stage in ('r3','r5','r6'):
    sys.path.insert(0,str(ROOT/stage))
from upper_replay import Stage,ReplanWitness,audit_upper,require,digest,seal,unpack,nat,Missing,Conflict,PASS,BLOCKED,NO_DATA,PIN
from store_replay import StoreTrace,audit_store,original_api,debts
from typed_handoff_adapter import original_backend

@dataclass(frozen=True)
class MissionTail:
    commits: tuple[bytes|None,...]|None
    snapshot: bytes|None

@dataclass(frozen=True)
class LoopWitness:
    upper: tuple[Stage,...]
    wa_activation: bytes|None
    first_cycle: ReplanWitness|None
    plan_activation: bytes|None
    act: Stage|None
    host_bundle: bytes|None
    host_license: bytes|None
    lower: tuple[StoreTrace,...]
    mission: MissionTail|None
    debt: bytes|None
    replan: Stage|None

def api(stem):
    if stem=='act':
        k=import_module('runtime.kuuos_act_os_kernel_v0_1')
        t=import_module('runtime.kuuos_act_os_types_v0_1')
        sd,ed=t.state_digest,t.event_digest
    elif stem=='replan':
        k=import_module('runtime.kuuos_plan_os_replan_kernel_v0_2')
        t=import_module('runtime.kuuos_plan_os_replan_types_v0_2')
        sd,ed=t.replan_state_digest,t.replan_event_digest
    else: raise Missing('unsupported_r7_replay')
    return SimpleNamespace(k=k,t=t,sd=sd,ed=ed,cd=t.store_commit_digest,rd=t.apply_result_digest,
        build=getattr(k,'build_'+stem+'_event'),apply=getattr(k,'apply_'+stem+'_event'),
        validate=getattr(k,'validate_'+stem+'_state'))

def attempt(fn,errors,missing,label):
    try:return fn()
    except Missing as e:missing.append(label+':'+str(e))
    except (Conflict,ValueError,TypeError,KeyError,UnicodeError,RecursionError) as e:errors.append(label+':'+str(e))
    except (ImportError,OSError,AttributeError,RuntimeError) as e:missing.append(label+':backend:'+str(e))
    return None

def outcome(errors,missing):
    return BLOCKED if errors else NO_DATA if missing else PASS

def append_check(result,fn,label):
    """Preserve independently observed diagnostics when a later check fails."""
    attempt(fn,result['errors'],result['missing'],label)
    result['status']=outcome(result['errors'],result['missing'])
    return result

def replay_stage(q,stem,expected_initial,phases,inspect_payload):
    """Preflight every supplied packet, then replay only the unbroken prefix.
    In particular replaying ActOS.apply_act_event NEVER invokes the host.
    """
    if q is None:raise Missing(stem+'_trace_missing')
    require(type(q) is Stage and q.stem==stem,'stage_type_or_stem')
    a=api(stem);errors=[];missing=[];checked=0;records=[]
    sd,ed,cd,rd=(stem+'_state_digest',stem+'_event_digest',stem+'_store_commit_digest',stem+'_apply_result_digest')
    pred,dest='predecessor_'+sd,'result_'+sd
    n=len(phases)-1
    def validate(s):
        before=seal(s)
        require(not a.validate(s) and seal(s)==before,'invalid_state_or_mutation')
        require(s['version']==a.t.STATE_VERSION and s[sd]==a.sd(s),'state_identity')
        return s
    def initial():
        s=validate(unpack(q.genesis,'genesis'))
        require(s['current_phase']==phases[0] and s['event_index']==0 and
            s['event_history']==[] and s['processed_event_digests']==[],'nonpristine_genesis')
        return s
    state=attempt(initial,errors,missing,'genesis')
    if expected_initial is None:missing.append('independent_constructor_missing')
    elif q.genesis is not None and q.genesis!=expected_initial:errors.append('genesis_constructor_image')
    final=attempt(lambda:validate(unpack(q.snapshot,'snapshot')),errors,missing,'snapshot')
    if final is not None:
        if final['event_index']<n:missing.append('snapshot_incomplete')
        else:
            if final['event_index']!=n or final['current_phase']!=phases[-1]:errors.append('snapshot_phase')
    rows=q.commits
    if rows is None:missing.append('commits_missing');rows=()
    if type(rows) is not tuple:errors.append('commits_not_tuple');rows=()
    if len(rows)<n:missing.append('commits_incomplete')
    if len(rows)>n:errors.append('extra_commits')
    for i,raw in enumerate(rows,1):
        def preflight():
            c=unpack(raw,'commit')
            require(set(c)=={'version','commit_index','predecessor_commit_digest',pred,dest,'event',cd},'commit_schema')
            require(c['version']==a.t.STORE_COMMIT_VERSION and nat(c,'commit_index')==i and c[cd]==a.cd(c),'commit_identity')
            e=c['event']
            require(type(e) is dict and set(e)=={'version',stem+'_id','lineage_id','expected_'+sd,'source_phase','target_phase','event_index','artifact_digest','payload','created_at_ms','non_authority',ed},'event_schema')
            require(e['version']==a.t.EVENT_VERSION and e[ed]==a.ed(e) and nat(e,'event_index')==i,'event_identity')
            require(i<=n and e['source_phase']==phases[i-1] and e['target_phase']==phases[i],'event_phase')
            require(e['expected_'+sd]==c[pred] and type(e['payload']) is dict,'event_binding')
            nat(e,'created_at_ms')
            if state is not None:
                require(e[stem+'_id']==state[stem+'_id'] and e['lineage_id']==state['lineage_id'] and e['non_authority']==state['non_authority'],'event_scope')
            if i==1:require(c['predecessor_commit_digest']=='','first_commit_predecessor')
            elif records[-1] is not None:
                prev=records[-1]
                require(c['predecessor_commit_digest']==prev[cd] and c[pred]==prev[dest] and e['created_at_ms']>=prev['event']['created_at_ms'],'commit_chain')
            return c
        records.append(attempt(preflight,errors,missing,'commit_'+str(i)))
    if state is not None:
        for i,c in enumerate(records,1):
            if c is None:break
            def step():
                e=c['event'];before=seal(state);raw=seal(e)
                require(c[pred]==state[sd] and e['created_at_ms']>=state['updated_at_ms'],'predecessor_or_time')
                rebuilt=a.build(state=state,target_phase=e['target_phase'],artifact_digest=e['artifact_digest'],payload=e['payload'],now_ms=e['created_at_ms'])
                require(seal(rebuilt)==raw and seal(state)==before and seal(e)==raw,'event_constructor_image')
                inspect_payload(state,e)
                require(seal(state)==before and seal(e)==raw,'payload_inspection_mutation')
                res=a.apply(state,e)
                require(seal(state)==before and seal(e)==raw,'apply_mutation')
                require(res['status']=='APPLIED' and not res['errors'],'native_transition:'+repr(res['errors']))
                t=validate(res['state'])
                require(res['version']==a.t.APPLY_RESULT_VERSION and res[rd]==a.rd(res) and res[ed]==e[ed]
                    and res[pred]==state[sd] and res[dest]==t[sd] and t[pred]==state[sd] and c[dest]==t[sd],'result_binding')
                hist={k:e[k] for k in ('event_index','source_phase','target_phase','artifact_digest',ed,'created_at_ms')}
                require(t['event_history']==state['event_history']+[hist] and t['processed_event_digests']==state['processed_event_digests']+[e[ed]]
                    and t['event_index']==i and t['current_phase']==phases[i] and t['updated_at_ms']==e['created_at_ms'],'history_append')
                return t
            nxt=attempt(step,errors,missing,'step_'+str(i))
            if nxt is None:break
            state=nxt;checked+=1
    if checked!=n:missing.append('replay_incomplete')
    elif final is not None and seal(state)!=q.snapshot:errors.append('snapshot_not_full_replay_image')
    return dict(status=outcome(errors,missing),errors=errors,missing=missing,checked_steps=checked,expected_steps=n)

def mission_api():
    return (import_module('runtime.kuuos_autonomous_mission_cycle_kernel_v0_21'),
            import_module('runtime.kuuos_autonomous_mission_cycle_types_v0_21'))

def mission_commit(c,ms,s,e,r,t):
    row={'version':t.STORE_COMMIT_VERSION,'mission_id':c['mission_id'],
        'contract_digest':c['mission_contract_digest'],'source_state_digest':s['mission_cycle_state_digest'],
        'event_digest':e['mission_cycle_event_digest'],'result_state_digest':r['result_state_digest'],
        'mission_state':ms,'event':e,'mission_usage_delta':r['mission_usage_delta'],'mission_cycle_store_commit_digest':''}
    row['mission_cycle_store_commit_digest']=t.store_commit_digest(row)
    return row

def replay_mission(first,tail):
    if first is None:raise Missing('first_cycle_missing')
    if tail is None:raise Missing('mission_tail_missing')
    require(type(first) is ReplanWitness and type(tail) is MissionTail,'mission_witness_type')
    k,t=mission_api();errors=[];missing=[];records=[];steps=[]
    c=unpack(first.contract,'contract');ms=unpack(first.mission_state,'mission_state')
    initial=unpack(first.final,'first_cycle_final')
    require(not k.validate_mission_cycle_state(initial,c,ms) and initial['current_phase']=='replan'
        and initial['cycle_index']==1 and initial['event_count']==6,'first_cycle_boundary')
    require(c['valid_from_ms']<=initial['updated_at_ms']<c['expires_at_ms'],'first_cycle_contract_expiry')
    phases=('replan','plan','act','observe','verify','learn','replan')
    rows=tail.commits
    if rows is None:missing.append('tail_commits_missing');rows=()
    require(type(rows) is tuple,'mission_tail_commits_not_tuple')
    if len(rows)<6:missing.append('tail_incomplete')
    if len(rows)>6:errors.append('tail_extra_commits')
    for i,raw in enumerate(rows,1):
        def preflight():
            x=unpack(raw,'mission_commit');e=x['event']
            require(set(x)=={'version','mission_id','contract_digest','source_state_digest','event_digest','result_state_digest','mission_state','event','mission_usage_delta','mission_cycle_store_commit_digest'},'mission_commit_schema')
            require(x['version']==t.STORE_COMMIT_VERSION and x['mission_cycle_store_commit_digest']==t.store_commit_digest(x),'mission_commit_identity')
            require(x['mission_id']==c['mission_id'] and x['contract_digest']==c['mission_contract_digest'] and seal(x['mission_state'])==first.mission_state,'mission_commit_scope')
            require(e['version']==t.EVENT_VERSION and e['mission_cycle_event_digest']==t.event_digest(e)==x['event_digest'],'mission_event_identity')
            require(e['mission_id']==c['mission_id'] and e['lineage_id']==c['lineage_id'] and e['contract_digest']==c['mission_contract_digest'] and e['source_mission_state_digest']==ms['mission_state_digest'],'mission_event_scope')
            require(i<=6 and e['cycle_index']==1 and e['from_phase']==phases[i-1] and e['to_phase']==phases[i],'mission_event_phase')
            require(c['valid_from_ms']<=nat(e,'issued_at_ms')<c['expires_at_ms'],'mission_contract_expired')
            require(e['source_cycle_state_digest']==x['source_state_digest'],'mission_source_state')
            if i==1:require(x['source_state_digest']==initial['mission_cycle_state_digest'],'mission_prefix_disconnected')
            elif records[-1] is not None:
                require(x['source_state_digest']==records[-1]['result_state_digest'] and e['issued_at_ms']>=records[-1]['event']['issued_at_ms'],'mission_tail_chain')
            return x
        records.append(attempt(preflight,errors,missing,'tail_'+str(i)))
    s=initial
    for i,x in enumerate(records,1):
        if x is None:break
        def step():
            e=x['event'];before=seal(s);raw=seal(e)
            rebuilt=k.build_mission_cycle_event(contract=c,mission_state=ms,cycle_state=s,artifact_digest=e['artifact_digest'],
                actor_id=e['actor_id'],actor_role=e['actor_role'],issued_at_ms=e['issued_at_ms'],cost=e['cost'],
                artifact_refs=e['artifact_refs'],metadata=e['metadata'])
            require(seal(rebuilt)==raw and seal(s)==before,'mission_event_constructor')
            r=k.apply_mission_cycle_event(contract=c,mission_state=ms,cycle_state=s,event=e)
            require(seal(s)==before and seal(e)==raw and seal(c)==first.contract and seal(ms)==first.mission_state,'mission_apply_mutation')
            require(r['status']=='APPLIED' and r['mission_cycle_apply_result_digest']==t.apply_result_digest(r)
                and r['previous_state_digest']==s['mission_cycle_state_digest'] and r['event_digest']==e['mission_cycle_event_digest'],'mission_apply_result')
            z=r['result_state']
            require(not k.validate_mission_cycle_state(z,c,ms) and z['event_count']==6+i and
                z['predecessor_cycle_state_digest']==s['mission_cycle_state_digest'] and r['result_state_digest']==z['mission_cycle_state_digest'],'mission_result')
            require(seal(mission_commit(c,ms,s,e,r,t))==rows[i-1],'mission_commit_full_image')
            return z
        z=attempt(step,errors,missing,'tail_replay_'+str(i))
        if z is None:break
        s=z;steps.append((x['event'],s))
    snapshot=attempt(lambda:unpack(tail.snapshot,'mission_snapshot'),errors,missing,'snapshot')
    if snapshot is not None and k.validate_mission_cycle_state(snapshot,c,ms):errors.append('mission_snapshot_invalid')
    if len(steps)!=6:missing.append('mission_tail_replay_incomplete')
    elif snapshot is not None:
        if seal(s)!=tail.snapshot:errors.append('mission_snapshot_full_image')
        if s['current_phase']!='replan' or s['cycle_index']!=2 or s['cycle_summaries'][:1]!=initial['cycle_summaries']:errors.append('mission_cycle_history_changed')
    return dict(status=outcome(errors,missing),errors=errors,missing=missing,checked_steps=len(steps)),steps

def make_debt(plan,act,observe,verify,learn,cycle):
    """A research sidecar; no invented discharge. Full originals are still required."""
    d=set(debts(learn,'learn'))
    if observe['observation_debt_discharged'] is not True:d.add('observation')
    if observe['reobservation_required'] is True or verify['reobservation_required'] is True:d.add('reobservation')
    if verify['corrective_action_required'] is True:d.add('correction')
    require(learn['replan_required'] is True and 'replan' in d,'replan_debt_missing')
    for s in (act,observe,verify,learn):
        require(s['lineage_id']==plan['lineage_id'] and s['mission_contract_digest']==plan['mission_contract_digest'],'debt_scope')
    return {'version':'r7_research_debt_sidecar_v1','lineage_id':plan['lineage_id'],
        'mission_contract_digest':plan['mission_contract_digest'],'plan_state_digest':plan['plan_state_digest'],
        'act_state_digest':act['act_state_digest'],'host_receipt_digest':act['host_receipt_digest'],
        'observe_state_digest':observe['observe_state_digest'],'verify_state_digest':verify['verify_state_digest'],
        'learn_state_digest':learn['learn_state_digest'],'learning_route':learn['route'],
        'learning_delta_digest':learn['learning_delta_digest'],'middle_way_report_digest':learn['middle_way_report_digest'],
        'source_counterevidence_digests':learn['source_counterevidence_digests'],
        'source_counterevidence_digest':learn['source_counterevidence_digest'],'open_debts':sorted(d),
        'current_cycle_index':cycle,'active_from_cycle':cycle+1,
        'future_only':True,'active_now':False,'execution_permission':False,'authority_granted':False}

def history_for(s,plan,act,observe,verify,learn,mission_final,debt):
    k=api('replan').k
    v=verify['route']
    return k.build_history_packet(state=s,previous_plan_change_digests=[],
        successful_transition_digests=[verify['verify_state_digest']] if v=='VERIFICATION_PASSED' else [],
        failed_transition_digests=[verify['verify_state_digest']] if v=='VERIFICATION_FAILED' else [],
        oscillation_history_digests=[],recovery_history_digests=[],stagnation_history_digests=[],
        action_history_digest=digest(seal(act['event_history'])),
        observation_history_digest=digest(seal(observe['event_history'])),
        verification_history_digest=digest(seal(verify['event_history'])),
        learning_history_digest=digest(seal(learn['event_history'])),
        history_window=mission_final['event_count'],
        path_dependence_digest=digest(seal([plan['plan_state_digest'],mission_final['mission_cycle_state_digest'],digest(seal(debt))])))

def expected_mission_artifacts(plan,act,observe,verify,learn,debt):
    verdict={'VERIFICATION_PASSED':'passed','VERIFICATION_FAILED':'failed','VERIFICATION_INDETERMINATE':'indeterminate'}[verify['route']]
    # Explicit synthetic convention; a license digest is not an authentic act-phase receipt.
    return [(plan['plan_state_digest'],{}),
        (act['host_receipt_digest'],{'action_receipt_digest':act['host_receipt_digest'],'lower_authority_receipt_digest':act['host_license_digest'],'licensed_effect_applied':True}),
        (observe['observe_state_digest'],{}),
        (verify['verification_evidence_digest'],{'verdict':verdict,'verification_evidence_digest':verify['verification_evidence_digest']}),
        (learn['learning_delta_digest'],{'future_only':True,'memory_overwrite':False}),
        (digest(seal(debt)),{'next_plan_basis_digest':digest(seal(debt))})]

def audit_loop(w):
    errors=[];missing=[];details={};open_debts=[];cycle=None
    def check(fn,label):return attempt(fn,errors,missing,label)
    def collect(label,r):
        if r is None:return
        details[label]=r
        errors.extend(label+':'+str(x) for x in r['errors'])
        missing.extend(label+':'+str(x) for x in r['missing'])
    if type(w) is not LoopWitness:
        return dict(status=BLOCKED,errors=['loop_witness_type'],missing=[],details={},open_debts=[],
                    current_cycle_index=None,authority_granted=False,admission_status=NO_DATA)
    upper=check(lambda:audit_upper(w.upper,w.wa_activation,w.first_cycle),'upper')
    collect('upper',upper)
    def plan_state():
        require(type(w.upper) is tuple and len(w.upper)==4 and w.upper[-1].stem=='plan','full_upper_plan_required')
        return unpack(w.upper[-1].snapshot,'plan')
    p=check(plan_state,'plan')
    ext=check(lambda:replay_mission(w.first_cycle,w.mission),'mission')
    mission_steps=[]
    if ext is not None:
        summary,mission_steps=ext;collect('mission',summary)
    def activation():
        if p is None or not mission_steps:raise Missing('plan_or_mission_phase_missing')
        from runtime.kuuos_plan_os_kernel_v0_1 import build_plan_phase_activation_receipt
        a=unpack(w.plan_activation,'plan_activation');ev,s=mission_steps[0]
        require(ev['to_phase']=='plan' and ev['artifact_digest']==p['plan_state_digest'],'plan_mission_artifact')
        require(p['updated_at_ms']<=ev['issued_at_ms']<=nat(a,'created_at_ms'),'plan_activation_time')
        require(a['created_at_ms']<unpack(w.first_cycle.contract,'contract')['expires_at_ms'],'plan_activation_contract_expired')
        before=seal(p)
        rebuilt=build_plan_phase_activation_receipt(state=p,mission_cycle_phase='plan',mission_cycle_state_digest=s['mission_cycle_state_digest'],
            plan_phase_receipt_digest=ev['mission_cycle_event_digest'],now_ms=a['created_at_ms'])
        require(seal(rebuilt)==w.plan_activation and seal(p)==before,'plan_activation_constructor_image')
        return a
    pa=check(activation,'activation')
    def act_audit():
        if w.act is None:raise Missing('act_trace_missing')
        k=api('act').k
        if p is None or pa is None:raise Missing('act_source_plan_or_activation_missing')
        args=unpack(w.act.arguments,'act_arguments')
        require(set(args)=={'act_id','now_ms'},'act_arguments_schema')
        require(nat(args,'now_ms')>=pa['created_at_ms'],'act_initial_time')
        bundle=unpack(w.host_bundle,'host_bundle');license=unpack(w.host_license,'host_license')
        require(license['operation_allowlist']==['fixture.success'],'non_fixture_host_license')
        source_before=seal(p)
        genesis=seal(k.build_initial_act_state(plan_state=p,plan_activation_receipt=pa,**args))
        require(seal(p)==source_before and seal(pa)==w.plan_activation,'act_constructor_mutation')
        from runtime.kuuos_cooperative_host_adapter_v0_17 import project_host_work,validate_host_license
        from runtime.kuuos_cooperative_host_adapter_types_v0_17 import invocation_digest
        def inspect(state,e):
            payload=e['payload'];phase=e['target_phase'];ts=e['created_at_ms']
            require(ts<unpack(w.first_cycle.contract,'contract')['expires_at_ms'],'act_contract_expired')
            if phase=='select':
                require(seal(payload['plan_state'])==seal(p),'act_select_plan_substitution')
                require(payload['selected_step_id']=='act-candidate' and payload['operation_id']=='fixture.success'
                    and payload['operation_input_digest']==k.sha({'value':1}),'act_fixture_operation_scope')
            elif phase=='authorize':
                require(seal(payload['host_license'])==w.host_license,'act_license_substitution')
                a=payload['step_authorization']
                keys=('authorization_id','operation_id','operation_input_digest','act_phase_receipt_digest','invocation_id',
                    'source_supervisor_bundle_digest','host_job_id','host_step_id','human_approval_receipt_digest','human_approver_id','issued_at_ms','expires_at_ms')
                require(a['source_supervisor_bundle_digest']==bundle['supervisor_bundle_digest'],'act_bundle_substitution')
                require(seal(k.build_step_authorization(state=state,host_license=license,**{x:a[x] for x in keys}))==seal(a),'act_authorization_constructor_image')
            elif phase=='project':
                q=payload['host_projection']
                require(q['projected_at_ms']<=ts,'host_projection_future')
                require(seal(project_host_work(supervisor_bundle=bundle,now_ms=q['projected_at_ms'],
                    operation_allowlist=['fixture.success']))==seal(q) and seal(bundle)==w.host_bundle,'act_projection_constructor_image')
            elif phase=='invoke':
                a=state['step_authorization'];tick=payload['host_tick'];receipt=tick['receipt']
                require(a['issued_at_ms']<=ts<a['expires_at_ms'] and not validate_host_license(license,now_ms=ts),'act_invoke_expired')
                inv=invocation_digest(invocation_id=a['invocation_id'],source_bundle_digest=a['source_supervisor_bundle_digest'],
                    projection=state['host_projection_digest'],worker_id=receipt['worker_id'])
                require(inv==receipt['invocation_digest']==tick['invocation_digest'],'act_invocation_binding')
                require(e['artifact_digest']==k.sha({'host_tick_digest':tick['host_tick_digest'],'authorization_digest':state['step_authorization_digest']}),'act_invoke_artifact_binding')
                require(tick['result_supervisor_bundle']['supervisor_bundle_digest']==receipt['result_supervisor_bundle_digest']
                    ==k.bundle_digest(tick['result_supervisor_bundle']),'act_result_bundle_binding')
        return replay_stage(w.act,'act',genesis,k.PHASES if hasattr(k,'PHASES') else api('act').t.PHASES,inspect)
    collect('act',check(act_audit,'act'))
    act=check(lambda:unpack(w.act.snapshot,'act_snapshot') if w.act is not None else None,'act_snapshot')
    lower_states=[]
    if type(w.lower) is not tuple or len(w.lower)!=3 or any(type(q) is not StoreTrace for q in w.lower):
        errors.append('lower_trace_shape')
    else:
        prior=w.act.snapshot if w.act is not None else None
        edges=(('ActOS','ObserveOS'),('ObserveOS','VerifyOS'),('VerifyOS','LearnOS'))
        for i,(q,edge,stem) in enumerate(zip(w.lower,edges,('observe','verify','learn'))):
            if (q.initial.source_os,q.initial.target_os)!=edge:errors.append(stem+':edge_order')
            if prior is None or q.initial.source is None:missing.append(stem+':source_link_missing')
            elif q.initial.source!=prior:errors.append(stem+':source_bytes_not_previous_snapshot')
            r=check(lambda:audit_store(q,original_backend(),original_api(stem)),stem)
            if r is not None:collect(stem,asdict(r))
            lower_states.append(check(lambda:unpack(q.snapshot,stem+'_snapshot'),stem+'_snapshot'))
            prior=q.snapshot
    d=None
    def debt_check():
        if p is None or act is None or len(lower_states)!=3 or any(s is None for s in lower_states) or not mission_steps:
            raise Missing('debt_sources_missing')
        o,v,l=lower_states
        d=make_debt(p,act,o,v,l,mission_steps[0][0]['cycle_index'])
        supplied=unpack(w.debt,'debt')
        require(seal(d)==w.debt and d==supplied,'debt_not_exact_source_image')
        return d
    d=check(debt_check,'debt')
    if d is not None:open_debts=d['open_debts'];cycle=d['current_cycle_index']
    def mission_links():
        if len(mission_steps)!=6 or d is None:raise Missing('mission_or_debt_link_missing')
        o,v,l=lower_states
        arts=expected_mission_artifacts(p,act,o,v,l,d)
        for i,((e,s),(artifact,metadata)) in enumerate(zip(mission_steps,arts)):
            require(e['artifact_digest']==artifact and e['metadata']==metadata,'mission_artifact_substitution:'+str(i))
        for (e,_),s in zip(mission_steps[:5],(p,act,o,v,l)):
            require(e['issued_at_ms']>=s['updated_at_ms'],'mission_observed_before_source:'+e['to_phase'])
        require(act['effect_recorded'] is True and act['observation_required'] is True and act['verification_required'] is True,'act_effect_debt_missing')
        return True
    details['mission_artifact_binding']=check(mission_links,'mission_artifacts')
    def replan_check():
        if w.replan is None:raise Missing('replan_trace_missing')
        if d is None or len(mission_steps)!=6:raise Missing('replan_sources_missing')
        o,v,l=lower_states
        e,final=mission_steps[-1];k=api('replan').k
        args=unpack(w.replan.arguments,'replan_arguments')
        require(set(args)=={'replan_id','current_cycle_index','plan_budget','maximum_candidate_risk','base_switch_threshold','now_ms'},'replan_arguments_schema')
        require(args['current_cycle_index']==d['current_cycle_index'] and final['cycle_index']==d['active_from_cycle'],'replan_cycle_binding')
        require(nat(args,'now_ms')>=e['issued_at_ms'],'replan_before_mission_boundary')
        c=unpack(w.first_cycle.contract,'contract')
        require(args['now_ms']<c['expires_at_ms'],'replan_contract_expired')
        before=(seal(p),seal(l))
        genesis=k.build_initial_replan_state(current_plan_state=p,learn_state=l,**args)
        require((seal(p),seal(l))==before and genesis['lineage_id']==l['lineage_id'],'replan_constructor_scope')
        def inspect(s,event):
            require(event['created_at_ms']<c['expires_at_ms'],'replan_history_contract_expired')
            hist=history_for(s,p,act,o,v,l,final,d)
            require(event['payload']=={'history_packet':hist} and event['artifact_digest']==hist['history_packet_digest'],'replan_history_source_image')
        r=replay_stage(w.replan,'replan',seal(genesis),('bind','history'),inspect)
        def future_boundary():
            final_r=unpack(w.replan.snapshot,'replan_snapshot')
            require(final_r['active_from_cycle']==d['active_from_cycle'] and final_r['active_now'] is False
                and final_r['next_plan_basis_committed'] is False and final_r['host_license_granted'] is False
                and final_r['source_learning_delta']==l['learning_delta'] and final_r['source_middle_way_report']==l['middle_way_report'],'replan_future_boundary')
        return append_check(r,future_boundary,'boundary')
    collect('replan',check(replan_check,'replan'))
    return dict(status=outcome(errors,missing),errors=errors,missing=missing,details=details,
        open_debts=open_debts,current_cycle_index=cycle,authority_granted=False,admission_status=NO_DATA,
        obligations=['synthetic_fixture_only','authentic_issuers_and_latest_tips','canonical_mission_receipt_semantics_unproved',
                     'no_production_R2_admission','no_Lean_refinement','replan_history_only_not_new_plan_activation'])

"""R6 research: replay upper OS ledgers without changing R3/R5 or invoking ActOS.
Original functions are loaded only from an independently verified fixed checkout.
A local structural result never grants admission, truth or execution authority.
"""
from __future__ import annotations
from dataclasses import dataclass, asdict
from importlib import import_module
from pathlib import Path
from types import SimpleNamespace
from hashlib import sha256
import sys
sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'r3'))
from typed_handoff_adapter import (InitRequest, audit_initial, original_backend,
    seal, unpack, need, nat, nonempty, Missing, Conflict, PASS, BLOCKED, NO_DATA, PIN)

SPECS = {
    'decision': ('kuuos_decision_os', 'v0_1', 'DecisionOS', 'frame'),
    'plural': ('kuuos_decision_os_plural', 'v0_2', 'PluralDecisionOS', 'bind_v01'),
    'wa': ('kuuos_decision_os_wa', 'v0_3', 'WaOS', 'bind'),
    'plan': ('kuuos_plan_os', 'v0_1', 'PlanOS', 'bind'),
}
ORDER = tuple(SPECS)
ROUTES = dict(ENDORSE='PLAN_CANDIDATE', REOBSERVE='OBSERVATION_PLAN',
              REPAIR='REPAIR_PLAN', ESCALATE='HANDOVER_PLAN', HOLD='HOLD')
TERMINAL = {'REJECT', 'QUARANTINE'}

@dataclass(frozen=True)
class Stage:
    stem: str
    arguments: bytes | None
    genesis: bytes | None
    commits: tuple[bytes | None, ...] | None
    snapshot: bytes | None

@dataclass(frozen=True)
class ReplanWitness:
    contract: bytes
    mission_state: bytes
    initial: bytes
    initial_time: int
    events: tuple[bytes, ...]
    final: bytes
    artifact: bytes  # R6 fixture convention, NOT an upstream receipt schema
    store_genesis: bytes | None = None
    commits: tuple[bytes | None, ...] | None = None

def require(condition, label):
    if not condition:
        raise Conflict(label)

def digest(raw):
    return sha256(raw).hexdigest() if type(raw) is bytes else None

def api(stem):
    if stem not in SPECS:
        raise Missing('unsupported_upper_kernel')
    prefix, version, _, phase = SPECS[stem]
    k = import_module('runtime.'+prefix+'_kernel_'+version)
    t = import_module('runtime.'+prefix+'_types_'+version)
    m = k if stem == 'plural' else import_module('runtime.'+prefix+'_state_'+version)
    prefix = stem+'_' if stem in ('wa','plan') else ''
    return SimpleNamespace(phases=t.PHASES, initial_phase=phase,
        version=t.STORE_COMMIT_VERSION, event_version=t.EVENT_VERSION,
        state_version=t.STATE_VERSION, result_version=t.APPLY_RESULT_VERSION,
        build=getattr(m,'build_'+stem+'_event'), apply=getattr(k,'apply_'+stem+'_event'),
        validate=getattr(m,'validate_'+stem+'_state'),
        init=getattr(m,'build_initial_'+stem+'_state'),
        state_digest=getattr(t,prefix+'state_digest'),
        event_digest=getattr(t,prefix+'event_digest'),
        result_digest=getattr(t,prefix+'apply_result_digest'),
        commit_digest=getattr(t,prefix+'store_commit_digest'))

def binding(s, stem):
    fixed={stem+'_id','version','lineage_id','mission_contract_digest','non_authority','boundary',
           'weights','thresholds','decision_context_digest','decision_budget','mission_state_digest',
           'replan_activation_receipt_digest','replan_receipt_digest','mission_cycle_state_digest',
           'next_plan_basis_digest','plan_budget','maximum_step_risk'}
    # Plural register_stakeholders legitimately introduces this receipt.
    # It remains subject to exact native event/replay/snapshot equality.
    return seal({k:v for k,v in s.items() if (k.startswith('source_') or k in fixed)
                 and not (stem=='plural' and k=='source_binding_receipt_digest')})

def stage_audit(q, a):
    """Independent local trace validation. A valid later record can be checked
    for structural contradictions even if an earlier payload is missing."""
    errors=[]; missing=[]; checked=0
    stem=q.stem
    expected=len(a.phases)-1
    sd,ed,cd,rd=(stem+'_state_digest',stem+'_event_digest',stem+'_store_commit_digest',
                  stem+'_apply_result_digest')
    pred,dest='predecessor_'+sd,'result_'+sd
    state=None; final=None; records=[]
    def check_state(s):
        raw=seal(s); es=a.validate(s)
        require(seal(s)==raw,'validator_mutation')
        require(not es,'state_invalid:'+repr(es))
        require(s['version']==a.state_version and s[sd]==a.state_digest(s),'state_digest_or_version')
    def attempt(fn):
        try: return fn()
        except Missing as exc: missing.append(str(exc))
        except (Conflict,ValueError,TypeError,KeyError,UnicodeError,RecursionError) as exc: errors.append(str(exc))
        except (ImportError,OSError,AttributeError,RuntimeError) as exc: missing.append('backend_unavailable:'+str(exc))
        return None
    def initial():
        s=unpack(q.genesis,'genesis'); check_state(s)
        require(s['current_phase']==a.initial_phase and nat(s,'event_index')==0
                and s['event_history']==[] and s['processed_event_digests']==[],'not_initial_image')
        return s
    state=attempt(initial)
    def snapshot():
        s=unpack(q.snapshot,'snapshot');check_state(s)
        if s['current_phase']!='commit': raise Missing('snapshot_not_committed')
        require(nat(s,'event_index')==expected,'snapshot_event_count')
        if state is not None:require(binding(state,stem)==binding(s,stem),'snapshot_binding')
        return s
    final=attempt(snapshot)
    if q.commits is None: missing.append('commits_missing')
    elif type(q.commits) is not tuple: errors.append('commits_not_tuple')
    else:
        if len(q.commits)<expected: missing.append('commits_incomplete')
        if len(q.commits)>expected: errors.append('extra_commits')
        for i,raw in enumerate(q.commits,1):
            def inspect():
                c=unpack(raw,'commit_'+str(i))
                keys={'version','commit_index','predecessor_commit_digest',pred,dest,'event',cd}
                require(set(c)==keys,'commit_schema:'+str(i))
                require(c['version']==a.version and nat(c,'commit_index')==i
                        and c[cd]==a.commit_digest(c),'commit_identity:'+str(i))
                e=c['event']
                ek={'version',stem+'_id','lineage_id','expected_'+sd,'source_phase','target_phase',
                    'event_index','artifact_digest','payload','created_at_ms','non_authority',ed}
                require(type(e) is dict and set(e)==ek,'event_schema:'+str(i))
                require(e['version']==a.event_version and nat(e,'event_index')==i
                        and e[ed]==a.event_digest(e),'event_identity:'+str(i))
                require(i<=expected and e['source_phase']==a.phases[i-1]
                        and e['target_phase']==a.phases[i],'event_phase:'+str(i))
                require(e['expected_'+sd]==c[pred] and type(e['payload']) is dict,'event_binding:'+str(i))
                nat(e,'created_at_ms'); nonempty(e,'artifact_digest')
                if state is not None:
                    require(e[stem+'_id']==state[stem+'_id'] and e['lineage_id']==state['lineage_id']
                            and seal(e['non_authority'])==seal(state['non_authority']),'event_scope:'+str(i))
                if i==1: require(c['predecessor_commit_digest']=='','first_commit_predecessor')
                elif records[-1] is not None:
                    prev=records[-1]
                    require(c['predecessor_commit_digest']==prev[cd] and c[pred]==prev[dest]
                            and e['created_at_ms']>=prev['event']['created_at_ms'],'commit_chain:'+str(i))
                return c
            records.append(attempt(inspect))
    if state is not None:
        bound=binding(state,stem)
        for i,c in enumerate(records,1):
            if c is None: break
            def step():
                e=c['event']; eb=seal(e); sb=seal(state)
                require(c[pred]==state[sd] and nat(e,'created_at_ms')>=nat(state,'updated_at_ms'),
                        'predecessor_or_time:'+str(i))
                rebuilt=a.build(state=state,target_phase=e['target_phase'],artifact_digest=e['artifact_digest'],
                                payload=e['payload'],now_ms=e['created_at_ms'])
                require(seal(state)==sb and seal(e)==eb and seal(rebuilt)==eb,'event_constructor_image:'+str(i))
                r=a.apply(state,e)
                require(seal(state)==sb and seal(e)==eb,'apply_mutation')
                require(r['status']=='APPLIED' and not r['errors'],'transition_rejected:'+repr(r['errors']))
                t=r['state'];check_state(t)
                require(r['version']==a.result_version and r[rd]==a.result_digest(r) and r[ed]==e[ed]
                        and r[pred]==state[sd] and r[dest]==t[sd] and t[pred]==state[sd] and c[dest]==t[sd],
                        'result_binding:'+str(i))
                row={k:e[k] for k in ('event_index','source_phase','target_phase','artifact_digest',ed,'created_at_ms')}
                require(t['event_history']==state['event_history']+[row]
                        and t['processed_event_digests']==state['processed_event_digests']+[e[ed]]
                        and t['current_phase']==e['target_phase'] and t['event_index']==i
                        and t['updated_at_ms']==e['created_at_ms'],'history:'+str(i))
                require(binding(t,stem)==bound,'source_binding_changed:'+str(i))
                if final is not None:
                    require(final['event_history'][:i]==t['event_history']
                            and final['processed_event_digests'][:i]==t['processed_event_digests'],
                            'snapshot_history_prefix:'+str(i))
                return t
            t=attempt(step)
            if t is None: break
            state=t;checked+=1
    if checked!=expected:missing.append('replay_incomplete')
    elif final is not None and seal(state)!=q.snapshot:errors.append('snapshot_not_full_replay_image')
    return dict(stem=stem,status=BLOCKED if errors else NO_DATA if missing else PASS,
                errors=errors,missing=missing,checked_steps=checked,expected_steps=expected,
                snapshot_sha256=digest(q.snapshot),reconstructed_sha256=digest(seal(state)) if state is not None else None)

def audit_replan(w, activation, decision, wa):
    """One complete v0.21 cycle with a fixed mission-state input.
    R6 explicitly binds replan_receipt_digest to the replayed event artifact
    digest; this is a fixture convention, not a proved canonical interpretation.
    """
    if w is None: raise Missing('mission_replan_witness_missing')
    require(type(w) is ReplanWitness,'mission_witness_type')
    k=import_module('runtime.kuuos_autonomous_mission_cycle_kernel_v0_21')
    t=import_module('runtime.kuuos_autonomous_mission_cycle_types_v0_21')
    c=unpack(w.contract,'mission_contract'); ms=unpack(w.mission_state,'mission_state')
    initial=unpack(w.initial,'mission_cycle_initial')
    s=k.build_initial_mission_cycle_state(contract=c,mission_state=ms,now_ms=w.initial_time)
    require(seal(s)==w.initial,'mission_initial_image')
    require(seal(c)==w.contract and seal(ms)==w.mission_state,'mission_initial_mutated_input')
    require(decision['mission_contract_digest']==c['mission_contract_digest']==wa['mission_contract_digest']
            and decision['mission_state_digest']==ms['mission_state_digest'],'mission_source_binding')
    lineage_missing=decision['lineage_id']!=c['lineage_id'] or wa['lineage_id']!=c['lineage_id']
    if type(w.events) is not tuple: raise Conflict('mission_events_not_tuple')
    if len(w.events)>6: raise Conflict('extra_mission_events')
    if w.commits is not None:
        require(type(w.commits) is tuple and len(w.commits)<=6,'mission_commit_sequence')
    if w.store_genesis is not None:
        require(unpack(w.store_genesis,'mission_store_genesis')=={
            'contract_digest':c['mission_contract_digest'],'mission_id':c['mission_id'],
            'mission_state':ms,'initial_cycle_state':initial},'mission_store_genesis_image')
    ledger_missing=w.store_genesis is None or w.commits is None or len(w.commits)<6
    if len(w.events)<6:
        raise Missing('complete_first_mission_cycle_required')
    for index,raw in enumerate(w.events,1):
        e=unpack(raw,'mission_event')
        before=seal(s)
        rebuilt=k.build_mission_cycle_event(contract=c,mission_state=ms,cycle_state=s,
            artifact_digest=e['artifact_digest'],actor_id=e['actor_id'],actor_role=e['actor_role'],
            issued_at_ms=e['issued_at_ms'],cost=e['cost'],artifact_refs=e['artifact_refs'],metadata=e['metadata'])
        require(seal(rebuilt)==raw and seal(s)==before and e['mission_cycle_event_digest']==t.event_digest(e),
                'mission_event_image:'+str(index))
        r=k.apply_mission_cycle_event(contract=c,mission_state=ms,cycle_state=s,event=e)
        require(seal(s)==before and seal(e)==raw and seal(c)==w.contract and seal(ms)==w.mission_state,
                'mission_apply_mutation')
        require(r['status']=='APPLIED' and r['mission_cycle_apply_result_digest']==t.apply_result_digest(r)
                and r['previous_state_digest']==s['mission_cycle_state_digest']
                and r['result_state_digest']==r['result_state']['mission_cycle_state_digest'],'mission_result_binding')
        if w.commits is not None and index<=len(w.commits):
            if w.commits[index-1] is None:
                ledger_missing=True
            else:
                row=unpack(w.commits[index-1],'mission_store_commit')
                expected={'version':t.STORE_COMMIT_VERSION,'mission_id':c['mission_id'],
                    'contract_digest':c['mission_contract_digest'],
                    'source_state_digest':s['mission_cycle_state_digest'],
                    'event_digest':e['mission_cycle_event_digest'],
                    'result_state_digest':r['result_state_digest'],'mission_state':ms,
                    'event':e,'mission_usage_delta':r['mission_usage_delta'],
                    'mission_cycle_store_commit_digest':''}
                expected['mission_cycle_store_commit_digest']=t.store_commit_digest(expected)
                require(seal(expected)==w.commits[index-1] and row==expected,
                        'mission_store_commit_image:'+str(index))
        s=r['result_state']
        sb=seal(s)
        require(not k.validate_mission_cycle_state(s,c,ms) and nat(s,'event_count')==index
                and seal(s)==sb,'mission_state_invalid_or_validator_mutation')
    require(seal(s)==w.final and s['current_phase']=='replan' and s['cycle_index']==1,'mission_final_image')
    artifact=unpack(w.artifact,'replan_artifact')
    require(artifact=={'mission_id':c['mission_id'],'lineage_id':c['lineage_id'],
            'contract_digest':c['mission_contract_digest'],'closed_cycle_index':e['cycle_index'],
            'next_plan_basis_digest':e['metadata']['next_plan_basis_digest']},'replan_artifact_scope')
    require(digest(w.artifact)==e['artifact_digest']==s['artifact_digests']['replan'],'replan_artifact_digest')
    require(activation['mission_cycle_phase']=='replan'
            and activation['mission_cycle_state_digest']==s['mission_cycle_state_digest']
            and activation['replan_receipt_digest']==e['artifact_digest']
            and activation['next_plan_basis_digest']==e['metadata']['next_plan_basis_digest']
            and nat(activation,'created_at_ms')>=nat(s,'updated_at_ms'),'activation_mission_replan_binding')
    if lineage_missing: raise Missing('independent_lineage_transport_required')
    if ledger_missing: raise Missing('complete_mission_store_evidence_required')
    return s['mission_cycle_state_digest']

def audit_upper(stages, activation=None, mission=None):
    errors=[];missing=[];locals_=[];edges=[];replan=None;route=None
    def check(fn,label):
        try: return fn()
        except Missing as exc:missing.append(label+':'+str(exc))
        except (Conflict,ValueError,TypeError,KeyError,UnicodeError,RecursionError) as exc:errors.append(label+':'+str(exc))
        except (ImportError,OSError,RuntimeError,AttributeError) as exc:missing.append(label+':backend:'+str(exc))
        return None
    if type(stages) is not tuple or any(type(s) is not Stage for s in stages) or tuple(s.stem for s in stages) not in (ORDER,ORDER[:3]):
        errors.append('upper_stage_order')
    else:
        backend=check(original_backend,'original_backend')
        for q in stages:
            r=check(lambda:stage_audit(q,api(q.stem)),q.stem)
            if r is not None:
                locals_.append(r)
                errors.extend(q.stem+':'+x for x in r['errors'])
                missing.extend(q.stem+':'+x for x in r['missing'])
        def decision_init():
            q=stages[0];args=unpack(q.arguments,'decision_arguments')
            require(set(args)=={'decision_id','lineage_id','mission_contract_digest','mission_state_digest',
                'source_belief_receipt_digest','decision_context_digest','decision_budget','weights','thresholds','now_ms'},'decision_argument_schema')
            require(seal(api('decision').init(**args))==q.genesis,'decision_initial_image')
        check(decision_init,'DecisionOS')
        for i in range(1,len(stages)):
            q=stages[i];p=stages[i-1]
            if backend is None: continue
            result=check(lambda:audit_initial(InitRequest(SPECS[p.stem][2],SPECS[q.stem][2],
                       p.snapshot,q.genesis,q.arguments,activation if q.stem=='plan' else None),backend),q.stem+'_handoff')
            if result is not None:
                edges.append(dict(edge=[p.stem,q.stem],**asdict(result)))
                (errors if result.status==BLOCKED else missing if result.status==NO_DATA else []).extend(result.issues)
        def upper_route():
            nonlocal route
            wa=unpack(stages[2].snapshot,'wa_snapshot');route=nonempty(wa,'route')
            if route in TERMINAL:
                require(len(stages)==3 and activation is None and mission is None,'terminal_wa_cannot_activate')
                require(wa['pending_replan_activation'] is False,'terminal_wa_pending_activation')
                return
            require(route in ROUTES,'unknown_wa_route')
            require(wa['pending_replan_activation'] is True,'active_wa_not_pending')
            if len(stages)!=4:raise Missing('plan_stage_missing')
            p=unpack(stages[3].snapshot,'plan_snapshot')
            require(p['route']==ROUTES[route] and p['source_wa_route']==route,'plan_route_not_wa_image')
            if route!='ENDORSE':
                require(not any(s['effectful'] for s in p['steps']),'restricted_plan_effect')
                if route=='HOLD': require(p['steps']==[] and p['pending_plan_phase_activation'] is False,'hold_not_active_plan')
            else:
                require(all(s['source_option_id'] in wa['endorsed_option_ids'] for s in p['steps']),
                        'plan_option_not_endorsed')
        check(upper_route,'route')
        if len(stages)==4:
            replan=check(lambda:audit_replan(mission,unpack(activation,'activation'),
                         unpack(stages[0].snapshot,'decision_snapshot'),
                         unpack(stages[2].snapshot,'wa_snapshot')),'mission_replan')
    return dict(status=BLOCKED if errors else NO_DATA if missing else PASS,
        errors=errors,missing=missing,local_traces=locals_,edges=edges,replan_state_digest=replan,
        wa_route=route,source_commit=PIN,admission_status=NO_DATA,authority_granted=False,
        obligations=['authentic_issuers_and_external_artifacts','canonical_replan_receipt_semantics_unproved',
                     'trusted_latest_store_tip','semantic_refinement_unproved'])

def capture(stem,store,args):
    def line(p):
        raw=p.read_bytes()
        require(raw.endswith(b'\n'),'missing_line_terminator')
        return raw[:-1]
    return Stage(stem,seal(args),line(store.genesis_path),tuple(line(store.ledger_path).split(b'\n')),line(store.snapshot_path))

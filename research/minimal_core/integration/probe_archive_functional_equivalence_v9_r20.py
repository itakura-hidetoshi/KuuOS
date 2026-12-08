"""R20 finite functional equivalence from the R19 compact archive.

No original fixture execution or source rebuilding from uncompressed R18
files is used as an input. Archived native stores, mission rows and debt
are recovered through the contextual reader. Missing auxiliary R7 fixture
constructor images are re-derived from their original fixed builders and
checked against the retained identities. This is not independent request
authentication or arbitrary historical recovery. Re-run original R10 using
restored assessment and source; expected successor witness is read only
after generation. Compare actual persisted output ledgers to exact pins.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from dataclasses import replace
from hashlib import sha256
from pathlib import Path
from unittest.mock import patch
import json,sys,tempfile

def seal(v):return json.dumps(v,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode()
def h(b):return sha256(b).hexdigest()
def need(ok,k):
    if not ok:raise ValueError(k)
def write(p,v):
    with p.open('xb') as f:f.write(seal(v)+b'\n')
def inventory(p):return {x.relative_to(p).as_posix():h(x.read_bytes()) for x in p.rglob('*') if x.is_file()}

NAMES=('DecisionOS','DecisionOSPlural','DecisionOSWa','PlanOS','ActOS','ObserveOS','VerifyOS','LearnOS')
STEMS=('decision','plural','wa','plan','act','observe','verify','learn')
ARGS={'decision':('decision_id','lineage_id','mission_contract_digest','mission_state_digest','source_belief_receipt_digest','decision_context_digest','decision_budget','weights','thresholds'),
      'plural':('plural_id','lineage_id','thresholds'),'wa':('wa_id','weights','thresholds'),
      'plan':('plan_id','plan_budget','maximum_step_risk'),'act':('act_id',),'observe':('observe_id',),'verify':('verify_id',),'learn':('learn_id',)}

def reconstruct(session,label,root):
    from closed_loop_replay import LoopWitness,MissionTail,mission_api,mission_commit,history_for,audit_loop,PASS
    from upper_replay import ReplanWitness,capture as capture_upper
    from run_original_store_replay import capture as capture_lower
    from runtime import kuuos_minimal_core_v0_2 as core
    from runtime import kuuos_lean_python_os_path_composition_v0_6 as path
    from runtime import kuuos_minimal_core_reassembly_v9_r17 as r17
    from runtime.kuuos_decision_os_wa_kernel_v0_3 import build_replan_wa_activation_receipt
    from runtime.kuuos_plan_os_kernel_v0_1 import build_plan_phase_activation_receipt
    from runtime.kuuos_act_os_fixture_v0_1 import host_inputs
    from runtime.kuuos_plan_os_replan_kernel_v0_2 import build_initial_replan_state,build_replan_event
    from runtime.kuuos_plan_os_replan_store_v0_2 import ReplanStore
    from probe_learn_next_cycle_v9_r18 import replay,surfaces
    owner='source-'+label
    def read(k):return session.read(owner,k)
    originals={};states={};initial={};args={};pins={}
    for n,s in zip(NAMES,STEMS):
        st=core._new_store(n,root/'restored'/s)[0];st.root.mkdir(parents=True,exist_ok=False)
        for key,p in zip(('genesis.json','ledger.jsonl','snapshot.json'),(st.genesis_path,st.ledger_path,st.snapshot_path)):
            b=read(n+'/'+key)
            with p.open('xb') as f:f.write(b)
            pins[n+'/'+key]=h(b)
        x=core.observe_native(n,st.root);states[n]=x.state;initial[n]=json.loads(st.genesis_path.read_bytes())
        g=initial[n];args[s]=dict({k:g[k] for k in ARGS[s]},now_ms=g['updated_at_ms'])
        originals[n]=st
    extra={}
    for key in ('mission/prefix.json','mission/historical_tail.json','mission/contract.json','mission/state.json','debt.json'):
        extra[key]=read(key);pins[key]=h(extra[key])
    need(len(pins)==29,'all_source_roots')
    c=json.loads(extra['mission/contract.json']);ms=json.loads(extra['mission/state.json']);debt=json.loads(extra['debt.json'])
    prefix=json.loads(extra['mission/prefix.json']);tail=json.loads(extra['mission/historical_tail.json'])
    need(len(prefix)==11 and len(tail)==6 and prefix[6:]==tail[:5],'mission_prefix_tail')
    rows=prefix[:6]+tail
    mk,mt=mission_api()
    # Original R6 fixture starts at time 2, and every re-derived state
    # must match the archived commit chain. No synthetic replacement row.
    start=2;initial_m=mk.build_initial_mission_cycle_state(contract=c,mission_state=ms,now_ms=start)
    s=initial_m;history=[]
    for row in rows:
        e=row['event'];need(row['source_state_digest']==s['mission_cycle_state_digest'],'mission_predecessor')
        r=mk.apply_mission_cycle_event(contract=c,mission_state=ms,cycle_state=s,event=e)
        need(r['status']=='APPLIED' and mission_commit(c,ms,s,e,r,mt)==row,'original_mission_commit')
        s=r['result_state'];history.append(s)
    e=rows[5]['event']
    artifact=seal(dict(mission_id=c['mission_id'],lineage_id=c['lineage_id'],contract_digest=c['mission_contract_digest'],
                  closed_cycle_index=e['cycle_index'],next_plan_basis_digest=e['metadata']['next_plan_basis_digest']))
    need(h(artifact)==e['artifact_digest'],'mission_artifact')
    first=ReplanWitness(seal(c),seal(ms),seal(initial_m),start,tuple(seal(x['event']) for x in rows[:6]),seal(history[5]),artifact,
        seal(dict(contract_digest=c['mission_contract_digest'],mission_id=c['mission_id'],mission_state=ms,initial_cycle_state=initial_m)),
        tuple(seal(x) for x in rows[:6]))
    wa=build_replan_wa_activation_receipt(state=states['DecisionOSWa'],mission_cycle_phase='replan',
        mission_cycle_state_digest=history[5]['mission_cycle_state_digest'],replan_receipt_digest=e['artifact_digest'],
        next_plan_basis_digest=e['metadata']['next_plan_basis_digest'],now_ms=50_000)
    pa=build_plan_phase_activation_receipt(state=states['PlanOS'],mission_cycle_phase='plan',
        mission_cycle_state_digest=history[6]['mission_cycle_state_digest'],plan_phase_receipt_digest=rows[6]['event']['mission_cycle_event_digest'],now_ms=80_001)
    need(wa['wa_activation_receipt_digest']==initial['PlanOS']['replan_activation_receipt_digest'] and pa['plan_activation_receipt_digest']==initial['ActOS']['plan_activation_receipt_digest'],'derived_activation_binding')
    act_rows=[json.loads(b)['event'] for b in originals['ActOS'].ledger_path.read_bytes().splitlines()]
    auth=next(e['payload'] for e in act_rows if e['target_phase']=='authorize')
    job=auth['step_authorization']['host_job_id']
    # Original pure fixture builder, not executor; check against exact retained authorization/projection.
    _,bundle,license,projection=host_inputs(job_id=job)
    need(license==auth['host_license'] and bundle['supervisor_bundle_digest']==auth['step_authorization']['source_supervisor_bundle_digest'],'derived_fixture_host_binding')
    need(projection==next(e['payload']['host_projection'] for e in act_rows if e['target_phase']=='project'),'derived_projection')
    rc={'DecisionOSWa->PlanOS':wa,'PlanOS->ActOS':pa}
    x=replay(originals,root/'native',NAMES,rc,core,path)
    a=r17.audit_cycle(x['roots'],x['tips'],rc)
    need(a['status']==r17.STATUS and len(a['edges'])==7 and x['states']==states,'restored_native_chain')
    # Reconstruct the old R7 history-only Replan trace using its exact fixed
    # fixture parameters. It was not separately stored in the R18 roots.
    rp_args=dict(replan_id='r7-'+label+'-replan',current_cycle_index=1,plan_budget=2.0,maximum_candidate_risk=.5,base_switch_threshold=.1,now_ms=300_000)
    rp=ReplanStore(root/'replan')
    g=rp.initialize(build_initial_replan_state(current_plan_state=states['PlanOS'],learn_state=states['LearnOS'],**rp_args))
    hist=history_for(g,states['PlanOS'],states['ActOS'],states['ObserveOS'],states['VerifyOS'],states['LearnOS'],history[-1],debt)
    event=build_replan_event(state=g,target_phase='history',artifact_digest=hist['history_packet_digest'],payload={'history_packet':hist},now_ms=310_001)
    need(rp.apply(event)['status']=='APPLIED','replan_history_constructor')
    upper=tuple(capture_upper(stem,x['stores'][n],args[stem]) for n,stem in zip(NAMES[:4],STEMS[:4]))
    act=capture_upper('act',x['stores']['ActOS'],args['act'])
    lower=tuple(capture_lower(x['stores'][b],(a,b),states[a],args[s])
                for (a,b),s in zip(zip(NAMES[4:7],NAMES[5:8]),STEMS[5:8]))
    loop=LoopWitness(upper,seal(wa),first,seal(pa),act,seal(bundle),seal(license),
              lower,MissionTail(tuple(seal(y) for y in tail),seal(history[-1])),seal(debt),capture_upper('replan',rp,rp_args))
    audit=audit_loop(loop)
    need(audit['status']==PASS and audit['authority_granted'] is False and audit['admission_status']=='NO_DATA','R7_archive_audit:'+repr(audit['errors']+audit['missing']))
    need(audit['open_debts']==debt['open_debts'],'debt_binding')
    need(all(surfaces(originals[n])==surfaces(x['stores'][n]) for n in NAMES),'source_bytes_retained')
    return loop,dict(root_pins=pins,native_events=sum(x['counts'].values()),typed_edges=len(x['edges']),
        mission_events=len(rows),open_debts=audit['open_debts'],learn_state_digest=states['LearnOS']['learn_state_digest'],
        auxiliary_reconstructed=dict(mission_initial=h(first.initial),mission_final=h(first.final),wa_activation=h(loop.wa_activation),plan_activation=h(loop.plan_activation),fixture_host_bundle=h(loop.host_bundle),history_only_replan=h(loop.replan.snapshot)),
        independently_supplied_request=False,external_receipt_authenticated=False,authority=False)

def run(repo,out):
    sys.path.append(str(repo));c=repo/'research/minimal_core'
    sys.path.insert(0,str(c/'integration'));sys.path.insert(0,str(c/'r10'))
    from generation import construct,audit_generation,PASS,BLOCKED,NO_DATA
    from grave_registry import verify_repository,assert_active_imports
    from probe_learn_next_cycle_v9_r18 import replay,surfaces
    from runtime import kuuos_minimal_core_v0_2 as core
    from runtime import kuuos_lean_python_os_path_composition_v0_6 as path
    from runtime.kuuos_minimal_core_reassembly_v9_r20 import ScopedArchiveSession,Missing,Conflict,Held
    from runtime.kuuos_self_organization_types_v0_78 import StructureState
    profile=verify_repository(repo);assert_active_imports(repo,profile['grave_paths'])
    evidence=c/'evidence/integration';parent=evidence/'reassembly-v9-r19-whole-cycle-organization-independent-r2'
    receipt=json.loads((parent/'receipt.json').read_bytes());saved=inventory(parent);saved.pop('receipt.json')
    need(saved==receipt['files'] and len(saved)==12 and receipt['status']=='SCOPED_REASSEMBLY_V9_R19_INDEPENDENT_PASS','fixed_R19')
    archive=(parent/'normal/archive.json').read_bytes();invraw=(parent/'normal/root-inventory.json').read_bytes()
    pins=json.loads(invraw);stages=json.loads((parent/'normal/supervisor-evidence.json').read_bytes())['stages']
    need(receipt['lazy_sha256']==h(archive) and receipt['files']['normal/root-inventory.json']==h(invraw),'retained_archive_pins')
    session=ScopedArchiveSession(archive,receipt['lazy_sha256'],invraw,receipt['files']['normal/root-inventory.json'])
    out.mkdir(parents=True,exist_ok=False);checks=[];cases=[];negatives=[];all_seen=set();prior_results={};cached={}
    def negative(name,fn,kind,reason):
        try:fn()
        except kind as e:need(reason in str(e),'wrong_negative:'+name+':'+str(e));negatives.append([name,str(e)])
        else:raise ValueError('accepted_negative:'+name)
    negative('missing_external_pin',lambda:ScopedArchiveSession(archive,None,invraw,h(invraw)),Missing,'retained_pins')
    negative('changed_archive',lambda:ScopedArchiveSession(archive+b' ',h(archive),invraw,h(invraw)),Conflict,'archive_pin')
    negative('changed_inventory',lambda:ScopedArchiveSession(archive,h(archive),invraw+b' ',h(invraw)),Conflict,'inventory_pin')
    with tempfile.TemporaryDirectory(prefix='r20-restored-') as tmp:
        t=Path(tmp)
        # Even original fixture construction is forbidden on this path.
        with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('R20_no_host')) as no_host:
            for i,(row,stage) in enumerate(zip(receipt['stages'],stages,strict=True)):
                label=row['context'];active=set(row['active']);final=stage['final']
                native=StructureState(final['revision'],tuple(tuple(v) for v in final['coordinates']),tuple(final['protected_coordinates']),tuple(final['lineage']),final['version'])
                need(native.digest==row['final_digest'] and {k.removeprefix('case/') for k,v in native.values.items() if k.startswith('case/') and v==1.}==active,'R19_working_set_binding')
                session.switch(active,row['choice'])
                if label=='empty':
                    negative('empty_context',lambda:session.read('source-divergent','debt.json'),Held,'inactive_context')
                    need(session.report().get('resident_bytes',0)==0,'empty_residency')
                    checks.append(dict(stage=i,context=label,roots=0,generated=0));continue
                if label=='all':
                    for owner in sorted(pins['case_roots']):
                        for address in pins['case_roots'][owner]:
                            b=session.read(owner,address.split('/',1)[1]);need(h(b)==pins['roots'][address]['sha256'],'all_reactivation')
                            all_seen.add(address)
                    # Explicit monotone local revocation after a warm read.
                    session.read('source-divergent','debt.json');before=session.report().get('root_requests',0)
                    session.revoke('source-divergent')
                    negative('revoked_warm_source',lambda:session.read('source-divergent','debt.json'),Held,'revoked_dependency')
                    negative('revoked_successor',lambda:session.require_route('source-divergent','next-divergent-repair'),Held,'revoked_dependency')
                    need(session.report().get('root_requests',0)==before,'revoked_not_read')
                    need(h(session.read('source-matched','debt.json'))==pins['roots']['source-matched/debt.json']['sha256'],'unaffected_root')
                    checks.append(dict(stage=i,context=label,roots=len(all_seen),generated=0));continue
                source='source-'+label
                loop,detail=reconstruct(session,label,t/('source-'+str(i)))
                for k in detail['root_pins']:all_seen.add(source+'/'+k)
                successors=sorted(n for n in active if n.startswith('next-'))
                generated=[]
                for name in successors:
                    session.require_route(source,name)
                    spec=json.loads(session.read(name,'successor/assessment.json'))
                    actual=construct(loop,spec,t/('generation-'+str(i)+'-'+name))
                    # Only now read the expected full successor witness.
                    expected=session.read(name,'successor/witness.json')
                    need(seal(actual)+b'\n'==expected,'fresh_generation_exact:'+name)
                    z=audit_generation(loop,spec,expected[:-1])
                    need(z['status']==PASS and z['receipt']==actual['receipt'],'actual_generation_audit')
                    need(session.read(name,'source/learn.json')==loop.lower[-1].snapshot+b'\n' and session.read(name,'source/debt.json')==loop.debt+b'\n','source_alias_scope')
                    root=t/('generation-'+str(i)+'-'+name);ns=NAMES[:4]
                    orig={n:core._new_store(n,root/s)[0] for n,s in zip(ns,STEMS)}
                    nxt=replay(orig,t/('replayed-'+str(i)+'-'+name),ns,{'DecisionOSWa->PlanOS':actual['wa_activation']},core,path)
                    for n in ns:
                        for key,b in zip(('genesis.json','ledger.jsonl','snapshot.json'),surfaces(nxt['stores'][n])):
                            need(session.read(name,n+'/'+key)==b,'generated_native_bytes:'+name+'/'+n)
                    for k in pins['case_roots'][name]:all_seen.add(k)
                    r=actual['receipt']
                    need(not any(r[k] for k in ('authority_granted','execution_permission','debt_discharged','canonical_compiler_receipt_issued','plan_phase_activation_issued')) and all(not s['effectful'] for s in actual['plan']['snapshot']['steps']),'future_boundary')
                    q=dict(name=name,witness_sha256=h(expected),route=r['route'],selected=r['selected_candidate_id'],native_events=sum(nxt['counts'].values()),typed_edges=len(nxt['edges']),replan_events=len(actual['replan']['events']),open_debts=r['open_debts'],obstructions=r['old_native_obstructions'],receipt_sha256=actual['receipt_sha256'])
                    if name in prior_results:need(q==prior_results[name],'reactivation_generation_exact')
                    else:prior_results[name]=q
                    generated.append(q);cached[name]=(loop,spec,actual)
                if label=='divergent' and i==0:
                    negative('wrong_context_route',lambda:session.require_route(source,'next-conflicted-hold'),Conflict,'cross_context_route')
                    negative('inactive_archive',lambda:session.read('source-matched','debt.json'),Held,'inactive_context')
                    negative('missing_root',lambda:session.read(source,'absent.json'),Missing,'NO_DATA:root')
                    a,s,w=cached['next-divergent-repair'];_,ss,hh=cached['next-divergent-hold']
                    need(audit_generation(a,ss,seal(w))['status']==BLOCKED,'different_assessment')
                    negatives.append(['different_assessment','BLOCKED'])
                    need(audit_generation(a,s,None)['status']==NO_DATA,'missing_witness')
                    negatives.append(['missing_witness','NO_DATA'])
                    need(w['constrained']==hh['constrained'] and w['receipt']['selected_candidate_id']!=hh['receipt']['selected_candidate_id'],'same_admissibility_different_preference')
                if label=='conflicted':
                    a,s,w=cached['next-divergent-repair'];b,ss,ww=cached['next-conflicted-reobserve']
                    need(audit_generation(b,ss,seal(w))['status']==BLOCKED,'cross_lineage')
                    negatives.append(['cross_lineage','BLOCKED'])
                cases.append(dict(stage=i,context=label,source=detail,successors=generated))
                checks.append(dict(stage=i,context=label,roots=row['root_count'],generated=len(generated)))
                print('PASS R20 archive functional stage '+str(i)+' '+label,flush=True)
            no_host.assert_not_called()
    session.retire();assert_active_imports(repo,profile['grave_paths'])
    need(len(all_seen)==228 and len(prior_results)==7 and len(cases)==5 and len(checks)==7 and len(negatives)==12,'whole_fixture_domain')
    need(sum(len(v['successors']) for v in cases)==9,'reactivated_generation_count')
    after=inventory(parent);after.pop('receipt.json');need(after==saved,'parent_unchanged')
    write(out/'result.json',dict(status='SCOPED_REASSEMBLY_V9_R20_ARCHIVE_FUNCTIONAL_EQUIVALENCE_PASS',R19_independent_preserved=True,
        roots=228,unique_source_cases=4,unique_successor_cases=7,source_reconstructions=5,successor_generations=9,
        unique_native_events=418,actual_source_native_events=sum(v['source']['native_events'] for v in cases),
        actual_successor_native_events=sum(q['native_events'] for v in cases for q in v['successors']),
        actual_replan_events=sum(q['replan_events'] for v in cases for q in v['successors']),
        checks=checks,cases=cases,negative_checks=negatives,exact_successor_witnesses=True,exact_native_bytes=True,
        source_fixture_executor_calls=0,auxiliary_constructor_reconstruction=True,independent_request_authenticated=False,
        live_memory_authority_connected=False,global_revocation_certified=False,full_integration=False,
        authority=False,execution_permission=False,formal_descent=False,source_retirement=False,R16_independent_pending=True))
    print('SCOPED_REASSEMBLY_V9_R20_ARCHIVE_FUNCTIONAL_EQUIVALENCE_PASS',flush=True)
if __name__=='__main__':run(Path(sys.argv[1]),Path(sys.argv[2]))

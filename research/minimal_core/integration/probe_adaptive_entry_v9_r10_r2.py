"""Actual R10 read-planning and finite structural organization fixtures."""
import json,os,signal,sys,tempfile
from collections import Counter
from pathlib import Path
from runtime.kuuos_minimal_core_reassembly_v9_r10 import AdaptiveFunctionalSession
from runtime.kuuos_minimal_core_reassembly_v9 import h,seal,blob,HistoricalMissing
from runtime.kuuos_minimal_core_reassembly_v9_r9 import HistoricalConflict

BASE='research/minimal_core/'
R6=BASE+'evidence/integration/reassembly-v9-r6-runtime-boundary-independent/'
R5=BASE+'evidence/integration/reassembly-v9-r5-read-boundary-independent/'
R7=BASE+'evidence/integration/reassembly-v9-r7-launch-boundary-independent/'
CAP=BASE+'recovery_capsules/20261207_restart_v1/evidence/r32/'
def need(ok,msg):
    if not ok:raise ValueError(msg)
def digest(v):return h(seal(v))
def write(p,v):Path(p).write_bytes(seal(v)+b'\n')
def member_json(s,p):return json.loads(s.member(p).data)
def alias_observation(session,image,inv):
    # Inspect the actual two imported modules without merging sys.modules.
    names=('memory_image','research.minimal_core.r23.memory_image')
    a,b=[sys.modules[n] for n in names]
    expected=session.member(BASE+'r23/memory_image.py')
    need(a.__file__==b.__file__ and Path(a.__file__).read_bytes()==expected.data and blob(expected.data)=='558ea0c5707d87ec90b36b8e6944f6f909f1cfce','alias_source_identity')
    hashes={}
    for k,v in sorted(inv.items()):
        x,y=a.unpack(image,k,v['sha256']),b.unpack(image,k,v['sha256'])
        need(x==y and h(x)==v['sha256'],'alias_root_content')
        hashes[k]=h(x)
    errors=[]
    for m,other in ((a,b),(b,a)):
        try:m.unpack(dict(version='r23_exact_memory_image_v1',roots={},objects={}), 'missing', '0'*64)
        except m.Missing as ex:
            errors.append(dict(module=m.__name__,exception=type(ex).__name__,message=str(ex),caught_by_other_type=isinstance(ex,other.Missing)))
        else:raise ValueError('missing_root_accepted')
    same=dict(module=a is b,missing_type=a.Missing is b.Missing,conflict_type=a.Conflict is b.Conflict,unpack_function=a.unpack is b.unpack)
    need(same==dict(module=False,missing_type=False,conflict_type=False,unpack_function=False) and all(x['caught_by_other_type'] is False for x in errors),'observed_alias_type_obstruction')
    return dict(names=list(names),source=expected.name,blob=blob(expected.data),same_objects=same,root_hashes=hashes,exceptions=errors,merge_status='HOLD_DISTINCT_TYPE_IDENTITY',alias_removed=False,authority=False)

def planning(repo,session,out):
    from research.minimal_core.memoryos import hierarchical_worker as hw,verify_selective as v1,hierarchical_planner as hp,trace_index as ti,cost_residency as cost,verify_trace_index_v4 as v4
    from common_service import AuthenticatedArchive,GraveArchive,TIP,domain_for,confirm
    from recovery_service import live_group
    from test_scoped_selector import value_image,capture
    from research.minimal_core.memoryos.inputs import read_members
    b,pin,pins,inv=v1.inputs();real=tuple(sorted(inv));index=ti.open_index(b,pin,inv)
    need(len(real)==25,'root_domain')
    refs=member_json(session,R5+'binding-root-relations.json')
    synthetic=tuple('r32-binding/'+x['record_sha256'] for x in refs)
    need(len(synthetic)==len(set(synthetic))==920 and not set(real)&set(synthetic),'synthetic_domain')
    orig=member_json(session,R6+'original-trajectory.json')
    lines=session.member(R6+'original-transcript.jsonl').data.splitlines()
    fixtures=[]
    for obs in orig['observations']:
        ready=obs['ready'];tip=ready['transcript_tip'];at=next(i for i,x in enumerate(lines) if h(x)==tip)
        fixtures.append((ready,obs['scan'],b''.join(x+b'\n' for x in lines[:at+1])))
    historic=member_json(session,BASE+'memoryos/evidence/adaptive-v2/r52-replay/continuation-observation.json')[-1]
    j=next(x for x in member_json(session,R7+'joined-workers.json') if x['purpose']=='ambiguous')
    oldscan=member_json(session,R7+'mixed/'+j['purpose']+'/'+j['outer_generation']+'/'+j['worker']+'.json')['scan']
    raw=session.member(BASE+'memoryos/evidence/adaptive-v2/r52-replay/continuation.jsonl').data
    fixtures.append((historic,oldscan,raw))
    need(len(fixtures)==6,'actual_worker_inventory')
    decisions=[];timings=[];workers=[];faults=[];old_port=None;old_bundle=None
    def cleanup(w):
        if w.process.is_alive():
            if w.confirmed and w.pgid==w.process.pid and w.pgid!=os.getpgrp() and live_group(w.pgid):os.killpg(w.pgid,signal.SIGKILL)
            else:w.process.kill()
            w.process.join(10)
        w.disconnect()
    with tempfile.TemporaryDirectory(prefix='r10-plan-fixtures-') as tmp:
        tmp=Path(tmp);r23=v1.make_directory(tmp/'r23',b,pin,pins,inv)
        members=read_members(r23);need({k:h(v) for k,v in members.items()}==pins,'R23_exact_members')
        aliases=alias_observation(session,json.loads(members['memory-image.json']),inv)
        write(out/'alias-observation.json',aliases)
        r21=repo/BASE/'memoryos/data/r21';r42=repo/BASE/'memoryos/data/r42/normal-archive';inputs=(repo,r21,r23,r42)
        auth=AuthenticatedArchive(repo,r21,r23);domain=domain_for(auth.archive)
        grave=GraveArchive.load(r42);profile,_=grave.verify(repo,TIP);profile=profile['sha256']
        for i,(expected,scan,raw) in enumerate(fixtures,1):
            tip=expected['transcript_tip'];d=out/'workers'/str(i);d.mkdir(parents=True,exist_ok=False)
            w=hw.CommonWorker(inputs,raw,tip,'direct','indexed',d)
            try:
                ready=confirm(w,domain,profile,raw,tip,'direct');need(ready==expected,'original_worker_ready')
                if old_port is not None:
                    x=capture(lambda:session.plan_current(old_port,real))
                    y=capture(lambda:session.read_current(w.read,'batch_read',old_bundle))
                    need(x==('error','Missing','NO_DATA:worker_unavailable') and y==('error','Held','HOLD:stale_coordinator_evidence'),'old_port_and_term')
                    need(session.planning_status()==dict(active=False,trace_payload_bytes=0,atlas_payload_bytes=0,authority=False),'failed_plan_dormant')
                    faults.extend([dict(stage=i,kind='old_plan_port',result=list(x)),dict(stage=i,kind='stale_bundle',result=list(y))])
                full=real+synthetic
                now=session.read_current(w.read,'immediate',full)
                need(value_image(now)==scan['readout'],'exact_original_current_scope')
                scope=value_image(now)[0]['scope']
                accepted=tuple(k for k,_ in now[2])
                def case(label,keys,want,route,*,q=None,forecast=1,reset=False):
                    if reset:session.retire_planning()
                    with hp.measure_calls() as calls:
                        result,restores,elapsed=v4.observe(lambda:session.plan_current(w.read,keys,profile=q,expected_plans=forecast))
                    need(result['accepted']==list(want) and result['scope']==scope and result['choice']==cost.plan(index,want,q),'exact_admitted_plan:'+label)
                    r=result['route'];need(r['route']==route and r['roots']==len(want) and r['scope_code']==hp.scope_code(index.roots,want),'selected_route:'+label)
                    need(calls=={k:r['calls'][k] for k in calls} and restores==dict(history_restores=0,trace_restores=0),'measured_parent_planning:'+label)
                    need(result['root_digests']=={k:inv[k]['sha256'] for k in want} and result['reobserved'] is True and all(result[k] is False for k in ('authority','execution_permission','live_policy_changed')),'reobserved_exact_roots:'+label)
                    need(all(x[0] not in want for x in result['refused']),'refused_not_planned')
                    decisions.append(dict(stage=i,label=label,plan=result,actual_calls=calls,actual_parent_restores=restores,authority=False))
                    timings.append(dict(stage=i,label=label,ns=elapsed))
                    return result
                if i==1:
                    small=real[:3];other=real[3:6]
                    case('cold-small',small,small,'indexed_fresh',reset=True)
                    case('same-count-other',other,other,'indexed_fresh',reset=True)
                    case('forecast-small',small,small,'atlas_reuse',forecast=64,reset=True)
                    case('full-cold',real,real,'atlas_reuse',reset=True)
                    warm=case('full-warm',real,real,'atlas_reuse')
                    need(warm['route']['calls']['trace_opens']==warm['route']['calls']['atlas_opens']==0,'warm_reuse')
                    case('warm-small',small,small,'atlas_reuse')
                    case('changed-profile',small,small,'indexed_fresh',q=dict(cost.DEFAULT,memory=64))
                    need(session.planning_status()['atlas_payload_bytes']==0,'atlas_dormancy')
                # Full mixed request uses only actually admitted root keys;
                # every synthetic identifier is refused by the real port.
                result=case('mixed-scope',full,accepted,'atlas_reuse' if accepted else 'empty_dormant',reset=True)
                need(result['refused']==scan['readout'][1] and sum(x[0] in synthetic for x in result['refused'])==920,'full_original_refusal_partition')
                if not accepted:
                    need(session.planning_status()['trace_payload_bytes']==session.planning_status()['atlas_payload_bytes']==0,'empty_scope_dormant')
                # Original R44 rejects duplicate keys; no implicit fallback.
                if i==1:
                    bad=capture(lambda:session.plan_current(w.read,(real[0],real[0])))
                    need(bad[0]=='error' and 'duplicate_root_key' in bad[-1],'duplicate_scope_refused')
                    faults.append(dict(stage=i,kind='duplicate_request',result=list(bad)))
                dormant=session.retire_planning();need(dormant==dict(active=False,trace_payload_bytes=0,atlas_payload_bytes=0,authority=False),'retire_all_planning')
                need(w.admin.request('status',[])==ready and w.stop()==ready and not live_group(w.pgid),'actual_worker_stop')
                workers.append(dict(stage=i,incarnation=ready['incarnations'],ready_sha256=digest(ready),readout_sha256=digest(value_image(now)),accepted=len(accepted),synthetic_refusals=920,stopped=True,planning_dormant=dormant,authority=False))
                old_port,old_bundle=w.read,now[0]
            finally:
                if w.process.is_alive():cleanup(w)
    need(len(workers)==6 and len(decisions)==13 and len(faults)==11 and [x['accepted'] for x in workers]==[25,17,15,17,17,0],'plan_fixture_totals')
    write(out/'plan-decisions.json',decisions);write(out/'plan-timing.json',timings)
    write(out/'plan-observation.json',dict(workers=workers,decisions=len(decisions),routes=dict(Counter(x['plan']['route']['route'] for x in decisions)),refusals=faults,synthetic_refusals=5520,actual_parent_planning_restores=0,all_planning_retired=True,alias_merge_status=aliases['merge_status'],authority=False,execution_permission=False))

def organization(repo,session,out):
    from research.minimal_core.memoryos import r32,self_organization,verify_selective as v1
    b,pin,pins,inv=v1.inputs()
    with tempfile.TemporaryDirectory(prefix='r10-organization-') as tmp:
        directory=v1.make_directory(Path(tmp)/'r23',b,pin,pins,inv)
        result=session.organize_views(directory)
    a,z=result['support'],result['native']
    for name,obj in [('support_audit.json',a),('native_self_organization.json',z)]:
        raw=seal(obj)+b'\n';want=session.member(CAP+name)
        need(raw==want.data,'original_self_organization:'+name)
        (out/name).write_bytes(raw)
    selected=a['selected'];targets=z['targets']
    need(selected=={'coarse':['abelian','trace'],'exact':['word']} and type(targets) is dict and set(targets)==set(selected),'original_support_domain')
    need(all(type(selected[k]) is list and type(targets[k]) is tuple for k in selected),'original_support_types')
    need(targets!=selected,'original_R1_type_failure_not_reproduced')
    need(all(tuple(selected[k])==targets[k] for k in selected),'original_supports_ordered_equivalence')
    write(out/'support-type-observation.json',dict(original_list_tuple_equality=False,selection_types={k:type(v).__name__ for k,v in selected.items()},native_types={k:type(v).__name__ for k,v in targets.items()},ordered_elements_equal=True,selection=selected,native_targets=targets,original_runtime_changed=False,authority=False))
    need(len(a['audit']['coarse'])==16 and len(a['audit']['exact'])==2 and len(z['receipts'])==11 and len(z['stages'])==4 and z['rollback']['status']=='ROLLED_BACK' and z['rollback']['source_restored'] is True,'original_selforg_scope')
    need(z['protected']==dict(archive_retained=1.,binding_count=0.,obstruction_count=144.,original_word_count=76.,provenance_nodes=99.,authority_granted=0.),'scoped_protected_values')
    write(out/'organization-observation.json',dict(support_candidates=18,sections=93,stages=z['stages'],receipts=11,rollback=z['rollback']['status'],source_restored=True,original_bytes_equal=True,protected=z['protected'],original_R31_full_run=False,new_920_binding_certification=False,authority=False,execution_permission=False))

def main(repo,catalog,pin,route,out):
    repo=Path(repo).resolve();out=Path(out)
    session=AdaptiveFunctionalSession(repo,Path(catalog).read_bytes(),pin,budget=16384)
    need(session.planning_status()==dict(active=False,trace_payload_bytes=0,atlas_payload_bytes=0,authority=False),'cold_plan')
    if route=='plan':planning(repo,session,out)
    elif route=='organization':organization(repo,session,out)
    else:raise ValueError('unknown_route')
if __name__=='__main__':main(*sys.argv[1:])

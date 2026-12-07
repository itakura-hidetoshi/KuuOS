"""Finite R12 launch isolation, original scope comparisons and refusal evidence."""
import json,os,signal,sys,tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from threading import Barrier,Event,Lock
from unittest.mock import patch
from . import reassemble_bound_organization_v9_r11_r2_independent as prior
from . import reassembly_frontier as f
from research.minimal_core.memoryos.inputs import CORE,HERE as MEM,h,seal,blob,need,read_members

SAVED='dff0ec5d51bc25e7a031fb706fe4edf0bcbc9738'
TREE='4bcca3fecf897bf108398d7e958b46d626d32e14'
INDEP=CORE/'evidence/integration/reassembly-v9-r11-bound-organization-r2-independent'
STATUS='SCOPED_REASSEMBLY_V9_R12_CONCURRENT_LAUNCH_PASS'
def read(p):return json.loads(Path(p).read_bytes())
def write(p,x):
    with Path(p).open('xb') as file:file.write(seal(x)+b'\n')
def digest(x):return h(seal(x))
def verify_prior():
    need(f.object_tree(SAVED)==TREE and f.git('rev-parse',SAVED+'^').decode().strip()=='03a00b872d02b3281750eefd5d8308e2177d6393','R11_saved_tree')
    need(blob(INDEP/'receipt.json')=='970f56b9330458b65e30cecb872facaf56965358','R11_independent_receipt_pin')
    need(blob(Path(prior.__file__))=='1f37a2a3bfe17f40f7cbb5b5fc2168057836f519','R11_independent_source_pin')
    rec=read(INDEP/'receipt.json');a=prior.inventory(INDEP);a.pop('receipt.json')
    need(a==rec['files'] and len(a)==55 and rec['status']==prior.STATUS and rec['run_id']=='47917576686' and rec['tested_head']=='03a00b872d02b3281750eefd5d8308e2177d6393','R11_all_55_saved_hashes')
    _,fixed=prior.verify_prior()
    relation=prior.reconcile(INDEP,fixed,prior.oracle())
    need(relation==rec['relation'] and relation==read(INDEP/'structural-reconciliation.json'),'R11_exact_independent_relation')
    det=prior.deterministic(prior.PRE)
    need(len(det)==39 and all(a[k]==v for k,v in det.items()),'R11_all_39_common')
    need(all(rec[k] is False for k in ('full_integration','production_authority','execution_permission','source_retirement','complete_runtime_dependency_proof','all_stage_operational_connections_certified','actual_inflight_death_recovered','global_old_route_revocation','lean_executed')),'R11_limits')
    print('PASS 55 retained R11 independent hashes, 39 common files, all 5520 transitions',flush=True)
    return relation

def original_overlap(hw,core):
    # Intercept only the original launcher constructor, not the actual
    # worker process. Deterministic witness against the original wrapper.
    baseline=core.serve;started=Event();entered=Event();exited=Event()
    observations=[]
    def intercepted(self,tag):
        if tag=='A':
            observations.append(['A_inside',core.serve is hw.serve]);started.set()
            need(entered.wait(10),'B_enter_timeout')
        else:
            observations.append(['B_inside',core.serve is hw.serve]);entered.set()
            need(exited.wait(10),'A_exit_timeout')
            observations.append(['B_after_A',core.serve is hw.serve])
    def a():
        hw.CommonWorker('A');exited.set()
    def b():
        need(started.wait(10),'A_enter_timeout');hw.CommonWorker('B')
    try:
        with patch.object(core.CommonWorker,'__init__',intercepted):
            with ThreadPoolExecutor(max_workers=2) as pool:
                x=pool.submit(a);y=pool.submit(b);x.result();y.result()
        observations.append(['after_both',core.serve is hw.serve])
        need(observations==[['A_inside',True],['B_inside',True],['B_after_A',False],['after_both',True]],'original_wrapper_overlap_not_reproduced')
    finally:
        core.serve=baseline
    need(core.serve is baseline,'diagnostic_restoration')
    return dict(observations=observations,intercepted_constructor=True,old_real_worker_failure_claimed=False,restored=True,authority=False)

def run(out):
    previous=verify_prior();out=Path(out);out.mkdir(parents=True,exist_ok=False)
    from research.minimal_core.memoryos import hierarchical_worker as hw,indexed_worker as core,isolated_worker_v9_r12 as candidate,verify_selective as v1
    from common_service import AuthenticatedArchive,GraveArchive,TIP,domain_for,confirm
    from recovery_service import live_group
    from test_scoped_selector import capture,value_image
    need(blob(Path(hw.__file__))=='50851ee6d41779c59f3c8ad7a9473c95fd304ff4' and blob(Path(core.__file__))=='2223797a6567536993b62b44e8fa34385b243612','fixed_worker_sources')
    write(out/'original-overlap.json',original_overlap(hw,core))
    baseline=(core.serve,core.activate,core.CommonWorker,core.ti)
    def parent_unchanged():need(all(a is b for a,b in zip(baseline,(core.serve,core.activate,core.CommonWorker,core.ti),strict=True)),'parent_module_changed')
    ro,ready,scans=prior.r10.read_oracle();raw,_=prior.r10.r6.derive(ro);lines=raw.splitlines()
    raws=[]
    for rd in ready[:5]:
        at=next(i for i,x in enumerate(lines) if h(x)==rd['transcript_tip'])
        raws.append(b''.join(x+b'\n' for x in lines[:at+1]))
    raws.append((MEM/'evidence/adaptive-v2/r52-replay/continuation.jsonl').read_bytes())
    b,pin,pins,inv=v1.inputs();real=tuple(sorted(inv))
    refs=read(prior.R5/'binding-root-relations.json')
    synthetic=tuple('r32-binding/'+x['record_sha256'] for x in refs)
    need(len(real)==25 and len(set(synthetic))==920 and not set(real)&set(synthetic),'exact_request_domain')
    keys=real+synthetic
    workers=[];cross=[];survivors=[];old_ports=[]
    groups=((0,1,5),(2,3,4))
    def dispose(w):
        if w.process.is_alive():
            if w.confirmed and w.pgid==w.process.pid and w.pgid!=os.getpgrp() and live_group(w.pgid):
                os.killpg(w.pgid,signal.SIGKILL)
            else:w.process.kill()
            w.process.join(10)
        w.disconnect()
    with tempfile.TemporaryDirectory(prefix='r12-concurrent-fixture-') as tmp:
        r23=v1.make_directory(Path(tmp)/'r23',b,pin,pins,inv)
        need({k:h(v) for k,v in read_members(r23).items()}==pins,'original_R23_members')
        r21=MEM/'data/r21';r42=MEM/'data/r42/normal-archive';inputs=(f.REPO,r21,r23,r42)
        auth=AuthenticatedArchive(f.REPO,r21,r23);domain=domain_for(auth.archive)
        grave=GraveArchive.load(r42);profile,_=grave.verify(f.REPO,TIP);profile=profile['sha256']
        for ids in groups:
            selected={};lock=Lock();barrier=Barrier(len(ids))
            def launch(i):
                d=out/'workers'/str(i+1);d.mkdir(parents=True,exist_ok=False)
                barrier.wait(timeout=20);parent_unchanged()
                w=candidate.CommonWorker(inputs,raws[i],ready[i]['transcript_tip'],'direct','indexed',d)
                with lock:selected[i]=w
                parent_unchanged()
                return w
            def observe(i):
                w=selected[i]
                result=w.read.call('immediate',keys)
                need(value_image(result)==scans[i]['readout'],'exact_scope:'+str(i+1))
                need(w.read.call('batch_read',result[0])==(result[2],result[3]),'same_scope_revalidation')
                return result
            try:
                with ThreadPoolExecutor(max_workers=3) as pool:
                    futures=[pool.submit(launch,i) for i in ids]
                    for future in futures:future.result()
                need(len({selected[i].process.pid for i in ids})==3 and all(selected[i].process.is_alive() for i in ids),'three_live_workers')
                for i in ids:
                    w=selected[i];rd=confirm(w,domain,profile,raws[i],ready[i]['transcript_tip'],'direct')
                    need(rd==ready[i],'original_ready:'+str(i+1))
                need(all(selected[i].process.is_alive() for i in ids),'simultaneous_confirmed_workers')
                with ThreadPoolExecutor(max_workers=3) as pool:
                    futures={i:pool.submit(observe,i) for i in ids}
                    current={i:futures[i].result() for i in ids}
                for i in ids:
                    if not current[i][2]:continue
                    for j in ids:
                        if i==j:continue
                        need(ready[i]['state']['term']!=ready[j]['state']['term'],'different_fixture_terms')
                        result=capture(lambda:selected[j].read.call('batch_read',current[i][0]))
                        need(result==('error','Held','HOLD:stale_coordinator_evidence'),'cross_scope_bundle:'+str((i+1,j+1)))
                        cross.append(dict(source=i+1,target=j+1,result=list(result)))
                # Stop only the selected worker. The other two must still
                # answer with their unchanged actual read scopes.
                first=ids[0];w=selected[first]
                need(w.stop()==ready[first] and not live_group(w.pgid),'selected_worker_stop')
                denied=capture(lambda:w.read.call('immediate',keys))
                need(denied==('error','Missing','NO_DATA:worker_unavailable'),'stopped_port_reuse')
                old_ports.append(dict(stage=first+1,result=list(denied)))
                for i in ids[1:]:
                    need(selected[i].process.is_alive() and selected[i].admin.request('status',[])==ready[i],'survivor_ready')
                    need(value_image(observe(i))==value_image(current[i]),'survivor_scope')
                    survivors.append(dict(stopped=first+1,survivor=i+1,scope_unchanged=True))
                for i in ids[1:]:
                    w=selected[i];need(w.stop()==ready[i] and not live_group(w.pgid),'remaining_worker_stop')
                for i in ids:
                    d=out/'workers'/str(i+1)
                    boot=read(d/'boot.json');stop=read(d/'stop.json')
                    need(boot['ready_sha256']==stop['ready_sha256']==digest(ready[i]) and boot['representation']==stop['representation']=='indexed','worker_receipt_identity')
                    need(all(x['authority'] is False for x in (boot,stop)) and boot['selection']['accepted']==scans[i]['archive_accepted'],'worker_no_authority')
                    stats=stop['stats'];need(0<=stats['resident_bytes']<=stats['peak_resident_bytes']<=stats['budget'],'resident_budget')
                    if i==5:need(stats['resident_bytes']==stats['budget']==0 and all(v==0 for v in stop['read_work'].values()),'empty_scope_dormant')
                    workers.append(dict(stage=i+1,ready_sha256=digest(ready[i]),readout_sha256=digest(value_image(current[i])),archive_roots=scans[i]['archive_read'],synthetic_refusals=920,stopped=True,authority=False))
                parent_unchanged()
            finally:
                for w in selected.values():
                    if w.process.is_alive():dispose(w)
                    else:w.disconnect()
            write(out/('group-'+str(ids[0]+1)+'.json'),dict(workers=[i+1 for i in ids],simultaneous_confirmed=True,authority=False))
            print('PASS R12 three simultaneous workers',tuple(i+1 for i in ids),flush=True)
        need({k:h(v) for k,v in read_members(r23).items()}==pins,'archive_unchanged')
    need(len(workers)==6 and len(cross)==10 and len(survivors)==4 and len(old_ports)==2,'finite_test_domain')
    write(out/'cross-scope.json',cross);write(out/'survivors.json',survivors);write(out/'stopped-ports.json',old_ports)
    write(out/'result.json',dict(status=STATUS,workers=sorted(workers,key=lambda x:x['stage']),simultaneous_groups=2,peak_confirmed_workers=3,cross_scope_refusals=10,survivor_reobservations=4,stopped_port_refusals=2,synthetic_refusals=5520,parent_module_unchanged=True,prior_binding_checks=previous['stage_binding_checks'],prior_gates=previous['gate_observations'],new_concurrent_adoption_certified=False,actual_inflight_death_recovered=False,same_owner_thread_safety=False,global_old_route_revocation=False,complete_runtime_dependency_proof=False,full_integration=False,source_retirement=False,authority=False,production_authority=False,execution_permission=False,lean_executed=False))
    verify_prior();print(STATUS,flush=True)
if __name__=='__main__':
    need(len(sys.argv)==2,'usage: verify or output directory')
    if sys.argv[1]=='verify':verify_prior()
    else:run(sys.argv[1])

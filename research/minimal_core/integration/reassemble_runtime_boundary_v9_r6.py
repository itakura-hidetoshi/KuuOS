"""R6: carry R5 read boundaries across actual R52 and adaptive worker restarts.

Only trusted disposable research fixtures perform stopped configuration,
boot, stop, exact-prefix recovery and observed idle group-death recovery.
The R5 view/record identifiers are never converted to genuine read roots.
Retain R42-R56, including the separate certified v8 R3 launch-port scope.
"""
import json,sys,tempfile,os,signal,time
from pathlib import Path
from . import reassemble_read_boundary_v9_r5_independent as prior
from research.minimal_core.memoryos.inputs import CORE,HERE as MEM,blob,h,seal,need,read_members
from .reassembly_frontier import git

PRE=CORE/'evidence/integration/reassembly-v9-r5-read-boundary-independent'
SAVED='f0d8e551020a98d900547f53b44f9334022f764b'
SAVED_TREE='1ec46d598796db9a52d7b42a8273f8378ff80bda'
TESTED='aa545dffd96ef555b0ec6c2da5e79954ee02176d'
TESTED_TREE='a3baa84fbebe013779d315fb08d585900f5fa17d'
RECEIPT='8aa40c972c9706c0eb060bb9d75188fae695b695'
RESULT='cde4ca54b55ec3276cedc8903737f5bbf37454233410c8a76e50935a83ae38a5'
V8=MEM/'evidence/adaptive-v8-r3-independent'
V8_RECEIPT='56e86bf4ac08fd1cad42c2da9b38d404fe2e718c'
V8_RESULT='677e8b07a782d8e70c615882de13d0c386178789366afdbce3795eed733fb1a8'
STATUS='SCOPED_REASSEMBLY_V9_R6_RUNTIME_BOUNDARY_PASS'
PINS={
 'integration/reassemble_read_boundary_v9_r5_independent.py':'a14123756bddd48162ffaabb55bc00bb71297570',
 'r43/test_grave_transfer.py':'c22a285b1533363ea10bffb1397bd77ff8ae3ccc',
 'evidence/r43/independent-ci-47621935386-job-145994748481.json':'d05a183e03b2ac45aefc4754d3315f7c0c26c515',
 'memoryos/hierarchical_worker.py':'50851ee6d41779c59f3c8ad7a9473c95fd304ff4',
 'memoryos/hierarchical_planner.py':'d0905cc087f5abcda78122ba375bf2381f9e6777',
 'memoryos/indexed_worker.py':'2223797a6567536993b62b44e8fa34385b243612',
 'memoryos/successor_port.py':'4eefa0c914d76cfded636563b0ae8830a7f225de',
 'memoryos/verify_successor_v8_r3.py':'3ca912ed0202c3d68358e3071d611eacd986c306',
 'memoryos/verify_successor_v8_r3_independent.py':'d46605d7339c2ed4f2d5c4603b7a80872c0a3b6f',
}
def read(p):return json.loads(Path(p).read_bytes())
def write(p,v):prior.write(p,v)
def digest(v):return h(seal(v))
def verify_prior():
    for rel,pin in PINS.items():
        p=CORE/rel;need(p.is_file() and not p.is_symlink() and blob(p)==pin,'fixed_source:'+rel)
    need(git('rev-parse',SAVED+'^').decode().strip()==TESTED and git('rev-parse',SAVED+'^{tree}').decode().strip()==SAVED_TREE and git('rev-parse',TESTED+'^{tree}').decode().strip()==TESTED_TREE,'R5_independent_fixed_trees')
    need(blob(PRE/'receipt.json')==RECEIPT,'R5_independent_receipt')
    r=read(PRE/'receipt.json');actual=prior.inventory(PRE);actual.pop('receipt.json')
    need(len(actual)==9 and actual==r['files'] and actual['result.json']==RESULT,'R5_independent_nine_files')
    need(r['tested_head']==TESTED and r['run_id']=='47812083205' and r['status']==prior.STATUS and r['deterministic_files']==5 and r['normal_optimized_sandbox_equal'] is True,'R5_independent_scope')
    need(all(v is False for k,v in r.items() if k.startswith('original_') or k in ('full_integration','production_authority','execution_permission','lean_executed')),'R5_limits')
    s=prior.verify_prior()
    need(all(actual[k]==v for k,v in s['files'].items() if k!='preflight.log'),'R5_five_common_bytes')
    relation=prior.reconcile(PRE,prior.source_oracle())
    need(relation==r['relation']==read(PRE/'structural-reconciliation.json'),'R5_independent_relation')
    inv=read(CORE/'integration/r1-r56-reassembly-inventory-20261206.json')
    stages=inv['stages'][41:56];need([x['stage'] for x in stages]==list(range(42,57)),'R42_R56_domain')
    for x in stages:
        p=x['primary_source'];need(x['allow_omit'] is False and x['integrated'] is False and blob(CORE.parents[1]/p['path'])==p['blob'],'original_stage:'+str(x['stage']))
    need(blob(V8/'receipt.json')==V8_RECEIPT,'V8_R3_independent_receipt')
    v=read(V8/'receipt.json');files=prior.inventory(V8);files.pop('receipt.json')
    need(len(files)==153 and files==v['files'] and files['result.json']==V8_RESULT,'V8_R3_all_153_files')
    need(v['status']=='SCOPED_ADAPTIVE_V8_R3_INDEPENDENT_PASS' and v['run_id']=='47786513513' and v['actual_workers']==21 and v['actual_outer_generations']==5 and v['recovery_generations']==[1,3,4] and v['unlaunched_reservations']==[2] and v['retained_cost_objections']==12,'V8_R3_scope')
    need(all(v[k] is True for k in ('pending_request_recovery_blocked','raw_host_obstruction','withheld_reply_fixture','old_credential_revoked')) and all(v[k] is False for k in ('actual_inflight_death_recovered','global_old_route_revocation','operational_successor_authorized','production_authority','execution_permission','full_integration','lean_executed')),'V8_R3_limits')
    print('PASS R5 nine independent files, five common outputs, 15 original execution-stage sources, V8 R3 153 files',flush=True)
    return dict(r5_relation=relation,v8_retained_files=153,v8_workers=21,v8_actual_generations=[1,3,4],v8_unlaunched=[2],pending_request_recovery_blocked=True,raw_host_obstruction=True,retained_cost_objections=12)

def run(out):
    fixed=verify_prior();out=Path(out);out.mkdir(parents=True,exist_ok=False)
    from research.minimal_core.memoryos import hierarchical_worker as hw,verify_selective as v1
    from common_service import AuthenticatedArchive,GraveArchive,TIP,domain_for,confirm,MODES
    from recovery_service import RecoveryLog,live_group
    from restart_service import root
    from test_scoped_selector import capture,value_image
    sys.path.insert(0,str(CORE/'r43'))
    import test_grave_transfer
    r52=hw.r52
    stages=read(PRE/'read-boundary-stages.json');refs=read(PRE/'binding-root-relations.json')
    real=tuple(sorted(read(PRE/'r33-original-regressions.json')['bindings']))
    synthetic=tuple('r32-binding/'+r['record_sha256'] for r in refs);keys=real+synthetic
    need(len(real)==25 and len(synthetic)==len(set(synthetic))==920 and not set(real)&set(synthetic),'request_domain')
    b,pin,pins,inv=v1.inputs()
    def reject(fn,why):
        x=capture(fn);need(x[0]=='error' and why in x[-1],'wrong_refusal:'+why+':'+str(x[:2]))
        return list(x)
    def cleanup(w):
        if w is None:return
        if w.process.is_alive():
            if w.confirmed and w.pgid==w.process.pid and w.pgid!=os.getpgrp() and live_group(w.pgid):
                os.killpg(w.pgid,signal.SIGKILL)
            else:w.process.kill()
            w.process.join(10)
        w.disconnect()
    def idle_death(owner):
        w=owner.worker
        need(w is not None and w.confirmed and w.pgid==w.process.pid and w.pgid!=os.getpgrp() and w.process.is_alive(),'owned_idle_fixture')
        os.killpg(w.pgid,signal.SIGKILL);w.process.join(10)
        end=time.monotonic()+10
        while live_group(w.pgid) and time.monotonic()<end:time.sleep(.05)
        need(not live_group(w.pgid),'fixture_group_not_drained')
        return owner.recover_dead()
    with tempfile.TemporaryDirectory(prefix='r6-runtime-fixture-') as t:
        t=Path(t);r23=v1.make_directory(t/'r23',b,pin,pins,inv)
        need({k:h(v) for k,v in read_members(r23).items()}==pins,'R23_exact_members')
        repo=CORE.parents[1];r21=MEM/'data/r21';r42=MEM/'data/r42/normal-archive';inputs=(repo,r21,r23,r42)
        auth=AuthenticatedArchive(repo,r21,r23);archive=auth.archive;domain=domain_for(archive)
        grave=GraveArchive.load(r42);profile,probe=grave.verify(repo,TIP);profile=profile['sha256']
        need(len(probe)==58 and tuple(sorted(archive.inventory()))==real,'original_grave_and_roots')
        r43=test_grave_transfer.run(*inputs)
        receipt=read(CORE/'evidence/r43/independent-ci-47621935386-job-145994748481.json')
        need(receipt['status']=='R43_INDEPENDENT_MATCH_SCOPED_ONLY' and receipt['independent']['conclusion']=='success' and h(seal(r43)+b'\n')==receipt['result']['result_sha256'],'original_R43_exact_result')
        need(r43['transported_cases']==58 and r43['captured_endpoints_refused']==13 and r43['total_trust_reset_counterexample'] is True and r43['production_authority'] is False,'R43_limits')
        write(out/'r43-regression.json',r43)
        def scan(port,ready,stage):
            q=ready['state'];want=tuple(stage['archive_accepted'])
            need(q['contexts']==stage['contexts'] and q['revoked']==stage['revoked'] and ready['execution_permission'] is False and ready['terminal_bytes_unchanged'] is True,'actual_stopped_scope')
            now=port.call('immediate',keys)
            bundle,bad,reads,readbad=now
            need(tuple(k for k,_ in bundle.entries)==tuple(k for k,_ in reads)==want and readbad==(),'actual_read_partition')
            need(all(not e.authority for _,e in bundle.entries) and all(raw==archive.restore(k) for k,raw in reads),'actual_root_bytes')
            need(len(bad)==len(keys)-len(want) and {k for k,_,_ in bad}==set(keys)-set(want),'actual_refusal_partition')
            syn=[x for x in bad if x[0] in synthetic]
            need(syn==[(k,'Missing','NO_DATA:unbound_object') for k in synthetic] and digest(syn)==stage['synthetic_refusal_digest'],'actual_wire_synthetic_refusals')
            need(port.call('batch_validate',keys)==(bundle,bad) and port.call('batch_read',bundle)==(reads,readbad),'actual_wire_contracts')
            k='r18-initial/memorial';need(k in want,'safe_fixture_key')
            ev=port.call('scalar_validate',k);need(port.call('scalar_read',k,ev)==archive.restore(k) and not ev.inner.inner.inner.authority,'actual_scalar_bytes')
            badscalar=reject(lambda:port.call('scalar_validate',synthetic[0]),'NO_DATA:unbound_object')
            badevidence=reject(lambda:port.call('scalar_read',k,None),'stale_coordinator_evidence')
            empty=port.call('immediate',());need(not empty[0].entries and not any(empty[1:]),'empty_wire')
            return bundle,dict(name=stage['name'],scope=dict(bundle=value_image(bundle.scope),contexts=q['contexts'],revoked=q['revoked']),archive_accepted=list(want),archive_read=len(want),synthetic_refusals=len(syn),synthetic_refusal_digest=digest(syn),readout=value_image(now),readout_sha256=digest(value_image(now)),scalar_refusal=badscalar,evidence_refusal=badevidence,authority=False)
        def trajectory(kind):
            raw=root(domain,profile)+b'\n';top=h(raw.splitlines()[-1])
            log=RecoveryLog(t/(kind+'.jsonl'),domain,profile,raw,top)
            diag=out/'diagnostics'/kind
            owner=r52.CommonOwner(inputs,log,'direct') if kind=='original' else hw.CommonOwner(inputs,log,'direct',diag)
            observations=[];faults=[];last_port=None;last_bundle=None;first=None;death=None;prefix_recovered=False
            try:
                for i,stage in enumerate(stages):
                    if i in (1,2):owner.configure(stage['contexts'],stage['revoked'])
                    if i==3:
                        before,_=log.checked()
                        data=dict(contexts=stage['contexts'],revoked=stage['revoked'])
                        faults.append(dict(name='interrupted_append',result=reject(lambda:log.append('configure',data,fixture_cut=7),'injected_append_interruption')))
                        intent=log.pending
                        faults.append(dict(name='pending_start',result=reject(owner.start,'pending_transcript_append')))
                        need(log.recover()==intent.tip and log.checked()[0]==before+intent.suffix,'exact_prefix_recovery')
                        prefix_recovered=True
                    port,ready=owner.start()
                    if i==0:first=log.checked()[0]
                    if last_port is not None:
                        faults.append(dict(name='closed_old_port:'+str(i),result=reject(lambda:last_port.call('immediate',real),'worker_unavailable')))
                        faults.append(dict(name='stale_bundle:'+str(i),result=reject(lambda:port.call('batch_read',last_bundle),'stale_coordinator_evidence')))
                    bundle,scanresult=scan(port,ready,stage)
                    faults.append(dict(name='overlapping_start:'+str(i),result=reject(owner.start,'worker_still_selected')))
                    faults.append(dict(name='live_death:'+str(i),result=reject(owner.recover_dead,'worker_death_unconfirmed')))
                    faults.append(dict(name='live_configure:'+str(i),result=reject(lambda:owner.configure(stage['contexts'],stage['revoked']),'worker_still_selected')))
                    if i==2:
                        death=idle_death(owner)
                        need(death['incarnation']==3 and death['group_nonrunning'] is True and death['ready_observed'] is True and death['exitcode']==-signal.SIGKILL,'idle_death_evidence')
                        closed=dict(kind='observed_idle_death',record=death)
                    else:
                        need(owner.stop()==ready,'actual_stop_report')
                        closed=dict(kind='normal_stop',report_sha256=digest(ready))
                    observations.append(dict(incarnation=i+1,ready=ready,scan=scanresult,closed=closed))
                    last_port,last_bundle=port,bundle
                need(prefix_recovered and death is not None and len({x['ready']['state']['term'] for x in observations})==5,'distinct_runtime_terms')
                final=log.checked()[0]
                (out/(kind+'-transcript.jsonl')).write_bytes(final)
                write(out/(kind+'-trajectory.json'),dict(observations=observations,faults=faults,prefix_recovered=prefix_recovered,death=death))
                if kind=='adaptive':
                    for i,x in enumerate(observations,1):
                        d=diag/str(i);boot=read(d/'boot.json');sel=boot['selection']
                        need(boot['authority'] is False and boot['ready_sha256']==digest(x['ready']) and sel['legacy_archive_collected'] is True and sel['cache_authority'] is False and sel['accepted']==x['scan']['archive_accepted'],'adaptive_boot_selection')
                        plan=read(d/'hierarchy.json')
                        need(plan['authority'] is False and plan['after_planning']=={'trace_payload_bytes':0,'atlas_payload_bytes':0},'retired_planning')
                        if i==3:need(not (d/'stop.json').exists(),'no_fabricated_stop')
                        else:
                            stop=read(d/'stop.json')
                            need(stop['authority'] is False and stop['ready_sha256']==boot['ready_sha256'] and stop['stats']['resident_bytes']<=sel['choice']['budget'],'adaptive_resident_bound')
                return observations,faults,final,first
            finally:
                if owner.worker is not None:cleanup(owner.worker)
        original=trajectory('original');adaptive=trajectory('adaptive')
        need(original==adaptive,'R52_adaptive_trajectory_exact')
        first=original[3];top=h(first.splitlines()[-1])
        modes=[]
        for mode in MODES:
            if mode=='direct':continue
            d=out/'diagnostics'/'extra-modes'/mode;d.mkdir(parents=True,exist_ok=False)
            a=z=None
            try:
                a=r52.CommonWorker(inputs,first,top,mode);x=confirm(a,domain,profile,first,top,mode)
                _,ar=scan(a.read,x,stages[0]);need(a.stop()==x and not live_group(a.pgid),'extra_original_stop');a=None
                z=hw.CommonWorker(inputs,first,top,mode,'indexed',d);y=confirm(z,domain,profile,first,top,mode)
                _,zr=scan(z.read,y,stages[0]);need(x==y and ar==zr and z.stop()==y and not live_group(z.pgid),'extra_mode_equivalence');z=None
                boot=read(d/'boot.json');stop=read(d/'stop.json');sel=boot['selection']
                need(sel['accepted']==zr['archive_accepted'] and sel['legacy_archive_collected'] is True and sel['cache_authority'] is False and stop['authority'] is False and stop['stats']['resident_bytes']<=sel['choice']['budget'],'extra_mode_resident_bound')
                modes.append(dict(mode=mode,ready=x,scan=ar,adaptive_exact=True))
            finally:
                if a is not None:cleanup(a)
                if z is not None:cleanup(z)
        write(out/'extra-mode-comparisons.json',modes)
        need([x['scan']['archive_read'] for x in original[0]]==[25,17,15,17,17] and len(modes)==3,'five_scope_four_boot_routes')
        need({k:h(v) for k,v in read_members(r23).items()}==pins,'R23_original_bytes_preserved')
        result=dict(status=STATUS,r5_relation=fixed['r5_relation'],stages=5,trajectory_worker_pairs=5,extra_boot_mode_pairs=3,actual_workers=16,boot_modes=list(MODES),archive_reads=[25,17,15,17,17],synthetic_refusals_immediate_per_representation=920*8,synthetic_refusals_immediate_all_workers=920*16,synthetic_refusals_batch_validate_all_workers=920*16,normal_stops=14,observed_idle_deaths=2,exact_interrupted_append_recoveries=2,r43_transported_cases=58,r43_captured_endpoint_refusals=13,original_and_adaptive_exact=True,original_sources_preserved=True,retained_v8=fixed,r5_live_coordinator_transfer_not_replayed_as_live=True,r55_r56_new_launch_path_reexecuted=False,actual_inflight_death_recovered=False,global_old_route_revocation=False,operational_successor_authorized=False,original_R33_R1_recovered=False,original_R33_R2_certified=False,original_r24_r25_authentication=False,full_integration=False,production_authority=False,execution_permission=False,lean_executed=False,scope='five R5 observed policy scopes across original R52 and certified hierarchical worker bounded read IPC, actual stopped restart and idle recovery, original R43 finite regression; V8 R3 launch scope retained and rehashed, no new launch authority or full integration')
        write(out/'result.json',result)
        print(STATUS,flush=True)
    verify_prior()
if __name__=='__main__':
    if len(sys.argv)!=2:raise ValueError('usage: verify or output directory')
    if sys.argv[1]=='verify':verify_prior()
    else:run(Path(sys.argv[1]))

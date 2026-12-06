"""R48 paired isolated replay and compact bootstrap on actual R47 history."""
from pathlib import Path
import json,sys,tempfile
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'r48'))
from compact_boot import (certified_inputs,images_for,ReplayWorker,CompactOwner,
    confirm,install_unpublished_history,bootstrap,derive,TIP,need,seal,sha)
from terminal_read import AuthenticatedArchive,provision_research_copy,NEW_LABELS
from monotone_read import domain_for,Projection
from coordinator_transfer import CoordinatorFence
from recovery_service import RecoveryLog,live_group,verify_log
from grave_transfer import GraveArchive
from test_scoped_selector import capture,probe
from test_grave_transfer import reterm
from test_historical_image import run as prior_run

RESULT='808ad02409889d72f957a2e22c578d3b665b9b3c8ed3224a617c553437f0c123'

def run(repo,r21,r23,r42,r45,r46,r47,out):
    auth=AuthenticatedArchive(repo,r21,r23);a=auth.archive;domain=domain_for(a)
    archive=GraveArchive.load(r42);profile,archived_probe=archive.verify(repo,TIP);profile=profile['sha256']
    data,prior_obs,image=certified_inputs(repo,r47,auth,domain,profile)
    raw=data['continuation.jsonl'];oldtip=prior_obs['transcript_tip']
    keys=tuple(sorted(a.inventory()));checks=[];refusals=[];comparisons=[]
    def ok(n,v):need(v,'test:'+n);checks.append(n)
    def deny(n,fn,why):
        v=capture(fn);need(v[0]=='error' and why in v[2],'wrong_refusal:'+n+':'+str(v[:3]));refusals.append(n)
    def scan(read,ready):
        v=read.call('immediate',keys);q=ready['state']
        blocked=a.codec.affected(a.graph(),q['revoked'])
        expected=tuple(k for k in keys if a.binding(k).origin not in blocked and
                       q['contexts'][k.split('/')[0]] in ('all',k.split('/')[1]))
        need(tuple(k for k,_ in v[2])==expected and len(v[1])==25-len(expected) and not v[3],'oracle_partition')
        need(all(b==a.restore(k) for k,b in v[2]) and all(not e.authority for _,e in v[0].entries),'root_binding')
        return v
    def without_counts(ready):return {k:v for k,v in ready.items() if k!='counts'}
    with tempfile.TemporaryDirectory(prefix='r48-fixture-') as tmp:
        tmp=Path(tmp)
        prior=prior_run(repo,r21,r23,r42,r45,r46,tmp/'prior')
        ok('R47_exact_replay_and_four_outputs',sha(seal(prior)+b'\n')==RESULT and
           all((tmp/'prior'/n).read_bytes()==b for n,b in data.items()))
        ok('actual_R47_generation_ten',len(raw.splitlines())==15 and prior_obs['incarnations']==10)
        inputs=(repo,r21,r23,r42)
        log=RecoveryLog(tmp/'next.jsonl',domain,profile,raw,oldtip)
        finalrow=log.prepare('boot',dict(incarnation=11))
        next_raw=raw+finalrow.suffix
        next_tip=finalrow.tip
        # Only pinned prefix observations are used for the shadow fixtures.
        # Sequential fresh processes; do not publish their ports outside
        # this experiment or treat them as new historical observations.
        lines=raw.splitlines()
        for prefix,n in [(2,1),(5,3),(7,4),(9,5),(16,11)]:
            t=b''.join(row+b'\n' for row in lines[:prefix]) if n!=11 else next_raw
            tip=sha(t.splitlines()[-1]) if n!=11 else next_tip
            results=[]
            for mode in ('full','compact'):
                w=ReplayWorker(inputs,t,tip,mode)
                try:
                    ready=confirm(w,domain,profile,t,tip,mode)
                    v=scan(w.read,ready)
                    if n==1:
                        need(probe(w.read.call,keys,a)==reterm(archived_probe,
                             archived_probe[0]['result'][1]['term'],ready['state']['term']),'probe58')
                    results.append((ready,v))
                    need(w.stop()==ready and not live_group(w.pgid),'shadow_stop')
                finally:
                    if w.process.is_alive():w.process.kill();w.process.join(10)
                    w.disconnect()
            l,lv=results[0];rr,rv=results[1]
            need(without_counts(l)==without_counts(rr) and lv==rv,'shadow_identity')
            comparisons.append(dict(incarnation=n,allowed=len(lv[2]),held=len(lv[1]),
                full=l['counts'],compact=rr['counts'],term=l['state']['term'],
                checkpoint=l['state']['checkpoint'],term_rows=len(l['term_records']),
                images=l['image_sha256'],policy_rows=len(l['policy_history'])))
        ok('five_shadow_states_exact',len(comparisons)==5 and [v['allowed'] for v in comparisons]==[25,17,15,3,0])
        ok('real_historical_handover_calls_reduced',all(v['full']['handovers']==v['incarnation']+1 and
           v['compact']['handovers']==2 and v['full']['policy_updates']==v['compact']['policy_updates'] and
           v['full']['projection_syncs']==v['compact']['projection_syncs'] for v in comparisons))
        ok('all_historical_transfer_images_preserved',all(len(v['images'])==v['term_rows'] for v in comparisons))
        deny('missing_retained_tip',lambda:verify_log(next_raw,domain,profile,None),'retained_restart_tip')
        deny('rolled_back_transcript',lambda:verify_log(raw,domain,profile,next_tip),'restart_tip_mismatch')
        deny('wrong_profile',lambda:derive(domain,'0'*64,next_raw,next_tip),'restart_domain')
        # Test actual live overlap, not just hash agreement. A fresh
        # genesis group cannot install a historical revoked policy image.
        paths={k:provision_research_copy(tmp/(k+'.sqlite'),auth.records[k]) for k in NEW_LABELS}
        p=Projection.provision(tmp/'overlap.sqlite',domain)
        with CoordinatorFence(domain) as f:
            from grave_transfer import activate
            c=f.controller();term,state=c.checkpoint()
            c,_=activate(repo,archive,TIP,auth,paths,p,c,term,state)
            before=c.checkpoint();records=list(f.records)
            deny('derived_history_not_live_overlap',lambda:install_unpublished_history(f,c,p,domain,profile,raw,oldtip),'historical_live_overlap')
            ok('failed_install_no_fence_change',before==c.checkpoint() and records==f.records)
        # Actual continuation from certified incarnation ten. Owner
        # retains the old trusted tip and exact last observation.
        owner=CompactOwner(inputs,log);owner.last=prior_obs
        reader,ready=owner.start()
        try:
            ok('actual_continuation_exact',log.path.read_bytes()==next_raw and
                ready['incarnations']==11 and ready['state']['term']==comparisons[-1]['term'] and
                ready['term_records'][:len(prior_obs['term_records'])]==prior_obs['term_records'])
            v=scan(reader,ready)
            ok('all_25_revocations_retained',not v[2] and len(v[1])==25 and
                ready['policy_history']==prior_obs['policy_history'])
            deny('reader_no_bootstrap',lambda:reader._channel.request('bootstrap',[]),'read_operation_not_allowed')
            deny('admin_no_install',lambda:owner.worker.admin.request('install',[]),'stopped_policy_only')
            deny('historical_view_not_authority',lambda:reader.call('batch_read',prior_obs),'bundle_schema')
            deny('overlapping_start',owner.start,'worker_still_selected')
            old_bundle=v[0]
        finally:need(owner.stop()==ready,'actual_stop')
        deny('closed_port',lambda:reader.call('immediate',keys),'worker_unavailable')
        # Real subsequent boot, same policy, different term. Old bundle
        # must fail despite identical current admissibility.
        reader,second=owner.start()
        try:
            deny('old_bundle_after_compact_restart',lambda:reader.call('batch_read',old_bundle),'stale_coordinator_evidence')
            ok('new_term_same_policy',second['incarnations']==12 and second['state']['checkpoint']==ready['state']['checkpoint']
               and second['state']['term']!=ready['state']['term'] and not scan(reader,second)[2])
        finally:need(owner.stop()==second,'second_stop')
        ok('original_sources_and_reservation_preserved',certified_inputs(repo,r47,auth,domain,profile)[0]==data and
           image.session().m['reservation_only']==[8] and len(log.path.read_bytes().splitlines())==17)
        files={'comparisons.json':seal(comparisons)+b'\n','continuation.jsonl':log.path.read_bytes(),
               'continuation-observation.json':seal([ready,second])+b'\n'}
        out.mkdir(parents=True,exist_ok=True)
        for name,b in files.items():(out/name).write_bytes(b)
    return dict(status='R48_SCOPED_COMPACT_BOOT_PASS',prior_r47_exact=True,roots=25,histories=7,journal_rows=92,
        causal_nodes=99,comparison_incarnations=[v['incarnation'] for v in comparisons],
        allowed=[v['allowed'] for v in comparisons],full_handovers=[v['full']['handovers'] for v in comparisons],
        compact_handovers=[v['compact']['handovers'] for v in comparisons],
        policy_updates=[v['full']['policy_updates'] for v in comparisons],
        actual_continuation_incarnations=[11,12],actual_continuation_handovers=[ready['counts']['handovers'],second['counts']['handovers']],
        checks=checks,rejections=refusals,output_member_sha256={n:sha(b) for n,b in files.items()},
        historical_records_reconstructed=True,all_transfer_images_preserved=True,
        live_policy_replay_preserved=True,current_handover_executed=True,unpublished_bootstrap_only=True,
        reservation_only=[8],total_trust_reset_counterexample=prior['prior_obstructions_preserved'],
        new_trust_layer=False,production_authority=False,execution_permission=False,
        all_input_refinement=False,formal_python_refinement=False,lean_executed=False,source_retirement=False)
if __name__=='__main__':
    print(seal(run(*map(Path,sys.argv[1:9]))).decode())

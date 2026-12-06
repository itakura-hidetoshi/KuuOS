"""R49 batch policy initialization versus unchanged R48 sequential bootstrap."""
from pathlib import Path
import json,sys,tempfile
from batch_boot import (certified_inputs,apply_unpublished_policy_batch,BatchWorker,BatchOwner,
    confirm,images_for,TIP,need,seal,sha)
from terminal_read import AuthenticatedArchive,provision_research_copy,NEW_LABELS
from monotone_read import domain_for,Projection
from coordinator_transfer import CoordinatorFence,CoordinatorRead
from recovery_service import RecoveryLog,live_group,verify_log
from grave_transfer import GraveArchive,activate
from test_scoped_selector import capture,probe
from test_grave_transfer import reterm
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'r48_r2'))
from test_compact_boot import run as prior_run

RESULT='61e8d2e09886d48eb5d3e19ec29c645d11b3ac493742a2264c2a0e4c6cdcc2af'

def run(repo,r21,r23,r42,r45,r46,r47,r48,out):
    auth=AuthenticatedArchive(repo,r21,r23);a=auth.archive;domain=domain_for(a)
    archive=GraveArchive.load(r42);profile,archived_probe=archive.verify(repo,TIP);profile=profile['sha256']
    data,last=certified_inputs(repo,r48,domain,profile)
    raw=data['continuation.jsonl'];tip=last['transcript_tip'];keys=tuple(sorted(a.inventory()))
    checks=[];rejections=[];comparisons=[];cuts=[]
    def ok(n,v):need(v,'test:'+n);checks.append(n)
    def deny(n,fn,why):
        v=capture(fn);need(v[0]=='error' and why in v[2],'wrong_refusal:'+n+':'+str(v[:3]));rejections.append(n)
    def scan(read,ready):
        v=read.call('immediate',keys);q=ready['state'];blocked=a.codec.affected(a.graph(),q['revoked'])
        expected=tuple(k for k in keys if a.binding(k).origin not in blocked and
                       q['contexts'][k.split('/')[0]] in ('all',k.split('/')[1]))
        need(tuple(k for k,_ in v[2])==expected and len(v[1])==25-len(expected) and not v[3],'oracle_partition')
        need(all(b==a.restore(k) for k,b in v[2]) and all(not e.authority for _,e in v[0].entries),'root_binding')
        return v
    with tempfile.TemporaryDirectory(prefix='r49-fixture-') as tmp:
        tmp=Path(tmp)
        prior=prior_run(repo,r21,r23,r42,r45,r46,r47,tmp/'prior')
        ok('R48_exact_replay_and_three_outputs',sha(seal(prior)+b'\n')==RESULT and
           all((tmp/'prior'/n).read_bytes()==b for n,b in data.items()))
        ok('actual_R48_generation_twelve',len(raw.splitlines())==17 and last['incarnations']==12)
        inputs=(repo,r21,r23,r42)
        log=RecoveryLog(tmp/'next.jsonl',domain,profile,raw,tip)
        reserve=log.prepare('boot',dict(incarnation=13));next_raw=raw+reserve.suffix
        lines=raw.splitlines()
        for prefix,n in [(2,1),(5,3),(7,4),(9,5),(18,13)]:
            t=b''.join(row+b'\n' for row in lines[:prefix]) if n!=13 else next_raw
            h=sha(t.splitlines()[-1]);results=[]
            for mode in ('sequential','batch'):
                w=BatchWorker(inputs,t,h,mode)
                try:
                    ready=confirm(w,domain,profile,t,h,mode);v=scan(w.read,ready)
                    if n==1:
                        need(probe(w.read.call,keys,a)==reterm(archived_probe,
                             archived_probe[0]['result'][1]['term'],ready['state']['term']),'probe58')
                    results.append((ready,v))
                    need(w.stop()==ready and not live_group(w.pgid),'shadow_stop')
                finally:
                    if w.process.is_alive():w.process.kill();w.process.join(10)
                    w.disconnect()
            l,lv=results[0];rr,rv=results[1]
            need({k:v for k,v in l.items() if k!='counts'}=={k:v for k,v in rr.items() if k!='counts'} and lv==rv,'shadow_identity')
            comparisons.append(dict(incarnation=n,allowed=len(lv[2]),held=len(lv[1]),
                sequential=l['counts'],batch=rr['counts'],term=l['state']['term'],
                checkpoint=l['state']['checkpoint'],term_rows=len(l['term_records']),
                policy_rows=len(l['policy_history']),images=l['image_sha256']))
        ok('five_shadow_states_exact',len(comparisons)==5 and [v['allowed'] for v in comparisons]==[25,17,15,3,0])
        ok('all_real_witness_updates_preserved',all(v['sequential']['witness_updates']==v['batch']['witness_updates']==3*(v['policy_rows']-1)
           and v['sequential']['handovers']==v['batch']['handovers']==2 for v in comparisons))
        ok('intermediate_group_and_projection_rounds_reduced',all(v['sequential']['group_updates']==v['sequential']['projection_syncs']==v['policy_rows']-1
           and v['batch']['group_updates']==0 and v['batch']['projection_syncs']==int(v['policy_rows']>1) for v in comparisons))
        paths={k:provision_research_copy(tmp/(k+'.sqlite'),auth.records[k]) for k in NEW_LABELS}
        def fresh(label):
            f=CoordinatorFence(domain);p=Projection.provision(tmp/(label+'.sqlite'),domain)
            c=f.controller();te,st=c.checkpoint()
            c,_=activate(repo,archive,TIP,auth,paths,p,c,te,st)
            return f,p,c
        # Inject all twelve actual witness append interruption positions.
        # No subsequent read or ordinary single-step recovery is allowed.
        expected=images_for(domain,profile,raw,tip)[0]
        for cut in range(1,13):
            f,p,c=fresh('cut-'+str(cut))
            with f:
                before=c.checkpoint()
                v=capture(lambda:apply_unpublished_policy_batch(f,c,p,domain,profile,raw,tip,fixture_interrupt_after=cut))
                need(v==('error','Held','HOLD:injected_batch_interruption'),'interruption')
                g=f._group
                with g._pins() as histories:
                    lengths=[len(histories[k])-1 for k in sorted(histories)]
                    need(sum(lengths)==cut and all([json.loads(x) for x in histories[k]]==expected['policy_history'][:len(histories[k])] for k in histories),'partial_exact_prefixes')
                with p.tx() as db:need(p.rows(db)==(domain.genesis(),),'partial_projection_unchanged')
                need(g.history==(domain.genesis(),) and g.pending is not None,'pending_retained')
                need(capture(c.checkpoint)==('error','Held','HOLD:pending_witness_update'),'partial_read_hold')
                need(capture(lambda:CoordinatorRead(auth,paths,p,c).revalidate(keys[0]))==('error','Held','HOLD:pending_witness_update'),'partial_root_hold')
                v=capture(c.recover)
                need(v[0]=='error' and 'pending_chain' in v[2],'no_single_step_recovery')
                need(f.tip==before[0],'partial_term_unchanged')
                cuts.append(dict(cut=cut,witness_updates=lengths,ordinary_recovery='REFUSED',read='HOLD'))
            need(not f._group.members,'discarded_unpublished_group')
        ok('all_twelve_partial_batches_hold_and_discard',len(cuts)==12)
        f,p,c=fresh('negative')
        with f:
            before=c.checkpoint()
            deny('missing_tip',lambda:apply_unpublished_policy_batch(f,c,p,domain,profile,raw,None),'retained_restart_tip')
            deny('wrong_tip',lambda:apply_unpublished_policy_batch(f,c,p,domain,profile,raw,'0'*64),'restart_tip_mismatch')
            deny('wrong_profile',lambda:apply_unpublished_policy_batch(f,c,p,domain,'0'*64,raw,tip),'restart_domain')
            deny('invalid_cut',lambda:apply_unpublished_policy_batch(f,c,p,domain,profile,raw,tip,fixture_interrupt_after=0),'batch_cut')
            ok('preflight_refusals_no_change',c.checkpoint()==before)
            need(apply_unpublished_policy_batch(f,c,p,domain,profile,raw,tip)==12,'batch_actual')
            deny('cannot_reapply_to_non_genesis',lambda:apply_unpublished_policy_batch(f,c,p,domain,profile,raw,tip),'batch_genesis_group')
            with c.reader.pin() as h:
                need([json.loads(x) for x in h]==expected['policy_history'],'exact_final_policy')
                with p.tx() as db:p.exact(db,h)
            ok('complete_history_and_projection_exact',True)
        owner=BatchOwner(inputs,log);owner.last=last
        read,ready=owner.start()
        try:
            v=scan(read,ready)
            ok('actual_generation_thirteen',log.path.read_bytes()==next_raw and ready['incarnations']==13 and
               ready['policy_history']==last['policy_history'] and ready['term_records'][:len(last['term_records'])]==last['term_records'] and
               ready['counts']==dict(handovers=2,group_updates=0,witness_updates=12,projection_syncs=1) and not v[2])
            deny('reader_no_batch_install',lambda:read._channel.request('install',[]),'read_operation_not_allowed')
            deny('admin_no_batch_update',lambda:owner.worker.admin.request('configure',{}),'stopped_policy_only')
            deny('overlapping_start',owner.start,'worker_still_selected')
            old_bundle=v[0]
        finally:need(owner.stop()==ready,'first_stop')
        deny('closed_port',lambda:read.call('immediate',keys),'worker_unavailable')
        read,second=owner.start()
        try:
            deny('old_term_bundle',lambda:read.call('batch_read',old_bundle),'stale_coordinator_evidence')
            ok('same_policy_new_term',second['incarnations']==14 and second['state']['checkpoint']==ready['state']['checkpoint']
               and second['state']['term']!=ready['state']['term'] and not scan(read,second)[2])
        finally:need(owner.stop()==second,'second_stop')
        ok('source_and_exact_prefix_preserved',certified_inputs(repo,r48,domain,profile)[0]==data and
           log.path.read_bytes().startswith(raw) and len(log.path.read_bytes().splitlines())==19)
        files={'comparisons.json':seal(comparisons)+b'\n','interruption-cuts.json':seal(cuts)+b'\n',
               'continuation.jsonl':log.path.read_bytes(),'continuation-observation.json':seal([ready,second])+b'\n'}
        out.mkdir(parents=True,exist_ok=True)
        for n,b in files.items():(out/n).write_bytes(b)
    return dict(status='R49_SCOPED_BATCH_BOOT_PASS',prior_r48_exact=True,roots=25,histories=7,journal_rows=92,causal_nodes=99,
        comparison_incarnations=[v['incarnation'] for v in comparisons],allowed=[v['allowed'] for v in comparisons],
        sequential_group_updates=[v['sequential']['group_updates'] for v in comparisons],
        batch_group_updates=[v['batch']['group_updates'] for v in comparisons],
        sequential_projection_syncs=[v['sequential']['projection_syncs'] for v in comparisons],
        batch_projection_syncs=[v['batch']['projection_syncs'] for v in comparisons],
        witness_updates=[v['batch']['witness_updates'] for v in comparisons],interruption_cuts=len(cuts),
        actual_incarnations=[13,14],actual_counts=[ready['counts'],second['counts']],
        checks=checks,rejections=rejections,output_member_sha256={n:sha(b) for n,b in files.items()},
        full_witness_history_validated=True,live_witness_successors_preserved=True,
        batch_interruption_requires_discard=True,unpublished_bootstrap_only=True,
        reservation_only=[8],total_trust_reset_counterexample=prior['total_trust_reset_counterexample'],
        live_general_batch_update=False,new_trust_layer=False,production_authority=False,
        execution_permission=False,all_input_refinement=False,formal_python_refinement=False,lean_executed=False,source_retirement=False)
if __name__=='__main__':
    print(seal(run(*map(Path,sys.argv[1:10]))).decode())

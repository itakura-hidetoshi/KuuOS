"""R50 fresh read-only witnesses versus certified R49 writer replay."""
from pathlib import Path
import json,sys,tempfile
from seeded_boot import (certified_inputs,SeedWitness,install_seed_witnesses,SeedWorker,
    SeedOwner,confirm,receipt,RESULT,TIP,need,seal,sha,prior)
from terminal_read import AuthenticatedArchive,provision_research_copy,NEW_LABELS
from monotone_read import domain_for,Projection
from coordinator_transfer import CoordinatorFence,CoordinatorRead
from recovery_service import RecoveryLog,live_group,verify_log
from grave_transfer import GraveArchive,activate
from test_scoped_selector import capture,probe
from test_grave_transfer import reterm
from test_batch_boot import run as prior_run

def run(repo,r21,r23,r42,r45,r46,r47,r48,r49,out):
    auth=AuthenticatedArchive(repo,r21,r23);a=auth.archive;domain=domain_for(a)
    archive=GraveArchive.load(r42);profile,archived_probe=archive.verify(repo,TIP);profile=profile['sha256']
    data,last=certified_inputs(repo,r49,domain,profile)
    raw=data['continuation.jsonl'];tip=last['transcript_tip'];keys=tuple(sorted(a.inventory()))
    checks=[];rejections=[];comparisons=[];cuts=[];seed_receipts=[]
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
    with tempfile.TemporaryDirectory(prefix='r50-fixture-') as tmp:
        tmp=Path(tmp)
        previous=prior_run(repo,r21,r23,r42,r45,r46,r47,r48,tmp/'prior')
        ok('R49_exact_replay_and_four_outputs',sha(seal(previous)+b'\n')==RESULT and
           all((tmp/'prior'/n).read_bytes()==b for n,b in data.items()))
        ok('actual_R49_generation_fourteen',len(raw.splitlines())==19 and last['incarnations']==14)
        inputs=(repo,r21,r23,r42);log=RecoveryLog(tmp/'next.jsonl',domain,profile,raw,tip)
        reserve=log.prepare('boot',dict(incarnation=15));next_raw=raw+reserve.suffix
        lines=raw.splitlines()
        for prefix,n in [(2,1),(5,3),(7,4),(9,5),(20,15)]:
            t=b''.join(row+b'\n' for row in lines[:prefix]) if n!=15 else next_raw
            h=sha(t.splitlines()[-1]);results=[]
            for mode in ('batch','seed'):
                w=prior.BatchWorker(inputs,t,h,'batch') if mode=='batch' else SeedWorker(inputs,t,h)
                try:
                    ready=prior.confirm(w,domain,profile,t,h,'batch') if mode=='batch' else confirm(w,domain,profile,t,h)
                    v=scan(w.read,ready)
                    if n==1:
                        need(probe(w.read.call,keys,a)==reterm(archived_probe,
                             archived_probe[0]['result'][1]['term'],ready['state']['term']),'probe58')
                    results.append((ready,v));need(w.stop()==ready and not live_group(w.pgid),'shadow_stop')
                finally:
                    if w.process.is_alive():w.process.kill();w.process.join(10)
                    w.disconnect()
            l,lv=results[0];rr,rv=results[1]
            need({k:v for k,v in l.items() if k!='counts'}=={k:v for k,v in rr.items() if k!='counts'} and lv==rv,'shadow_identity')
            comparisons.append(dict(incarnation=n,allowed=len(lv[2]),held=len(lv[1]),
                batch=l['counts'],seed=rr['counts'],term=l['state']['term'],checkpoint=l['state']['checkpoint'],
                term_rows=len(l['term_records']),policy_rows=len(l['policy_history']),images=l['image_sha256']))
        ok('five_shadow_states_exact',len(comparisons)==5 and [v['allowed'] for v in comparisons]==[25,17,15,3,0])
        ok('writer_rpc_replaced_by_verified_provisioning',all(
            v['batch']['witness_updates']==3*(v['policy_rows']-1) and v['seed']['witness_updates']==0 and
            v['seed']['handovers']==v['batch']['handovers']==2 and
            v['seed']['projection_syncs']==v['batch']['projection_syncs'] for v in comparisons))
        # Actual child startup rejects a missing or stale trusted tip.
        # A self-consistent but invalid policy transition also fails.
        history,expected=receipt(domain,profile,raw,tip)
        prefix=b''.join(row+b'\n' for row in lines[:9])
        deny('child_missing_tip',lambda:SeedWitness(domain,profile,raw,None),'retained_restart_tip')
        deny('child_stale_prefix',lambda:SeedWitness(domain,profile,prefix,tip),'restart_tip_mismatch')
        deny('child_wrong_profile',lambda:SeedWitness(domain,'0'*64,raw,tip),'restart_domain')
        deny('child_noncanonical_transcript',lambda:SeedWitness(domain,profile,raw.replace(b'\n',b'\r\n'),tip),'restart_log_encoding')
        q=json.loads(history[-1])
        relaxed=seal(dict(seq=len(lines),parent=tip,kind='configure',
                          data=dict(contexts=q['contexts'],revoked=[])))
        deny('child_revocation_relaxation',lambda:SeedWitness(domain,profile,raw+relaxed+b'\n',sha(relaxed)),'revocation_relaxation')
        # An older valid prefix can still be accepted when the trusted
        # host itself supplies its old tip. Retain that obstruction.
        with SeedWitness(domain,profile,prefix,sha(lines[8])) as stale:
            with stale.reader.pin() as h:
                ok('old_tip_obstruction_retained',len(h)==4 and h!=history and
                   previous['total_trust_reset_counterexample'])
        paths={k:provision_research_copy(tmp/(k+'.sqlite'),auth.records[k]) for k in NEW_LABELS}
        def fresh(label):
            f=CoordinatorFence(domain);p=Projection.provision(tmp/(label+'.sqlite'),domain)
            c=f.controller();te,st=c.checkpoint()
            c,_=activate(repo,archive,TIP,auth,paths,p,c,te,st)
            return f,p,c
        for cut in range(1,4):
            f,p,c=fresh('cut-'+str(cut));former=tuple(f._group.members.values())
            with f:
                v=capture(lambda:install_seed_witnesses(f,c,p,domain,profile,raw,tip,fixture_interrupt_after=cut))
                need(v==('error','Held','HOLD:injected_seed_interruption'),'seed_interruption')
                need(f.closed and not f._group.members and all(not w.process.is_alive() for w in former),'closed_failed_boot')
                need(capture(c.checkpoint)==('error','Held','HOLD:inactive_coordinator'),'failed_boot_hold')
                need(capture(lambda:CoordinatorRead(auth,paths,p,c).revalidate(keys[0]))==('error','Held','HOLD:inactive_coordinator'),'failed_read_hold')
                with p.tx() as db:need(p.rows(db)==(domain.genesis(),),'failed_projection_unchanged')
                cuts.append(dict(cut=cut,old_fence_closed=True,read='HOLD',projection='GENESIS'))
        ok('all_three_candidate_interruptions_discarded',len(cuts)==3)
        # Inject a failure after a complete candidate swap but before
        # projection synchronization. No reopening of the old fence.
        f,p,c=fresh('sync-failure')
        with f:
            def fail(_):raise prior.Held('HOLD:fixture_projection_failure')
            p.synchronize=fail
            deny('projection_failure_disposes_fence',lambda:install_seed_witnesses(f,c,p,domain,profile,raw,tip),'fixture_projection_failure')
            need(f.closed and not f._group.members and capture(c.checkpoint)==('error','Held','HOLD:inactive_coordinator'),'sync_failure_closed')
        f,p,c=fresh('valid')
        with f:
            before=c.checkpoint();former=tuple(f._group.members.values())
            deny('invalid_cut',lambda:install_seed_witnesses(f,c,p,domain,profile,raw,tip,fixture_interrupt_after=0),'seed_cut')
            deny('unbound_tip',lambda:install_seed_witnesses(f,c,p,domain,profile,raw,None),'retained_restart_tip')
            ok('preflight_failures_do_not_change_fence',before==c.checkpoint())
            seed_receipts=list(install_seed_witnesses(f,c,p,domain,profile,raw,tip))
            need(seed_receipts==[(k,expected) for k in ('a','b','c')],'child_receipts')
            g=f._group
            ok('three_independently_validated_histories',len({w.process.pid for w in g.members.values()})==3 and
               all(w.process.is_alive() for w in g.members.values()) and
               all(not w.process.is_alive() for w in former))
            with g._pins() as h:need(all(v==history for v in h.values()),'child_complete_history')
            # These read-only witnesses do not accept any live policy write.
            for k,w in sorted(g.members.items()):
                deny('seed_write_'+k,lambda w=w:w.writer.advance(sha(history[-1]),q['contexts'],q['revoked']),'seed_witness_read_only')
            with c.reader.pin() as h:
                need(h==history,'final_policy')
                with p.tx() as db:p.exact(db,h)
            ok('full_projection_and_witness_bytes_exact',True)
            deny('non_genesis_reseed',lambda:install_seed_witnesses(f,c,p,domain,profile,raw,tip),'seed_genesis')
        owner=SeedOwner(inputs,log);owner.last=last
        read,ready=owner.start()
        try:
            v=scan(read,ready)
            ok('actual_generation_fifteen',log.path.read_bytes()==next_raw and ready['incarnations']==15 and
               ready['policy_history']==last['policy_history'] and ready['term_records'][:len(last['term_records'])]==last['term_records']
               and ready['counts']==dict(handovers=2,group_updates=0,witness_updates=0,projection_syncs=1) and not v[2])
            deny('reader_no_seed',lambda:read._channel.request('seed',[]),'read_operation_not_allowed')
            deny('admin_no_live_update',lambda:owner.worker.admin.request('configure',{}),'stopped_policy_only')
            deny('overlapping_start',owner.start,'worker_still_selected')
            old_bundle=v[0]
        finally:need(owner.stop()==ready,'first_stop')
        deny('closed_port',lambda:read.call('immediate',keys),'worker_unavailable')
        # Context change is permitted while stopped, cumulative revocation
        # remains. New witness validates the complete extended history.
        ctx=dict(ready['state']['contexts']);ctx['r18-initial']='memorial'
        need(ctx!=ready['state']['contexts'],'context_change')
        owner.configure(ctx,ready['state']['revoked'])
        read,second=owner.start()
        try:
            deny('old_term_bundle',lambda:read.call('batch_read',old_bundle),'stale_coordinator_evidence')
            ok('stopped_update_new_term_and_full_history',second['incarnations']==16 and
               second['policy_history'][:len(ready['policy_history'])]==ready['policy_history'] and
               len(second['policy_history'])==6 and second['state']['revoked']==ready['state']['revoked'] and
               second['state']['contexts']==ctx and second['state']['term']!=ready['state']['term'] and not scan(read,second)[2])
        finally:need(owner.stop()==second,'second_stop')
        ok('source_and_exact_prefix_preserved',certified_inputs(repo,r49,domain,profile)[0]==data and
           log.path.read_bytes().startswith(raw) and len(log.path.read_bytes().splitlines())==22)
        files={'comparisons.json':seal(comparisons)+b'\n','interruption-cuts.json':seal(cuts)+b'\n',
               'seed-receipts.json':seal(seed_receipts)+b'\n','continuation.jsonl':log.path.read_bytes(),
               'continuation-observation.json':seal([ready,second])+b'\n'}
        out.mkdir(parents=True,exist_ok=True)
        for n,b in files.items():(out/n).write_bytes(b)
    return dict(status='R50_SCOPED_VERIFIED_SEED_PASS',prior_r49_exact=True,roots=25,histories=7,journal_rows=92,causal_nodes=99,
        comparison_incarnations=[v['incarnation'] for v in comparisons],allowed=[v['allowed'] for v in comparisons],
        batch_witness_updates=[v['batch']['witness_updates'] for v in comparisons],
        seed_witness_updates=[v['seed']['witness_updates'] for v in comparisons],
        per_child_history_rows=[v['policy_rows'] for v in comparisons],
        candidate_interruptions=len(cuts),child_receipts=len(seed_receipts),
        actual_incarnations=[15,16],actual_counts=[ready['counts'],second['counts']],
        actual_policy_rows=[len(ready['policy_history']),len(second['policy_history'])],
        checks=checks,rejections=rejections,output_member_sha256={n:sha(b) for n,b in files.items()},
        all_children_validate_full_history=True,read_only_seed_witnesses=True,
        genesis_and_seed_processes_distinct=True,unpublished_bootstrap_only=True,
        reservation_only=[8],total_trust_reset_counterexample=True,
        historical_witness_rpc_replay_omitted=True,full_history_validation_omitted=False,
        live_general_update=False,production_authority=False,execution_permission=False,
        all_input_refinement=False,formal_python_refinement=False,lean_executed=False,source_retirement=False)
if __name__=='__main__':
    print(seal(run(*map(Path,sys.argv[1:11]))).decode())

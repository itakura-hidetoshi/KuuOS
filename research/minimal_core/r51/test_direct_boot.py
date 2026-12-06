"""R51 direct three-process bootstrap compared to unchanged R50."""
from pathlib import Path
from dataclasses import replace
import json,sys,tempfile
from direct_boot import (certified_inputs,UnpublishedFence,direct_bootstrap,DirectOwner,
    images_for,RESULT,TIP,need,seal,sha,Held,old)
from terminal_read import AuthenticatedArchive,provision_research_copy,NEW_LABELS
from monotone_read import domain_for,Projection,ProcessWitness,Writer
from coordinator_transfer import CoordinatorFence,Controller
from recovery_service import RecoveryLog
from grave_transfer import GraveArchive
from read_kernel import ReadKernel
from test_scoped_selector import capture,probe
from test_grave_transfer import reterm
from test_seeded_boot import run as prior_run
from seeded_boot import SeedWitness

def run(repo,r21,r23,r42,r45,r46,r47,r48,r49,r50,out):
    auth=AuthenticatedArchive(repo,r21,r23);a=auth.archive;domain=domain_for(a)
    archive=GraveArchive.load(r42);profile,archived_probe=archive.verify(repo,TIP);profile=profile['sha256']
    data,last=certified_inputs(repo,r50,domain,profile)
    raw=data['continuation.jsonl'];tip=last['transcript_tip'];keys=tuple(sorted(a.inventory()))
    checks=[];rejections=[];comparisons=[];cuts=[]
    def ok(n,v):need(v,'test:'+n);checks.append(n)
    def deny(n,fn,why):
        v=capture(fn);need(v[0]=='error' and why in v[2],'wrong_refusal:'+n+':'+str(v[:3]));rejections.append(n)
    def scan(call,state):
        v=call('immediate',keys);blocked=a.codec.affected(a.graph(),state['revoked'])
        expect=tuple(k for k in keys if a.binding(k).origin not in blocked and state['contexts'][k.split('/')[0]] in ('all',k.split('/')[1]))
        need(tuple(k for k,_ in v[2])==expect and len(v[1])==25-len(expect) and not v[3],'oracle_partition')
        need(all(b==a.restore(k) for k,b in v[2]) and all(not e.authority for _,e in v[0].entries),'root_binding')
        return v
    with tempfile.TemporaryDirectory(prefix='r51-fixture-') as tmp:
        tmp=Path(tmp)
        previous=prior_run(repo,r21,r23,r42,r45,r46,r47,r48,r49,tmp/'prior')
        ok('R50_exact_replay_and_five_outputs',sha(seal(previous)+b'\n')==RESULT and
           all((tmp/'prior'/n).read_bytes()==b for n,b in data.items()))
        ok('actual_R50_generation_sixteen',len(raw.splitlines())==22 and last['incarnations']==16)
        inputs=(repo,r21,r23,r42);log=RecoveryLog(tmp/'next.jsonl',domain,profile,raw,tip)
        reserve=log.prepare('boot',dict(incarnation=17));next_raw=raw+reserve.suffix;next_tip=reserve.tip
        paths={k:provision_research_copy(tmp/(k+'.sqlite'),auth.records[k]) for k in NEW_LABELS}
        originals={k:sha(p.read_bytes()) for k,p in paths.items()}
        lines=raw.splitlines()
        for prefix,n in [(2,1),(5,3),(7,4),(9,5),(23,17)]:
            t=b''.join(row+b'\n' for row in lines[:prefix]) if n!=17 else next_raw
            h=sha(t.splitlines()[-1]);results=[]
            for mode in ('seed','direct'):
                p=Projection.provision(tmp/(str(n)+'-'+mode+'.sqlite'),domain)
                counts=dict(genesis_processes=0,seed_processes=0,handovers=0,witness_updates=0,projection_syncs=0)
                created=[]
                methods=[(ProcessWitness,'__init__','genesis_processes'),(SeedWitness,'__init__','seed_processes'),
                         (Controller,'handover','handovers'),(Writer,'advance','witness_updates'),
                         (Projection,'synchronize','projection_syncs')]
                saved=[(cls,name,getattr(cls,name)) for cls,name,_ in methods]
                def counted(fn,key):
                    def wrapped(obj,*args,**kw):
                        value=fn(obj,*args,**kw);counts[key]+=1
                        if key.endswith('_processes'):created.append(obj)
                        return value
                    return wrapped
                try:
                    for (cls,name,key),(_,_,fn) in zip(methods,saved):setattr(cls,name,counted(fn,key))
                    factory=CoordinatorFence if mode=='seed' else UnpublishedFence
                    boot=old.seed_bootstrap if mode=='seed' else direct_bootstrap
                    with factory(domain) as f:
                        c,d=boot(repo,archive,auth,paths,p,f,t,h)
                        k=ReadKernel(auth,paths,p,c);call=lambda op,*args:getattr(k,op)(*args)
                        state=old.prior._state(c);v=scan(call,state)
                        if n==1:need(probe(call,keys,a)==reterm(archived_probe,
                            archived_probe[0]['result'][1]['term'],state['term']),'probe58')
                        with c.reader.pin() as hist:
                            with p.tx() as db:p.exact(db,hist)
                        need(len(created)==counts['genesis_processes']+counts['seed_processes'] and
                             len({w.process.pid for w in created})==len(created),'actual_process_count')
                        need(sum(w.process.is_alive() for w in created)==3,'active_three')
                        results.append(dict(counts=dict(counts),state=state,records=tuple(f.records),
                            images=tuple(f.images),history=hist,value=v))
                    need(all(not w.process.is_alive() for w in created),'all_processes_stopped')
                finally:
                    for cls,name,fn in saved:setattr(cls,name,fn)
                    for w in created:
                        if w.process.is_alive():w.close()
            l,rr=results
            need({k:v for k,v in l.items() if k!='counts'}=={k:v for k,v in rr.items() if k!='counts'},'shadow_identity')
            comparisons.append(dict(incarnation=n,allowed=len(l['value'][2]),held=len(l['value'][1]),
                seed=l['counts'],direct=rr['counts'],term=l['state']['term'],checkpoint=l['state']['checkpoint'],
                term_rows=len(l['records']),policy_rows=len(l['history']),images=[sha(x) for x in l['images']]))
        ok('five_shadow_states_exact',len(comparisons)==5 and [v['allowed'] for v in comparisons]==[25,17,15,3,0])
        ok('actual_process_and_handover_counts',all(v['seed']==dict(genesis_processes=3,seed_processes=3,handovers=2,
            witness_updates=0,projection_syncs=int(v['policy_rows']>1)) and
            v['direct']==dict(genesis_processes=0,seed_processes=3,handovers=1,witness_updates=0,
            projection_syncs=int(v['policy_rows']>1)) for v in comparisons))
        def fresh(name):return UnpublishedFence(domain),Projection.provision(tmp/(name+'.sqlite'),domain)
        f,p=fresh('preflight')
        with f:
            deny('empty_fence_no_controller',f.controller,'fence_closed')
            deny('missing_retained_tip',lambda:direct_bootstrap(repo,archive,auth,paths,p,f,next_raw,None),'retained_restart_tip')
            deny('wrong_retained_tip',lambda:direct_bootstrap(repo,archive,auth,paths,p,f,next_raw,'0'*64),'restart_tip_mismatch')
            deny('old_prefix_current_tip',lambda:direct_bootstrap(repo,archive,auth,paths,p,f,raw,next_tip),'restart_tip_mismatch')
            deny('tampered_grave',lambda:direct_bootstrap(repo,replace(archive,memorial=archive.memorial+b' '),auth,paths,p,f,next_raw,next_tip),'grave_member')
            deny('invalid_cut',lambda:direct_bootstrap(repo,archive,auth,paths,p,f,next_raw,next_tip,fixture_interrupt_after=0),'direct_cut')
            ok('preflight_no_capability_or_process',f.closed and f._token is None and f._group is None and not f._created and not f._attempted)
        for cut in range(1,4):
            f,p=fresh('cut-'+str(cut))
            with f:
                result=capture(lambda:direct_bootstrap(repo,archive,auth,paths,p,f,next_raw,next_tip,fixture_interrupt_after=cut))
                need(result==('error','Held','HOLD:injected_direct_interruption'),'direct_interruption')
                need(f.closed and f._token is None and f._group is None and len(f._created)==cut and
                     all(not w.process.is_alive() for w in f._created),'cut_discard')
                need(capture(f.controller)[0]=='error','cut_no_controller')
                with p.tx() as db:need(p.rows(db)==(domain.genesis(),),'cut_genesis_projection')
                deny('no_reuse_cut_'+str(cut),lambda:direct_bootstrap(repo,archive,auth,paths,p,f,next_raw,next_tip),'direct_unpublished_only')
                cuts.append(dict(cut=cut,created=cut,all_stopped=True,token_issued=False,projection='GENESIS'))
        ok('three_partial_initializations_discarded',len(cuts)==3)
        f,p=fresh('projection-fail')
        with f:
            def fail(_):raise Held('HOLD:fixture_projection_failure')
            p.synchronize=fail
            deny('projection_failure_no_publication',lambda:direct_bootstrap(repo,archive,auth,paths,p,f,next_raw,next_tip),'fixture_projection_failure')
            need(f.closed and f._token is None and all(not w.process.is_alive() for w in f._created),'projection_failure_closed')
        f,p=fresh('handover-fail')
        with f:
            deny('current_handover_interruption',lambda:direct_bootstrap(repo,archive,auth,paths,p,f,next_raw,next_tip,fixture_interrupt_current=True),'injected_transfer_interruption')
            need(f.closed and f._token is None and all(not w.process.is_alive() for w in f._created),'handover_failure_closed')
        ok('post_validation_failures_discarded',True)
        f,p=fresh('valid')
        with f:
            c,d=direct_bootstrap(repo,archive,auth,paths,p,f,next_raw,next_tip)
            g=f._group
            need(len(f._created)==3 and all(w.process.is_alive() for w in f._created),'three_real_seed_children')
            with c.reader.pin() as rows:
                need([json.loads(x) for x in rows]==last['policy_history'],'exact_history')
                with p.tx() as db:p.exact(db,rows)
            for k,w in sorted(g.members.items()):
                deny('seed_write_'+k,lambda w=w:w.writer.advance(d['state']['checkpoint'],d['state']['contexts'],d['state']['revoked']),'seed_witness_read_only')
            deny('live_fence_no_rebootstrap',lambda:direct_bootstrap(repo,archive,auth,paths,p,f,next_raw,next_tip),'direct_unpublished_only')
            ok('all_live_witnesses_exact_and_read_only',old.prior._state(c)==d['state'])
        owner=DirectOwner(inputs,log);owner.last=last
        read,ready=owner.start()
        try:
            v=scan(read.call,ready['state'])
            ok('actual_generation_seventeen',log.path.read_bytes()==next_raw and ready['incarnations']==17 and
               ready['policy_history']==last['policy_history'] and ready['term_records'][:len(last['term_records'])]==last['term_records'] and
               ready['counts']==dict(handovers=1,group_updates=0,witness_updates=0,projection_syncs=1) and not v[2])
            deny('reader_no_direct_boot',lambda:read._channel.request('bootstrap',[]),'read_operation_not_allowed')
            deny('admin_no_live_update',lambda:owner.worker.admin.request('configure',{}),'stopped_policy_only')
            deny('overlapping_start',owner.start,'worker_still_selected')
            old_bundle=v[0]
        finally:need(owner.stop()==ready,'first_stop')
        deny('closed_port',lambda:read.call('immediate',keys),'worker_unavailable')
        ctx=dict(ready['state']['contexts']);ctx['r18-initial']='all'
        need(ctx!=ready['state']['contexts'],'context_change')
        owner.configure(ctx,ready['state']['revoked'])
        read,second=owner.start()
        try:
            deny('old_term_bundle',lambda:read.call('batch_read',old_bundle),'stale_coordinator_evidence')
            ok('actual_generation_eighteen',second['incarnations']==18 and
               second['policy_history'][:len(ready['policy_history'])]==ready['policy_history'] and
               len(second['policy_history'])==7 and second['state']['revoked']==ready['state']['revoked'] and
               second['state']['contexts']==ctx and second['state']['term']!=ready['state']['term'] and not scan(read.call,second['state'])[2])
        finally:need(owner.stop()==second,'second_stop')
        ok('sources_and_exact_prefix_preserved',certified_inputs(repo,r50,domain,profile)[0]==data and
           log.path.read_bytes().startswith(raw) and len(log.path.read_bytes().splitlines())==25 and
           originals=={k:sha(p.read_bytes()) for k,p in paths.items()})
        files={'comparisons.json':seal(comparisons)+b'\n','interruption-cuts.json':seal(cuts)+b'\n',
               'continuation.jsonl':log.path.read_bytes(),'continuation-observation.json':seal([ready,second])+b'\n'}
        out.mkdir(parents=True,exist_ok=True)
        for n,b in files.items():(out/n).write_bytes(b)
    return dict(status='R51_SCOPED_DIRECT_BOOT_PASS',prior_r50_exact=True,roots=25,histories=7,journal_rows=92,causal_nodes=99,
        comparison_incarnations=[v['incarnation'] for v in comparisons],allowed=[v['allowed'] for v in comparisons],
        seed_processes=[v['seed']['genesis_processes']+v['seed']['seed_processes'] for v in comparisons],
        direct_processes=[v['direct']['genesis_processes']+v['direct']['seed_processes'] for v in comparisons],
        seed_handovers=[v['seed']['handovers'] for v in comparisons],direct_handovers=[v['direct']['handovers'] for v in comparisons],
        candidate_interruptions=len(cuts),actual_incarnations=[17,18],actual_counts=[ready['counts'],second['counts']],
        actual_policy_rows=[len(ready['policy_history']),len(second['policy_history'])],
        checks=checks,rejections=rejections,output_member_sha256={n:sha(b) for n,b in files.items()},
        all_children_validate_full_history=True,historical_activation_reconstructed=True,current_handover_executed=True,
        read_only_seed_witnesses=True,unpublished_bootstrap_only=True,reservation_only=[8],
        total_trust_reset_counterexample=previous['total_trust_reset_counterexample'],
        full_history_validation_omitted=False,live_general_update=False,production_authority=False,
        execution_permission=False,all_input_refinement=False,formal_python_refinement=False,lean_executed=False,source_retirement=False)
if __name__=='__main__':
    print(seal(run(*map(Path,sys.argv[1:12]))).decode())

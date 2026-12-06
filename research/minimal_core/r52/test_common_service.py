"""R52 differential service tests and inherited recovery at actual R51 tip."""
from pathlib import Path
import copy,json,os,signal,sys,tempfile,time
from common_service import (certified_inputs,CommonWorker,CommonOwner,confirm,verify_report,
    expected_counts,MODES,RESULT,TIP,need,seal,sha,batch,seed,direct)
from terminal_read import AuthenticatedArchive
from monotone_read import domain_for
from recovery_service import RecoveryLog,live_group
from grave_transfer import GraveArchive
from test_scoped_selector import capture,probe
from test_grave_transfer import reterm

def run(repo,r21,r23,r42,r51,out):
    auth=AuthenticatedArchive(repo,r21,r23);a=auth.archive;domain=domain_for(a)
    archive=GraveArchive.load(r42);profile,archived_probe=archive.verify(repo,TIP);profile=profile['sha256']
    data,last=certified_inputs(repo,r51,domain,profile)
    raw=data['continuation.jsonl'];tip=last['transcript_tip'];keys=tuple(sorted(a.inventory()))
    checks=[];rejections=[];comparisons=[];matched=[]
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
    def dispose(w):
        if w.process.is_alive():
            if w.confirmed and live_group(w.pgid):os.killpg(w.pgid,signal.SIGKILL)
            else:w.process.kill()
            w.process.join(10)
        w.disconnect()
    def shadow(inputs,t,h,mode,legacy=False,full_probe=False):
        if legacy:
            if mode in ('sequential','batch'):
                w=batch.BatchWorker(inputs,t,h,mode);check=lambda:batch.confirm(w,domain,profile,t,h,mode)
            elif mode=='seed':
                w=seed.SeedWorker(inputs,t,h);check=lambda:seed.confirm(w,domain,profile,t,h)
            else:
                w=direct.DirectWorker(inputs,t,h);check=lambda:direct.confirm(w,domain,profile,t,h)
        else:
            w=CommonWorker(inputs,t,h,mode);check=lambda:confirm(w,domain,profile,t,h,mode)
        try:
            ready=check();v=scan(w.read,ready)
            need(w.admin.request('status',[])==ready,'status_exact')
            if full_probe:
                need(probe(w.read.call,keys,a)==reterm(archived_probe,
                     archived_probe[0]['result'][1]['term'],ready['state']['term']),'probe58')
            need(w.stop()==ready and not live_group(w.pgid),'shadow_stop')
            return ready,v
        finally:dispose(w)
    ok('R51_certified_four_documents',len(data)==4 and last['incarnations']==18 and len(raw.splitlines())==25)
    inputs=(repo,r21,r23,r42)
    with tempfile.TemporaryDirectory(prefix='r52-fixture-') as tmp:
        tmp=Path(tmp);log=RecoveryLog(tmp/'next.jsonl',domain,profile,raw,tip)
        reserve=log.prepare('boot',dict(incarnation=19));next_raw=raw+reserve.suffix
        lines=raw.splitlines()
        for prefix,n in [(2,1),(5,3),(7,4),(9,5),(26,19)]:
            t=b''.join(row+b'\n' for row in lines[:prefix]) if n!=19 else next_raw
            h=sha(t.splitlines()[-1]);baseline=None;counts={}
            for mode in MODES:
                ready,v=shadow(inputs,t,h,mode,full_probe=n==1)
                ident={k:x for k,x in ready.items() if k!='counts'}
                if baseline is None:baseline=(ident,v)
                else:need((ident,v)==baseline,'cross_mode_identity')
                counts[mode]=ready['counts']
                if n in (1,19):
                    old=shadow(inputs,t,h,mode,legacy=True,full_probe=n==1)
                    need(old==(ready,v),'legacy_exact')
                    matched.append(dict(incarnation=n,mode=mode))
            comparisons.append(dict(incarnation=n,allowed=len(baseline[1][2]),held=len(baseline[1][1]),
                term=baseline[0]['state']['term'],checkpoint=baseline[0]['state']['checkpoint'],
                policy_rows=len(baseline[0]['policy_history']),counts=counts))
        ok('twenty_common_boots_exact',len(comparisons)==5 and [v['allowed'] for v in comparisons]==[25,17,15,3,0])
        ok('eight_legacy_service_comparisons',matched==[dict(incarnation=n,mode=m) for n in (1,19) for m in MODES])
        deny('unknown_boot_mode',lambda:CommonOwner(inputs,log,'unknown'),'boot_mode')
        # One common report contract checks every field, not just the final tip.
        verify_report(last,domain,profile,raw,tip,'direct')
        for field in sorted(last):
            changed=copy.deepcopy(last);changed[field]=None
            deny('report_'+field,lambda changed=changed:verify_report(changed,domain,profile,raw,tip,'direct'),'current_boot_observation')
        deny('extra_report_field',lambda:verify_report({**last,'extra':False},domain,profile,raw,tip,'direct'),'current_boot_observation')
        deny('same_term_not_continuation',lambda:verify_report(last,domain,profile,raw,tip,'direct',last),'term_continuity')
        ok('report_fields_and_continuity_checked',len([x for x in rejections if x.startswith('report_')])==len(last))
        owner=CommonOwner(inputs,log,'direct');owner.last=last
        read,ready=owner.start()
        try:
            v=scan(read,ready);old_bundle=v[0]
            ok('actual_generation_nineteen',log.path.read_bytes()==next_raw and ready['incarnations']==19 and
               ready['policy_history']==last['policy_history'] and ready['term_records'][:len(last['term_records'])]==last['term_records']
               and not v[2])
            deny('wire_no_mode_selection',lambda:read._channel.request('mode',['seed']),'read_operation_not_allowed')
            deny('admin_no_mode_selection',lambda:owner.worker.admin.request('mode',['seed']),'stopped_policy_only')
            deny('admin_no_live_update',lambda:owner.worker.admin.request('configure',{}),'stopped_policy_only')
            deny('overlapping_start',owner.start,'worker_still_selected')
            deny('live_death_not_confirmed',owner.recover_dead,'worker_death_unconfirmed')
            deny('noncanonical_wire',lambda:read._channel.raw(b'{"op":"immediate", "args":[]}'),'wire_canonical')
            deny('duplicate_roots',lambda:read.call('batch_validate',(keys[0],keys[0])),'duplicate_root_key')
            ok('malformed_calls_no_state_change',owner.worker.admin.request('status',[])==ready)
            # Actual failure of this explicitly owned cooperative fixture group.
            w=owner.worker
            need(w.confirmed and w.pgid==w.process.pid and w.pgid!=os.getpgrp(),'owned_fixture_group')
            os.killpg(w.pgid,signal.SIGKILL);w.process.join(10)
            for _ in range(200):
                if not live_group(w.pgid):break
                time.sleep(.05)
            need(not live_group(w.pgid),'fixture_group_not_drained')
            death=owner.recover_dead()
            ok('inherited_actual_death_recovery',death['exitcode']==-9 and death['incarnation']==19 and death['group_nonrunning'])
            deny('dead_port_not_reissued',lambda:read.call('immediate',keys),'worker_unavailable')
            ctx=dict(ready['state']['contexts']);ctx['r18-initial']='memorial'
            need(ctx!=ready['state']['contexts'],'context_change')
            body=dict(contexts=ctx,revoked=ready['state']['revoked'])
            deny('interrupted_stopped_append',lambda:log.append('configure',body,fixture_cut=1),'injected_append_interruption')
            deny('pending_blocks_boot',owner.start,'pending_transcript_append')
            intent=log.pending;need(log.recover()==intent.tip,'exact_append_recovery')
            read,second=owner.start()
            try:
                deny('old_term_bundle',lambda:read.call('batch_read',old_bundle),'stale_coordinator_evidence')
                ok('actual_generation_twenty',second['incarnations']==20 and
                   second['policy_history'][:len(ready['policy_history'])]==ready['policy_history'] and
                   len(second['policy_history'])==8 and second['state']['revoked']==ready['state']['revoked'] and
                   second['state']['contexts']==ctx and second['state']['term']!=ready['state']['term'] and not scan(read,second)[2])
            finally:need(owner.stop()==second,'second_stop')
            deny('closed_port',lambda:read.call('immediate',keys),'worker_unavailable')
            ok('source_and_exact_prefix_preserved',certified_inputs(repo,r51,domain,profile)[0]==data and
               log.path.read_bytes().startswith(raw) and len(log.path.read_bytes().splitlines())==28)
        finally:
            if owner.worker is not None:dispose(owner.worker)
        files={'comparisons.json':seal(comparisons)+b'\n','legacy-matches.json':seal(matched)+b'\n',
               'death-observation.json':seal(death)+b'\n','continuation.jsonl':log.path.read_bytes(),
               'continuation-observation.json':seal([ready,second])+b'\n'}
        out.mkdir(parents=True,exist_ok=True)
        for n,b in files.items():(out/n).write_bytes(b)
    return dict(status='R52_SCOPED_COMMON_SERVICE_PASS',prior_r51_certified_inputs=True,
        roots=25,histories=7,journal_rows=92,causal_nodes=99,modes=list(MODES),
        comparison_incarnations=[v['incarnation'] for v in comparisons],allowed=[v['allowed'] for v in comparisons],
        common_boots=20,legacy_comparisons=8,actual_incarnations=[19,20],actual_policy_rows=[7,8],
        actual_abnormal_deaths=1,transcript_rows=28,checks=checks,rejections=rejections,
        output_member_sha256={n:sha(b) for n,b in files.items()},
        shared_report_contract=True,existing_stop_and_death_reused=True,existing_boot_algorithms_reused=True,
        historical_sources_preserved=True,prior_nested_runtime_replayed=False,
        route_selection_monkeypatch=False,full_history_validation_omitted=False,
        live_general_update=False,production_authority=False,execution_permission=False,
        all_input_refinement=False,formal_python_refinement=False,lean_executed=False,source_retirement=False,
        total_trust_reset_counterexample=True,reservation_only=[8])
if __name__=='__main__':
    print(seal(run(*map(Path,sys.argv[1:7]))).decode())

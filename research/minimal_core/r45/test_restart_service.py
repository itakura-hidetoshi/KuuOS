"""R45 controlled multi-incarnation replay on the genuine archive."""
from pathlib import Path
import json,sys,tempfile
from restart_service import Transcript,Owner,verify_log,GraveArchive,TIP,need,seal,sha
from monotone_read import domain_for,validate_history
from terminal_read import AuthenticatedArchive,r22
from test_bounded_service import run as prior_run
from test_scoped_selector import probe,capture
from test_grave_transfer import reterm

R44='3d6f24e10a1ce9b0412addfcd8c8baa4a63d45018849a3edeaa1d5a0c2455414'
RECEIPT='research/minimal_core/evidence/r44/independent-ci-47623063701-job-145998308382.json'
PIN='78ca4ffe55fcde11991c84c717c22b1d945e571c'

def run(repo,r21,r23,r42,out):
    prior=prior_run(repo,r21,r23,r42)
    need(sha(seal(prior)+b'\n')==R44,'R44_exact')
    receipt=json.loads(r22.fixed(repo/RECEIPT,PIN))
    need(receipt['status']=='R44_INDEPENDENT_MATCH_SCOPED_ONLY' and receipt['independent']['conclusion']=='success'
         and receipt['result']['result_sha256']==R44,'R44_receipt')
    archive=GraveArchive.load(r42);profile,expected=archive.verify(repo,TIP)
    auth=AuthenticatedArchive(repo,r21,r23);a=auth.archive;domain=domain_for(a)
    keys=tuple(sorted(a.inventory()));target='r22-independent-g3:0';other='r18-initial:0'
    key='r22-independent-g3/memorial';safe='r18-initial/memorial'
    graph=a.graph();checks=[];rejections=[];observations=[]
    def ok(n,v):
        need(v,'test:'+n);checks.append(n)
    def deny(n,fn,why):
        v=capture(fn);need(v[0]=='error' and why in v[2],'wrong_refusal:'+n+':'+str(v[:3]));rejections.append(n)
    def affected(k,rev):
        seen=set();todo=[a.binding(k).origin]
        while todo:
            n=todo.pop()
            if n in rev:return True
            if n not in seen:seen.add(n);todo.extend(graph[n])
        return False
    ok('R44_exact_replay',prior['process_boundary'] and prior['owner_reissue_obstruction'])
    with tempfile.TemporaryDirectory(prefix='r45-fixture-') as tmp:
        tmp=Path(tmp);log=Transcript(tmp/'restart.jsonl',domain,profile['sha256'])
        owner=Owner((repo,r21,r23,r42),log)
        genesis=log.path.read_bytes()
        def scan(reader,ready,allowed):
            state=ready['state'];rev=set(state['revoked']);ctx=state['contexts']
            oracle=[]
            for k in keys:
                label,suffix=k.split('/')
                if not affected(k,rev) and (ctx[label]=='all' or ctx[label]==suffix):oracle.append(k)
            v=reader.call('immediate',keys)
            need(tuple(k for k,_ in v[2])==tuple(oracle) and len(v[2])==allowed and len(v[1])==25-allowed and not v[3],'read_partition')
            need(all(raw==a.restore(k) for k,raw in v[2]) and all(not e.authority for _,e in v[0].entries),'read_binding')
            observations.append(dict(incarnation=ready['incarnations'],checkpoint=state['checkpoint'],
                term=state['term'],membership=state['membership'],allowed=allowed,held=25-allowed,
                transcript_tip=ready['transcript_tip'],policy_history=ready['policy_history'],term_records=ready['term_records']))
            return v[0]
        def stop(reader,ready):
            result=owner.stop()
            need(result==ready and result['terminal_bytes_unchanged'],'stop_identity')
            deny('closed_port_'+str(ready['incarnations']),lambda:reader.call('scalar_validate',safe),'worker_unavailable')
        read,s1=owner.start()
        b1=scan(read,s1,25)
        old_term=expected[0]['result'][1]['term']
        ok('initial_58_case_transport',probe(read.call,keys,a)==reterm(expected,old_term,s1['state']['term']))
        deny('overlapping_start',owner.start,'worker_still_selected')
        deny('live_configuration',lambda:owner.configure(s1['state']['contexts'],[target]),'worker_still_selected')
        deny('worker_admin_no_live_configuration',lambda:owner.worker.admin.request('configure',{}),'stopped_policy_only')
        deny('reader_no_restart',lambda:read._channel.request('boot',[]),'read_operation_not_allowed')
        stop(read,s1)
        read,s2=owner.start()
        b2=scan(read,s2,25)
        ok('same_policy_new_incarnation',s2['state']['checkpoint']==s1['state']['checkpoint'] and
            s2['state']['term']!=s1['state']['term'] and s2['policy_history']==s1['policy_history'])
        deny('same_policy_old_bundle',lambda:read.call('batch_read',b1),'stale_coordinator_evidence')
        ok('restart_58_case_transport',probe(read.call,keys,a)==reterm(expected,old_term,s2['state']['term']))
        stop(read,s2)
        ctx=s2['state']['contexts'];owner.configure(ctx,[target])
        revoked_prefix=log.path.read_bytes();revoked_tip=log.tip
        deny('revocation_relaxation',lambda:owner.configure(ctx,[]),'revocation_relaxation')
        deny('no_change_configuration',lambda:owner.configure(ctx,[target]),'configuration_no_change')
        deny('unknown_revocation',lambda:owner.configure(ctx,sorted([target,'unknown'])),'unknown_revocation')
        ok('refused_updates_no_append',log.path.read_bytes()==revoked_prefix and log.tip==revoked_tip)
        read,s3=owner.start();scan(read,s3,17)
        deny('revoked_after_restart',lambda:read.call('scalar_validate',key),'revoked_dependency')
        deny('pre_revocation_bundle',lambda:read.call('batch_read',b2),'stale_coordinator_evidence')
        stop(read,s3)
        owner.configure({**ctx,'r18-initial':'memorial'},[target])
        read,s4=owner.start();scan(read,s4,15)
        deny('context_narrowed_after_restart',lambda:read.call('scalar_validate','r18-initial/basis'),'read_context')
        stop(read,s4)
        owner.configure(ctx,sorted([target,other]))
        raw,(lines,policy,boots)=log.checked()
        deny('missing_retained_tip',lambda:verify_log(raw,domain,profile['sha256'],None),'retained_restart_tip')
        deny('wrong_profile',lambda:verify_log(raw,domain,'0'*64,log.tip),'restart_domain')
        deny('noncanonical_log',lambda:verify_log(raw.replace(b'\n',b'\r\n'),domain,profile['sha256'],log.tip),'restart_log_encoding')
        deny('valid_prefix_wrong_tip',lambda:verify_log(revoked_prefix,domain,profile['sha256'],log.tip),'restart_tip_mismatch')
        bad=list(lines);event=json.loads(bad[1]);event['data']['incarnation']=99;bad[1]=seal(event)
        deny('interior_tamper',lambda:verify_log(b'\n'.join(bad)+b'\n',domain,profile['sha256'],log.tip),'restart_incarnation')
        # A real local rollback of the disposable file cannot trigger a
        # start while the current trusted tip is retained.
        log.path.write_bytes(genesis)
        deny('rolled_back_file_no_boot',owner.start,'restart_tip_mismatch')
        log.path.write_bytes(raw)
        log.path.unlink()
        deny('missing_log_no_boot',owner.start,'restart_log')
        ok('missing_log_not_recreated',not log.path.exists())
        log.path.write_bytes(raw)
        read,s5=owner.start();scan(read,s5,3)
        deny('second_revocation_after_restart',lambda:read.call('scalar_validate',safe),'revoked_dependency')
        stop(read,s5)
        raw,(lines,policy,boots)=log.checked()
        ok('five_distinct_terms_and_same_membership',len({x['term'] for x in observations})==5
           and len({x['membership'] for x in observations})==1)
        ok('all_prior_term_records_exact_prefix',all(
            y['term_records'][:len(x['term_records'])]==x['term_records'] for x,y in zip(observations,observations[1:])))
        q=validate_history(domain,policy)
        ok('three_monotone_policy_updates',boots==5 and q['generation']==3 and q['revoked']==sorted([target,other])
            and len(lines)==9 and len(policy)==4)
        ok('final_durable_transcript_and_archives',sha(lines[-1])==log.tip and
           archive.verify(repo,TIP)[0]==profile and all(x['term_records'][0]==observations[0]['term_records'][0] for x in observations))
        # Total loss/replacement of the trusted tip is still an obstruction:
        # the old prefix can be validated if the external owner accepts it.
        _,old_policy,old_boots=verify_log(revoked_prefix,domain,profile['sha256'],revoked_tip)
        ok('external_tip_rollback_obstruction_retained',validate_history(domain,old_policy)['revoked']==[target] and old_boots==2
           and prior['total_trust_reset_counterexample'])
        out.mkdir(parents=True,exist_ok=True)
        (out/'transcript.jsonl').write_bytes(raw)
        (out/'restart-observations.json').write_bytes(seal(observations)+b'\n')
    return dict(status='R45_SCOPED_RESTART_PASS',prior_r44_exact=True,roots=25,histories=7,
        journal_rows=92,causal_nodes=99,incarnations=5,policy_updates=3,transcript_rows=9,
        allowed=[x['allowed'] for x in observations],held=[x['held'] for x in observations],
        transcript_tip=sha(lines[-1]),transcript_sha256=sha(raw),
        observations_sha256=sha(seal(observations)+b'\n'),
        checks=checks,rejections=rejections,controlled_stops_only=True,
        retained_external_tip_required=True,old_epoch_terms_preserved=True,
        external_tip_rollback_obstruction=True,total_trust_reset_counterexample=True,
        automatic_restart=False,live_reconfiguration=False,abrupt_crash_recovery=False,
        durable_external_authority=False,production_authority=False,execution_permission=False,
        formal_python_refinement=False,lean_executed=False)

if __name__=='__main__':
    print(seal(run(*map(Path,sys.argv[1:6]))).decode())

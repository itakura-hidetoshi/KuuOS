"""Separate consumer, retained owner and actual R54 stopped launches."""
from pathlib import Path
from multiprocessing import get_context
import sys,json,os
from launch_port import LaunchService,prior,setup,TERM,admission,MODES,Channel,need,seal,sha,common
from launch_selector import execute_case
from test_scoped_selector import capture

def consumer(pipe,result,expected,retired,prior_term,expected_parent):
    try:
        c=Channel(pipe);checks=[];denials=[]
        def ok(n,v):need(v,'test:'+n);checks.append(n)
        def deny(n,fn,why):
            v=capture(fn);need(v[0]=='error' and why in v[2],'wrong_refusal:'+n+':'+str(v[:3]));denials.append(n)
        status=c.request('status',[])
        ok('consumer_separate_process',os.getpid()!=expected_parent)
        ok('bounded_status',status==expected and set(status)=={'term','grave_tip','profile','modes','completed','denied','old_entry_calls','old_credential_revoked','execution_permission','authority_granted'})
        q=dict(term=status['term'],profile=status['profile'],mode='direct',incarnation=20)
        def launch(**kw):return c.request('launch',dict(q,**kw))
        for op in ('controller','handover','legacy','raw','configure','stop','import','execute','credentials','reset'):
            deny('operation_'+op,lambda op=op:c.request(op,[]),'launch_operation_not_allowed')
        for m,h in retired:
            deny('retired_'+m,lambda m=m,h=h:launch(mode=m,profile=h),'launch_profile_retired_or_unknown')
        deny('prior_term',lambda:launch(term=prior_term),'launch_term_mismatch')
        deny('forged_term',lambda:launch(term='0'*64),'launch_term_mismatch')
        deny('unknown_mode',lambda:launch(mode='other'),'launch_scope')
        deny('unknown_incarnation',lambda:launch(incarnation=8),'launch_scope')
        deny('boolean_incarnation',lambda:launch(incarnation=True),'launch_scope')
        deny('path_injection',lambda:launch(path='/tmp/other'),'wire_fields')
        deny('token_injection',lambda:launch(token='forged'),'wire_fields')
        deny('callback_injection',lambda:launch(callback='execute_case'),'wire_fields')
        deny('profile_object',lambda:launch(profile={'sha256':q['profile']}),'launch_profile_retired_or_unknown')
        deny('malformed',lambda:c.raw(b'not-json'),'wire_json')
        deny('noncanonical',lambda:c.raw(b'{ "op":"status","args":[] }'),'wire_canonical')
        deny('extra_envelope_field',lambda:c.raw(seal(dict(op='status',args=[],token='x'))),'wire_fields')
        deny('status_arity',lambda:c.request('status',['x']),'wire_arity')
        ok('rejections_precede_launch',c.request('status',[])==dict(status,denied=len(denials)))
        actual=[launch(mode=m,incarnation=i) for i in (1,20) for m in MODES]
        ok('eight_results',len(actual)==8 and all(v['stopped'] for v in actual))
        final=c.request('status',[])
        ok('retained_status',final==dict(status,completed=8,denied=len(denials)))
        result.send_bytes(seal(dict(checks=checks,denials=denials,actual=actual,final=final)))
    finally:pipe.close();result.close()

def run(repo,r21,r23,r42,r52,r53,r54,out):
    inputs=(repo,r21,r23,r42,r52,r53,r54)
    d,a,domain,profile,probe,transcripts,old,new,source=setup(*inputs)
    checks=[]
    def ok(n,v):need(v,'test:'+n);checks.append(n)
    ok('actual_R54_archive',len(d['transfer.json'])==2 and d['boundary.json']['transfer_tip']==TERM)
    ctx=get_context('spawn')
    with LaunchService(inputs) as s:
        ready=s.ready
        ok('private_worker_ready',s.process.pid!=os.getpid() and ready['term']==TERM and
           ready['profile']==new['sha256'] and ready['old_credential_revoked'] and not ready['execution_permission'])
        r,w=ctx.Pipe(duplex=False)
        p=ctx.Process(target=consumer,args=(s.client,w,ready,[(v['mode'],v['sha256']) for v in old],
            d['boundary.json']['prior_term'],os.getpid()))
        p.start();w.close()
        try:
            need(p.pid!=s.process.pid and r.poll(180),'consumer_process_result')
            x=json.loads(r.recv_bytes());p.join(10)
            need(not p.is_alive() and p.exitcode==0,'consumer_stop')
        finally:
            r.close()
            if p.is_alive():p.terminate();p.join(10)
        ok('consumer_results_match_R54',x['actual']==d['comparisons.json'] and len(x['actual'])==8)
        ok('admin_status_matches',s.admin.request('status',[])==x['final'])
        stop=s.stop()
        ok('confirmed_stop',stop==x['final'] and s.process.exitcode==0)
        v=capture(lambda:Channel(s.client).request('status',[]))
        ok('stopped_channel_refused',v[0]=='error' and 'worker_unavailable' in v[2])
    # Trusted parent remains able to run historical raw source. This is
    # explicitly outside the consumer protocol and is not globally revoked.
    raw=execute_case((repo,r21,r23,r42),a,domain,profile,*transcripts[20],'direct',True,probe)
    ok('raw_host_obstruction_retained',raw==d['boundary.json']['raw_owner_obstruction'])
    ok('prior_artifact_unchanged',prior(repo,r54)==d)
    out.mkdir(parents=True,exist_ok=True)
    for n,v in [('consumer.json',x),('owner.json',dict(ready=ready,stop=stop)),('obstruction.json',raw)]:
        (out/n).write_bytes(seal(v)+b'\n')
    return dict(status='R55_SCOPED_LAUNCH_PORT_PASS',checks=checks,consumer_checks=x['checks'],rejections=x['denials'],
        common_launches=len(x['actual']),old_entry_calls_inside_port=stop['old_entry_calls'],retired_profiles=4,
        successor_modes=list(MODES),transfer_tip=TERM,consumer_process_distinct=True,worker_process_distinct=True,
        old_credential_revoked=True,scoped_byte_port=True,raw_host_obstruction=True,
        new_credential_registry=False,production_authority=False,execution_permission=False,
        global_old_route_revocation=False,os_privilege_isolation=False,source_retirement=False,
        prior_nested_runtime_replayed=False,formal_python_refinement=False,lean_executed=False,
        replay_sha256={p.name:sha(p.read_bytes()) for p in sorted(out.iterdir())})
if __name__=='__main__':
    print(seal(run(*map(Path,sys.argv[1:9]))).decode())

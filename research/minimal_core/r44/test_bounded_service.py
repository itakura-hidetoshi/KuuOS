"""R44 actual process and protocol regression, with R43 exact replay."""
from pathlib import Path
from dataclasses import replace
from multiprocessing import get_context
import os,sys,json
from bounded_service import (ResearchService,ReadPort,GraveArchive,TIP,R43_RESULT,
    verify_prior,scope_evidence,OPS,MAX_MESSAGE,need,seal,sha)
from shared_read import encode
from test_scoped_selector import probe,capture
from test_grave_transfer import run as prior_run,reterm
from terminal_read import AuthenticatedArchive

def consumer(pipe,report,repo,r21,r23,r42,term):
    try:
        auth=AuthenticatedArchive(repo,r21,r23);a=auth.archive
        keys=tuple(sorted(a.inventory()));reader=ReadPort(pipe)
        _,old=GraveArchive.load(r42).verify(repo,TIP)
        oldterm=old[0]['result'][1]['term']
        actual=probe(reader.call,keys,a)
        need(actual==reterm(old,oldterm,term),'remote_probe')
        # No admin endpoint or worker controller is passed to this process.
        rejected=[]
        for op in ('configure','status','stop','controller','handover','rotate_member','submit','legacy','__getattribute__','__class__','exec','import'):
            v=capture(lambda op=op:reader._channel.request(op,[]))
            need(v==('error','Conflict','read_operation_not_allowed'),'consumer_op:'+op)
            rejected.append(op)
        report.send_bytes(seal(dict(probe=actual,rejected=rejected)))
    finally:
        pipe.close();report.close()

def run(repo,r21,r23,r42):
    prior=prior_run(repo,r21,r23,r42)
    need(sha(seal(prior)+b'\n')==R43_RESULT,'R43_exact')
    ev=verify_prior(repo)
    auth=AuthenticatedArchive(repo,r21,r23);a=auth.archive
    keys=tuple(sorted(a.inventory()));key='r22-independent-g3/memorial'
    safe='r18-initial/memorial';target='r22-independent-g3:0'
    archive=GraveArchive.load(r42);profile,expected=archive.verify(repo,TIP)
    checks=[];rejections=[]
    def ok(n,v):
        need(v,'test:'+n);checks.append(n)
    def deny(n,fn,reason):
        v=capture(fn)
        need(v[0]=='error' and reason in v[2],'wrong_refusal:'+n+':'+str(v[:3]))
        rejections.append(n)
    def scope(x):return {k:x[k] for k in ('term','membership','checkpoint')}
    ok('R43_exact_replay',prior['captured_endpoints_refused']==13 and prior['owner_reissue_obstruction'])
    svc=ResearchService(repo,r21,r23,r42)
    try:
        read=svc.reader;admin=svc.admin
        genesis=svc.ready['state'];term=genesis['term']
        ok('distinct_worker_and_retained_identity',svc.process.is_alive() and svc.process.pid!=os.getpid()
           and term==ev['result']['final_coordinator_term'] and svc.ready['archive_tip']==TIP
           and svc.ready['profile_sha']==profile['sha256']
           and svc.ready['authority_granted'] is False and svc.ready['execution_permission'] is False)
        # Explicitly transfer only the read endpoint to a separate consumer.
        # The parent does not access that endpoint during the child probe.
        ctx=get_context('spawn');rx,tx=ctx.Pipe(duplex=False)
        child=ctx.Process(target=consumer,args=(read._channel._pipe,tx,repo,r21,r23,r42,term))
        child.start();tx.close()
        try:
            need(rx.poll(90),'consumer_timeout')
            report=json.loads(rx.recv_bytes(MAX_MESSAGE))
        finally:
            rx.close();child.join(5)
            if child.is_alive():child.terminate();child.join(5)
        ok('separate_consumer_58_cases',child.exitcode==0 and len(report['probe'])==58
           and report['probe']==reterm(expected,expected[0]['result'][1]['term'],term))
        ok('consumer_12_nonread_operations_refused',report['rejected']==['configure','status','stop','controller','handover',
            'rotate_member','submit','legacy','__getattribute__','__class__','exec','import'])
        ok('read_probe_has_no_policy_effect',admin.request('status',[])==genesis)
        # Both exposed channels use bytes, not Python object deserialization.
        # Benign malformed pickle-shaped data, no executable payload.
        for n,raw,reason in [
            ('invalid_json',b'not-json','wire_json'),
            ('pickle_shaped_bytes',b'\x80\x04N.','wire_json'),
            ('noncanonical_json',b'{"op":"scalar_validate", "args":[]}','wire_canonical'),
            ('duplicate_json_field',b'{"args":[],"op":"stop","op":"scalar_validate"}','wire_canonical'),
            ('unknown_field',seal(dict(op='scalar_validate',args=[key],path='/tmp/fake')),'wire_fields'),
            ('authority_field',seal(dict(op='scalar_validate',args=[key],execution_permission=True)),'wire_fields'),
            ('bad_op_type',seal(dict(op=1,args=[])),'wire_string'),
            ('bad_args_type',seal(dict(op='scalar_validate',args=key)),'wire_args'),
            ('bad_arity',seal(dict(op='scalar_validate',args=[])),'wire_arity'),
            ('bad_key_type',seal(dict(op='scalar_validate',args=[0])),'wire_string'),
            ('bad_hex',seal(dict(op='batch_read',args=['not-hex'])),'wire_hex')]:
            deny(n,lambda raw=raw:read._channel.raw(raw),reason)
        deny('client_oversize',lambda:read._channel.raw(b'x'*(MAX_MESSAGE+1)),'wire_size')
        deny('admin_cannot_read',lambda:admin.request('scalar_validate',[key]),'admin_operation_not_allowed')
        deny('admin_cannot_reissue_controller',lambda:admin.request('controller',[]),'admin_operation_not_allowed')
        deny('admin_cannot_select_legacy',lambda:admin.request('legacy',[]),'admin_operation_not_allowed')
        e=read.call('scalar_validate',key)
        other=read.call('scalar_validate',safe)
        deny('scalar_wire_cross_root',lambda:read._channel.request('scalar_read',[key,scope_evidence(safe,other)]),'wire_scalar_key_binding')
        forged=replace(e,inner=replace(e.inner,inner=replace(e.inner.inner,inner=replace(e.inner.inner.inner,authority=True))))
        deny('authority_flag_not_permission',lambda:read.call('scalar_read',key,forged),'stale_or_wrong_read_evidence')
        b,bad=read.call('batch_validate',keys)
        ok('all_25_bound_read_bytes',not bad and read.call('batch_read',b)==(tuple((k,a.restore(k)) for k in keys),()))
        ok('all_refusals_leave_state_unchanged',admin.request('status',[])==genesis)
        request=dict(expected=scope(genesis),contexts=genesis['contexts'],revoked=[target])
        deny('read_channel_configuration',lambda:read._channel.request('configure',request),'read_operation_not_allowed')
        deny('stale_admin_scope',lambda:admin.request('configure',{**request,'expected':{**request['expected'],'term':'0'*64}}),'stale_configuration_request')
        deny('admin_scope_expansion',lambda:admin.request('configure',{**request,'controller':True}),'wire_fields')
        q=admin.request('configure',request)
        ok('explicit_admin_update_only',q['term']==term and q['membership']==genesis['membership']
           and q['checkpoint']!=genesis['checkpoint'] and q['revoked']==[target])
        deny('replay_configuration',lambda:admin.request('configure',request),'stale_configuration_request')
        deny('revocation_relaxation',lambda:admin.request('configure',dict(expected=scope(q),contexts=q['contexts'],revoked=[])),'revocation_relaxation')
        deny('old_scalar_evidence',lambda:read.call('scalar_read',key,e),'stale_checkpoint_evidence')
        deny('old_batch_evidence',lambda:read.call('batch_read',b),'stale_checkpoint_evidence')
        deny('revoked_scalar',lambda:read.call('scalar_validate',key),'revoked_dependency')
        v=read.call('immediate',keys)
        ok('current_17_8_partition',len(v[2])==17 and len(v[1])==8 and not v[3]
           and all(raw==a.restore(k) for k,raw in v[2]) and all(not e.authority for _,e in v[0].entries))
        ok('fresh_allowed_scalar',read.call('scalar_read',safe,read.call('scalar_validate',safe))==a.restore(safe))
        ok('admin_cannot_widen_revocation',admin.request('status',[])==q)
        stopped=svc.close()
        ok('worker_stopped_original_bytes_preserved',stopped==dict(state=q,terminal_bytes_unchanged=True)
           and svc.process.exitcode==0)
        deny('closed_read_no_automatic_reissue',lambda:read.call('scalar_validate',safe),'NO_DATA:worker_unavailable')
    finally:svc.close()
    return dict(status='R44_SCOPED_BOUNDED_PROTOCOL_PASS',prior_r43_exact=True,
        roots=25,histories=7,journal_rows=92,causal_nodes=99,read_operations=5,
        transported_cases=58,consumer_nonread_refusals=12,checks=checks,rejections=rejections,
        process_boundary=True,byte_json_only=True,existing_fence_reused=True,
        consumer_has_no_admin_endpoint=True,controller_not_returned=True,
        owner_reissue_obstruction=prior['owner_reissue_obstruction'],
        total_trust_reset_counterexample=prior['total_trust_reset_counterexample'],
        hostile_host_isolation=False,production_authority=False,execution_permission=False,
        global_old_route_revocation=False,durable_fence_authority=False,
        formal_python_refinement=False,wa_plan_act_receipts_present=False,lean_executed=False)

if __name__=='__main__':
    print(seal(run(*map(Path,sys.argv[1:5]))).decode())

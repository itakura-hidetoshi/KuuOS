"""Adaptive v8 R3: new-profile bounded IPC and retained recovery fixtures.

Eight distinct consumer-process launches, twelve generation/recovery
launches, and one actual completed nested launch with a withheld reply.
No arbitrary in-flight death recovery or operational authority.
"""
import json,os,signal,sys,tempfile,time
from collections import Counter
from multiprocessing import get_context
from pathlib import Path
from unittest.mock import patch
from .inputs import HERE,h,blob,seal,need
from . import successor_port as port,verify_selective as v1
from . import verify_launch_bridge_v8 as v8,verify_trace_index_v4 as v4
from bound_archive import Held,Missing
PORT_PIN='4eefa0c914d76cfded636563b0ae8830a7f225de'

def read(p):return json.loads(Path(p).read_bytes())
def write(p,v):Path(p).write_bytes(seal(v)+b'\n')
def verify_prior():return port.verify_prior(PORT_PIN)
def consumer(pipe,result,ready,retired,prior_term,expected_parent):
    try:
        c=port.Channel(pipe);denials=[];checks=[]
        def ok(n,v):need(v,'consumer_check:'+n);checks.append(n)
        def deny(n,fn,why):v4.refuse(fn,why);denials.append(n)
        status=c.request('status',[])
        ok('separate_consumer',os.getpid()!=expected_parent)
        ok('initial_status_exact',status==ready)
        args=dict(generation=ready['generation'],term=ready['term'],profile=ready['profile'],mode='direct',incarnation=20)
        def launch(**kw):return c.request('launch',dict(args,**kw))
        for op in ('controller','handover','legacy','raw','configure','stop','import','execute','credentials','reset'):
            deny('operation_'+op,lambda op=op:c.request(op,[]),'launch_operation_not_allowed')
        for i,entry in enumerate(retired):
            deny('retired_profile_'+str(i),lambda entry=entry:launch(profile=entry['sha256']),'launch_profile_retired_or_unknown')
        deny('historical_term',lambda:launch(term=prior_term),'launch_term_mismatch')
        deny('forged_term',lambda:launch(term='0'*64),'launch_term_mismatch')
        deny('wrong_generation',lambda:launch(generation='0'*64),'launch_generation_mismatch')
        deny('term_as_generation',lambda:launch(generation=ready['term']),'launch_generation_mismatch')
        deny('unknown_mode',lambda:launch(mode='other'),'launch_scope')
        deny('unknown_incarnation',lambda:launch(incarnation=8),'launch_scope')
        deny('boolean_incarnation',lambda:launch(incarnation=True),'launch_scope')
        deny('path_injection',lambda:launch(path='/tmp/other'),'wire_fields')
        deny('token_injection',lambda:launch(token='forged'),'wire_fields')
        deny('callback_injection',lambda:launch(callback='execute_case'),'wire_fields')
        deny('profile_object',lambda:launch(profile={'sha256':ready['profile']}),'launch_profile_retired_or_unknown')
        deny('malformed',lambda:c.raw(b'not-json'),'wire_json')
        deny('noncanonical',lambda:c.raw(b'{ "op":"status","args":[] }'),'wire_canonical')
        deny('extra_envelope_field',lambda:c.raw(seal(dict(op='status',args=[],token='x'))),'wire_fields')
        deny('status_arity',lambda:c.request('status',['x']),'wire_arity')
        ok('denials_precede_launch',c.request('status',[])==dict(status,denied=len(denials)))
        actual=[launch(mode=m,incarnation=i) for i in (1,20) for m in port.MODES]
        ok('eight_stopped',len(actual)==8 and all(v['stopped'] for v in actual))
        final=c.request('status',[])
        ok('retained_status',final==dict(status,completed=8,denied=len(denials)))
        result.send_bytes(seal(dict(checks=checks,denials=denials,actual=actual,final=final)))
    finally:pipe.close();result.close()

def wait_group(pgid):
    end=time.monotonic()+10
    while port.live_group(pgid) and time.monotonic()<end:time.sleep(.05)
    need(not port.live_group(pgid),'fixture_group_not_stopped')

def observe_generation(out,owner,ready,expected,stopped):
    d=owner.diagnostics/ready['transcript_tip']
    saved=read(d/'ready.json');records=read(d/'transfer.json');life=read(d/'lifecycle.json')
    need(saved==ready['port'] and records==port.expected_transfer(owner.fixed,ready['transcript_tip']),'generation_evidence')
    need(life==dict(grave_tip=port.GRAVE,archive_sha256=owner.fixed['archive']['archive_sha256'],rows=10,read_only_replay=True,authority=False),'generation_lifecycle')
    workers=sorted((d/'workers').iterdir())
    need(len(workers)==len(expected),'actual_nested_workers')
    rows=[]
    for w,want in zip(workers,expected,strict=True):
        need({p.name for p in w.iterdir()}=={'boot.json','stop.json','hierarchy.json','cost-planning.json','timing.json'},'worker_evidence_inventory')
        b,s,r,p=[read(w/n) for n in ('boot.json','stop.json','hierarchy.json','cost-planning.json')]
        n=want['allowed']
        need(b['ready_sha256']==s['ready_sha256']==want['ready_sha256'] and len(b['selection']['accepted'])==n,'worker_ready')
        need(p['choice']==b['selection']['choice'] and r['route']==('atlas_reuse' if n else 'empty_dormant'),'worker_plan')
        need(r['actual_calls']==dict(atlas_opens=int(bool(n)),trace_opens=int(bool(n)),fresh_calls=0) and r['after_planning']==dict(trace_payload_bytes=0,atlas_payload_bytes=0),'worker_dormancy')
        need(all(v['authority'] is False for v in (b,s,r,p)),'worker_authority')
        rows.append(dict(purpose=owner.purpose,generation=ready['transcript_tip'],term=ready['state']['term'],worker=w.name,roots=n,route=r['route'],ready_sha256=want['ready_sha256'],read_sha256=want['read_sha256'],authority=False))
    need((d/'stop-status.json').is_file()==stopped,'no_fabricated_outer_stop')
    return rows

def run(out):
    out=Path(out);out.mkdir(parents=True,exist_ok=False);fixed=verify_prior()
    checks=[];denials=[];nested=[]
    def ok(n,v):need(v,'check:'+n);checks.append(n)
    def deny(n,fn,why):v4.refuse(fn,why);denials.append(n)
    repo=HERE.parents[2];b,pin,pins,inv=v1.inputs()
    r21=HERE/'data/r21';r42=HERE/'data/r42/normal-archive';r52=HERE/'evidence/adaptive-v2/r52-replay'
    r1=HERE/'evidence/adaptive-v8-r1-independent/recovered'
    with tempfile.TemporaryDirectory(prefix='v8-r3-') as tmp:
        tmp=Path(tmp);r23=v1.make_directory(tmp/'r23',b,pin,pins,inv)
        inputs=(repo,r21,r23,r42,r52,r1/'r53/replay',r1/'r54/replay')
        # R55-style separate consumer fixture. The host marks the entire
        # raw-channel experiment pending until exact results are observed.
        o=port.Owner(inputs,PORT_PIN,'wire',tmp/'wire.jsonl',out/'wire')
        try:
            p,ready=o.start();w=o.worker
            ctx=get_context('spawn');r,s=ctx.Pipe(duplex=False)
            o.pending=True
            c=ctx.Process(target=consumer,args=(w.client._pipe,s,ready['port'],o.old,port.HISTORICAL_TERM,os.getpid()))
            c.start();s.close()
            try:
                need(c.pid!=w.process.pid and r.poll(180),'consumer_result')
                data=json.loads(r.recv_bytes());c.join(10);need(c.exitcode==0,'consumer_stop')
            finally:
                r.close()
                if c.is_alive():c.terminate();c.join(10)
            ok('wire_comparison',data['actual']==fixed['baseline'] and len(data['denials'])==len(set(data['denials'])))
            ok('wire_owner_status',w.admin.request('status',[])==data['final']==dict(ready['port'],completed=8,denied=len(data['denials'])))
            o.completed=8;o.denied=len(data['denials']);o.pending=False
            stopped=o.stop()
            ok('wire_stop',stopped['group_nonrunning'] and stopped['status']==data['final'])
            deny('wire_stopped_port',lambda:p.launch(p.generation,p.term,o.new['sha256'],'direct',1),'inactive_launch_generation')
            nested.extend(observe_generation(out,o,ready,data['actual'],True))
            write(out/'wire-result.json',dict(ready=ready,consumer=data,stop=stopped))
            (out/'wire-reservations.jsonl').write_bytes(o.log.checked()[0])
        finally:o.dispose_fixture()
        # R56-style retained recovery, with a different fresh term at
        # each real reservation, not the same historical R2 term.
        o=port.Owner(inputs,PORT_PIN,'recovery',tmp/'recovery.jsonl',out/'recovery')
        try:
            p1,r1=o.start();g1=p1.generation;t1=p1.term;new=o.new['sha256']
            deny('overlap',o.start,'worker_still_selected')
            deny('live_death',o.recover_dead,'worker_death_unconfirmed')
            deny('configure',lambda:o.configure({},[]),'launch_reservations_only')
            for i,e in enumerate(o.old):deny('old_profile_'+str(i),lambda e=e:p1.launch(g1,t1,e['sha256'],'direct',1),'launch_profile_retired_or_unknown')
            a1=[p1.launch(g1,t1,new,m,1) for m in port.MODES];s1=o.stop()
            ok('first_stop',a1==fixed['baseline'][:4] and s1['group_nonrunning'])
            nested.extend(observe_generation(out,o,r1,a1,True))
            deny('stopped_port',lambda:p1.launch(g1,t1,new,'direct',1),'inactive_launch_generation')
            raw0,_=o.log.checked()
            deny('interrupted_reservation',lambda:o.log.append('boot',dict(incarnation=2),fixture_cut=7),'injected_append_interruption')
            deny('pending_start',o.start,'pending_transcript_append')
            intent=o.log.pending;g2=o.log.recover();raw2,_=o.log.checked()
            ok('exact_unlaunched',g2==intent.tip and raw2==raw0+intent.suffix and o.worker is None)
            deny('rollback_prefix',lambda:port.checked(raw0,o.log.domain,o.log.profile,g2),'restart_tip_mismatch')
            p3,r3=o.start(fixture_survivor=True);g3=p3.generation;t3=p3.term
            ok('third_fresh_term',r3['incarnations']==3 and len({g1,g2,g3})==3 and t3!=t1 and t3!=port.HISTORICAL_TERM)
            deny('stale_first_port',lambda:p1.launch(g1,t1,new,'direct',1),'inactive_launch_generation')
            deny('old_generation',lambda:p3.launch(g1,t3,new,'direct',20),'launch_generation_mismatch')
            deny('unlaunched_generation',lambda:p3.launch(g2,t3,new,'direct',20),'launch_generation_mismatch')
            deny('historical_term_as_generation',lambda:p3.launch(port.HISTORICAL_TERM,t3,new,'direct',20),'launch_generation_mismatch')
            deny('old_term_current_generation',lambda:p3.launch(g3,t1,new,'direct',20),'launch_term_mismatch')
            deny('historical_term_current_generation',lambda:p3.launch(g3,port.HISTORICAL_TERM,new,'direct',20),'launch_term_mismatch')
            # The actual bounded wire also rejects these stale requests.
            q=dict(generation=g3,term=t3,profile=new,mode='direct',incarnation=20)
            deny('wire_stale_term',lambda:o.worker.client.request('launch',dict(q,term=t1)),'launch_term_mismatch')
            deny('wire_stale_generation',lambda:o.worker.client.request('launch',dict(q,generation=g1)),'launch_generation_mismatch')
            o.denied=2
            a3=[p3.launch(g3,t3,new,m,20) for m in port.MODES]
            ok('third_actual',a3==fixed['baseline'][4:] and not o.pending)
            w=o.worker;need(w.confirmed and w.pgid==w.process.pid and not o.pending,'fixture_death_scope')
            w.process.kill();w.process.join(10);need(w.process.exitcode==-signal.SIGKILL,'actual_idle_exit')
            deny('surviving_group',o.recover_dead,'worker_group_still_live')
            deny('start_before_reconciliation',o.start,'worker_still_selected')
            os.killpg(w.pgid,signal.SIGKILL);wait_group(w.pgid)
            death=o.recover_dead()
            ok('idle_death_exact',death==dict(incarnation=3,reserved_tip=g3,term=t3,exitcode=-9,group_nonrunning=True,ready_observed=True) and o.worker is None)
            nested.extend(observe_generation(out,o,r3,a3,False))
            p4,r4=o.start();g4=p4.generation;t4=p4.term
            deny('dead_port',lambda:p3.launch(g3,t3,new,'direct',20),'inactive_launch_generation')
            deny('dead_generation',lambda:p4.launch(g3,t4,new,'direct',20),'launch_generation_mismatch')
            deny('dead_term',lambda:p4.launch(g4,t3,new,'direct',20),'launch_term_mismatch')
            for i,e in enumerate(o.old):deny('recovery_old_profile_'+str(i),lambda e=e:p4.launch(g4,t4,e['sha256'],'direct',20),'launch_profile_retired_or_unknown')
            a4=[p4.launch(g4,t4,new,m,20) for m in port.MODES];s4=o.stop()
            ok('recovered_exact',a4==a3 and r4['incarnations']==4 and s4['group_nonrunning'])
            ok('distinct_generation_terms',len({t1,t3,t4,port.HISTORICAL_TERM,v8.bridge.r55.TERM})==5)
            nested.extend(observe_generation(out,o,r4,a4,True))
            raw,(lines,_,n)=o.log.checked()
            ok('append_only_reservations',n==4 and raw.startswith(raw2) and [h(x) for x in lines[1:]]==[g1,g2,g3,g4])
            ok('unlaunched_no_diagnostics',not (o.diagnostics/g2).exists())
            (out/'recovery-reservations.jsonl').write_bytes(raw)
            write(out/'recovery-result.json',dict(ready=[r1,r3,r4],stops=[s1,s4],death=death,unlaunched=g2,comparisons=[a1,a3,a4]))
        finally:o.dispose_fixture()
        # Observe a real nested call finishing, but withhold the response
        # at the trusted host transport boundary. This is not in-flight
        # process death. Pending stays set; no restart/recovery/retry.
        o=port.Owner(inputs,PORT_PIN,'ambiguous',tmp/'ambiguous.jsonl',out/'ambiguous')
        try:
            p,ready=o.start();w=o.worker;original=w.client.request;withheld=[]
            def drop(op,args):
                value=original(op,args)
                withheld.append(value)
                raise Missing('NO_DATA:fixture_withheld_launch_reply')
            with patch.object(w.client,'request',drop):
                deny('withheld_reply',lambda:p.launch(p.generation,p.term,o.new['sha256'],'direct',20),'fixture_withheld_launch_reply')
            ok('pending_retained',o.pending is True and o.completed==0 and len(withheld)==1 and withheld[0]==fixed['baseline'][-1])
            deny('ambiguous_retry',lambda:p.launch(p.generation,p.term,o.new['sha256'],'direct',20),'launch_outcome_unresolved')
            deny('ambiguous_stop',o.stop,'launch_outcome_unresolved')
            deny('ambiguous_start',o.start,'launch_outcome_unresolved')
            deny('ambiguous_recover',o.recover_dead,'launch_outcome_unresolved')
            status=w.admin.request('status',[])
            ok('test_observer_not_reconciliation',status['completed']==1 and o.pending is True and o.completed==0)
            nested.extend(observe_generation(out,o,ready,withheld,False))
            write(out/'ambiguous-result.json',dict(ready=ready,observer_status=status,observer_stopped_result=withheld[0],host_pending=True,host_completed=0,retry=False,recovery=False,actual_inflight_death=False,fixture_teardown_only=True))
            (out/'ambiguous-reservations.jsonl').write_bytes(o.log.checked()[0])
            # The test observer proved this nested worker stopped. Only
            # explicit owned-fixture cleanup follows; no owner restart.
        finally:o.dispose_fixture()
        s=port.setup(inputs,PORT_PIN,'recovery')
        raw_obstruction=port.r53.execute_case(inputs[:4],s['a'],s['domain'],s['profile'],*s['transcripts'][20],'direct',False,s['probe'])
        ok('raw_host_obstruction',raw_obstruction==fixed['baseline'][-1])
        write(out/'obstruction.json',raw_obstruction)
    ok('all_nested_workers',len(nested)==21 and Counter(x['purpose'] for x in nested)==Counter(wire=8,recovery=12,ambiguous=1))
    ok('all_routes',Counter(x['route'] for x in nested)==Counter(atlas_reuse=8,empty_dormant=13))
    ok('five_distinct_outer_terms',len({x['term'] for x in nested})==5 and len({x['generation'] for x in nested})==5)
    verify_prior()
    result=dict(status='SCOPED_ADAPTIVE_V8_R3_NEW_PORT_RECOVERY_PASS',parent_r2_result=port.RESULT,profile_sha256=fixed['entry']['sha256'],grave_tip=port.GRAVE,port_blob=PORT_PIN,checks=checks,refusals=denials,consumer_refusals=data['denials'],actual_workers=nested,actual_outer_generations=5,recovery_reservations=4,recovery_generations=[1,3,4],unlaunched_reservations=[2],idle_deaths=1,withheld_reply_fixture=True,pending_request_recovery_blocked=True,actual_inflight_death_recovered=False,old_credential_revoked=True,raw_host_obstruction=True,r55_r56_new_profile_connected=True,retained_cost_objections=12,fixture_only=True,global_old_route_revocation=False,operational_successor_authorized=False,full_integration=False,production_authority=False,execution_permission=False,lean_executed=False,scope='R2 distinct research profile, bounded byte IPC and per-reservation fresh R37 fixture transfer; observed idle death and interrupted append; withheld reply remains unresolved; no operational authority')
    write(out/'result.json',result)
    print('SCOPED_ADAPTIVE_V8_R3_NEW_PORT_RECOVERY_PASS',len(checks),len(denials),len(data['denials']),len(nested),flush=True)
if __name__=='__main__':
    if sys.argv[1]=='verify':verify_prior();print('PASS retained R2 independent 105 evidence files and R3 port source pins')
    else:run(Path(sys.argv[1]))

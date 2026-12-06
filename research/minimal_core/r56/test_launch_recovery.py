"""R56: actual normal stop, retained reservation recovery, idle death."""
from pathlib import Path
import json,os,signal,sys,tempfile,time
from launch_recovery import Owner,prior,checked,TERM,MODES,need,seal,sha,live_group,Held
from launch_port import setup
from launch_selector import execute_case
from test_scoped_selector import capture

def run(repo,r21,r23,r42,r52,r53,r54,r55,out):
    inputs=(repo,r21,r23,r42,r52,r53,r54);d=prior(repo,r55)
    checks=[];denials=[]
    def ok(n,v):need(v,'test:'+n);checks.append(n)
    def deny(n,fn,why):
        v=capture(fn);need(v[0]=='error' and why in v[2],'wrong_refusal:'+n+':'+str(v[:3]));denials.append(n)
    def wait_group(pgid):
        end=time.monotonic()+10
        while live_group(pgid) and time.monotonic()<end:time.sleep(.05)
        need(not live_group(pgid),'fixture_group_not_stopped')
    with tempfile.TemporaryDirectory(prefix='r56-') as tmp:
        o=Owner(inputs,r55,Path(tmp)/'launch-reservations.jsonl')
        try:
            p1,r1=o.start();g1=p1.generation;new=o.new['sha256']
            ok('first_generation',r1['incarnations']==1 and r1['state']['term']==TERM)
            deny('overlapping_start',o.start,'worker_still_selected')
            deny('live_death',o.recover_dead,'worker_death_unconfirmed')
            for p in o.old:
                deny('retired_'+p['mode'],lambda p=p:p1.launch(g1,p['sha256'],p['mode'],1),'launch_profile_retired_or_unknown')
            a1=[p1.launch(g1,new,m,1) for m in MODES]
            s1=o.stop()
            ok('first_stopped_comparison',a1==d['consumer.json']['actual'][:4] and s1['group_nonrunning'])
            deny('stopped_port',lambda:p1.launch(g1,new,'direct',1),'inactive_launch_generation')
            # Reserve incarnation 2, interrupt a real fsync append, and
            # recover exact bytes without pretending this reservation ran.
            raw0,_=o.log.checked()
            deny('interrupted_reservation',lambda:o.log.append('boot',dict(incarnation=2),fixture_cut=7),'injected_append_interruption')
            deny('pending_start',o.start,'pending_transcript_append')
            intent=o.log.pending;g2=o.log.recover();raw2,_=o.log.checked()
            ok('exact_unlaunched_reservation',g2==intent.tip and raw2==raw0+intent.suffix and o.worker is None)
            deny('rollback_prefix',lambda:checked(raw0,o.log.domain,o.log.profile,g2),'restart_tip_mismatch')
            p3,r3=o.start(fixture_survivor=True);g3=p3.generation
            ok('third_generation',r3['incarnations']==3 and len({g1,g2,g3})==3 and r3['state']['term']==TERM)
            deny('stale_first_port',lambda:p1.launch(g1,new,'direct',1),'inactive_launch_generation')
            deny('stale_generation_on_current_port',lambda:p3.launch(g1,new,'direct',20),'launch_generation_mismatch')
            deny('unlaunched_generation_on_current_port',lambda:p3.launch(g2,new,'direct',20),'launch_generation_mismatch')
            deny('historical_term_as_generation',lambda:p3.launch(TERM,new,'direct',20),'launch_generation_mismatch')
            a3=[p3.launch(g3,new,m,20) for m in MODES]
            ok('third_actual_comparison',a3==d['consumer.json']['actual'][4:] and not o.pending)
            # Kill only the owned idle fixture leader. The intentional
            # same-group survivor proves leader exit alone is insufficient.
            w=o.worker;need(w.confirmed and w.pgid==w.process.pid and not o.pending,'fixture_death_scope')
            w.process.kill();w.process.join(10)
            need(w.process.exitcode==-signal.SIGKILL,'fixture_exit')
            deny('surviving_group',o.recover_dead,'worker_group_still_live')
            deny('start_before_death_reconciled',o.start,'worker_still_selected')
            os.killpg(w.pgid,signal.SIGKILL);wait_group(w.pgid)
            death=o.recover_dead()
            ok('actual_idle_death_recovery',death==dict(incarnation=3,reserved_tip=g3,term=TERM,
                exitcode=-9,group_nonrunning=True,ready_observed=True) and o.worker is None)
            p4,r4=o.start();g4=p4.generation
            deny('dead_port',lambda:p3.launch(g3,new,'direct',20),'inactive_launch_generation')
            deny('dead_generation_on_current_port',lambda:p4.launch(g3,new,'direct',20),'launch_generation_mismatch')
            for p in o.old:
                deny('post_recovery_retired_'+p['mode'],lambda p=p:p4.launch(g4,p['sha256'],p['mode'],20),'launch_profile_retired_or_unknown')
            a4=[p4.launch(g4,new,m,20) for m in MODES];s4=o.stop()
            ok('recovered_comparison',a4==a3 and r4['incarnations']==4 and s4['group_nonrunning'])
            raw,(lines,_,n)=o.log.checked()
            ok('append_only_reservations',n==4 and raw.startswith(raw2) and
                [sha(x) for x in lines[1:]]==[g1,g2,g3,g4] and len(set((g1,g2,g3,g4)))==4)
            # A host's unresolved request marker is a blocker even with no
            # selected worker. This is an explicit negative state fixture,
            # not observation of a lost reply during a real R52 launch.
            o.pending=True
            deny('ambiguous_outcome_restart',o.start,'launch_outcome_unresolved')
            deny('ambiguous_outcome_recovery',o.recover_dead,'launch_outcome_unresolved')
            o.pending=False
        finally:o.dispose_fixture()
    d54,a,domain,profile,probe,transcripts,old,new,source=setup(*inputs)
    obstruction=execute_case((repo,r21,r23,r42),a,domain,profile,*transcripts[20],'direct',True,probe)
    ok('raw_host_obstruction',obstruction==d['obstruction.json'])
    ok('prior_evidence_unchanged',prior(repo,r55)==d)
    out.mkdir(parents=True,exist_ok=True)
    (out/'reservations.jsonl').write_bytes(raw)
    for n,v in [('observations.json',dict(ready=[r1,r3,r4],stops=[s1,s4],death=death,unlaunched=g2)),
                ('comparisons.json',dict(first=a1,before_death=a3,recovered=a4,obstruction=obstruction))]:
        (out/n).write_bytes(seal(v)+b'\n')
    return dict(status='R56_SCOPED_LAUNCH_RECOVERY_PASS',checks=checks,rejections=denials,
        reservations=4,actual_generations=[1,3,4],unlaunched_reservations=[2],common_launches=12,
        stopped_generations=2,idle_abnormal_deaths=1,retired_profiles=4,terminal_reservation=g4,
        historical_transfer_term=TERM,old_generation_ports_refused=True,raw_host_obstruction=True,
        pending_request_recovery_blocked=True,actual_inflight_death_recovered=False,
        global_old_route_revocation=False,production_authority=False,execution_permission=False,
        os_privilege_isolation=False,source_retirement=False,prior_nested_runtime_replayed=False,
        formal_python_refinement=False,lean_executed=False,
        replay_sha256={p.name:sha(p.read_bytes()) for p in sorted(out.iterdir())})
if __name__=='__main__':
    print(seal(run(*map(Path,sys.argv[1:10]))).decode())

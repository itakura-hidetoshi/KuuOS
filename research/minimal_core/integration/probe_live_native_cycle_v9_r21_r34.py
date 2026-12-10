"""R34 Sandbox: a fresh scoped Native v0.22 continuation from certified R33.
Re-use fixed archival bytes, not saved verdicts, and boot the real R28 owner.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from unittest.mock import patch
import json,shutil,sys

STATUS='SCOPED_REASSEMBLY_V9_R21_R34_LIVE_NATIVE_CYCLE_SANDBOX_PASS'
def need(ok,why):
    if not ok:raise ValueError(why)
def run(repo,out):
    sys.path.insert(0,str(repo/'research/minimal_core/integration'))
    import reconcile_native_migration_store_v9_r21_r33_independent as prev
    c=prev.setup(repo)
    from runtime import kuuos_autonomous_mission_cycle_live_v0_22_r34 as m
    r33=m.r33;raw=m.raw;h=m.h;pin=m.pin
    parent=repo/'research/minimal_core/evidence/integration/reassembly-v9-r21-native-migration-store-r33-independent'
    rb33,receipt=prev.fixed(parent,m.RECEIPT,m.BLOB,prev.STATUS,112)
    normal=parent/'r21-r33-independent-normal'
    ab33=(normal/'independent-live-qualification.json').read_bytes()
    need(h(ab33)==m.AUDIT,'r34_parent_audit')
    rows={x['source_plan_pin']:x for x in json.loads(ab33)}
    _,_,_,d29=prev.paths(repo)
    rb29,_=prev.fixed(d29,prev.R29,'ae75bb6376b54ffe9ef6c09e9f48f58cddb55a59',
        'SCOPED_REASSEMBLY_V9_R21_R29_FRESH_CYCLE_INDEPENDENT_PASS',18)
    ab29=(d29/'r21-r29-independent-normal/independent-fresh-cycles.json').read_bytes()
    contract=(normal/'contract-source.json').read_bytes()
    out.mkdir(parents=True,exist_ok=False)
    for n in ('archives','journals','successors','refused'): (out/n).mkdir()
    certs={p:prev.certificate(repo,contract,p) for p in rows}
    for p in rows:
        shutil.copytree(normal/'stores'/p,out/'archives'/p)
        shutil.copytree(normal/'journals'/p,out/'journals'/p)
    baseline=prev.inventory(parent);positive=[];refusals=[];saved={}
    def deny(p,label,fn,why,roots,dest):
        before=[prev.inventory(x) for x in roots]
        try:fn()
        except ValueError as exc:need(why in str(exc),'r34_wrong_refusal:'+label+':'+str(exc))
        else:raise ValueError('r34_fail_open:'+label)
        need(before==[prev.inventory(x) for x in roots] and not dest.exists(),'r34_refusal_mutation:'+label)
        refusals.append(dict(plan_pin=p,case=label,reason=why,**m.FLAGS))
    def hook(rb,ab,p,source,boundary,bridge,live,old_ticket,directory,q,z):
        target=r33.Store(out/'archives'/p,certs[p])
        journal=r33.r30.Store(out/'journals'/p,r33.r30.load(rb29,ab29,p))
        args=(rb33,ab33,target,journal,rb,ab,source,boundary,bridge,live,directory,q)
        roots=(target.root,journal.root,source.root,Path(directory))
        before=[prev.inventory(x) for x in roots]
        dest=out/'successors'/p;result=m.run_next(*args,dest)
        archived=m.recover_segment(rb33,ab33,target,dest)
        need(result['manifest_pin']==archived['manifest_pin'] and archived['state']['event_count']==23 and
             archived['state']['extension_event_count']==10 and archived['historical_only'] is True and
             result['current_compute_admission_metered'] is True and m.noauthority(result) and
             before==[prev.inventory(x) for x in roots],'r34_current_success')
        for label,fn,why in (
            ('wrong_R33_receipt',lambda d:m.run_next(rb33+b' ',*args[1:],d),'r34_R33_receipt'),
            ('wrong_R33_audit',lambda d:m.run_next(rb33,ab33+b' ',*args[2:],d),'r34_R33_audit'),
            ('tight_current_wall_budget',lambda d:m.run_next(*args,d,limits=m.r32.Limits(max_wall_ns=1)),'r32_wall_budget')):
            d=out/'refused'/(p+'-'+label);deny(p,label,lambda:fn(d),why,roots,d)
        # Existing segment cannot be overwritten or re-used for execution.
        inventory=prev.inventory(dest)
        try:m.run_next(*args,dest)
        except ValueError as exc:need(str(exc)=='r34_destination_exists','r34_duplicate_reason')
        else:raise ValueError('r34_duplicate_open')
        need(prev.inventory(dest)==inventory,'r34_duplicate_mutation')
        refusals.append(dict(plan_pin=p,case='existing_segment',reason='r34_destination_exists',**m.FLAGS))
        positive.append(result);saved[p]=(args,roots)
    def stale(label,p,why):
        args,roots=saved[p];dest=out/'refused'/(p+'-'+label)
        deny(p,label,lambda:m.run_next(*args,dest),why,roots,dest)
    source=c/'integration/probe_live_archival_connection_v9_r21_r28.py'
    original=source.read_bytes();code=original.decode()
    anchors=[
        ('            observations.append(z);return ticket\n',
         '            r34_hook(rb,ab,p,st,bounds[mp],bridges[mp],lives[mp],ticket,records,q,z)\n'),
        ("            deny('old_scope_after_shrink',lambda:call(pa,ta),'r28_scope_not_current')\n",
         "            r34_stale('old_scope_after_shrink',pa,'r28_scope_not_current')\n"
         "            r34_stale('removed_scope_after_shrink',pb,'HOLD:inactive_context')\n"),
        ("            deny('revoked_scope',lambda:call(ps,ts),'r28_scope_not_current')\n",
         "            r34_stale('revoked_scope',ps,'HOLD:bridge_revoked_dependency')\n"),
        ("            deny('stopped_worker',lambda:call(ps,ts),'HOLD:inactive_generation')\n",
         "            r34_stale('stopped_worker',ps,'HOLD:inactive_generation')\n")]
    for anchor,extra in anchors:
        need(code.count(anchor)==1,'r34_hook_anchor');code=code.replace(anchor,extra+anchor)
    env=dict(__name__='r34_parent',__file__=str(source),r34_hook=hook,r34_stale=stale)
    with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r34_no_host')) as forbidden:
        exec(compile(code,str(source),'exec'),env);env['run'](repo,out/'replay');forbidden.assert_not_called()
    need(source.read_bytes()==original and prev.inventory(parent)==baseline and
         prev.inventory(out/'replay')==prev.inventory(normal/'replay'),'r34_parent_unchanged')
    need(len(positive)==3 and len(refusals)==16 and not any((out/'refused').iterdir()),'r34_counts')
    for p in rows:
        need(prev.inventory(out/'archives'/p)==prev.inventory(normal/'stores'/p) and
             prev.inventory(out/'journals'/p)==prev.inventory(normal/'journals'/p),'r34_archive_changed')
    (out/'continuations.json').write_bytes(raw(positive));(out/'refusals.json').write_bytes(raw(refusals))
    result=dict(status=STATUS,R33_independent_files_rehashed=112,actual_worker_boots=1,
        fresh_qualified_candidate_cycles=3,new_candidate_events=15,new_isolated_observations=18,
        new_epistemic_updates=9,segment_reopens=3,additional_refusals=16,
        old_archive_bytes_unchanged=True,current_compute_admission_metered=True,
        candidate_native_cycle_index=4,candidate_research_cycle_index=7,selected_mode='sequential',
        new_segment_interruption_repair_certified=False,production_clock_validated=False,
        production_resource_policy='HOLD',current_native_execution_eligibility='HOLD',native_promotion='HOLD',
        independent_runner_certified=False,canonical_mission_kernel_repaired=False,
        full_integration=False,formal_descent=False,active_now=False,**m.FLAGS)
    (out/'result.json').write_bytes(raw(result));print(STATUS,flush=True)

if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())

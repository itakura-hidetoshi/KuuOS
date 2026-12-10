"""R33 scoped Native migration Store, real process deaths and cold recovery.
Reuse fixed R31/R32 evidence, never recursively rerun their workers.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
from dataclasses import replace
from unittest.mock import patch
from hashlib import sha256
import json,os,signal,shutil,subprocess,sys
STATUS='SCOPED_REASSEMBLY_V9_R21_R33_NATIVE_MIGRATION_STORE_SANDBOX_PASS'
STAGES=('legacy-ledger.jsonl','native-events.jsonl','manifest.json')
def need(v,why):
    if not v:raise ValueError(why)
def h(b):return sha256(b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)+'\n').encode()
def inventory(d):return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*') if p.is_file()}
def setup(repo):
    c=repo/'research/minimal_core';sys.path.append(str(repo))
    for k in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/k))
    return c
def parents(repo):
    e=repo/'research/minimal_core/evidence/integration'
    return (e/'reassembly-v9-r21-native-migration-budget-r32-independent',
            e/'reassembly-v9-r21-native-route-kernel-r31-independent',
            e/'reassembly-v9-r21-fresh-cycle-r29-independent')
def cert(repo,contract,p):
    from runtime import kuuos_autonomous_mission_cycle_store_v0_22 as m
    d,d31,_=parents(repo);n=d/'r21-r32-independent-normal';o=d/'r21-r32-independent-optimized'
    return m.load(receipt32=(d/'receipt.json').read_bytes(),
        migrations=(n/'independent-migrations.json').read_bytes(),
        resource_normal=(n/'resource-measurements.json').read_bytes(),
        resource_optimized=(o/'resource-measurements.json').read_bytes(),
        receipt31=(d31/'receipt.json').read_bytes(),
        cycles=(d31/'r21-r31-independent-normal/independent-native-cycles.json').read_bytes(),
        contract=contract,legacy_genesis=(n/'legacy-history/genesis.json').read_bytes(),
        legacy_ledger=(n/'legacy-history/cycle-ledger.jsonl').read_bytes(),
        legacy_snapshot=(n/'legacy-history/snapshot.json').read_bytes(),source_plan_pin=p)
def child(repo,contract_path,root,p,action):
    setup(repo)
    from runtime import kuuos_autonomous_mission_cycle_store_v0_22 as m
    st=m.Store(root,cert(repo,contract_path.read_bytes(),p))
    if action in STAGES:
        append=m.r26._append
        def interrupt(target,name,old,extra):
            if name!=action:return append(target,name,old,extra)
            need(old is None and len(extra)>3,'r33_cut_domain')
            append(target,name,old,extra[:len(extra)//3])
            os.kill(os.getpid(),signal.SIGKILL)
            raise ValueError('r33_writer_survived')
        with patch.object(m.r26,'_append',side_effect=interrupt):st.recover(repair=True)
        raise ValueError('r33_fault_not_reached')
    if action=='lock_probe':
        try:
            with st._locked(blocking=False):raise ValueError('r33_lock_split')
        except BlockingIOError:print('BLOCKED',flush=True)
        return
    need(action in ('repair','recover'),'r33_child_action')
    print(raw(st.recover(repair=action=='repair')).decode().rstrip('\n'),flush=True)

def run(repo,out):
    c=setup(repo)
    from runtime import kuuos_autonomous_mission_cycle_store_v0_22 as m
    from run_generation import build_loop
    d,d31,d29=parents(repo)
    for folder,count in ((d,50),(d31,44),(d29,18)):
        f=inventory(folder);del f['receipt.json']
        need(len(f)==count and f==json.loads((folder/'receipt.json').read_bytes())['files'],'r33_parent_inventory:'+folder.name)
    rb29=(d29/'receipt.json').read_bytes();ab29=(d29/'r21-r29-independent-normal/independent-fresh-cycles.json').read_bytes()
    plan_rows={x['route_source_plan_pin']:x for x in json.loads((d/'r21-r32-independent-normal/independent-migrations.json').read_bytes())}
    need(len(plan_rows)==3,'r33_domain')
    out.mkdir(parents=True,exist_ok=False);stores=out/'stores';stores.mkdir();journals=out/'journals';journals.mkdir()
    recovery=[];qualified=[];faults=[];saved={};certs={}
    def record(p,case,reason):
        faults.append(dict(plan_pin=p,case=case,reason=reason,**m.FLAGS))
    def deny(p,case,fn,why,roots=()):
        before=[inventory(x) for x in roots]
        try:fn()
        except ValueError as ex:
            reason=str(ex);options=(why,) if isinstance(why,str) else why
            need(any(x in reason for x in options),'r33_wrong_refusal:'+case+':'+reason)
        else:raise ValueError('r33_fail_open:'+case)
        need(before==[inventory(x) for x in roots],'r33_denial_mutation:'+case)
        record(p,case,reason)
    rt=Path(m.__file__).resolve().parents[1];script=Path(__file__).resolve()
    def cold(p,root,action,contract_path):
        return subprocess.run([sys.executable,'-I','-B',*(['-O'] if sys.flags.optimize else []),'-c',
            'import sys,runpy;sys.path.insert(0,sys.argv[1]);sys.argv=sys.argv[2:];runpy.run_path(sys.argv[0],run_name="__main__")',
            str(rt),str(script),'--child',str(repo),str(contract_path),str(root),p,action],
            capture_output=True,check=False,timeout=90)
    def response(proc,why):
        need(proc.returncode==0,why+':'+proc.stderr.decode());return json.loads(proc.stdout)
    def surfaces(root):
        return {n:(root/n).read_bytes() if (root/n).is_file() else None for n in m.ORDER}
    with TemporaryDirectory(prefix='r33-contract-fixture-') as t:
        loop,_=build_loop(Path(t)/'historical','inconclusive','INCONCLUSIVE','INDETERMINATE',
                          'reobservation','observation_policy')
        contract=raw(json.loads(loop.first_cycle.contract))
    need(h(contract)==m.CONTRACT_PIN,'r33_fixture_contract')
    cp=out/'contract-source.json';cp.write_bytes(contract)
    for p in plan_rows:
        certs[p]=cert(repo,contract,p)
    for p,certificate in certs.items():
        migration,candidate,expected=m.validate(certificate)
        need(migration==plan_rows[p],'r33_fixed_migration')
        for stage in STAGES:
            with TemporaryDirectory(prefix='r33-kill-') as td:
                root=Path(td)/'store';st=m.Store(root,certificate);st.initialize()
                dead=cold(p,root,stage,cp)
                need(dead.returncode==-signal.SIGKILL,'r33_not_killed:'+dead.stderr.decode())
                before=surfaces(root);idx=m.ORDER.index(stage)
                want={n:expected[n] if i<idx else expected[n][:len(expected[n])//3] if i==idx else None
                      for i,n in enumerate(m.ORDER)}
                need(before==want,'r33_torn_prefix')
                old={k:(root/k).stat().st_ino for k,b in before.items() if b is not None}
                lock=(root/m.LOCK).stat().st_ino
                denied=cold(p,root,'recover',cp)
                need(denied.returncode!=0 and b'r33_incomplete_endpoint' in denied.stderr and surfaces(root)==before,
                     'r33_cold_refusal')
                record(p,'cold_incomplete:'+stage,'r33_incomplete_endpoint')
                repaired=response(cold(p,root,'repair',cp),'r33_cold_repair')
                reopened=response(cold(p,root,'recover',cp),'r33_cold_reopen')
                again=st.recover(repair=True)
                need(repaired['status']=='APPENDED' and repaired['appended_bytes']=={
                     k:len(v)-len(before[k] or b'') for k,v in expected.items()} and
                     reopened==again and reopened['status']=='RECOVERED' and
                     reopened['appended_bytes']=={k:0 for k in m.ORDER} and
                     reopened['candidate_state']==candidate['state'] and reopened['current_eligibility']=='HOLD' and
                     reopened['historical_only'] is True and m.nonauthority(reopened) and
                     surfaces(root)==expected and all((root/k).stat().st_ino==i for k,i in old.items()) and
                     (root/m.LOCK).stat().st_ino==lock and (root/m.LOCK).read_bytes()==b'','r33_cold_exact')
                recovery.append(dict(plan_pin=p,torn_surface=stage,killed_writer=True,
                    prefix_pins={k:h(b) if b is not None else None for k,b in before.items()},
                    repair=repaired,reopen=reopened,inodes_preserved=True,idempotent_repair=True,**m.FLAGS))
                if stage=='manifest.json':shutil.copytree(root,stores/p)
        st=m.Store(stores/p,certificate)
        with st._locked():
            lock_inode=(st.root/m.LOCK).stat().st_ino
            blocked=cold(p,st.root,'lock_probe',cp)
            need(blocked.returncode==0 and blocked.stdout==b'BLOCKED\n' and
                 (st.root/m.LOCK).stat().st_ino==lock_inode,'r33_stable_lock_exclusion')
        record(p,'second_process_lock_excluded','r33_stable_lock_exclusion')
        for field,why in [('receipt32','r33_R32_receipt'),('migrations','r33_R32_migrations'),
            ('resource_normal','r33_R32_resource:normal'),('cycles','r32_r21-r31_audit'),
            ('contract','r33_contract_pin'),('legacy_ledger','r33_legacy_member')]:
            bad=replace(certificate,**{field:getattr(certificate,field)+b' '})
            deny(p,'changed_certificate_'+field,lambda:m.validate(bad),why,(st.root,))
        other=next(k for k in certs if k!=p);_,_,alt=m.validate(certs[other])
        with TemporaryDirectory(prefix='r33-static-fault-') as td:
            for case,why in [('legacy_same_length','r33_nonprefix:legacy-ledger.jsonl'),
                 ('mixed_native_events',('r33_nonprefix:native-events.jsonl','r26_file_identity:native-events.jsonl')),
                 ('resource_same_length','r33_nonprefix:resource-evidence.json'),
                 ('out_of_order','r33_surface_order:native-initial.json'),
                 ('symlink','r26_file_open:native-state.json'),
                 ('hardlink','r26_file_identity:native-state.json'),
                 ('unknown_surface','r33_unknown_surface'),('nonempty_lock','r33_lock_identity')]:
                target=Path(td)/case;shutil.copytree(st.root,target)
                if case=='legacy_same_length':
                    b=expected['legacy-ledger.jsonl'];(target/'legacy-ledger.jsonl').write_bytes(bytes([b[0]^1])+b[1:])
                elif case=='mixed_native_events':(target/'native-events.jsonl').write_bytes(alt['native-events.jsonl'])
                elif case=='resource_same_length':
                    b=expected['resource-evidence.json'];(target/'resource-evidence.json').write_bytes(bytes([b[0]^1])+b[1:])
                elif case=='out_of_order':(target/'migration.json').write_bytes(expected['migration.json'][:-1])
                elif case in ('symlink','hardlink'):
                    f=target/'native-state.json';f.unlink()
                    if case=='symlink':f.symlink_to(st.root/'native-state.json')
                    else:os.link(st.root/'native-state.json',f)
                elif case=='unknown_surface':(target/'extra').write_bytes(b'x')
                else:(target/m.LOCK).write_bytes(b'x')
                deny(p,case,lambda:m.Store(target,certificate).recover(repair=True),why,(target,st.root))
                if case=='hardlink':(target/'native-state.json').unlink()
    def hook(rb,ab,p,source,boundary,bridge,live,old_ticket,directory,q,z):
        root=journals/p;shutil.copytree(d/'r21-r32-independent-normal/journals'/p,root)
        journal=m.r30.Store(root,m.r30.load(rb29,ab29,p))
        target=m.Store(stores/p,certs[p])
        args=(target,journal,rb,ab,source,boundary,bridge,live,directory,q)
        roots=(target.root,root,source.root,Path(directory));baseline=[inventory(x) for x in roots]
        other=next(k for k in certs if k!=p)
        mixed=m.Store(target.root,certs[other])
        deny(p,'mixed_live_scope',lambda:m.inspect_live(mixed,*args[1:]),'r33_scope',roots)
        actual=m.inspect_live(*args)
        need(actual['migration_pin']==plan_rows[p]['migration_pin'] and actual['source_scope_pin']==z['scope_pin'] and
             actual['candidate_terminal_digest']==plan_rows[p]['candidate_terminal_digest'] and
             actual['exact_archive_observed'] is True and actual['fresh_source_observed'] is True and
             actual['current_native_execution_eligibility']=='HOLD' and actual['observation_not_capability'] is True and
             m.nonauthority(actual) and baseline==[inventory(x) for x in roots],'r33_live')
        with TemporaryDirectory(prefix='r33-live-partial-') as td:
            droot=Path(td)/'store';shutil.copytree(target.root,droot);f=droot/'manifest.json';f.write_bytes(f.read_bytes()[:-1])
            partial=m.Store(droot,certs[p])
            deny(p,'incomplete_live_store',lambda:m.inspect_live(partial,*args[1:]),
                 'r33_incomplete_endpoint',(droot,*roots))
        if not qualified:
            real=m._qualify;calls=[]
            def mismatch(*a,**kw):
                result=real(*a,**kw);calls.append(1)
                return dict(result,next_plan_pin='0'*64) if len(calls)==2 else result
            with patch.object(m,'_qualify',side_effect=mismatch):
                deny(p,'final_live_mismatch',lambda:m.inspect_live(*args),'r33_final_live_reobservation',roots)
            need(calls==[1,1],'r33_final_fault_reached')
        qualified.append(actual);saved[p]=(args,roots)
    def stale(case,p,why):
        args,roots=saved[p];deny(p,case,lambda:m.inspect_live(*args),why,roots)
    source=c/'integration/probe_live_archival_connection_v9_r21_r28.py';original=source.read_bytes();code=original.decode()
    anchors=[
        ('            observations.append(z);return ticket\n',
         '            r33_hook(rb,ab,p,st,bounds[mp],bridges[mp],lives[mp],ticket,records,q,z)\n'),
        ("            deny('old_scope_after_shrink',lambda:call(pa,ta),'r28_scope_not_current')\n",
         "            r33_stale('old_scope_after_shrink',pa,'r28_scope_not_current')\n"
         "            r33_stale('removed_scope_after_shrink',pb,'HOLD:inactive_context')\n"),
        ("            deny('revoked_scope',lambda:call(ps,ts),'r28_scope_not_current')\n",
         "            r33_stale('revoked_scope',ps,'HOLD:bridge_revoked_dependency')\n"),
        ("            deny('stopped_worker',lambda:call(ps,ts),'HOLD:inactive_generation')\n",
         "            r33_stale('stopped_worker',ps,'HOLD:inactive_generation')\n")]
    for anchor,added in anchors:
        need(code.count(anchor)==1,'r33_hook_anchor');code=code.replace(anchor,added+anchor)
    env=dict(__name__='r33_parent',__file__=str(source),r33_hook=hook,r33_stale=stale)
    with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r33_no_host')) as forbidden:
        exec(compile(code,str(source),'exec'),env);env['run'](repo,out/'replay');forbidden.assert_not_called()
    need(source.read_bytes()==original and inventory(out/'replay')==inventory(d/'r21-r32-independent-normal/replay'),
         'r33_parent_replay')
    need(len(recovery)==9 and len(qualified)==3 and len(faults)==65 and
         {(x['plan_pin'],x['torn_surface']) for x in recovery}=={(p,k) for p in certs for k in STAGES},
         'r33_counts')
    for p in certs:
        target=m.Store(stores/p,certs[p]);migr,_,expected=m.validate(certs[p])
        need(surfaces(target.root)==expected and target.recover()['current_eligibility']=='HOLD' and
             inventory(journals/p)==inventory(d/'r21-r32-independent-normal/journals'/p),'r33_final_archive')
    for name,v in [('cold-recovery',recovery),('live-qualification',qualified),('additional-refusals',faults)]:
        (out/(name+'.json')).write_bytes(raw(v))
    result=dict(status=STATUS,R32_independent_members_rehashed=50,R31_independent_members_rehashed=44,
        R29_independent_members_rehashed=18,actual_worker_boots=1,integrated_candidate_stores=3,
        legacy_events_preserved=39,extension_events_replayed=15,resource_mode_records_bound=6,
        real_interrupted_repairs=9,cold_incomplete_refusals=9,cold_repairs=9,cold_reopens=9,
        idempotent_repairs=9,stable_lock_exclusions=3,fresh_source_observations=3,additional_refusals=65,
        exact_legacy_bytes=True,exact_extension_replay=True,exact_parent_replay=True,
        resource_evidence_bound=True,resource_evidence_historical_only=True,exact_prefix_inode_preserved=True,
        final_live_fault_refused=True,cooperating_local_writers_only=True,cold_recovery_historical_only=True,
        source_cycle_qualification=4,candidate_native_cycle_index=3,candidate_research_cycle_index=6,
        production_resource_policy='HOLD',current_native_execution_eligibility='HOLD',
        legacy_mixed_writer_safety_proven=False,power_loss_safety_proven=False,
        current_compute_admission_metered=False,selected_mode='sequential',all_modes_certified=False,
        recursive_parent_worker_replay=False,native_promotion='HOLD',canonical_mission_kernel_repaired=False,
        formal_descent=False,full_integration=False,active_now=False,**m.FLAGS)
    (out/'result.json').write_bytes(raw(result));print(STATUS,flush=True)
if __name__=='__main__':
    if sys.argv[1]=='--child':child(Path(sys.argv[2]).resolve(),Path(sys.argv[3]).resolve(),Path(sys.argv[4]).resolve(),sys.argv[5],sys.argv[6])
    else:run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())

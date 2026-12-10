"""R30 focused archival process-restart and actual live qualification probe.
Real killed writer and separate repair/reopen processes, no recursive CI.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import patch
from hashlib import sha256
import json,os,signal,shutil,subprocess,sys

STATUS='SCOPED_REASSEMBLY_V9_R21_R30_FRESH_CYCLE_PERSISTENCE_SANDBOX_PASS'
def need(ok,why):
    if not ok:raise ValueError(why)
def h(b):return sha256(b).hexdigest()
def raw(v):return (json.dumps(v,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)+'\n').encode()
def inventory(d):return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*') if p.is_file()}
def parent(repo):
    d=repo/'research/minimal_core/evidence/integration/reassembly-v9-r21-fresh-cycle-r29-independent'
    rb=(d/'receipt.json').read_bytes();ab=(d/'r21-r29-independent-normal/independent-fresh-cycles.json').read_bytes()
    return d,rb,ab
def child(repo,root,p,action):
    c=repo/'research/minimal_core'
    sys.path.append(str(repo))
    for k in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/k))
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r30 as m
    _,rb,ab=parent(repo);cert=m.load(rb,ab,p);st=m.Store(root,cert)
    if action in m.ORDER:
        _,expected=m.validate(cert)
        with st._locked():
            need(all(v is None for v in st._observe(expected).values()),'r30_child_initial')
            for name in m.ORDER:
                data=expected[name]
                if name==action:
                    m.r26._append(root,name,None,data[:len(data)//2])
                    os.kill(os.getpid(),signal.SIGKILL)
                    raise ValueError('r30_child_survived')
                m.r26._append(root,name,None,data)
        raise ValueError('r30_child_bad_stage')
    if action not in ('repair','recover'):raise ValueError('r30_child_action')
    print(raw(st.recover(repair=action=='repair')).decode().rstrip('\n'),flush=True)

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo))
    for p in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/p))
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r30 as m
    d,rb29,ab29=parent(repo);rows=m.fixed(rb29,ab29);r=json.loads(rb29)
    files=inventory(d);del files['receipt.json']
    need(len(files)==18 and files==r['files'],'r30_parent_inventory')
    source=c/'integration/probe_live_archival_connection_v9_r21_r28.py';original=source.read_bytes()
    out.mkdir(parents=True,exist_ok=False);journals=out/'journals';journals.mkdir()
    recovery=[];qualified=[];faults=[];saved={}
    rt=Path(m.__file__).resolve().parents[1];script=Path(__file__).resolve()
    def cold(p,root,action):
        return subprocess.run([sys.executable,'-I','-B',*(['-O'] if sys.flags.optimize else []),'-c',
            'import sys,runpy;sys.path.insert(0,sys.argv[1]);sys.argv=sys.argv[2:];runpy.run_path(sys.argv[0],run_name="__main__")',
            str(rt),str(script),'--child',str(repo),str(root),p,action],capture_output=True,check=False,timeout=60)
    def record(p,case,reason):
        faults.append(dict(plan_pin=p,case=case,reason=reason,**m.FLAGS))
    def deny(p,case,fn,why,paths=()):
        before=[inventory(x) for x in paths]
        try:fn()
        except ValueError as ex:
            reason=str(ex);need(any(w in reason for w in ((why,) if isinstance(why,str) else why)),
                'r30_wrong_refusal:'+case+':'+reason)
        else:raise ValueError('r30_fail_open:'+case)
        need(before==[inventory(x) for x in paths],'r30_denial_mutation:'+case)
        record(p,case,reason)
    def hook(rb,ab,p,source_store,boundary,bridge,live,ticket,directory,q,z):
        cert=m.load(rb29,ab29,p);row,expected=m.validate(cert)
        need(m.pin(z)==row['genesis']['R28_observation_pin'],'r30_parent_observation')
        st=m.Store(journals/p,cert);st.initialize()
        stage=m.ORDER[len(recovery)]
        killed=cold(p,st.root,stage)
        need(killed.returncode==-signal.SIGKILL,'r30_not_killed:'+killed.stderr.decode())
        with st._locked():before=st._observe(expected)
        need(before[stage]==expected[stage][:len(expected[stage])//2],'r30_torn_exact')
        prefix={k:h(b) if b is not None else None for k,b in before.items()}
        denied=cold(p,st.root,'recover')
        need(denied.returncode!=0 and b'r30_incomplete_endpoint' in denied.stderr,'r30_cold_incomplete')
        with st._locked():need(st._observe(expected)==before,'r30_cold_refusal_mutation')
        record(p,'cold_incomplete','r30_incomplete_endpoint')
        inodes={k:(st.root/k).stat().st_ino for k,b in before.items() if b is not None}
        lock_inode=(st.root/m.LOCK).stat().st_ino
        repaired=cold(p,st.root,'repair');need(repaired.returncode==0,'r30_cold_repair:'+repaired.stderr.decode())
        first=json.loads(repaired.stdout)
        need(first['status']=='APPENDED' and first['exact_endpoint'] is True and
             first['appended_bytes']=={k:len(v)-len(before[k] or b'') for k,v in expected.items()} and
             first['current_eligibility']=='HOLD' and first['historical_only'] is True and m.nonauthority(first),
             'r30_repaired')
        reopened=cold(p,st.root,'recover');need(reopened.returncode==0,'r30_cold_reopen:'+reopened.stderr.decode())
        second=json.loads(reopened.stdout)
        need(second==st.recover() and second['status']=='RECOVERED' and
             second['appended_bytes']=={k:0 for k in m.ORDER} and second['current_eligibility']=='HOLD' and
             all((st.root/k).stat().st_ino==n for k,n in inodes.items()) and
             (st.root/m.LOCK).stat().st_ino==lock_inode and
             all((st.root/k).read_bytes()==v for k,v in expected.items()),'r30_cold_final')
        recovery.append(dict(plan_pin=p,killed_writer=True,torn_surface=stage,prefix_pins=prefix,
             repair=first,reopen=second,existing_inodes_preserved=True,**m.FLAGS))
        other=next(k for k in rows if k!=p)
        deny(p,'modified_receipt',lambda:m.load(rb29+b' ',ab29,p),'r30_R29_receipt')
        deny(p,'modified_audit',lambda:m.load(rb29,ab29+b' ',p),'r30_R29_audit')
        deny(p,'unknown_scope',lambda:m.load(rb29,ab29,'0'*64),'r30_certified_scope')
        with TemporaryDirectory(prefix='r30-fault-') as td:
            root=Path(td)
            for case,why in [('divergent_ledger','r30_nonprefix:events.jsonl'),
                 ('out_of_order','r30_surface_order:state.json'),('cross_snapshot',('r30_nonprefix:state.json','r26_file_identity:state.json')),
                 ('symlink','r26_file_open:state.json'),('hardlink','r26_file_identity:state.json'),
                 ('unknown_surface','r30_unknown_target')]:
                dst=root/case;shutil.copytree(st.root,dst)
                if case=='divergent_ledger':
                    b=expected['events.jsonl'];(dst/'events.jsonl').write_bytes(bytes([b[0]^1])+b[1:])
                elif case=='out_of_order':
                    (dst/'events.jsonl').write_bytes(expected['events.jsonl'][:7])
                elif case=='cross_snapshot':
                    _,alt=m.validate(m.load(rb29,ab29,other));(dst/'state.json').write_bytes(alt['state.json'])
                elif case in ('symlink','hardlink'):
                    path=dst/'state.json';path.unlink()
                    if case=='symlink':path.symlink_to(st.root/'state.json')
                    else:os.link(st.root/'state.json',path)
                else:(dst/'unknown').write_bytes(b'unknown')
                deny(p,case,lambda:m.Store(dst,cert).recover(repair=True),why,(dst,st.root))
                if case=='hardlink':(dst/'state.json').unlink()
        args=(st,rb,ab,source_store,boundary,bridge,live,directory,q)
        surfaces=(st.root,source_store.root,Path(directory))
        before_live=[inventory(x) for x in surfaces]
        deny(p,'legacy_cycle5_issue',lambda:boundary.issue(bridge,live,5),'r21_future_cycle_scope',surfaces)
        wrong=m.Store(st.root,m.load(rb29,ab29,other))
        deny(p,'cross_scope_live_source',lambda:m.qualify(wrong,*args[1:]),'r30_source_plan',surfaces)
        actual=m.qualify(*args)
        need(actual['cycle5_plan_source_requalified'] is True and actual['source_cycle_qualification']==4 and
             actual['cycle5_execution_eligibility']=='HOLD' and actual['native_promotion']=='HOLD' and
             actual['observation_not_capability'] is True and m.nonauthority(actual) and
             [inventory(x) for x in surfaces]==before_live,'r30_live_success')
        if not qualified:
            real=m.r28.observe;calls=[]
            def mismatch(*a,**kw):
                z=real(*a,**kw);calls.append(1)
                return dict(z,current_cycle_point='0'*64) if len(calls)==2 else z
            with patch.object(m.r28,'observe',side_effect=mismatch):
                deny(p,'final_live_mismatch',lambda:m.qualify(*args),'r30_final_live_reobservation',surfaces)
            need(calls==[1,1],'r30_final_fault_reached')
        qualified.append(actual);saved[p]=(args,surfaces)
    def stale(case,p,why):
        args,surfaces=saved[p]
        deny(p,case,lambda:m.qualify(*args),why,surfaces)
    code=original.decode()
    anchors=[
        ('            observations.append(z);return ticket\n',
         '            r30_hook(rb,ab,p,st,bounds[mp],bridges[mp],lives[mp],ticket,records,q,z)\n'),
        ("            deny('old_scope_after_shrink',lambda:call(pa,ta),'r28_scope_not_current')\n",
         "            r30_stale('old_scope_after_shrink',pa,'r28_scope_not_current')\n"
         "            r30_stale('removed_scope_after_shrink',pb,'HOLD:inactive_context')\n"),
        ("            deny('revoked_scope',lambda:call(ps,ts),'r28_scope_not_current')\n",
         "            r30_stale('revoked_scope',ps,'HOLD:bridge_revoked_dependency')\n"),
        ("            deny('stopped_worker',lambda:call(ps,ts),'HOLD:inactive_generation')\n",
         "            r30_stale('stopped_worker',ps,'HOLD:inactive_generation')\n")]
    for anchor,added in anchors:
        need(code.count(anchor)==1,'r30_hook_anchor');code=code.replace(anchor,added+anchor)
    env=dict(__name__='r30_parent',__file__=str(source),r30_hook=hook,r30_stale=stale)
    with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r30_no_host')) as forbidden:
        exec(compile(code,str(source),'exec'),env);env['run'](repo,out/'replay');forbidden.assert_not_called()
    need(source.read_bytes()==original and inventory(out/'replay')==inventory(d/'r21-r29-independent-normal/replay'),
         'r30_parent_replay')
    need(len(recovery)==len(qualified)==3 and len(faults)==41 and
         set(x['plan_pin'] for x in recovery)==set(rows) and
         set(x['source_plan_pin'] for x in qualified)==set(rows),'r30_counts')
    for p in rows:
        st=m.Store(journals/p,m.load(rb29,ab29,p));need(st.recover()['current_eligibility']=='HOLD','r30_archival_final')
    for name,data in [('cold-recovery',recovery),('live-qualification',qualified),('additional-refusals',faults)]:
        (out/(name+'.json')).write_bytes(raw(data))
    result=dict(status=STATUS,R29_independent_members_rehashed=18,actual_worker_boots=1,
        killed_writers=3,cold_incomplete_refusals=3,cold_repairs=3,cold_reopens=3,retained_research_events=15,
        renewed_source_qualifications=3,additional_refusals=41,exact_parent_replay=True,
        independent_process_recovery=True,exact_prefix_and_inode_preserved=True,final_live_fault_refused=True,
        historical_only_cold_recovery=True,source_cycle_qualification=4,research_cycle_index=5,
        cycle5_execution_eligibility='HOLD',selected_mode='sequential',all_modes_certified=False,
        recursive_parent_worker_replay=False,native_promotion='HOLD',native_cycle5_activated=False,
        canonical_mission_kernel_repaired=False,active_now=False,full_integration=False,formal_descent=False,**m.FLAGS)
    (out/'result.json').write_bytes(raw(result));print(STATUS,flush=True)
if __name__=='__main__':
    if sys.argv[1]=='--child':child(Path(sys.argv[2]).resolve(),Path(sys.argv[3]).resolve(),sys.argv[4],sys.argv[5])
    else:run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())

"""R36 integration Sandbox on an exact add-only overlay of canonical main.
Actual owner qualification; both mode-specific R35 endpoints; final fault and
revocation checks. Main is never written. Historical contracts are not renewed.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import patch
from hashlib import sha256,sha1
import json,os,shutil,subprocess,sys

STATUS='SCOPED_REASSEMBLY_V9_R21_R36_NATIVE_INTEGRATION_SANDBOX_PASS'
MAIN='122bd7399e3993fac2f002666929a901edfa50fc'
MAIN_TREE='af5ae020c2d29dbdedcefa5aea12f8f130444849'
HISTORICAL='3ea6eff7e42dd96af54f8d95af1e814a8e73d1c8'
def need(ok,why):
    if not ok:raise ValueError(why)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)+'\n').encode()
def h(b):return sha256(b).hexdigest()
def blob(b):return sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def git(repo,*args):return subprocess.check_output(['git','-C',str(repo),*args])
def tree(repo,rev):
    result={}
    for row in git(repo,'ls-tree','-r','-z',rev,'runtime').split(b'\0'):
        if not row:continue
        meta,path=row.split(b'\t',1);mode,kind,sha=meta.decode().split()
        need(kind=='blob','r36_overlay_git_kind')
        result[path.decode()]=(mode,sha)
    return result
def disk_bytes(path,mode):
    if mode=='120000':
        need(path.is_symlink(),'r36_overlay_symlink')
        return os.fsencode(os.readlink(path))
    need(path.is_file() and not path.is_symlink(),'r36_overlay_file')
    return path.read_bytes()
def verify_overlay(repo,overlay,manifest):
    base=tree(repo,MAIN)
    added=manifest['additions']
    need(set(base).isdisjoint(added),'r36_overlay_not_additive')
    expected={**base,**{k:(v['mode'],v['git_blob']) for k,v in added.items()}}
    observed={x.relative_to(overlay).as_posix() for x in (overlay/'runtime').rglob('*')
              if x.is_file() or x.is_symlink()}
    need(observed==set(expected),'r36_overlay_inventory')
    for path,(mode,sha) in expected.items():
        data=disk_bytes(overlay/path,mode)
        need(blob(data)==sha,'r36_overlay_byte_mismatch:'+path)
        if path in added:need(h(data)==added[path]['sha256'],'r36_overlay_added_sha256')
    need(manifest['canonical_runtime_members']==len(base) and manifest['added_runtime_members']==len(added),
         'r36_overlay_counts')

def prepare_overlay(repo,historical,overlay,out):
    need(git(repo,'rev-parse',MAIN+'^{tree}').decode().strip()==MAIN_TREE,'r36_main_tree')
    base=tree(repo,MAIN);old=tree(repo,HISTORICAL);head=tree(repo,'HEAD')
    actual={x.relative_to(historical).as_posix() for x in (historical/'runtime').rglob('*')
            if x.is_file() or x.is_symlink()}
    candidates=sorted(actual-set(old))
    need(len(candidates)>30,'r36_overlay_missing_candidates')
    additions={};reused={}
    for path in candidates:
        need(path in head,'r36_overlay_untracked:'+path);mode,sha=head[path]
        data=disk_bytes(historical/path,mode)
        need(blob(data)==sha,'r36_overlay_candidate_blob:'+path)
        row=dict(mode=mode,git_blob=sha,sha256=h(data))
        if path in base:
            need(base[path]==head[path],'r36_overlay_collision:'+path)
            reused[path]=row
        else:
            dst=overlay/path;need(not dst.exists() and not dst.is_symlink(),'r36_overlay_exists')
            dst.parent.mkdir(parents=True,exist_ok=True)
            if mode=='120000':dst.symlink_to(os.fsdecode(data))
            else:shutil.copy2(historical/path,dst)
            additions[path]=row
    manifest=dict(schema='r36-canonical-main-add-only-runtime-overlay',canonical_main=MAIN,
        canonical_main_tree=MAIN_TREE,canonical_runtime_members=len(base),added_runtime_members=len(additions),
        identical_reused_members=len(reused),candidate_source_members=len(candidates),
        additions=additions,reused=reused,existing_main_files_replaced=0,main_written=False)
    verify_overlay(repo,overlay,manifest);out.write_bytes(raw(manifest))
    print('R36 canonical runtime overlay:',len(base),'retained;',len(additions),'added',flush=True)
def run(repo,out):
    sys.path.insert(0,str(repo/'research/minimal_core/integration'))
    import probe_certified_native_segment_store_v9_r21_r35 as p35
    prev,r35=p35.setup(repo)
    from runtime import kuuos_autonomous_mission_cycle_native_integration_v0_22_r36 as m
    d=repo/'research/minimal_core/evidence/integration'
    d35=d/'reassembly-v9-r21-certified-native-segment-store-r35-independent'
    d33=d/'reassembly-v9-r21-native-migration-store-r33-independent'
    rb35,s35=prev.fixed(d35,m.RECEIPT,m.BLOB,
        'SCOPED_REASSEMBLY_V9_R21_R35_CERTIFIED_NATIVE_SEGMENT_STORE_INDEPENDENT_PASS',176)
    rb33,s33=prev.fixed(d33,m.r34.RECEIPT,m.r34.BLOB,prev.STATUS,112)
    need(s35['independent_runner_certified'] is True and s33['independent_runner_certified'] is True,'r36_parent_scope')
    normal=d35/'r21-r35-independent-normal';a35=(normal/'reference-audit.json').read_bytes()
    rows={(x['plan_pin'],x['measurement_mode']):x for x in json.loads(a35)}
    scopes=sorted({p for p,mode in rows});need(len(scopes)==3 and len(rows)==6,'r36_scope_domain')
    _,_,_,d29=prev.paths(repo)
    rb29,_=prev.fixed(d29,prev.R29,'ae75bb6376b54ffe9ef6c09e9f48f58cddb55a59',
        'SCOPED_REASSEMBLY_V9_R21_R29_FRESH_CYCLE_INDEPENDENT_PASS',18)
    ab29=(d29/'r21-r29-independent-normal/independent-fresh-cycles.json').read_bytes()
    source33=d33/'r21-r33-independent-normal'
    out.mkdir(parents=True,exist_ok=False)
    for n in ('parents','stores','journals'):(out/n).mkdir()
    for mode in m.MODES:(out/'stores'/mode).mkdir()
    pairs={}
    for p in scopes:
        root=out/'parents'/p;shutil.copytree(normal/'parents'/p,root)
        shutil.copytree(source33/'journals'/p,out/'journals'/p)
        _,cert,parent=p35.certificate(repo,root,p,'normal')
        _,oc,_=p35.certificate(repo,root,p,'optimized')
        stores=[]
        for mode,c in [('normal',cert),('optimized',oc)]:
            e=rows[p,mode]['endpoint_id'];dst=out/'stores'/mode/e
            shutil.copytree(normal/'stores'/mode/e,dst)
            stores.append(r35.Store(dst,c,parent))
        pairs[p]=tuple(stores)
    baseline=(prev.inventory(d35),prev.inventory(d33))
    archives=lambda:[prev.inventory(out/n) for n in ('parents','stores','journals')]
    initial=archives();reports=[];resources=[];faults=[];saved={};late=[]
    def record(p,case,reason):faults.append(dict(plan_pin=p,case=case,reason=reason,**m.FLAGS))
    def deny(p,case,fn,why,roots=()):
        before=[prev.inventory(x) for x in roots]
        try:fn()
        except ValueError as exc:need(why in str(exc),'r36_wrong_refusal:'+case+':'+str(exc))
        else:raise ValueError('r36_fail_open:'+case)
        need(archives()==initial and before==[prev.inventory(x) for x in roots],'r36_refusal_mutation:'+case)
        record(p,case,why)
    def hook(rb,ab,p,source,boundary,bridge,live,old_ticket,directory,q,z):
        a,b=pairs[p];parent=a.parent
        journal=m.r33.r30.Store(out/'journals'/p,m.r33.r30.load(rb29,ab29,p))
        args=(rb35,a35,a,b,journal,rb,ab,source,boundary,bridge,live,directory,q)
        roots=(source.root,Path(directory))
        before=[prev.inventory(x) for x in roots]
        obs,meas=m.inspect(*args)
        need(obs['source_plan_pin']==p and obs['candidate_native_cycle_index']==4 and
             obs['candidate_research_cycle_index']==7 and obs['review_scope']=='NON_EFFECT_NATIVE_INTEGRATION_REVIEW_CANDIDATE' and
             obs['current_scope_observed'] is True and obs['observation_not_capability'] is True and
             obs['wall_clock_window_start']==obs['wall_clock_window_end']=='EXPIRED' and
             obs['production_contract_in_window'] is False and obs['current_native_execution_eligibility']=='HOLD' and
             obs['current_compute_admission'] is False and obs['new_native_events']==0 and m.flags(obs) and
             meas['observation_pin']==m.pin(obs) and meas['first_wall_clock_ms']<=meas['last_wall_clock_ms'] and
             meas['first_wall_clock_ms']>=json.loads(parent.cert.contract)['expires_at_ms'] and
             tuple(x['stage'] for x in meas['stages'])==m.STAGES and
             all(0<sum(x[k] for x in meas['stages'])<=meas[k]<=meas['limits']['max_'+k]
                 for k in ('wall_ns','process_cpu_ns')) and
             archives()==initial and before==[prev.inventory(x) for x in roots],'r36_positive')
        for case,fn,why in (
            ('wrong_R35_receipt',lambda:m.inspect(rb35+b' ',*args[1:]),'r36_R35_receipt'),
            ('wrong_R35_audit',lambda:m.inspect(rb35,a35+b' ',*args[2:]),'r36_R35_audit'),
            ('swapped_modes',lambda:m.inspect(rb35,a35,b,a,*args[4:]),'r36_mode_pair'),
            ('cross_scope_pair',lambda:m.inspect(rb35,a35,a,pairs[next(x for x in scopes if x!=p)][1],*args[4:]),'r36_parent_identity'),
            ('tight_observation_budget',lambda:m.inspect(*args,limits=m.r32.Limits(max_wall_ns=1)),'r32_wall_budget')):
            deny(p,case,fn,why,roots)
        with TemporaryDirectory(prefix='r36-faults-') as td:
            t=Path(td)
            for label,file in [('partial_seal','seal.json'),('altered_meter','resource-measurement.json')]:
                base=t/label;base.mkdir();dst=base/b.root.name;shutil.copytree(b.root,dst)
                path=dst/file;v=path.read_bytes()
                if label=='partial_seal':path.write_bytes(v[:-1]);why='r36_segment_incomplete:optimized'
                else:path.write_bytes(bytes([v[0]^1])+v[1:]);why='r35_nonprefix:'+file
                trial=r35.Store(dst,b.cert,parent)
                deny(p,label,lambda:m.inspect(rb35,a35,a,trial,*args[4:]),why,(*roots,dst))
            if not late:
                base=t/'late';base.mkdir();dst=base/b.root.name;shutil.copytree(b.root,dst)
                trial=r35.Store(dst,b.cert,parent);path=dst/'resource-measurement.json';v=path.read_bytes()
                real=m.r33.inspect_live;calls=[]
                def inject(*a,**kw):
                    result=real(*a,**kw);calls.append(1);path.write_bytes(bytes([v[0]^1])+v[1:]);return result
                with patch.object(m.r33,'inspect_live',side_effect=inject):
                    try:m.inspect(rb35,a35,a,trial,*args[4:])
                    except ValueError as exc:need('r35_nonprefix:resource-measurement.json' in str(exc),'r36_late_reason:'+str(exc))
                    else:raise ValueError('r36_late_fail_open')
                need(calls==[1] and path.read_bytes()==bytes([v[0]^1])+v[1:] and archives()==initial and
                     before==[prev.inventory(x) for x in roots],'r36_late_fault_reached')
                late.append(dict(plan_pin=p,case='final_pair_divergence',actual_live_qualification_completed=True,
                    qualification_returned=False,retained_parent_unchanged=True,**m.FLAGS))
        reports.append(obs);resources.append(meas);saved[p]=(args,roots)
    def stale(label,p,why):
        args,roots=saved[p];deny(p,label,lambda:m.inspect(*args),why,roots)
    path=repo/'research/minimal_core/integration/probe_live_archival_connection_v9_r21_r28.py'
    original=path.read_bytes();code=original.decode()
    anchors=[
        ('            observations.append(z);return ticket\n',
         '            r36_hook(rb,ab,p,st,bounds[mp],bridges[mp],lives[mp],ticket,records,q,z)\n'),
        ("            deny('old_scope_after_shrink',lambda:call(pa,ta),'r28_scope_not_current')\n",
         "            r36_stale('old_scope_after_shrink',pa,'r28_scope_not_current')\n"
         "            r36_stale('removed_scope_after_shrink',pb,'HOLD:inactive_context')\n"),
        ("            deny('revoked_scope',lambda:call(ps,ts),'r28_scope_not_current')\n",
         "            r36_stale('revoked_scope',ps,'HOLD:bridge_revoked_dependency')\n"),
        ("            deny('stopped_worker',lambda:call(ps,ts),'HOLD:inactive_generation')\n",
         "            r36_stale('stopped_worker',ps,'HOLD:inactive_generation')\n")]
    for anchor,extra in anchors:
        need(code.count(anchor)==1,'r36_hook_anchor');code=code.replace(anchor,extra+anchor)
    env=dict(__name__='r36_parent',__file__=str(path),r36_hook=hook,r36_stale=stale)
    with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r36_no_host')) as forbidden:
        exec(compile(code,str(path),'exec'),env);env['run'](repo,out/'replay');forbidden.assert_not_called()
    need(path.read_bytes()==original and archives()==initial and baseline==(prev.inventory(d35),prev.inventory(d33)) and
         prev.inventory(out/'replay')==prev.inventory(source33/'replay'),'r36_retained_final')
    need(len(reports)==len(resources)==3 and len(faults)==25 and len(late)==1,'r36_counts')
    for name,data in [('integration-observations',reports),('resource-measurements',resources),
                      ('additional-refusals',faults),('late-fault-refusal',late)]:
        (out/(name+'.json')).write_bytes(raw(data))
    result=dict(status=STATUS,R35_independent_files_rehashed=176,R33_independent_files_rehashed=112,
        actual_worker_boots=1,scoped_integrated_observations=3,certified_segment_endpoints_joined=6,
        retained_legacy_events=39,retained_extension_events=30,historical_measurements_bound=6,
        current_observation_measurements=3,actual_wall_clock_expired_refusals=3,additional_refusals=25,
        final_pair_fault_refusals=1,canonical_main_runtime_overlay_exercised=True,
        original_archive_bytes_unchanged=True,mode_semantics_agree=True,observation_not_capability=True,
        scoped_integration_review_candidate=True,new_native_events=0,
        current_compute_admission=False,production_clock_validated=False,whole_worker_cpu_metered=False,
        initial_lock_creation_repair_certified=False,power_loss_safety_proven=False,
        current_native_execution_eligibility='HOLD',native_promotion='HOLD',production_resource_policy='HOLD',
        independent_runner_certified=False,canonical_mission_kernel_repaired=False,
        full_integration=False,formal_descent=False,active_now=False,**m.FLAGS)
    (out/'result.json').write_bytes(raw(result));print(STATUS,flush=True)
if __name__=='__main__':
    args=sys.argv[1:]
    if args[0]=='--prepare-overlay':prepare_overlay(*(Path(x).resolve() for x in args[1:]))
    elif args[0]=='--verify-overlay':
        repo,overlay,manifest=(Path(x).resolve() for x in args[1:])
        verify_overlay(repo,overlay,json.loads(manifest.read_bytes()))
    else:run(Path(args[0]).resolve(),Path(args[1]).resolve())

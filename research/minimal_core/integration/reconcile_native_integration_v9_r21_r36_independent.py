"""R36 independent canonical-overlay and scoped integration qualification.
Rebuild from fixed main and 43 exact source blobs, without historical runtime
assembly. Independently reconstruct the observation from fixed R35/R33 bytes
and a genuinely fresh lower-layer owner observation. Never promote authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
from types import SimpleNamespace
from unittest.mock import patch
from hashlib import sha256,sha1
import json,os,shutil,subprocess,sys

STATUS='SCOPED_REASSEMBLY_V9_R21_R36_NATIVE_INTEGRATION_INDEPENDENT_PASS'
MAIN='122bd7399e3993fac2f002666929a901edfa50fc'
MAIN_TREE='af5ae020c2d29dbdedcefa5aea12f8f130444849'
TESTED='ee9c035a4ad695bf8b023063d638e080d1685234'
SANDBOX='aace746803feb39ecc8d255e1bf37a4811a68a1caa27ac1ea2363c60c62c661f'
SANDBOX_BLOB='cd71f9f3117bb8adfecae8fe97f313e2271b9f48'
OVERLAY='a1833d851d66c1f31c6dbdf4681774ad05ca9fbec8524b8bde60f8d9052451e2'
R35='8b065bff22101126f9e94f4e636bc385170f7f0a53e8bc282374c1c38bb2874c'
R35_BLOB='f07b942238dbbd173681c537050effd057efc8d6'
R33='daf06acf1e5fdb82d1a6c8e14f34fde52878d21a76e17a1f162ee5255c42ff13'
R33_BLOB='3a0ab05d285461a11de72ac4c3c0a1d77fddcc90'
MODES=('normal','optimized')
SCHEMA='kuuos_native_v022_scoped_integration_observation_r36'
SEMANTIC=('origin.json','events.jsonl','state.json','manifest.json')
ORDER=('binding.json',*SEMANTIC,'resource-measurement.json','seal.json')
PARENT_ORDER=('contract.json','legacy-genesis.json','legacy-ledger.jsonl','legacy-snapshot.json',
              'migration.json','native-initial.json','native-events.jsonl','native-state.json',
              'resource-evidence.json','manifest.json')
STAGES=('fixed_pair_certificate','initial_exact_pair','current_source_observation','final_exact_pair_and_owner')
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,
           native_mission_event=False,production_activation=False)
HOLD=dict(current_native_execution_eligibility='HOLD',native_promotion='HOLD',production_resource_policy='HOLD')
def need(ok,why):
    if not ok:raise ValueError(why)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)+'\n').encode()
def h(b):return sha256(b).hexdigest()
def pin(x):return h(raw(x))
def blob(b):return sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def flags(x):return all(x.get(k) is False for k in FLAGS)
def inventory(d):return {x.relative_to(d).as_posix():h(x.read_bytes()) for x in d.rglob('*') if x.is_file()}
def git(repo,*args):return subprocess.check_output(['git','-C',str(repo),*args])
def paths(repo):
    d=repo/'research/minimal_core/evidence/integration'
    return (d/'reassembly-v9-r21-native-integration-r36',
            d/'reassembly-v9-r21-certified-native-segment-store-r35-independent',
            d/'reassembly-v9-r21-native-migration-store-r33-independent')
def fixed(d,sha,bs,status,count):
    b=(d/'receipt.json').read_bytes();r=json.loads(b);i=inventory(d);i.pop('receipt.json')
    need(h(b)==sha and blob(b)==bs and r['status']==status and len(i)==count and i==r['files'],
         'r36i_fixed:'+d.name)
    return r
def git_tree(repo,ref):
    rows={}
    for x in git(repo,'ls-tree','-r','-z',ref,'runtime').split(b'\0'):
        if not x:continue
        metadata,name=x.split(b'\t',1);mode,kind,sha=metadata.decode().split()
        need(kind=='blob','r36i_git_tree_kind');rows[name.decode()]=(mode,sha)
    return rows
def overlay_source(repo):
    s,_,_=paths(repo);b=(s/'r36-overlay.json').read_bytes()
    need(h(b)==OVERLAY and git(repo,'rev-parse',MAIN+'^{tree}').decode().strip()==MAIN_TREE,'r36i_overlay_pin')
    x=json.loads(b);base=git_tree(repo,MAIN);tested=git_tree(repo,TESTED)
    need(x['canonical_main']==MAIN and x['canonical_main_tree']==MAIN_TREE and
         x['canonical_runtime_members']==len(base)==2100 and x['added_runtime_members']==43 and
         x['candidate_source_members']==43 and x['existing_main_files_replaced']==0 and
         x['identical_reused_members']==0 and x['reused']=={} and x['main_written'] is False and
         len(x['additions'])==43 and not set(x['additions'])&set(base),'r36i_overlay_scope')
    additions={}
    for path,row in x['additions'].items():
        mode,sha=tested[path];data=git(repo,'cat-file','blob',sha)
        need((mode,sha)==(row['mode'],row['git_blob']) and h(data)==row['sha256'] and blob(data)==sha,
             'r36i_added_source:'+path)
        additions[path]=(mode,sha,data)
    return base,additions
def check_overlay(repo,root):
    base,added=overlay_source(repo)
    expected={**base,**{k:v[:2] for k,v in added.items()}}
    disk={x.relative_to(root).as_posix() for x in (root/'runtime').rglob('*') if x.is_file() or x.is_symlink()}
    need(disk==set(expected) and len(disk)==2143,'r36i_disk_domain')
    for path,(mode,sha) in expected.items():
        f=root/path
        if mode=='120000':
            need(f.is_symlink(),'r36i_symlink:'+path);data=os.fsencode(os.readlink(f))
        else:
            need(mode in ('100644','100755') and f.is_file() and not f.is_symlink() and
                 bool(f.stat().st_mode&0o100)==(mode=='100755'),'r36i_file_mode:'+path)
            data=f.read_bytes()
        need(blob(data)==sha,'r36i_disk_blob:'+path)
        if path in added:need(data==added[path][2],'r36i_added_bytes:'+path)
    return dict(schema='r36-independent-canonical-runtime-overlay',canonical_main=MAIN,canonical_main_tree=MAIN_TREE,
        sandbox_overlay_sha256=OVERLAY,canonical_members_rehashed=len(base),additional_members_rehashed=len(added),
        total_runtime_members=len(expected),exact_path_domain=True,git_modes_checked=True,
        existing_main_files_replaced=0,historical_runtime_assembly_used=False,main_written=False)
def prepare(repo,root,out):
    _,added=overlay_source(repo)
    for path,(mode,_,data) in added.items():
        dst=root/path;need(not dst.exists() and not dst.is_symlink(),'r36i_overlay_collision:'+path)
        dst.parent.mkdir(parents=True,exist_ok=True)
        if mode=='120000':dst.symlink_to(os.fsdecode(data))
        else:dst.write_bytes(data);dst.chmod(0o755 if mode=='100755' else 0o644)
    out.write_bytes(raw(check_overlay(repo,root)))

def window(contract,ms):
    start=contract['valid_from_ms'];end=contract['expires_at_ms']
    need(type(ms) is int and type(start) is int and type(end) is int and start<end,'r36i_clock_domain')
    if ms>=end:return 'EXPIRED'
    if ms<start:return 'NOT_YET_VALID'
    return 'IN_WINDOW'

def meter_audit(obs,measurement,contract):
    r=measurement;l=r['limits']
    need(r['schema']=='r36-scoped-integration-observation-measurement' and r['observation_pin']==pin(obs) and
         flags(r) and r['observation_only'] is True and r['worker_cpu_metered'] is False and
         r['hard_preemption'] is False and r['resource_scope']=='invoking_process_only' and
         r['cpu_scope']=='invoking_python_process_only' and r['wall_scope']=='elapsed_including_worker_waits' and
         r['production_resource_policy']=='HOLD' and tuple(x['stage'] for x in r['stages'])==STAGES and
         all(type(x[k]) is int and x[k]>=0 for x in r['stages'] for k in ('wall_ns','process_cpu_ns')) and
         all(type(r[k]) is int and 0<sum(x[k] for x in r['stages'])<=r[k]<=l['max_'+k]
             for k in ('wall_ns','process_cpu_ns')) and
         l==dict(max_wall_ns=240_000_000_000,max_process_cpu_ns=180_000_000_000,
                 max_events=5,max_observations=6,max_epistemic_updates=3),'r36i_measurement')
    a,b=r['first_wall_clock_ms'],r['last_wall_clock_ms']
    need(a<=b and window(contract,a)==obs['wall_clock_window_start']=='EXPIRED' and
         window(contract,b)==obs['wall_clock_window_end']=='EXPIRED' and
         obs['production_contract_in_window'] is False,'r36i_wall_clock')

def read_members(root,names):
    return {k:(root/k).read_bytes() for k in names}

def reference(normal,optimized,q,measurement,r35,r33,rows,qualifications):
    """Independent observation constructed from certified bytes and captured live q."""
    parent=normal.parent;p=parent.cert.source_plan_pin
    need(optimized.parent is parent and normal.cert.source_plan_pin==optimized.cert.source_plan_pin==p,
         'r36i_reference_scope')
    old=read_members(parent.root,PARENT_ORDER)
    for exe in MODES:
        stem='r21-r35-independent-'+exe+'/parents/'+p+'/'
        need(all(r35['files'][stem+k]==h(v) for k,v in old.items()),'r36i_r35_parent')
        stem='r21-r33-independent-'+exe+'/stores/'+p+'/'
        need(all(r33['files'][stem+k]==h(v) for k,v in old.items()),'r36i_r33_parent')
    pair={}
    for mode,st in zip(MODES,(normal,optimized)):
        data=read_members(st.root,ORDER);binding=json.loads(data['binding.json']);seal=json.loads(data['seal.json'])
        ep=h(data['binding.json']);row=rows[p,mode]
        need(st.root.name==ep==row['endpoint_id']==seal['endpoint_id'] and binding['measurement_mode']==mode and
             binding['source_plan_pin']==p and binding['independent_receipt_sha256']==r35['R34_independent_receipt_sha256'] and
             binding['certified_segment_member_pins']=={k:h(data[k]) for k in ORDER[1:-1]} and
             seal['member_pins']=={k:h(data[k]) for k in ORDER[:-1]} and
             row['exact_reference_pins']=={k:h(v) for k,v in data.items()} and
             row['resource_measurement_pin']==h(data['resource-measurement.json']) and
             (st.root/'.native-segment-v022-r35.lock').read_bytes()==b'' and all(flags(x) for x in (row,binding,seal)),
             'r36i_reference_binding:'+mode)
        for exe in MODES:
            stem='r21-r35-independent-'+exe+'/stores/'+mode+'/'+ep+'/'
            need(all(r35['files'][stem+k]==h(v) for k,v in data.items()),'r36i_endpoint_bytes:'+mode+':'+exe)
        pair[mode]=(ep,data)
    a,b=(pair[x][1] for x in MODES)
    need(all(a[k]==b[k] for k in SEMANTIC) and a['resource-measurement.json']!=b['resource-measurement.json'],
         'r36i_semantic_pair')
    origin=json.loads(a['origin.json']);state=json.loads(a['state.json']);prior=json.loads(old['native-state.json'])
    events=[json.loads(x) for x in a['events.jsonl'].splitlines()]
    plan=events[-1]['payload'];learning=events[2]['payload']['learning']
    need(len(events)==5 and len(old['legacy-ledger.jsonl'].splitlines())==13 and
         len(old['native-events.jsonl'].splitlines())==5 and
         [e['event_index'] for e in events]==list(range(19,24)) and
         events[0]['source_cycle_state_digest']==prior['mission_cycle_state_digest']==origin['parent_terminal_digest'] and
         origin['parent_manifest_pin']==h(old['manifest.json']) and origin['parent_event_bytes_sha256']==h(old['native-events.jsonl']) and
         origin['source_plan_pin']==p and q==qualifications[p] and pin(q)==origin['current_source_observation_pin'] and
         q['source_scope_pin']==origin['scope_pin'] and q['observation_not_capability'] is True and flags(q) and
         (state['event_count'],state['extension_event_count'],state['cycle_index'],state['research_cycle_index'],state['current_phase'])==(23,10,4,7,'plan') and
         state['current_plan_pin']==pin(plan) and state['pending_learning_pin']==pin(learning)==plan['future_learning_pin'] and
         learning['future_only'] is True and learning['active_now'] is False and
         (learning['active_from_native_cycle'],learning['active_from_research_cycle'])==(4,7) and
         plan['requires_fresh_qualification'] is True and all(flags(x) for x in (origin,state,plan,learning)),
         'r36i_reference_chain')
    contract=json.loads(old['contract.json'])
    ca,cb=(window(contract,measurement[x]) for x in ('first_wall_clock_ms','last_wall_clock_ms'))
    exact_pair=dict(parent_manifest_pin=h(old['manifest.json']),endpoint_pins={k:v[0] for k,v in pair.items()},
        seal_pins={k:h(v[1]['seal.json']) for k,v in pair.items()},
        resource_pins={k:h(v[1]['resource-measurement.json']) for k,v in pair.items()})
    obs=dict(schema=SCHEMA,source_plan_pin=p,scope_pin=origin['scope_pin'],R35_receipt_sha256=R35,
        exact_pair=exact_pair,source_observation_pin=pin(q),candidate_terminal_digest=state['mission_cycle_state_digest'],
        candidate_native_cycle_index=4,candidate_research_cycle_index=7,legacy_events=13,extension_events=10,
        next_plan_pin=state['current_plan_pin'],future_learning_pin=state['pending_learning_pin'],
        current_scope_observed=True,mode_semantics_agree=True,historical_measurements_distinct=True,
        old_archive_retained=True,observation_not_capability=True,requires_fresh_qualification_at_use=True,
        wall_clock_window_start=ca,wall_clock_window_end=cb,production_clock_validated=False,
        production_contract_in_window=ca==cb=='IN_WINDOW',review_scope='NON_EFFECT_NATIVE_INTEGRATION_REVIEW_CANDIDATE',
        new_native_events=0,current_compute_admission=False,current_scoped_observation_metered=True,active_now=False,
        **HOLD,**FLAGS)
    return obs,contract

def run(repo,out):
    s,d35,d33=paths(repo)
    sr=fixed(s,SANDBOX,SANDBOX_BLOB,'SCOPED_REASSEMBLY_V9_R21_R36_NATIVE_INTEGRATION_SANDBOX_PASS',209)
    r35=fixed(d35,R35,R35_BLOB,'SCOPED_REASSEMBLY_V9_R21_R35_CERTIFIED_NATIVE_SEGMENT_STORE_INDEPENDENT_PASS',176)
    r33=fixed(d33,R33,R33_BLOB,'SCOPED_REASSEMBLY_V9_R21_R33_NATIVE_MIGRATION_STORE_INDEPENDENT_PASS',112)
    need(sr['tested_head']==TESTED and sr['run_id']=='48540124434' and sr['canonical_main']==MAIN and
         sr['canonical_main_tree']==MAIN_TREE and sr['canonical_runtime_members']==2100 and sr['added_runtime_members']==43 and
         sr['R35_independent_receipt_sha256']==R35 and sr['normal_optimized_semantic_exact'] is True and
         sr['independent_runner_certified'] is False and sr['existing_main_files_replaced']==0 and
         r35['independent_runner_certified'] is True and r33['independent_runner_certified'] is True and
         all(flags(x) for x in (sr,r35,r33)),'r36i_parent_scope')
    sys.path.insert(0,str(repo/'research/minimal_core/integration'))
    import probe_certified_native_segment_store_v9_r21_r35 as p35
    p35.setup(repo)
    from runtime import kuuos_autonomous_mission_cycle_native_integration_v0_22_r36 as m
    rows={(x['plan_pin'],x['measurement_mode']):x for x in json.loads(
        (d35/'r21-r35-independent-normal/reference-audit.json').read_bytes())}
    qualifications={x['source_plan_pin']:x for x in json.loads(
        (d33/'r21-r33-independent-normal/independent-live-qualification.json').read_bytes())}
    need(len(rows)==6 and len(qualifications)==3,'r36i_domain')
    out.mkdir(parents=True,exist_ok=False)
    saved={};saved_measurements={}
    for mode in MODES:
        root=s/('r21-r36-'+mode)
        saved[mode]={x['source_plan_pin']:x for x in json.loads((root/'integration-observations.json').read_bytes())}
        saved_measurements[mode]={o['source_plan_pin']:r for o,r in zip(
            json.loads((root/'integration-observations.json').read_bytes()),
            json.loads((root/'resource-measurements.json').read_bytes()),strict=True)}
        need(len(saved[mode])==len(saved_measurements[mode])==3,'r36i_saved_scope')
    reports=[];faults=[];clock_cases=[];regression=[]
    def actual(*args):
        normal,optimized=args[2:4];p=normal.cert.source_plan_pin
        parent=normal.parent
        roots=(parent.root,normal.root,optimized.root,args[4].root,args[7].root,Path(args[11]))
        before=[inventory(x) for x in roots];real=m.r33.inspect_live;fresh=[]
        def capture(*a,**kw):
            q=real(*a,**kw);fresh.append(q);return q
        with patch.object(m.r33,'inspect_live',side_effect=capture):
            obs,measurement=m.inspect(*args)
        need(len(fresh)==1,'r36i_actual_lower_observation')
        expected,contract=reference(normal,optimized,fresh[0],measurement,r35,r33,rows,qualifications)
        need(raw(obs)==raw(expected),'r36i_independent_reference')
        meter_audit(obs,measurement,contract)
        for mode in MODES:
            need(raw(saved[mode][p])==raw(expected),'r36i_sandbox_observation:'+mode)
            meter_audit(saved[mode][p],saved_measurements[mode][p],contract)
        # Try using the just-returned integration observation as an old lower-layer ticket.
        boundary,bridge,live,directory,record_pin=args[8:13]
        try:boundary.read_retained(bridge,live,4,obs,directory,record_pin)
        except ValueError as exc:need('r21_stale_or_wrong_live_ticket' in str(exc),'r36i_wrong_ticket_refusal:'+str(exc))
        else:raise ValueError('r36i_observation_capability')
        faults.append(dict(plan_pin=p,case='integration_observation_as_ticket',reason='r21_stale_or_wrong_live_ticket',**FLAGS))
        with TemporaryDirectory(prefix='r36i-pair-fault-') as td:
            root=Path(td)/normal.root.name;shutil.copytree(normal.root,root)
            path=root/'seal.json';b=path.read_bytes();path.write_bytes(bytes([b[0]^1])+b[1:])
            trial=m.r35.Store(root,normal.cert,parent);snapshot=inventory(root)
            try:m.inspect(*args[:2],trial,optimized,*args[4:])
            except ValueError as exc:need('r35_nonprefix:seal.json' in str(exc),'r36i_wrong_seal_refusal:'+str(exc))
            else:raise ValueError('r36i_bad_seal_accepted')
            need(inventory(root)==snapshot,'r36i_bad_seal_mutation')
            faults.append(dict(plan_pin=p,case='normal_seal_divergence',reason='r35_nonprefix:seal.json',**FLAGS))
        if not clock_cases:
            start,end=(contract[k] for k in ('valid_from_ms','expires_at_ms'))
            for label,ms,expected_class in [('before',start-1,'NOT_YET_VALID'),('start',start,'IN_WINDOW'),
                ('last_valid',end-1,'IN_WINDOW'),('end',end,'EXPIRED'),('after',end+1,'EXPIRED')]:
                need(window(contract,ms)==m.clock_window(contract,ms)==expected_class,'r36i_clock_edge')
                clock_cases.append(dict(case=label,classification=expected_class,synthetic_boundary_only=True,**FLAGS))
            try:m.clock_window(contract,True)
            except ValueError as exc:need('r36_clock_domain' in str(exc),'r36i_bad_clock_refusal')
            else:raise ValueError('r36i_bad_clock_accepted')
            clock_cases.append(dict(case='bool_time',classification='REFUSED',synthetic_boundary_only=True,**FLAGS))
            # Real live source observation still runs; only the wall clock at the two
            # boundary reads is injected. A regression must not return a qualification.
            values=iter((20_000_000,19_000_000));reached=[]
            def sample():
                v=next(values);reached.append(v);return v
            with patch.object(m,'time',SimpleNamespace(time_ns=sample)):
                try:m.inspect(*args)
                except ValueError as exc:need('r36_clock_regression' in str(exc),'r36i_clock_regression_reason:'+str(exc))
                else:raise ValueError('r36i_clock_regression_open')
            need(reached==[20_000_000,19_000_000],'r36i_clock_regression_reached')
            regression.append(dict(plan_pin=p,case='synthetic_wall_clock_regression',real_live_evaluation=True,
                two_clock_reads=True,qualification_returned=False,reason='r36_clock_regression',**FLAGS))
        need(before==[inventory(x) for x in roots],'r36i_positive_mutation')
        reports.append(dict(plan_pin=p,reference_observation_pin=pin(expected),fresh_lower_observation_pin=pin(fresh[0]),
            exact_sandbox_observations=2,saved_measurements_audited=2,fresh_measurement_audited=True,
            expired_clock_observed=True,production_eligibility='HOLD',**FLAGS))
        return obs,measurement
    src=repo/'research/minimal_core/integration/probe_native_integration_v9_r21_r36.py'
    original=src.read_bytes();code=original.decode()
    anchor='        obs,meas=m.inspect(*args)\n'
    need(code.count(anchor)==1,'r36i_orchestration_anchor')
    code=code.replace(anchor,'        obs,meas=r36i_actual(*args)\n')
    env=dict(__name__='r36i_orchestration',__file__=str(src),r36i_actual=actual)
    exec(compile(code,str(src),'exec'),env);env['run'](repo,out/'fresh')
    need(src.read_bytes()==original and len(reports)==3 and len(faults)==6 and
         len(clock_cases)==6 and len(regression)==1,'r36i_matrix')
    fresh=out/'fresh'
    for k in ('integration-observations.json','additional-refusals.json','late-fault-refusal.json','result.json'):
        need((fresh/k).read_bytes()==(s/'r21-r36-normal'/k).read_bytes(),'r36i_semantic:'+k)
    for n,v in [('reference-audit',reports),('additional-refusals',faults),
                ('clock-boundary-checks',clock_cases),('clock-regression-refusal',regression)]:
        (out/(n+'.json')).write_bytes(raw(v))
    result=dict(status=STATUS,R36_sandbox_files_rehashed=209,R35_independent_files_rehashed=176,
        R33_independent_files_rehashed=112,actual_worker_boots=1,independent_integrated_observations=3,
        independent_endpoint_pairs=3,independent_endpoints=6,fixed_sandbox_measurements_audited=6,
        fresh_measurements_audited=3,actual_expired_clock_observations=3,original_refusals_replayed=25,
        original_late_fault_refusals=1,additional_refusals=6,clock_boundary_checks=6,clock_regression_refusals=1,
        exact_reference_match=True,old_archive_unchanged=True,observation_not_capability=True,
        scoped_integration_review_candidate=True,production_clock_validated=False,production_contract_in_window=False,
        whole_worker_cpu_metered=False,initial_lock_creation_repair_certified=False,power_loss_safety_proven=False,
        current_compute_admission=False,new_native_events=0,canonical_mission_kernel_repaired=False,
        full_integration=False,formal_descent=False,active_now=False,**HOLD,**FLAGS)
    (out/'independent-result.json').write_bytes(raw(result));print(STATUS,flush=True)
if __name__=='__main__':
    args=sys.argv[1:]
    if args[0]=='--prepare-overlay':prepare(*(Path(x).resolve() for x in args[1:]))
    elif args[0]=='--verify-overlay':
        repo,root,receipt=(Path(x).resolve() for x in args[1:])
        need(raw(check_overlay(repo,root))==receipt.read_bytes(),'r36i_final_overlay')
    else:run(Path(args[0]).resolve(),Path(args[1]).resolve())

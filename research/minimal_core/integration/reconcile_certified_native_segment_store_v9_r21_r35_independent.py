"""R35 independent reconstruction of the exact externally certified endpoint.
No R35 fixed/endpoint constructor is used to produce the reference bytes.
Real interrupted writes at distinct byte cuts and fail-closed initial lock.
All conclusions remain historical and do not grant execution authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
from dataclasses import replace
from unittest.mock import patch
from hashlib import sha256,sha1
import json,os,signal,shutil,subprocess,sys

STATUS='SCOPED_REASSEMBLY_V9_R21_R35_CERTIFIED_NATIVE_SEGMENT_STORE_INDEPENDENT_PASS'
SANDBOX='0ea0f285dc9290db628d71a9310fd895451977c4ce09a408c9f8ca19a1ba197d'
SANDBOX_BLOB='80974725c2795b7b4e0abd066d823d8fe9569203'
R34='0b7db3f40e8617159c594d458355ce7e3eb2e22b91dd1d77877244a1b95f1344'
R34_BLOB='ccd45fc07111359f97234e34df3e46b1c105a8f1'
R33='daf06acf1e5fdb82d1a6c8e14f34fde52878d21a76e17a1f162ee5255c42ff13'
R33_BLOB='3a0ab05d285461a11de72ac4c3c0a1d77fddcc90'
AUDIT='dd66ba16886b5d16dd8ff5c2115cd7fdb7fd12adbeea0996448124ca67803c9d'
SCHEMA='kuuos_native_v022_certified_successor_segment_store_r35'
SEMANTIC=('origin.json','events.jsonl','state.json','manifest.json')
SEGMENT=(*SEMANTIC,'resource-measurement.json')
ORDER=('binding.json',*SEGMENT,'seal.json')
LOCK='.native-segment-v022-r35.lock'
MODES=('normal','optimized')
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,
           native_mission_event=False,production_activation=False)
HOLD=dict(current_native_execution_eligibility='HOLD',native_promotion='HOLD',production_resource_policy='HOLD')
def need(ok,why):
    if not ok:raise ValueError(why)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)+'\n').encode()
def h(b):return sha256(b).hexdigest()
def pins(d):return {k:h(v) if v is not None else None for k,v in d.items()}
def read(root,names=ORDER):return {k:(root/k).read_bytes() if (root/k).is_file() else None for k in names}
def inventory(d):return {x.relative_to(d).as_posix():h(x.read_bytes()) for x in d.rglob('*') if x.is_file()}
def flags(x):return all(x.get(k) is False for k in FLAGS)
def fixed(d,sha,blob,status,count):
    b=(d/'receipt.json').read_bytes();r=json.loads(b);i=inventory(d);i.pop('receipt.json')
    need(h(b)==sha and sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()==blob and
         r['status']==status and len(i)==count and i==r['files'],'r35i_fixed:'+d.name)
    return r
def paths(repo):
    d=repo/'research/minimal_core/evidence/integration'
    return (d/'reassembly-v9-r21-certified-native-segment-store-r35',
            d/'reassembly-v9-r21-live-native-cycle-r34-independent',
            d/'reassembly-v9-r21-native-migration-store-r33-independent')
def setup(repo):
    sys.path.insert(0,str(repo/'research/minimal_core/integration'))
    import probe_certified_native_segment_store_v9_r21_r35 as probe
    _,m=probe.setup(repo)
    return probe,m
def cut(name,full):
    n=len(full[name]);need(n>3,'r35i_cut_size')
    return 1 if ORDER.index(name)%2==0 else n-1
def reference(d34,r34,d33,r33,p,mode,row):
    """Construct independently from the fixed R34 archive and R33 member map."""
    stem='r21-r34-independent-';prefix=stem+mode+'/fresh/successors/'+p+'/'
    data=read(d34/prefix,SEGMENT);need(all(type(v) is bytes for v in data.values()),'r35i_reference_members')
    sp=pins(data);semantic={k:sp[k] for k in SEMANTIC}
    need(all(r34['files'][prefix+k]==v for k,v in sp.items()) and
         row['exact_reference_members']==semantic and flags(row),'r35i_reference_pin')
    for x in MODES:
        need(all(r34['files'][stem+x+'/reference/'+p+'/'+k]==v and
                 r34['files'][stem+x+'/fresh/successors/'+p+'/'+k]==v for k,v in semantic.items()),
             'r35i_reference_modes')
    oldprefix='r21-r33-independent-normal/stores/'+p+'/'
    old_manifest=(d33/oldprefix/'manifest.json').read_bytes()
    old_state=(d33/oldprefix/'native-state.json').read_bytes()
    old_events=(d33/oldprefix/'native-events.jsonl').read_bytes()
    need(all(r33['files'][oldprefix+k]==h(v) for k,v in
             [('manifest.json',old_manifest),('native-state.json',old_state),('native-events.jsonl',old_events)]),
         'r35i_parent_member')
    origin=json.loads(data['origin.json']);manifest=json.loads(data['manifest.json'])
    state=json.loads(data['state.json']);prior=json.loads(old_state);om=json.loads(old_manifest)
    need(origin['parent_receipt_sha256']==R33 and origin['source_plan_pin']==p==om['source_plan_pin'] and
         origin['scope_pin']==om['scope_pin']==manifest['scope_pin'] and
         origin['parent_manifest_pin']==h(old_manifest) and origin['parent_event_bytes_sha256']==h(old_events) and
         origin['parent_terminal_digest']==prior['mission_cycle_state_digest']==om['candidate_terminal_digest'] and
         manifest['member_pins']=={k:sp[k] for k in SEMANTIC[:-1]} and
         manifest['candidate_terminal_digest']==state['mission_cycle_state_digest'] and
         (state['event_count'],state['extension_event_count'],state['cycle_index'],state['research_cycle_index'])==(23,10,4,7)
         and all(flags(x) for x in (origin,manifest,state)),'r35i_parent_relation')
    events=[json.loads(l) for l in data['events.jsonl'].splitlines()]
    need(len(events)==5 and [x['to_phase'] for x in events]==['observe','verify','learn','replan','plan'] and
         [x['event_index'] for x in events]==list(range(19,24)) and
         events[0]['previous_extension_event_digest']==prior['last_extension_event_digest'] and
         events[0]['source_cycle_state_digest']==prior['mission_cycle_state_digest'] and
         all(x['previous_extension_event_digest']==y['mission_cycle_event_digest'] for x,y in zip(events[1:],events)) and
         events[-1]['mission_cycle_event_digest']==state['last_extension_event_digest'] and
         all(flags(x) and x['metadata']=={'effectful':False} and
             x['artifact_digest']==h(raw(x['payload'])) and
             x['mission_cycle_event_digest']==h(raw({k:v for k,v in x.items() if k!='mission_cycle_event_digest'})[:-1])
             for x in events),'r35i_event_chain')
    meas=json.loads(data['resource-measurement.json']);limits=meas['limits']
    need(meas['manifest_pin']==sp['manifest.json'] and raw(meas)==data['resource-measurement.json'] and
         meas['schema']=='r34-current-scoped-compute-measurement' and meas['accepted_within_research_limits'] is True and
         (meas['observed_events'],meas['observed_isolated_observations'],meas['observed_epistemic_updates'])==(5,6,3) and
         all(type(meas[k]) is int and 0<sum(s[k] for s in meas['stages'])<=meas[k]<=limits['max_'+k]
             for k in ('wall_ns','process_cpu_ns')) and meas['cpu_scope']=='invoking_python_process_only' and
         meas['hard_preemption'] is False and meas['persistence_time_included'] is False and
         meas['compute_cost_conversion'] is None and flags(meas),'r35i_measurement')
    binding=dict(schema=SCHEMA,source_plan_pin=p,scope_pin=om['scope_pin'],measurement_mode=mode,
        independent_receipt_sha256=R34,reference_audit_sha256=AUDIT,parent_receipt_sha256=R33,
        parent_manifest_pin=h(old_manifest),parent_terminal_digest=prior['mission_cycle_state_digest'],
        candidate_terminal_digest=state['mission_cycle_state_digest'],certified_segment_member_pins=sp,
        measurement_historical_only=True,current_compute_admission=False,**HOLD,**FLAGS)
    full={'binding.json':raw(binding),**data};endpoint=h(full['binding.json'])
    full['seal.json']=raw(dict(schema=SCHEMA,endpoint_id=endpoint,member_pins=pins(full),
        historical_only=True,external_certificate_bound=True,active_now=False,
        current_compute_admission=False,**HOLD,**FLAGS))
    need(tuple(full)==ORDER,'r35i_reference_order')
    return endpoint,full
def expected_result(p,mode,endpoint,full,before,status):
    return dict(schema=SCHEMA,status=status,endpoint_id=endpoint,measurement_mode=mode,source_plan_pin=p,
        binding_pin=h(full['binding.json']),seal_pin=h(full['seal.json']),
        resource_measurement_pin=h(full['resource-measurement.json']),surface_pins=pins(full),
        appended_bytes={k:len(v)-len(before[k] or b'') for k,v in full.items()},
        exact_endpoint=True,retained_prefix=True,external_certificate_bound=True,historical_only=True,
        measurement_historical_only=True,current_compute_admission=False,active_now=False,**HOLD,**FLAGS)
def child(repo,parentroot,root,p,mode,action):
    probe,m=setup(repo);_,cert,parent=probe.certificate(repo,parentroot,p,mode)
    st=m.Store(root,cert,parent)
    if action=='init-before-lock':
        real=m.r24._exclusive
        def kill(path,data):
            if path==root/LOCK:
                need(root.is_dir() and not list(root.iterdir()),'r35i_initial_cut')
                os.kill(os.getpid(),signal.SIGKILL)
                raise ValueError('r35i_initial_writer_survived')
            return real(path,data)
        with patch.object(m.r24,'_exclusive',side_effect=kill):st.initialize()
        raise ValueError('r35i_initial_fault_not_reached')
    if action in ORDER:
        real=m.r26._append
        def interrupted(dst,name,old,extra):
            if name!=action:return real(dst,name,old,extra)
            need(old is None and len(extra)>3,'r35i_write_cut_domain')
            real(dst,name,old,extra[:cut(name,{name:extra})])
            os.kill(os.getpid(),signal.SIGKILL)
            raise ValueError('r35i_writer_survived')
        with patch.object(m.r26,'_append',side_effect=interrupted):st.recover(repair=True)
        raise ValueError('r35i_fault_not_reached')
    if action=='lock_probe':
        try:
            with st._locked(blocking=False):raise ValueError('r35i_split_lock')
        except BlockingIOError:print('BLOCKED',flush=True)
        return
    need(action in ('repair','recover'),'r35i_child_action')
    print(raw(st.recover(repair=action=='repair')).decode().rstrip('\n'),flush=True)

def run(repo,out):
    probe,m=setup(repo);s,d34,d33=paths(repo)
    sr=fixed(s,SANDBOX,SANDBOX_BLOB,'SCOPED_REASSEMBLY_V9_R21_R35_CERTIFIED_NATIVE_SEGMENT_STORE_SANDBOX_PASS',174)
    r34=fixed(d34,R34,R34_BLOB,'SCOPED_REASSEMBLY_V9_R21_R34_LIVE_NATIVE_CYCLE_INDEPENDENT_PASS',170)
    r33=fixed(d33,R33,R33_BLOB,'SCOPED_REASSEMBLY_V9_R21_R33_NATIVE_MIGRATION_STORE_INDEPENDENT_PASS',112)
    need(sr['tested_head']=='3123e6d35b2906c2b630303555d64850d56f4e67' and sr['run_id']=='48534260135' and
         sr['R34_independent_receipt_sha256']==R34 and sr['R33_independent_receipt_sha256']==R33 and
         sr['normal_optimized_exact'] is True and sr['independent_runner_certified'] is False and
         sr['real_interrupted_repairs']==42 and sr['additional_refusals']==162 and
         sr['unbound_meter_refusals']==12 and sr['distinct_certified_endpoints']==6 and
         r34['independent_runner_certified'] is True and r33['independent_runner_certified'] is True and
         r34['standalone_meter_acceptances']==3 and all(flags(x) for x in (sr,r34,r33)),'r35i_receipt_scope')
    ab=(d34/'r21-r34-independent-normal/reference-audit.json').read_bytes()
    need(h(ab)==AUDIT and r34['files']['r21-r34-independent-normal/reference-audit.json']==AUDIT and
         r34['files']['r21-r34-independent-optimized/reference-audit.json']==AUDIT,'r35i_reference_audit')
    rows={x['plan_pin']:x for x in json.loads(ab)};scopes=sorted(rows);need(len(scopes)==3,'r35i_scopes')
    sandbox_audit={}
    for mode in MODES:
        b=(s/('r21-r35-'+mode)/'cold-recovery.json').read_bytes()
        a=json.loads(b)
        need(len(a)==42 and raw(a)==b,'r35i_sandbox_recovery_domain')
        sandbox_audit[mode]={(x['plan_pin'],x['measurement_mode'],x['torn_surface']):x for x in a}
        need(len(sandbox_audit[mode])==42,'r35i_sandbox_recovery_unique')
    out.mkdir(parents=True,exist_ok=False);parents=out/'parents';parents.mkdir();stores=out/'stores';stores.mkdir()
    for p in scopes:shutil.copytree(d33/'r21-r33-independent-normal/stores'/p,parents/p)
    original=inventory(parents);baseline=(inventory(s),inventory(d34),inventory(d33))
    rt=Path(m.__file__).resolve().parents[1];script=Path(__file__).resolve()
    reports=[];repairs=[];faults=[];initial_faults=[]
    refs={(p,mode):reference(d34,r34,d33,r33,p,mode,rows[p]) for p in scopes for mode in MODES}
    need(len(set(x[0] for x in refs.values()))==6,'r35i_distinct_endpoints')
    def cold(root,p,mode,action):
        return subprocess.run([sys.executable,'-I','-B',*(['-O'] if sys.flags.optimize else []),'-c',
            'import sys,runpy;sys.path.insert(0,sys.argv[1]);sys.argv=sys.argv[2:];runpy.run_path(sys.argv[0],run_name="__main__")',
            str(rt),str(script),'--child',str(repo),str(parents/p),str(root),p,mode,action],
            capture_output=True,check=False,timeout=90)
    def response(proc,why):
        need(proc.returncode==0,why+':'+proc.stderr.decode());return json.loads(proc.stdout)
    def record(p,mode,case,reason):
        faults.append(dict(plan_pin=p,measurement_mode=mode,case=case,reason=reason,**FLAGS))
    def deny(p,mode,case,fn,reason,root):
        before=inventory(root)
        try:fn()
        except ValueError as ex:need(reason in str(ex),'r35i_wrong_refusal:'+case+':'+str(ex))
        else:raise ValueError('r35i_fail_open:'+case)
        need(inventory(root)==before,'r35i_refusal_mutation:'+case)
        record(p,mode,case,reason)
    for mode in MODES:
        (stores/mode).mkdir()
        for p in scopes:
            endpoint,full=refs[p,mode];_,cert,parent=probe.certificate(repo,parents/p,p,mode)
            need(m.endpoint_id(cert,parent)==endpoint,'r35i_actual_id')
            for exe in MODES:
                saved=s/('r21-r35-'+exe)/'stores'/mode/endpoint
                need(read(saved)==full and (saved/LOCK).read_bytes()==b'' and
                     inventory(saved)==dict(pins(full),**{LOCK:h(b'')}),'r35i_sandbox_bytes')
                for name in ORDER:
                    row=sandbox_audit[exe][p,mode,name];i=ORDER.index(name)
                    midpoint={k:full[k] if j<i else full[k][:len(full[k])//2] if j==i else None for j,k in enumerate(ORDER)}
                    need(row['endpoint_id']==endpoint and row['cut_bytes']==len(full[name])//2 and
                         row['killed_writer'] is True and row['idempotent_repair'] is True and
                         row['existing_inodes_preserved'] is True and flags(row) and
                         row['repair']==expected_result(p,mode,endpoint,full,midpoint,'APPENDED') and
                         row['reopen']==expected_result(p,mode,endpoint,full,full,'RECOVERED'),'r35i_sandbox_crash_audit')
            for name in ORDER:
                with TemporaryDirectory(prefix='r35i-interrupted-') as td:
                    root=Path(td)/endpoint;st=m.Store(root,cert,parent);st.initialize()
                    killed=cold(root,p,mode,name)
                    need(killed.returncode==-signal.SIGKILL,'r35i_kill:'+killed.stderr.decode())
                    i=ORDER.index(name);n=cut(name,full)
                    want={k:full[k] if j<i else full[k][:n] if j==i else None for j,k in enumerate(ORDER)}
                    need(read(root)==want and n!=len(full[name])//2,'r35i_distinct_prefix')
                    inode={k:(root/k).stat().st_ino for k,v in want.items() if v is not None}
                    lock=(root/LOCK).stat().st_ino
                    refused=cold(root,p,mode,'recover')
                    need(refused.returncode!=0 and b'r35_incomplete_endpoint' in refused.stderr and
                         read(root)==want,'r35i_incomplete_refusal')
                    record(p,mode,'cold_incomplete:'+name,'r35_incomplete_endpoint')
                    repaired=response(cold(root,p,mode,'repair'),'r35i_cold_repair')
                    reopened=response(cold(root,p,mode,'recover'),'r35i_cold_reopen')
                    again=st.recover(repair=True)
                    need(repaired==expected_result(p,mode,endpoint,full,want,'APPENDED') and
                         reopened==again==expected_result(p,mode,endpoint,full,full,'RECOVERED') and
                         read(root)==full and all((root/k).stat().st_ino==v for k,v in inode.items()) and
                         (root/LOCK).stat().st_ino==lock,'r35i_exact_repair')
                    repairs.append(dict(plan_pin=p,measurement_mode=mode,endpoint_id=endpoint,torn_surface=name,
                        killed_writer=True,cut_bytes=n,cut_policy='one_byte' if i%2==0 else 'last_byte_missing',
                        existing_inodes_preserved=True,idempotent_repair=True,repair=repaired,reopen=reopened,**FLAGS))
                    if name=='seal.json':shutil.copytree(root,stores/mode/endpoint)
            root=stores/mode/endpoint;st=m.Store(root,cert,parent)
            with st._locked():
                lock=(root/LOCK).stat().st_ino
                blocked=cold(root,p,mode,'lock_probe')
                need(blocked.returncode==0 and blocked.stdout==b'BLOCKED\n' and
                     (root/LOCK).stat().st_ino==lock,'r35i_lock_exclusion')
            record(p,mode,'second_writer_excluded','r35i_lock_exclusion')
            othermode=next(x for x in MODES if x!=mode)
            _,oc,_=probe.certificate(repo,parents/p,p,othermode)
            otherp=next(x for x in scopes if x!=p)
            _,sc,_=probe.certificate(repo,parents/otherp,otherp,mode)
            deny(p,mode,'cross_mode_measurement',lambda:m.Store(root,replace(cert,resource=oc.resource),parent),
                 'r35_receipt_member:'+mode,root)
            deny(p,mode,'cross_scope_certificate',lambda:m.Store(root,sc,parent),'r35_scope',root)
            with TemporaryDirectory(prefix='r35i-faults-') as td:
                t=Path(td);d=t/'init';d.mkdir();initial=d/endpoint
                killed=cold(initial,p,mode,'init-before-lock')
                need(killed.returncode==-signal.SIGKILL and initial.is_dir() and
                     not list(initial.iterdir()),'r35i_initial_kill')
                refusal=cold(initial,p,mode,'repair')
                need(refusal.returncode!=0 and b'r24_missing_or_unreadable:' in refusal.stderr and
                     not list(initial.iterdir()),'r35i_initial_fail_closed')
                record(p,mode,'initial_lock_absent','r24_missing_or_unreadable')
                initial_faults.append(dict(plan_pin=p,measurement_mode=mode,endpoint_id=endpoint,
                    killed_before_lock_creation=True,empty_root_retained=True,repair_refused=True,**FLAGS))
                x=json.loads(full['resource-measurement.json']);x['wall_ns']=0;altered=raw(x)
                deny(p,mode,'unbound_meter_certificate',lambda:m.Store(root,replace(cert,resource=altered),parent),
                     'r35_receipt_member:'+mode,root)
                for label in ('local_unbound_meter','resealed_unbound_meter','missing_resource'):
                    base=t/label;base.mkdir();bad=base/endpoint;shutil.copytree(root,bad)
                    if label=='missing_resource':
                        (bad/'resource-measurement.json').unlink();reason='r35_surface_order:seal.json'
                    else:
                        (bad/'resource-measurement.json').write_bytes(altered);reason='r35_nonprefix:resource-measurement.json'
                        if label=='resealed_unbound_meter':
                            binding=json.loads(full['binding.json'])
                            binding['certified_segment_member_pins']['resource-measurement.json']=h(altered)
                            (bad/'binding.json').write_bytes(raw(binding))
                            seal=json.loads(full['seal.json']);seal['member_pins']=pins(read(bad,ORDER[:-1]))
                            seal['endpoint_id']=h(raw(binding));(bad/'seal.json').write_bytes(raw(seal))
                            reason='r35_nonprefix:binding.json'
                    deny(p,mode,label,lambda:m.Store(bad,cert,parent).recover(repair=True),reason,bad)
                wrong=t/'parent';shutil.copytree(parent.root,wrong)
                key='native-events.jsonl';v=(wrong/key).read_bytes();(wrong/key).write_bytes(bytes([v[0]^1])+v[1:])
                altered_parent=m.r33.Store(wrong,parent.cert)
                base=t/'parent-fault';base.mkdir();empty=base/endpoint;empty.mkdir();(empty/LOCK).write_bytes(b'')
                deny(p,mode,'changed_parent_before_write',lambda:m.Store(empty,cert,altered_parent).recover(repair=True),
                     'r33_nonprefix:'+key,empty)
            need(read(root)==full and inventory(parents)==original,'r35i_parent_retained')
            reports.append(dict(plan_pin=p,measurement_mode=mode,endpoint_id=endpoint,
                exact_reference_pins=pins(full),resource_measurement_pin=h(full['resource-measurement.json']),
                fixed_sandbox_modes_matched=2,alternate_crash_cuts=7,initial_lock_fail_closed=True,**FLAGS))
    need(len(reports)==6 and len(repairs)==42 and len(initial_faults)==6 and len(faults)==96 and
         {(x['plan_pin'],x['measurement_mode'],x['torn_surface']) for x in repairs}==
         {(p,mode,n) for p in scopes for mode in MODES for n in ORDER} and
         inventory(parents)==original and baseline==(inventory(s),inventory(d34),inventory(d33)),
         'r35i_matrix')
    for n,v in [('reference-audit',reports),('independent-cold-recovery',repairs),
                ('initial-lock-failures',initial_faults),('additional-refusals',faults)]:
        (out/(n+'.json')).write_bytes(raw(v))
    result=dict(status=STATUS,R35_sandbox_files_rehashed=174,R34_independent_files_rehashed=170,
        R33_independent_files_rehashed=112,independent_certified_endpoints=6,scope_count=3,measurement_mode_count=2,
        fixed_sandbox_recovery_rows_audited=84,independent_resource_measurements=6,
        preserved_native_events=15,real_interrupted_repairs=42,cold_incomplete_refusals=42,
        cold_repairs=42,cold_reopens=42,idempotent_repairs=42,stable_lock_exclusions=6,
        initial_lock_interrupted_processes=6,initial_lock_fail_closed=6,unbound_meter_refusals=18,
        additional_refusals=96,exact_reference_match=True,alternate_crash_cuts=True,
        existing_inodes_preserved=True,retained_parent_bytes=True,external_certificate_bound=True,
        measurement_historical_only=True,cooperating_local_writers_only=True,current_compute_admission=False,
        initial_lock_creation_repair_certified=False,power_loss_safety_proven=False,
        production_clock_validated=False,whole_worker_cpu_metered=False,actual_worker_boots=0,
        recursive_parent_worker_replay=False,canonical_mission_kernel_repaired=False,full_integration=False,
        formal_descent=False,active_now=False,**HOLD,**FLAGS)
    (out/'independent-result.json').write_bytes(raw(result));print(STATUS,flush=True)
if __name__=='__main__':
    if sys.argv[1]=='--child':child(Path(sys.argv[2]).resolve(),Path(sys.argv[3]).resolve(),
        Path(sys.argv[4]).resolve(),sys.argv[5],sys.argv[6],sys.argv[7])
    else:run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())

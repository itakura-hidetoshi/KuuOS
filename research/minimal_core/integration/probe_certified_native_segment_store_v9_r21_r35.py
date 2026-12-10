"""R35 Sandbox: exact R34 certificate-bound segment restore and crash matrix.
Six distinct scoped measurement endpoints, seven surfaces each, actual SIGKILL.
No prior worker replay and no live execution permission.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
from dataclasses import replace
from unittest.mock import patch
import json,os,signal,shutil,subprocess,sys

STATUS='SCOPED_REASSEMBLY_V9_R21_R35_CERTIFIED_NATIVE_SEGMENT_STORE_SANDBOX_PASS'
def need(ok,why):
    if not ok:raise ValueError(why)
def setup(repo):
    sys.path.insert(0,str(repo/'research/minimal_core/integration'))
    import reconcile_native_migration_store_v9_r21_r33_independent as prev
    prev.setup(repo)
    from runtime import kuuos_autonomous_mission_cycle_certified_segment_store_v0_22_r35 as m
    return prev,m
def evidence(repo):
    e=repo/'research/minimal_core/evidence/integration'
    return e/'reassembly-v9-r21-live-native-cycle-r34-independent',e/'reassembly-v9-r21-native-migration-store-r33-independent'
def certificate(repo,parentroot,p,mode):
    prev,m=setup(repo);a,b=evidence(repo);n=b/'r21-r33-independent-normal'
    target=m.r33.Store(parentroot,prev.certificate(repo,(n/'contract-source.json').read_bytes(),p))
    root=a/('r21-r34-independent-'+mode)/'fresh/successors'/p
    cert=m.Certificate((a/'receipt.json').read_bytes(),
        (a/'r21-r34-independent-normal/reference-audit.json').read_bytes(),
        (b/'receipt.json').read_bytes(),(n/'independent-live-qualification.json').read_bytes(),p,mode,
        *((root/k).read_bytes() for k in m.SEGMENT))
    return m,cert,target
def read(root,order):return {k:(root/k).read_bytes() if (root/k).is_file() else None for k in order}
def child(repo,parentroot,root,p,mode,action):
    m,cert,parent=certificate(repo,parentroot,p,mode);st=m.Store(root,cert,parent)
    if action in m.ORDER:
        append=m.r26._append
        def interrupted(target,name,old,extra):
            if name!=action:return append(target,name,old,extra)
            need(old is None and len(extra)>3,'r35_cut_domain')
            append(target,name,old,extra[:len(extra)//2])
            os.kill(os.getpid(),signal.SIGKILL)
            raise ValueError('r35_writer_survived')
        with patch.object(m.r26,'_append',side_effect=interrupted):st.recover(repair=True)
        raise ValueError('r35_fault_not_reached')
    if action=='lock_probe':
        try:
            with st._locked(blocking=False):raise ValueError('r35_split_lock')
        except BlockingIOError:print('BLOCKED',flush=True)
        return
    need(action in ('repair','recover'),'r35_child_action')
    print(m.raw(st.recover(repair=action=='repair')).decode().rstrip('\n'),flush=True)

def run(repo,out):
    prev,m=setup(repo);a,b=evidence(repo);raw=m.raw;h=m.h
    rb34,r34=prev.fixed(a,m.RECEIPT,m.BLOB,
        'SCOPED_REASSEMBLY_V9_R21_R34_LIVE_NATIVE_CYCLE_INDEPENDENT_PASS',170)
    rb33,r33=prev.fixed(b,m.r34.RECEIPT,m.r34.BLOB,prev.STATUS,112)
    need(r34['standalone_meter_acceptances']==3 and r34['independent_runner_certified'] is True and
         r33['independent_runner_certified'] is True,'r35_parent_scope')
    normal=b/'r21-r33-independent-normal'
    scopes=sorted(x['source_plan_pin'] for x in json.loads((normal/'independent-live-qualification.json').read_bytes()))
    need(len(set(scopes))==3,'r35_scope_domain')
    baseline=(prev.inventory(a),prev.inventory(b));out.mkdir(parents=True,exist_ok=False)
    parents=out/'parents';parents.mkdir();stores=out/'stores';stores.mkdir()
    for p in scopes:shutil.copytree(normal/'stores'/p,parents/p)
    parent_before=prev.inventory(parents)
    rt=Path(m.__file__).resolve().parents[1];script=Path(__file__).resolve()
    recovery=[];faults=[];accepted=[];endpoints={}
    def cold(root,p,mode,action):
        return subprocess.run([sys.executable,'-I','-B',*(['-O'] if sys.flags.optimize else []),'-c',
            'import sys,runpy;sys.path.insert(0,sys.argv[1]);sys.argv=sys.argv[2:];runpy.run_path(sys.argv[0],run_name="__main__")',
            str(rt),str(script),'--child',str(repo),str(parents/p),str(root),p,mode,action],
            capture_output=True,check=False,timeout=90)
    def response(proc,why):
        need(proc.returncode==0,why+':'+proc.stderr.decode());return json.loads(proc.stdout)
    def record(p,mode,case,reason):
        faults.append(dict(plan_pin=p,measurement_mode=mode,case=case,reason=reason,**m.FLAGS))
    def deny(p,mode,case,fn,reason,root=None):
        before=prev.inventory(root) if root is not None else None
        try:fn()
        except ValueError as exc:need(reason in str(exc),'r35_wrong_refusal:'+case+':'+str(exc))
        else:raise ValueError('r35_fail_open:'+case)
        if root is not None:need(prev.inventory(root)==before,'r35_refusal_mutation:'+case)
        record(p,mode,case,reason)
    for mode in m.MODES:
        (stores/mode).mkdir()
        for p in scopes:
            _,cert,parent=certificate(repo,parents/p,p,mode)
            endpoint,full,old=m.fixed(cert,parent)
            need(endpoint==h(full['binding.json']) and parent_before==prev.inventory(parents),'r35_fixed_parent')
            endpoints[(p,mode)]=endpoint
            for name in m.ORDER:
                with TemporaryDirectory(prefix='r35-killed-writer-') as td:
                    root=Path(td)/endpoint;st=m.Store(root,cert,parent);st.initialize()
                    killed=cold(root,p,mode,name)
                    need(killed.returncode==-signal.SIGKILL,'r35_not_killed:'+killed.stderr.decode())
                    i=m.ORDER.index(name);before=read(root,m.ORDER)
                    want={k:full[k] if j<i else full[k][:len(full[k])//2] if j==i else None
                          for j,k in enumerate(m.ORDER)}
                    need(before==want,'r35_torn_prefix:'+name)
                    inode={k:(root/k).stat().st_ino for k,v in before.items() if v is not None}
                    lock=(root/m.LOCK).stat().st_ino
                    refused=cold(root,p,mode,'recover')
                    need(refused.returncode!=0 and b'r35_incomplete_endpoint' in refused.stderr and
                         read(root,m.ORDER)==before,'r35_incomplete_not_refused')
                    record(p,mode,'cold_incomplete:'+name,'r35_incomplete_endpoint')
                    repaired=response(cold(root,p,mode,'repair'),'r35_cold_repair')
                    reopened=response(cold(root,p,mode,'recover'),'r35_cold_reopen')
                    again=st.recover(repair=True)
                    expect=dict(schema=m.SCHEMA,status='APPENDED',endpoint_id=endpoint,measurement_mode=mode,source_plan_pin=p,
                        binding_pin=h(full['binding.json']),seal_pin=h(full['seal.json']),
                        resource_measurement_pin=h(full['resource-measurement.json']),surface_pins=m.pins(full),
                        appended_bytes={k:len(v)-len(before[k] or b'') for k,v in full.items()},
                        exact_endpoint=True,retained_prefix=True,external_certificate_bound=True,historical_only=True,
                        measurement_historical_only=True,current_compute_admission=False,
                        current_native_execution_eligibility='HOLD',native_promotion='HOLD',production_resource_policy='HOLD',
                        active_now=False,**m.FLAGS)
                    exp_reopen=dict(expect,status='RECOVERED',appended_bytes={k:0 for k in m.ORDER})
                    need(repaired==expect and reopened==again==exp_reopen and read(root,m.ORDER)==full and
                         all((root/k).stat().st_ino==v for k,v in inode.items()) and
                         (root/m.LOCK).stat().st_ino==lock and (root/m.LOCK).read_bytes()==b'','r35_exact_repair')
                    recovery.append(dict(plan_pin=p,measurement_mode=mode,endpoint_id=endpoint,torn_surface=name,
                        killed_writer=True,cut_bytes=len(want[name]),repair=repaired,reopen=reopened,
                        existing_inodes_preserved=True,idempotent_repair=True,**m.FLAGS))
                    if name=='seal.json':shutil.copytree(root,stores/mode/endpoint)
            root=stores/mode/endpoint;st=m.Store(root,cert,parent)
            with st._locked():
                lock=(root/m.LOCK).stat().st_ino;blocked=cold(root,p,mode,'lock_probe')
                need(blocked.returncode==0 and blocked.stdout==b'BLOCKED\n' and
                     (root/m.LOCK).stat().st_ino==lock,'r35_split_lock')
            record(p,mode,'second_writer_excluded','r35_lock_exclusion')
            for field,value,why in [('receipt34',cert.receipt34+b' ','r35_R34_receipt'),
                    ('reference_audit',cert.reference_audit+b' ','r35_reference_audit'),
                    ('receipt33',cert.receipt33+b' ','r34_R33_receipt')]:
                deny(p,mode,'changed_certificate:'+field,
                    lambda:m.fixed(replace(cert,**{field:value}),parent),why,root)
            other_mode=next(x for x in m.MODES if x!=mode)
            _,other_cert,_=certificate(repo,parents/p,p,other_mode)
            deny(p,mode,'cross_mode_certificate',lambda:m.fixed(replace(cert,resource=other_cert.resource),parent),
                'r35_receipt_member:'+mode,root)
            deny(p,mode,'cross_mode_endpoint',lambda:m.Store(root,other_cert,parent),'r35_endpoint_identity',root)
            other=next(x for x in scopes if x!=p)
            _,other_scope,_=certificate(repo,parents/other,other,mode)
            deny(p,mode,'cross_scope_certificate',lambda:m.fixed(other_scope,parent),'r35_scope',root)
            with TemporaryDirectory(prefix='r35-faults-') as td:
                t=Path(td)
                for i,name in enumerate(m.ORDER):
                    dst=t/str(i);dst.mkdir();bad=dst/endpoint;shutil.copytree(root,bad)
                    value=full[name];(bad/name).write_bytes(bytes([value[0]^1])+value[1:])
                    deny(p,mode,'same_length_divergence:'+name,
                         lambda:m.Store(bad,cert,parent).recover(repair=True),'r35_nonprefix:'+name,bad)
                for label,name,reason in [('missing_binding','binding.json','r35_surface_order:origin.json'),
                                         ('missing_resource','resource-measurement.json','r35_surface_order:seal.json')]:
                    dst=t/label;dst.mkdir();bad=dst/endpoint;shutil.copytree(root,bad);(bad/name).unlink()
                    deny(p,mode,label,lambda:m.Store(bad,cert,parent).recover(repair=True),reason,bad)
                dst=t/'extra';dst.mkdir();bad=dst/endpoint;shutil.copytree(root,bad);(bad/'unrecognized').write_bytes(b'x')
                deny(p,mode,'extra_surface',lambda:m.Store(bad,cert,parent).recover(repair=True),'r35_unknown_surface',bad)
                # Reproduce the R34 unbound meter mutation on the new, receipt-bound endpoint.
                dst=t/'unbound-meter';dst.mkdir();bad=dst/endpoint;shutil.copytree(root,bad)
                x=json.loads(full['resource-measurement.json']);x['wall_ns']=0
                (bad/'resource-measurement.json').write_bytes(raw(x))
                deny(p,mode,'unbound_meter',lambda:m.Store(bad,cert,parent).recover(repair=True),
                     'r35_nonprefix:resource-measurement.json',bad)
                deny(p,mode,'unbound_meter_certificate',lambda:m.fixed(replace(cert,resource=raw(x)),parent),
                     'r35_receipt_member:'+mode,root)
                # A changed R33 archive must fail before any new surface can be written.
                badparent=t/'badparent';shutil.copytree(parent.root,badparent)
                trial=m.r33.Store(badparent,parent.cert);n='native-events.jsonl';v=(badparent/n).read_bytes()
                (badparent/n).write_bytes(bytes([v[0]^1])+v[1:])
                empty=t/'parent-fault';empty.mkdir();empty=empty/endpoint
                empty.mkdir();(empty/m.LOCK).write_bytes(b'')
                deny(p,mode,'changed_parent',lambda:m.Store(empty,cert,trial).recover(repair=True),
                     'r33_nonprefix:'+n,empty)
            need(read(root,m.ORDER)==full and parent_before==prev.inventory(parents),'r35_retained_bytes')
            accepted.append(dict(plan_pin=p,measurement_mode=mode,endpoint_id=endpoint,
                exact_surface_pins=m.pins(full),resource_measurement_pin=h(cert.resource),
                historical_only=True,external_certificate_bound=True,current_compute_admission=False,**m.FLAGS))
    need(len(accepted)==6 and len(set(endpoints.values()))==6 and len(recovery)==42 and
         {(x['plan_pin'],x['measurement_mode'],x['torn_surface']) for x in recovery}==
            {(p,mode,n) for p in scopes for mode in m.MODES for n in m.ORDER},'r35_recovery_matrix')
    need(len(faults)==162 and parent_before==prev.inventory(parents) and
         baseline==(prev.inventory(a),prev.inventory(b)),'r35_fault_matrix')
    for name,data in [('certified-endpoints',accepted),('cold-recovery',recovery),('refusals',faults)]:
        (out/(name+'.json')).write_bytes(raw(data))
    result=dict(status=STATUS,R34_independent_files_rehashed=170,R33_independent_files_rehashed=112,
        distinct_certified_endpoints=6,scope_count=3,measurement_mode_count=2,
        new_candidate_events_preserved=15,mode_bound_measurements=6,real_interrupted_repairs=42,
        cold_incomplete_refusals=42,cold_repairs=42,cold_reopens=42,idempotent_repairs=42,
        stable_lock_exclusions=6,unbound_meter_refusals=12,additional_refusals=162,
        exact_certified_segment_bytes=True,retained_parent_bytes=True,existing_inodes_preserved=True,
        external_certificate_bound=True,measurement_historical_only=True,cooperating_local_writers_only=True,
        current_compute_admission=False,actual_worker_boots=0,recursive_parent_worker_replay=False,
        initial_lock_creation_interruption_certified=False,power_loss_safety_proven=False,
        production_clock_validated=False,whole_worker_cpu_metered=False,
        production_resource_policy='HOLD',current_native_execution_eligibility='HOLD',native_promotion='HOLD',
        independent_runner_certified=False,canonical_mission_kernel_repaired=False,
        formal_descent=False,full_integration=False,active_now=False,**m.FLAGS)
    (out/'result.json').write_bytes(raw(result));print(STATUS,flush=True)
if __name__=='__main__':
    if sys.argv[1]=='--child':child(Path(sys.argv[2]).resolve(),Path(sys.argv[3]).resolve(),
        Path(sys.argv[4]).resolve(),sys.argv[5],sys.argv[6],sys.argv[7])
    else:run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())

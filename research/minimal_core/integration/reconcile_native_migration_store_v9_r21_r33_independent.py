"""R33 independent exact Native archive reconstruction and real recovery matrix.
Expected bytes are built from R31/R32 independently certified data and the
legacy kernel, never from the R33 store's validator or saved output.
The fixed endpoint remains archival; no current execution authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
from dataclasses import replace
from copy import deepcopy
from unittest.mock import patch
from hashlib import sha256,sha1
import json,os,signal,shutil,subprocess,sys

STATUS='SCOPED_REASSEMBLY_V9_R21_R33_NATIVE_MIGRATION_STORE_INDEPENDENT_PASS'
R33='abefd26550d959535f2a33cd4ce66549db216b8ffb3fd19ddd3abdae3118d677'
R32='9ac32d749e71f2a818a7a0334145da7a7afca1026e963832cbaafa2ff7bea50c'
R31='e33fd9b2d8e05fe1ea636f3560611de91288891246927acbfa5cfe63f806bd36'
R29='1c0e879e2d94d574e2e718a076e81748c7f6e743e6e622b2da66f642a97aec2d'
CONTRACT='2c3244aa7f1eb2a557e9d9d94891ed65ae1602f4ef7468a514fc0e84cc61dd54'
MISSION='fa2d64712cde56ed80d20eb5f840e15512618b19d9e7397b6f91a21c265ff0fb'
SCHEMA='kuuos_autonomous_mission_migration_store_v0_22'
ORDER=('contract.json','legacy-genesis.json','legacy-ledger.jsonl','legacy-snapshot.json',
       'migration.json','native-initial.json','native-events.jsonl','native-state.json',
       'resource-evidence.json','manifest.json')
LOCK='.native-v022.lock'
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,
           native_mission_event=False,production_activation=False)
LIMITS=dict(max_wall_ns=240_000_000_000,max_process_cpu_ns=180_000_000_000,
            max_events=5,max_observations=6,max_epistemic_updates=3)
STAGES=('source_qualification','legacy_witness','legacy_replay','independent_observations',
        'independent_native_cycle','migration_reconstruction','final_source_qualification')
RESOURCE_PINS={'normal':'f57cb06aa18596050c57bc4ee87e567ab7b7d4077818d0f099824aab642f5896',
               'optimized':'6d2fd407111d07c080e2c45fe38b8445d9fbe32e67c039a10c73e5de5af253d3'}

def need(v,why):
    if not v:raise ValueError(why)
def h(b):return sha256(b).hexdigest()
def blob(b):return sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)+'\n').encode()
def pretty(x):return (json.dumps(x,sort_keys=True,indent=2,ensure_ascii=False,allow_nan=False)+'\n').encode()
def pin(x):return h(raw(x))
def digest(x,field):return h(raw({k:v for k,v in x.items() if k!=field})[:-1])
def inventory(d):return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*') if p.is_file()}
def flags(x):return all(x.get(k) is False for k in FLAGS)
def setup(repo):
    c=repo/'research/minimal_core';sys.path.append(str(repo))
    for n in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/n))
    return c
def paths(repo):
    e=repo/'research/minimal_core/evidence/integration'
    return (e/'reassembly-v9-r21-native-migration-store-r33',
            e/'reassembly-v9-r21-native-migration-budget-r32-independent',
            e/'reassembly-v9-r21-native-route-kernel-r31-independent',
            e/'reassembly-v9-r21-fresh-cycle-r29-independent')
def fixed(d,sp,bp,status,count):
    b=(d/'receipt.json').read_bytes();r=json.loads(b);f=inventory(d);del f['receipt.json']
    need(h(b)==sp and blob(b)==bp and r['status']==status and len(f)==count and f==r['files'],
         'r33i_fixed:'+d.name)
    return b,r
def certificate(repo,contract,p):
    from runtime import kuuos_autonomous_mission_cycle_store_v0_22 as m
    _,d,d31,_=paths(repo);n=d/'r21-r32-independent-normal';o=d/'r21-r32-independent-optimized'
    return m.load(receipt32=(d/'receipt.json').read_bytes(),
        migrations=(n/'independent-migrations.json').read_bytes(),
        resource_normal=(n/'resource-measurements.json').read_bytes(),
        resource_optimized=(o/'resource-measurements.json').read_bytes(),
        receipt31=(d31/'receipt.json').read_bytes(),
        cycles=(d31/'r21-r31-independent-normal/independent-native-cycles.json').read_bytes(),
        contract=contract,legacy_genesis=(n/'legacy-history/genesis.json').read_bytes(),
        legacy_ledger=(n/'legacy-history/cycle-ledger.jsonl').read_bytes(),
        legacy_snapshot=(n/'legacy-history/snapshot.json').read_bytes(),source_plan_pin=p)
def read(root):return {k:(root/k).read_bytes() if (root/k).is_file() else None for k in ORDER}
def pins(data):return {k:h(v) if v is not None else None for k,v in data.items()}

def legacy_reference(contract_bytes,genesis_bytes,ledger_bytes,snapshot_bytes):
    from runtime import kuuos_autonomous_mission_cycle_kernel_v0_21 as k
    from runtime import kuuos_autonomous_mission_cycle_store_v0_21 as s
    contract=json.loads(contract_bytes);g=json.loads(genesis_bytes);mission=g['mission_state']
    need(h(contract_bytes)==CONTRACT and h(raw(mission))==MISSION and raw(contract)==contract_bytes and
         pretty(g)==genesis_bytes and g['contract_digest']==contract['mission_contract_digest'] and
         g['mission_id']==contract['mission_id'],'r33i_legacy_genesis')
    commits=[json.loads(x) for x in ledger_bytes.splitlines(keepends=True)]
    state=deepcopy(g['initial_cycle_state'])
    need(len(commits)==13 and state['event_count']==0 and not k.validate_mission_cycle_state(state,contract,mission),
         'r33i_legacy_domain')
    for row in commits:
        need(not s._validate_store_commit(row) and row['source_state_digest']==state['mission_cycle_state_digest']
             and row['event_digest']==row['event']['mission_cycle_event_digest'],'r33i_legacy_chain')
        result=k.apply_mission_cycle_event(contract=contract,mission_state=row['mission_state'],
                                           cycle_state=state,event=row['event'])
        need(result['status']=='APPLIED' and result['result_state_digest']==row['result_state_digest'] and
             raw(result['mission_usage_delta'])==raw(row['mission_usage_delta']),'r33i_legacy_usage')
        state=result['result_state']
    need(b''.join(raw(x) for x in commits)==ledger_bytes and pretty(state)==snapshot_bytes and
         state['event_count']==13 and state['cycle_index']==2 and state['current_phase']=='plan','r33i_legacy_terminal')
    return contract,mission,commits,state

def extension_reference(c,m):
    from runtime.kuuos_autonomous_mission_cycle_types_v0_21 import NON_AUTHORITY_FLAGS
    s=deepcopy(c['initial']);events=[];original=deepcopy(s)
    need(s['mission_cycle_state_digest']==digest(s,'mission_cycle_state_digest') and
         s['event_count']==13 and s['cycle_index']==2 and s['research_cycle_index']==5 and
         s['current_phase']=='plan' and s['route']=='OBSERVATION_PLAN' and s['extension_event_count']==0 and
         s['active_learning_pin'] is None and flags(s) and len(c['events'])==5,'r33i_extension_initial')
    phases=('plan','observe','verify','learn','replan','plan')
    for i,(left,right,e) in enumerate(zip(phases[:-1],phases[1:],c['events'],strict=True),1):
        payload=e['payload']
        need(s['current_phase']==left and s['event_count']==13+i-1 and flags(payload),'r33i_phase')
        if right=='verify':
            need(payload['verdict']=='passed' and payload['observations_pin']==s['artifact_digests']['observe'] and
                 payload['applied_learning_pin']==s['pending_learning_pin'],'r33i_verify')
        if right=='learn':
            l=payload['learning'];b=payload['belief']
            need(l['verification_pin']==s['artifact_digests']['verify'] and l['belief_pin']==pin(b) and
                 l['future_only'] is True and l['active_now'] is False and
                 l['active_from_native_cycle']==3 and l['active_from_research_cycle']==6 and
                 len(b['events'])==3 and b['snapshot']['revision']==16,'r33i_learning')
        if right=='replan':
            need(payload['source_learning_artifact_pin']==s['artifact_digests']['learn'],'r33i_replan')
        if right=='plan':
            need(payload['source_replan_pin']==s['artifact_digests']['replan'] and
                 payload['requires_fresh_qualification'] is True and payload['requested_native_cycle']==3 and
                 payload['requested_research_cycle']==6,'r33i_plan')
        rebuilt=dict(version='kuuos_autonomous_mission_cycle_event_v0_22',mission_id=s['mission_id'],
            lineage_id=s['lineage_id'],contract_digest=s['contract_digest'],
            source_mission_state_digest=s['mission_state_digest'],
            source_cycle_state_digest=s['mission_cycle_state_digest'],route='OBSERVATION_PLAN',
            cycle_index=2 if i<5 else 3,research_cycle_index=5 if i<5 else 6,
            from_phase=left,to_phase=right,artifact_kind={'observe':'observation','verify':'verification',
            'learn':'learning','replan':'replan','plan':'plan'}[right],artifact_digest=pin(payload),
            payload=payload,metadata={'effectful':False},event_index=13+i,
            previous_extension_event_digest=s['last_extension_event_digest'],
            non_authority=dict(NON_AUTHORITY_FLAGS),**FLAGS)
        rebuilt['mission_cycle_event_digest']=digest(rebuilt,'mission_cycle_event_digest')
        need(raw(rebuilt)==raw(e),'r33i_event_binding')
        s=dict(s,current_phase=right,event_count=13+i,phase_index=13+i,extension_event_count=i,
            last_extension_event_digest=rebuilt['mission_cycle_event_digest'],
            artifact_digests=dict(s['artifact_digests'],**{right:pin(payload)}),
            cycle_index=3 if i>=4 else 2,completed_cycles=3 if i>=4 else 2,
            research_cycle_index=6 if i>=4 else 5)
        if right=='verify':s['consumed_learning_pin']=original['pending_learning_pin']
        if right=='plan':
            s['current_plan_pin']=pin(payload);s['pending_learning_pin']=payload['future_learning_pin']
        s['mission_cycle_state_digest']=digest(s,'mission_cycle_state_digest');events.append(rebuilt)
    need(s==c['state'] and s['current_phase']=='plan' and s['event_count']==18 and
         s['active_learning_pin'] is None and s['compute_cost_metered'] is False and
         m['native_initial']==original and m['candidate_terminal_digest']==s['mission_cycle_state_digest'] and
         m['candidate_event_digests']==[e['mission_cycle_event_digest'] for e in events],
         'r33i_extension_terminal')
    return events,s

def resource_reference(m,measurement):
    a=measurement
    need(a['migration_pin']==m['migration_pin'] and a['plan_pin']==m['route_source_plan_pin'] and
         a['candidate_pin']==m['fresh_candidate_pin'] and a['limits']==m['resource_policy']==LIMITS and
         a['schema']=='r32-scoped-resource-measurement-v1' and
         a['observed_events']==5 and a['observed_isolated_observations']==6 and
         a['observed_epistemic_updates']==3 and a['accepted_within_research_limits'] is True and
         a['compute_cost_conversion'] is None and a['hard_preemption'] is False and flags(a) and
         a['cpu_scope']=='invoking_python_process_only' and
         a['wall_scope']=='elapsed_including_worker_waits','r33i_resource_relation')
    need(tuple(x['stage'] for x in a['stages'])==STAGES and all(
         type(x[k]) is int and x[k]>=0 for x in a['stages'] for k in ('wall_ns','process_cpu_ns')) and
         all(type(a[k]) is int and 0<a[k]<=LIMITS['max_'+k] and sum(x[k] for x in a['stages'])<=a[k]
             for k in ('wall_ns','process_cpu_ns')),'r33i_resource_bound')
def expected(m,c,contract_bytes,legacy_bytes,resource):
    contract,mission,commits,anchor=legacy_reference(contract_bytes,*legacy_bytes)
    p=m['route_source_plan_pin'];events,state=extension_reference(c,m)
    need(m['migration_pin']==pin({k:v for k,v in m.items() if k!='migration_pin'}) and
         m['archived_R31_candidate_pin']==m['fresh_candidate_pin']==pin(c) and
         anchor==c['legacy_anchor'] and pin(commits)==m['legacy_commits_pin']==c['legacy_commits_pin'] and
         anchor['mission_cycle_state_digest']==m['legacy_anchor_digest'] and
         m['legacy_surfaces']==dict(zip(('genesis.json','cycle-ledger.jsonl','snapshot.json'),map(h,legacy_bytes),strict=True))
         and m['scope_pin']==c['initial']['source_scope_pin'] and
         m['qualification_pin']==c['initial']['source_qualification_pin'] and
         m['native_promotion']=='HOLD' and m['production_resource_policy']=='HOLD' and
         m['archived_candidate_retroactively_committed'] is False and flags(m),'r33i_migration_relation')
    env=contract['resource_envelope'];b=m['legacy_resource_envelope']
    need(b['historical_cumulative_cost']==max(anchor['cumulative_cost'],mission['used_cost']) and
         b['projected_total_effect_cost']==b['historical_cumulative_cost'] and
         b['projected_total_effect_cost']<=env['max_total_cost']-env['reserve_floor'] and
         b['projected_cycle_effect_cost']<=env['max_cycle_cost'] and
         b['projected_completed_cycles']==3<=env['max_cycles_before_renewal'] and
         b['cost_unit']==env['cost_unit'] and b['compute_cost_conversion'] is None,'r33i_legacy_budget')
    mode_evidence={}
    for mode in RESOURCE_PINS:
        a=resource[mode][p];resource_reference(m,a)
        mode_evidence[mode]=dict(parent_member_sha256=RESOURCE_PINS[mode],measurement=a)
    re=raw(dict(schema='r33-retained-resource-evidence-v1',migration_pin=m['migration_pin'],
         source_plan_pin=p,parent_receipt_sha256=R32,mode_evidence=mode_evidence,
         historical_only=True,current_metered_admission=False,compute_cost_conversion=None,**FLAGS))
    data=dict(zip(ORDER[:-1],(contract_bytes,*legacy_bytes,raw(m),raw(c['initial']),
         b''.join(raw(e) for e in events),raw(state),re),strict=True))
    manifest=dict(schema=SCHEMA,R32_receipt_pin=R32,R31_receipt_pin=R31,
         migration_pin=m['migration_pin'],source_plan_pin=p,scope_pin=m['scope_pin'],
         legacy_anchor_digest=m['legacy_anchor_digest'],candidate_terminal_digest=m['candidate_terminal_digest'],
         legacy_event_count=13,extension_event_count=5,candidate_event_count=18,
         legacy_cycle_index=2,candidate_native_cycle_index=3,candidate_research_cycle_index=6,
         member_pins=pins(data),historical_only=True,legacy_prefix_rewritten=False,
         production_resource_policy='HOLD',native_promotion='HOLD',current_eligibility='HOLD',
         active_now=False,**FLAGS)
    data['manifest.json']=raw(manifest)
    return data

def child(repo,contract_path,root,p,action):
    setup(repo)
    from runtime import kuuos_autonomous_mission_cycle_store_v0_22 as m
    st=m.Store(root,certificate(repo,contract_path.read_bytes(),p))
    if action in ORDER:
        append=m.r26._append
        def interrupted(target,name,old,extra):
            if name!=action:return append(target,name,old,extra)
            need(old is None and len(extra)>3,'r33i_cut_domain')
            append(target,name,old,extra[:len(extra)//2])
            os.kill(os.getpid(),signal.SIGKILL)
            raise ValueError('r33i_writer_survived')
        with patch.object(m.r26,'_append',side_effect=interrupted):st.recover(repair=True)
        raise ValueError('r33i_fault_not_reached')
    if action=='lock_probe':
        try:
            with st._locked(blocking=False):raise ValueError('r33i_split_lock')
        except BlockingIOError:print('BLOCKED',flush=True)
        return
    need(action in ('repair','recover'),'r33i_child_action')
    print(raw(st.recover(repair=action=='repair')).decode().rstrip('\n'),flush=True)

def run(repo,out):
    c=setup(repo)
    from runtime import kuuos_autonomous_mission_cycle_store_v0_22 as m
    s,d,d31,d29=paths(repo)
    sb,sr=fixed(s,R33,'fb4b510663a58b317ae6a78f57c45554351aba29',
        'SCOPED_REASSEMBLY_V9_R21_R33_NATIVE_MIGRATION_STORE_SANDBOX_PASS',112)
    rb32,r32=fixed(d,R32,'0a1e92d02d92f24f6e17ae291d08b3ae6591e157',
        'SCOPED_REASSEMBLY_V9_R21_R32_NATIVE_MIGRATION_BUDGET_INDEPENDENT_PASS',50)
    rb31,r31=fixed(d31,R31,'d63ebae8e3f59163bc9c2c56e151631c207d7992',
        'SCOPED_REASSEMBLY_V9_R21_R31_NATIVE_ROUTE_KERNEL_INDEPENDENT_PASS',44)
    rb29,r29=fixed(d29,R29,'ae75bb6376b54ffe9ef6c09e9f48f58cddb55a59',
        'SCOPED_REASSEMBLY_V9_R21_R29_FRESH_CYCLE_INDEPENDENT_PASS',18)
    need(sr['run_id']=='48523564527' and sr['tested_head']=='90a070171015a2b93d80ae4877a354694480cdc5' and
         sr['R32_independent_receipt_sha256']==R32 and sr['normal_optimized_exact'] is True and
         sr['independent_runner_certified'] is False and r32['independent_runner_certified'] is True and
         r31['independent_runner_certified'] is True and r29['independent_runner_certified'] is True and
         sr['native_promotion']=='HOLD' and sr['current_native_execution_eligibility']=='HOLD' and
         flags(sr) and flags(r32) and flags(r31) and flags(r29),'r33i_receipt_scope')
    n=d/'r21-r32-independent-normal';o=d/'r21-r32-independent-optimized'
    a=(n/'independent-migrations.json').read_bytes();b=(d31/'r21-r31-independent-normal/independent-native-cycles.json').read_bytes()
    ab29=(d29/'r21-r29-independent-normal/independent-fresh-cycles.json').read_bytes()
    need(h(a)=='946e836a39c7b3794c2cac8d22eaa248dc5122e05ae10f622e7f6278cf024f88' and
         h(b)=='f0cd8d3a781a557c2cd02b861d52217d2136dbce7b8e8443e711b93cfc0d616e' and
         h(ab29)=='cf95529bae626415a1b946d8835fb90549963cb2ae28887d14ef39b1785d3ec3','r33i_fixed_audits')
    rows={x['route_source_plan_pin']:x for x in json.loads(a)}
    cycles={x['initial']['source_plan_pin']:x for x in json.loads(b)}
    research={x['genesis']['source_plan_pin']:x for x in json.loads(ab29)}
    need(len(rows)==len(cycles)==len(research)==3 and set(rows)==set(cycles)==set(research),'r33i_domain')
    contract=(s/'r21-r33-normal/contract-source.json').read_bytes()
    need(h(contract)==CONTRACT and contract==(s/'r21-r33-optimized/contract-source.json').read_bytes(),'r33i_contract_pin')
    legacy_bytes=tuple((n/'legacy-history'/name).read_bytes() for name in ('genesis.json','cycle-ledger.jsonl','snapshot.json'))
    resource={}
    for mode,base in [('normal',n),('optimized',o)]:
        data=(base/'resource-measurements.json').read_bytes()
        need(h(data)==RESOURCE_PINS[mode],'r33i_resource_pin')
        measurements=json.loads(data)['accepted'];resource[mode]={x['plan_pin']:x for x in measurements}
        need(len(measurements)==len(resource[mode])==3 and set(resource[mode])==set(rows),'r33i_resource_domain')
    expected_by={p:expected(rows[p],cycles[p],contract,legacy_bytes,resource) for p in rows}
    out.mkdir(parents=True,exist_ok=False);stores=out/'stores';stores.mkdir();journals=out/'journals';journals.mkdir()
    cp=out/'contract-source.json';cp.write_bytes(contract)
    certs={p:certificate(repo,contract,p) for p in rows}
    rt=Path(m.__file__).resolve().parents[1];script=Path(__file__).resolve()
    recovery=[];qualified=[];faults=[];saved={}
    def record(p,case,reason):faults.append(dict(plan_pin=p,case=case,reason=reason,**FLAGS))
    def deny(p,case,fn,why,roots=()):
        before=[inventory(x) for x in roots]
        try:fn()
        except ValueError as exc:
            reason=str(exc);need(any(x in reason for x in ((why,) if isinstance(why,str) else why)),
                 'r33i_wrong_refusal:'+case+':'+reason)
        else:raise ValueError('r33i_fail_open:'+case)
        need(before==[inventory(x) for x in roots],'r33i_denial_mutation:'+case)
        record(p,case,reason)
    def cold(p,root,action):
        return subprocess.run([sys.executable,'-I','-B',*(['-O'] if sys.flags.optimize else []),'-c',
            'import sys,runpy;sys.path.insert(0,sys.argv[1]);sys.argv=sys.argv[2:];runpy.run_path(sys.argv[0],run_name="__main__")',
            str(rt),str(script),'--child',str(repo),str(cp),str(root),p,action],
            capture_output=True,timeout=90,check=False)
    def response(proc,why):
        need(proc.returncode==0,why+':'+proc.stderr.decode());return json.loads(proc.stdout)
    for p,full in expected_by.items():
        migration=rows[p];candidate=cycles[p];cert=certs[p]
        for stage in ORDER:
            with TemporaryDirectory(prefix='r33i-repair-') as td:
                root=Path(td)/'store';st=m.Store(root,cert);st.initialize()
                killed=cold(p,root,stage)
                need(killed.returncode==-signal.SIGKILL,'r33i_not_killed:'+killed.stderr.decode())
                before=read(root);i=ORDER.index(stage)
                want={k:full[k] if j<i else full[k][:len(full[k])//2] if j==i else None
                      for j,k in enumerate(ORDER)}
                need(before==want,'r33i_torn_prefix:'+stage)
                inode={k:(root/k).stat().st_ino for k,v in before.items() if v is not None}
                lock=(root/LOCK).stat().st_ino
                rejected=cold(p,root,'recover')
                need(rejected.returncode!=0 and b'r33_incomplete_endpoint' in rejected.stderr and read(root)==before,
                     'r33i_cold_refusal')
                record(p,'cold_incomplete:'+stage,'r33_incomplete_endpoint')
                repaired=response(cold(p,root,'repair'),'r33i_cold_repair')
                reopened=response(cold(p,root,'recover'),'r33i_cold_reopen')
                again=st.recover(repair=True)
                expect=dict(schema=SCHEMA,status='APPENDED',migration_pin=migration['migration_pin'],
                    source_plan_pin=p,surface_pins=pins(full),appended_bytes={k:len(v)-len(before[k] or b'') for k,v in full.items()},
                    manifest_pin=h(full['manifest.json']),legacy_event_count=13,extension_event_count=5,
                    candidate_event_count=18,legacy_cycle_index=2,candidate_native_cycle_index=3,
                    candidate_state=candidate['state'],exact_endpoint=True,retained_prefix=True,historical_only=True,
                    current_eligibility='HOLD',production_resource_policy='HOLD',native_promotion='HOLD',active_now=False,**FLAGS)
                exp_reopen=dict(expect,status='RECOVERED',appended_bytes={k:0 for k in ORDER})
                need(repaired==expect and reopened==again==exp_reopen and read(root)==full and
                     all((root/k).stat().st_ino==v for k,v in inode.items()) and
                     (root/LOCK).stat().st_ino==lock and (root/LOCK).read_bytes()==b'','r33i_exact_repair')
                recovery.append(dict(plan_pin=p,torn_surface=stage,killed_writer=True,
                    cut_bytes=len(want[stage]),prefix_pins=pins(before),repair=repaired,reopen=reopened,
                    existing_inodes_preserved=True,idempotent_repair=True,**FLAGS))
                if stage=='manifest.json':shutil.copytree(root,stores/p)
        target=m.Store(stores/p,cert)
        for mode in ('normal','optimized'):
            sandbox=s/('r21-r33-'+mode)/'stores'/p
            need(read(sandbox)==full and (sandbox/LOCK).read_bytes()==b'','r33i_sandbox_comparison')
        with target._locked():
            lock=(target.root/LOCK).stat().st_ino
            blocked=cold(p,target.root,'lock_probe')
            need(blocked.returncode==0 and blocked.stdout==b'BLOCKED\n' and
                 (target.root/LOCK).stat().st_ino==lock,'r33i_lock_exclusion')
        record(p,'second_writer_excluded','r33i_lock_exclusion')
        for field,value,why in [('resource_normal',cert.resource_optimized,'r33_R32_resource:normal'),
            ('receipt31',cert.receipt31+b' ','r32_r21-r31_receipt'),
            ('migrations',cert.migrations+b' ','r33_R32_migrations')]:
            altered=replace(cert,**{field:value})
            deny(p,'changed_certificate_'+field,lambda:m.validate(altered),why,(target.root,))
        other=next(k for k in rows if k!=p)
        with TemporaryDirectory(prefix='r33i-static-fault-') as td:
            for case,why in [('same_length_legacy_snapshot','r33_nonprefix:legacy-snapshot.json'),
                ('missing_native_predecessor','r33_surface_order:native-events.jsonl'),
                ('cross_scope_native_state',('r33_nonprefix:native-state.json','r26_file_identity:native-state.json')),
                ('oversized_resource','r26_file_identity:resource-evidence.json')]:
                f=Path(td)/case;shutil.copytree(target.root,f)
                if case=='same_length_legacy_snapshot':
                    b=full['legacy-snapshot.json'];(f/'legacy-snapshot.json').write_bytes(bytes([b[0]^1])+b[1:])
                elif case=='missing_native_predecessor':(f/'native-initial.json').unlink()
                elif case=='cross_scope_native_state':(f/'native-state.json').write_bytes(expected_by[other]['native-state.json'])
                else:(f/'resource-evidence.json').write_bytes(full['resource-evidence.json']+b' ')
                deny(p,case,lambda:m.Store(f,cert).recover(repair=True),why,(f,target.root))
    def hook(rb,ab,p,source,boundary,bridge,live,old_ticket,directory,q,z):
        row=research[p];g=row['genesis'];migration=rows[p];full=expected_by[p]
        qref=dict(schema='r21-r30-fresh-cycle-persistence-v1',source_plan_pin=p,
            source_observation_pin=pin(z),journal_terminal_pin=pin(row['state']),
            next_plan_pin=pin(row['events'][4]['payload']),source_scope_pin=g['scope_pin'],
            research_cycle_index=5,native_cycle_index=2,fresh_source_boundary=True,source_cycle_qualification=4,
            cycle5_plan_source_requalified=True,current_source_eligibility='OBSERVED_RESEARCH_ONLY',
            cycle5_execution_eligibility='HOLD',observation_not_capability=True,requires_fresh_qualification_at_use=True,
            native_promotion='HOLD',native_cycle5_activated=False,active_now=False,**FLAGS)
        need(pin(qref)==migration['qualification_pin'] and z['scope_pin']==g['scope_pin'] and
             live.contract==contract and h(live.mission)==MISSION,'r33i_live_source')
        root=journals/p;shutil.copytree(n/'journals'/p,root)
        journal=m.r30.Store(root,m.r30.load(rb29,ab29,p))
        target=m.Store(stores/p,certs[p]);args=(target,journal,rb,ab,source,boundary,bridge,live,directory,q)
        roots=(target.root,root,source.root,Path(directory));baseline=[inventory(x) for x in roots]
        expected_live=dict(schema=SCHEMA,source_plan_pin=p,migration_pin=migration['migration_pin'],
            manifest_pin=h(full['manifest.json']),source_qualification_pin=pin(qref),
            candidate_terminal_digest=migration['candidate_terminal_digest'],source_scope_pin=migration['scope_pin'],
            exact_archive_observed=True,fresh_source_observed=True,source_cycle_qualification=4,
            candidate_native_cycle_index=3,candidate_research_cycle_index=6,
            observation_not_capability=True,requires_fresh_qualification_at_use=True,
            current_native_execution_eligibility='HOLD',production_resource_policy='HOLD',
            native_promotion='HOLD',active_now=False,**FLAGS)
        actual=m.inspect_live(*args)
        need(actual==expected_live and baseline==[inventory(x) for x in roots],'r33i_live_equivalence')
        other=next(k for k in rows if k!=p)
        wrong=m.Store(target.root,certs[other])
        deny(p,'mixed_live_scope',lambda:m.inspect_live(wrong,*args[1:]),'r33_scope',roots)
        deny(p,'archival_observation_as_ticket',lambda:boundary.read_retained(bridge,live,4,actual,directory,q),
             'r21_stale_or_wrong_live_ticket',roots)
        with TemporaryDirectory(prefix='r33i-live-fault-') as td:
            partial=Path(td)/'partial';shutil.copytree(target.root,partial)
            (partial/'manifest.json').write_bytes(full['manifest.json'][:-1])
            deny(p,'incomplete_live_archive',lambda:m.inspect_live(m.Store(partial,certs[p]),*args[1:]),
                 'r33_incomplete_endpoint',(partial,*roots))
            if not qualified:
                fault=Path(td)/'fault';shutil.copytree(target.root,fault)
                trial=m.Store(fault,certs[p]);real=m._qualify;calls=[]
                b=full['resource-evidence.json'];bad=bytes([b[0]^1])+b[1:]
                def inject(*a,**kw):
                    value=real(*a,**kw);calls.append(1)
                    if len(calls)==2:(fault/'resource-evidence.json').write_bytes(bad)
                    return value
                with patch.object(m,'_qualify',side_effect=inject):
                    try:m.inspect_live(trial,*args[1:])
                    except ValueError as exc:need('r33_nonprefix:resource-evidence.json' in str(exc),'r33i_final_fault:'+str(exc))
                    else:raise ValueError('r33i_final_fault_open')
                need(calls==[1,1] and (fault/'resource-evidence.json').read_bytes()==bad and
                     baseline==[inventory(x) for x in roots],'r33i_final_fault_reached')
                record(p,'final_resource_divergence','r33_nonprefix:resource-evidence.json')
        qualified.append(actual);saved[p]=(args,roots)
    def stale(case,p,why):
        args,roots=saved[p];deny(p,case,lambda:m.inspect_live(*args),why,roots)
    source=c/'integration/probe_live_archival_connection_v9_r21_r28.py';original=source.read_bytes();code=original.decode()
    anchors=[
        ('            observations.append(z);return ticket\n',
         '            r33i_hook(rb,ab,p,st,bounds[mp],bridges[mp],lives[mp],ticket,records,q,z)\n'),
        ("            deny('old_scope_after_shrink',lambda:call(pa,ta),'r28_scope_not_current')\n",
         "            r33i_stale('old_scope_after_shrink',pa,'r28_scope_not_current')\n"
         "            r33i_stale('removed_scope_after_shrink',pb,'HOLD:inactive_context')\n"),
        ("            deny('revoked_scope',lambda:call(ps,ts),'r28_scope_not_current')\n",
         "            r33i_stale('revoked_scope',ps,'HOLD:bridge_revoked_dependency')\n"),
        ("            deny('stopped_worker',lambda:call(ps,ts),'HOLD:inactive_generation')\n",
         "            r33i_stale('stopped_worker',ps,'HOLD:inactive_generation')\n")]
    for anchor,extra in anchors:
        need(code.count(anchor)==1,'r33i_hook_anchor');code=code.replace(anchor,extra+anchor)
    env=dict(__name__='r33i_parent',__file__=str(source),r33i_hook=hook,r33i_stale=stale)
    with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r33i_no_host')) as forbidden:
        exec(compile(code,str(source),'exec'),env);env['run'](repo,out/'replay');forbidden.assert_not_called()
    need(source.read_bytes()==original and inventory(out/'replay')==inventory(n/'replay'),'r33i_parent_replay')
    need(len(recovery)==30 and len(qualified)==3 and len(faults)==68 and
         {(x['plan_pin'],x['torn_surface']) for x in recovery}=={(p,k) for p in rows for k in ORDER},'r33i_counts')
    for mode in ('normal','optimized'):
        need(raw(qualified)==(s/('r21-r33-'+mode)/'live-qualification.json').read_bytes(),'r33i_live_comparison')
    for p in rows:
        need(read(stores/p)==expected_by[p] and inventory(journals/p)==inventory(n/'journals'/p),'r33i_final_archive')
    for name,data in [('independent-cold-recovery',recovery),('independent-live-qualification',qualified),
                      ('additional-refusals',faults)]:(out/(name+'.json')).write_bytes(raw(data))
    result=dict(status=STATUS,sandbox_files_rehashed=112,R32_independent_members_rehashed=50,
        R31_independent_members_rehashed=44,R29_independent_members_rehashed=18,actual_worker_boots=1,
        independent_candidate_stores=3,legacy_events_preserved=39,extension_events_reconstructed=15,
        resource_mode_records_bound=6,real_interrupted_repairs=30,cold_incomplete_refusals=30,cold_repairs=30,
        cold_reopens=30,idempotent_repairs=30,stable_lock_exclusions=3,fresh_source_observations=3,additional_refusals=68,
        exact_sandbox_stores=True,exact_sandbox_qualification=True,exact_legacy_bytes=True,exact_extension_replay=True,
        exact_parent_replay=True,resource_evidence_bound=True,resource_evidence_historical_only=True,
        exact_prefix_inode_preserved=True,final_live_fault_refused=True,cooperating_local_writers_only=True,
        cold_recovery_historical_only=True,source_cycle_qualification=4,candidate_native_cycle_index=3,
        candidate_research_cycle_index=6,production_resource_policy='HOLD',current_native_execution_eligibility='HOLD',
        legacy_mixed_writer_safety_proven=False,power_loss_safety_proven=False,current_compute_admission_metered=False,
        selected_mode='sequential',all_modes_certified=False,recursive_parent_worker_replay=False,native_promotion='HOLD',
        canonical_mission_kernel_repaired=False,formal_descent=False,full_integration=False,active_now=False,**FLAGS)
    (out/'independent-result.json').write_bytes(raw(result));print(STATUS,flush=True)
if __name__=='__main__':
    if sys.argv[1]=='--child':child(Path(sys.argv[2]).resolve(),Path(sys.argv[3]).resolve(),Path(sys.argv[4]).resolve(),sys.argv[5],sys.argv[6])
    else:run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())

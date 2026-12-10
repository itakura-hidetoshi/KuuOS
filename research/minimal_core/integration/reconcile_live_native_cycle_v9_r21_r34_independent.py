"""R34 independent live Native successor reconciliation.
One actual owner boot per mode, new source qualification and observations.
Reconstruct event payloads and transition digests without R34 semantic/fold.
Cold re-open and fixed-receipt tamper tests are historical, never authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
from copy import deepcopy
from unittest.mock import patch
from hashlib import sha256,sha1
import json,shutil,subprocess,sys

STATUS='SCOPED_REASSEMBLY_V9_R21_R34_LIVE_NATIVE_CYCLE_INDEPENDENT_PASS'
SANDBOX='c40f980dd1403c9a07e5822fc576d23758a61ba212e41ee290916a8e75f8b8b8'
SANDBOX_BLOB='55857f674d52a0c1c3f324eead00a26640466dc5'
R33='daf06acf1e5fdb82d1a6c8e14f34fde52878d21a76e17a1f162ee5255c42ff13'
R33_BLOB='3a0ab05d285461a11de72ac4c3c0a1d77fddcc90'
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,
           native_mission_event=False,production_activation=False)
SCHEMA='kuuos_native_v022_live_continuation_candidate_r34'
ORDER=('contract.json','legacy-genesis.json','legacy-ledger.jsonl','legacy-snapshot.json',
       'migration.json','native-initial.json','native-events.jsonl','native-state.json',
       'resource-evidence.json','manifest.json')
FILES=('origin.json','events.jsonl','state.json','manifest.json','resource-measurement.json')
CHECKS=['current_owner_qualification','fixed_receipt_and_scope','exact_ledger_bytes',
        'append_exact_suffix_only','reobserve_terminal','retain_counterevidence','ordered_surface_predecessor']
STAGES=('parent_certificate','current_source_qualification','observe_native_store',
        'verify_learn_replan','final_current_source_qualification')

def need(ok,why):
    if not ok:raise ValueError(why)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)+'\n').encode()
def h(x):return sha256(x).hexdigest()
def pin(x):return h(raw(x))
def digest(x,key):return h(raw({k:v for k,v in x.items() if k!=key})[:-1])
def flags(x):return all(x.get(k) is False for k in FLAGS)
def inventory(root):return {x.relative_to(root).as_posix():h(x.read_bytes()) for x in root.rglob('*') if x.is_file()}
def read(root,names):return {k:(root/k).read_bytes() if (root/k).is_file() else None for k in names}
def pins(d):return {k:h(v) if v is not None else None for k,v in d.items()}
def fixed(root,sha,blob,status,n):
    b=(root/'receipt.json').read_bytes();r=json.loads(b);f=inventory(root);f.pop('receipt.json')
    need(h(b)==sha and sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()==blob and
         r['status']==status and len(f)==n and f==r['files'],'r34i_fixed:'+root.name)
    return b,r
def paths(repo):
    d=repo/'research/minimal_core/evidence/integration'
    return d/'reassembly-v9-r21-live-native-cycle-r34',d/'reassembly-v9-r21-native-migration-store-r33-independent'
def setup(repo):
    sys.path.insert(0,str(repo/'research/minimal_core/integration'))
    import reconcile_native_migration_store_v9_r21_r33_independent as prev
    prev.setup(repo)
    from runtime import kuuos_autonomous_mission_cycle_live_v0_22_r34 as m
    return prev,m

def fresh_samples(m,target,full,migration,parent):
    """Independent reference from actual lower Store calls and pre/post bytes."""
    key='native-events.jsonl';b=full[key]
    trials=[
        ('exact_prefix',{'native-events.jsonl':b[:len(b)//2],**{k:None for k in ORDER[7:]}},
         [('recover',False,'r33_incomplete_endpoint'),('repair',True,''),('reobserve',False,'')]),
        ('same_length_divergence',{key:bytes([b[0]^1])+b[1:]},
         [('recover',False,'r33_nonprefix:'+key),('repair',True,'r33_nonprefix:'+key)]),
        ('missing_predecessor',{'native-initial.json':None},
         [('repair',True,'r33_surface_order:'+key)])]
    observations=[]
    with TemporaryDirectory(prefix='r34i-reference-') as tmp:
        for case,mutation,ops in trials:
            root=Path(tmp)/case;shutil.copytree(target.root,root)
            for name,value in mutation.items():
                if value is None:(root/name).unlink()
                else:(root/name).write_bytes(value)
            trial=m.r33.Store(root,target.cert)
            for op,repair,reason in ops:
                before=read(root,ORDER);got=None;error=''
                try:got=trial.recover(repair=repair)
                except ValueError as exc:error=str(exc)
                after=read(root,ORDER)
                if reason:
                    need(got is None and error==reason and before==after,'r34i_observation_refusal')
                else:
                    expected=dict(schema='kuuos_autonomous_mission_migration_store_v0_22',
                        status='APPENDED' if repair else 'RECOVERED',
                        migration_pin=migration['migration_pin'],source_plan_pin=migration['route_source_plan_pin'],
                        surface_pins=pins(full),appended_bytes={k:len(v)-len(before[k] or b'') for k,v in full.items()},
                        manifest_pin=h(full['manifest.json']),legacy_event_count=13,extension_event_count=5,
                        candidate_event_count=18,legacy_cycle_index=2,candidate_native_cycle_index=3,
                        candidate_state=parent,exact_endpoint=True,retained_prefix=True,historical_only=True,
                        current_eligibility='HOLD',production_resource_policy='HOLD',native_promotion='HOLD',
                        active_now=False,**FLAGS)
                    need(got==expected and error=='' and after==full,'r34i_observation_accept')
                observations.append(dict(case=case,operation=op,accepted=not bool(reason),reason=reason,
                    before=pins(before),after=pins(after),archive_result_pin=pin(got) if got is not None else None,**FLAGS))
    need(len(observations)==6 and read(target.root,ORDER)==full,'r34i_observation_scope')
    return observations

def reconstruct(m,target,qualification):
    """Reference payloads, belief updates, event chain and terminal bytes."""
    from runtime.kuuos_observation_belief_state_kernel_v0_21 import (
        build_observation,apply_observation,validate_belief_state)
    full=read(target.root,ORDER);migration=json.loads(full['migration.json'])
    parent=json.loads(full['native-state.json']);old_events=[json.loads(x) for x in full['native-events.jsonl'].splitlines()]
    old=old_events[2]['payload'];plan=old_events[-1]['payload']
    p=migration['route_source_plan_pin'];scope=migration['scope_pin']
    need(len(old_events)==5 and parent['mission_cycle_state_digest']==digest(parent,'mission_cycle_state_digest') and
         parent['event_count']==18 and parent['cycle_index']==3 and parent['research_cycle_index']==6 and
         parent['current_phase']=='plan' and parent['current_plan_pin']==pin(plan) and
         parent['pending_learning_pin']==pin(old['learning']) and old['learning']['required_checks']==CHECKS and
         old['learning']['active_from_native_cycle']==3 and old['learning']['active_from_research_cycle']==6 and
         old['learning']['future_only'] is True and old['learning']['active_now'] is False and
         plan['future_learning_pin']==pin(old['learning']) and plan['requires_fresh_qualification'] is True and
         qualification['source_plan_pin']==p and qualification['source_scope_pin']==scope and
         qualification['manifest_pin']==h(full['manifest.json']) and
         qualification['candidate_terminal_digest']==parent['mission_cycle_state_digest'] and flags(qualification),
         'r34i_reference_parent')
    samples=fresh_samples(m,target,full,migration,parent)
    observation=dict(source_plan_pin=pin(plan),parent_terminal_digest=parent['mission_cycle_state_digest'],
        parent_manifest_pin=h(full['manifest.json']),current_source_observation=qualification,samples=samples,**FLAGS)
    verification=dict(verdict='passed',observations_pin=pin(observation),applied_learning_pin=pin(old['learning']),
        qualification_pin=pin(qualification),checks=CHECKS,
        refused_observation_pins=[pin(x) for x in samples if not x['accepted']],**FLAGS)
    contract=json.loads(full['contract.json']);mission=json.loads(full['legacy-genesis.json'])['mission_state']
    original=old['belief']['snapshot'];belief=deepcopy(original);chart=belief['chart_id'];t=belief['updated_at_ms']
    need(original['revision']==16 and not validate_belief_state(belief,contract,mission),'r34i_belief_source')
    specs=[('suffix','The scoped R33 Native archive permits exact ordered suffix recovery','supports',1),
           ('length','Equal byte length proves integrity of a scoped R33 Native archive','opposes',3),
           ('order','A later Native Store surface can precede its required predecessor','opposes',5)]
    updates=[]
    for i,(name,prop,relation,sample) in enumerate(specs,1):
        obs=build_observation(contract=contract,mission_state=mission,chart_id=chart,
            observation_id=chart+'/r34/'+p+'/'+name,claim_id='r34-'+name,proposition=prop,relation=relation,
            source_id=chart+'/r34-isolated-native-store',source_kind='isolated_runtime',
            raw_artifact_digest=pin(samples[sample]),provenance_digests=[R33,pin(old['belief']),pin(verification),scope],
            observed_at_ms=t+i,valid_until_ms=t+1000,confidence=1.0,inference_rule_digest=pin(verification))
        response=apply_observation(contract=contract,mission_state=mission,belief_state=belief,observation=obs)
        need(response['status']=='APPLIED','r34i_belief_update')
        updates.append(dict(observation=obs,result=response));belief=response['result_state']
    replay=apply_observation(contract=contract,mission_state=mission,belief_state=belief,observation=updates[-1]['observation'])
    need(belief['revision']==19 and not validate_belief_state(belief,contract,mission) and
         belief['observation_history'][:len(original['observation_history'])]==original['observation_history'] and
         replay['status']=='REPLAYED' and replay['result_state']==belief and not any(belief['non_authority'].values()),
         'r34i_belief_replay')
    bl=dict(source_belief_pin=pin(old['belief']),events=updates,snapshot=belief,replay_exact=True,**FLAGS)
    learning=dict(verification_pin=pin(verification),belief_pin=pin(bl),previous_learning_pin=pin(old['learning']),
        condition='current_qualified_exact_native_archive_and_counterevidence',required_checks=CHECKS,
        active_from_native_cycle=4,active_from_research_cycle=7,future_only=True,active_now=False,
        past_records_changed=False,**FLAGS)
    lp=dict(learning=learning,belief=bl,**FLAGS)
    rp=dict(source_learning_artifact_pin=pin(lp),requested_native_cycle=4,requested_research_cycle=7,
        route='OBSERVATION_PLAN',future_only=True,active_now=False,**FLAGS)
    np=dict(source_replan_pin=pin(rp),future_learning_pin=pin(learning),requested_native_cycle=4,
        requested_research_cycle=7,route='OBSERVATION_PLAN',requires_fresh_qualification=True,
        steps=[dict(step='reobserve',effectful=False,checks=CHECKS),
               dict(step='verify',effectful=False,depends_on=['reobserve'])],active_now=False,**FLAGS)
    # Explicit reference transition table, not m.fold or m.semantic.
    st=deepcopy(parent);events=[]
    phases=('observe','verify','learn','replan','plan')
    kinds=('observation','verification','learning','replan','plan')
    for phase,kind,payload in zip(phases,kinds,(observation,verification,lp,rp,np),strict=True):
        ev=dict(version='kuuos_autonomous_mission_cycle_event_v0_22',mission_id=st['mission_id'],
            lineage_id=st['lineage_id'],contract_digest=st['contract_digest'],
            source_mission_state_digest=st['mission_state_digest'],source_cycle_state_digest=st['mission_cycle_state_digest'],
            route='OBSERVATION_PLAN',cycle_index=st['cycle_index'],research_cycle_index=st['research_cycle_index'],
            from_phase=st['current_phase'],to_phase=phase,artifact_kind=kind,artifact_digest=pin(payload),
            payload=payload,metadata={'effectful':False},event_index=st['event_count']+1,
            previous_extension_event_digest=st['last_extension_event_digest'],
            non_authority=deepcopy(st['non_authority']),**FLAGS)
        ev['mission_cycle_event_digest']=digest(ev,'mission_cycle_event_digest')
        st['current_phase']=phase
        for k in ('event_count','phase_index','extension_event_count'):st[k]+=1
        st['last_extension_event_digest']=ev['mission_cycle_event_digest'];st['artifact_digests'][phase]=pin(payload)
        if phase=='verify':st['consumed_learning_pin']=pin(old['learning'])
        if phase=='replan':
            for k in ('cycle_index','completed_cycles','research_cycle_index'):st[k]+=1
        if phase=='plan':
            st['current_plan_pin']=pin(np);st['pending_learning_pin']=pin(learning)
        st['mission_cycle_state_digest']=digest(st,'mission_cycle_state_digest');events.append(ev)
    need(st['event_count']==23 and st['extension_event_count']==10 and st['cycle_index']==4 and
         st['research_cycle_index']==7 and st['active_learning_pin'] is None and flags(st),'r34i_terminal')
    origin=dict(schema=SCHEMA,parent_receipt_sha256=R33,source_plan_pin=p,scope_pin=scope,
        parent_manifest_pin=h(full['manifest.json']),parent_terminal_digest=parent['mission_cycle_state_digest'],
        parent_event_bytes_sha256=h(full['native-events.jsonl']),current_source_observation_pin=pin(qualification),**FLAGS)
    data={'origin.json':raw(origin),'events.jsonl':b''.join(raw(x) for x in events),'state.json':raw(st)}
    manifest=dict(schema=SCHEMA,member_pins=pins(data),parent_receipt_sha256=R33,source_plan_pin=p,scope_pin=scope,
        candidate_terminal_digest=st['mission_cycle_state_digest'],new_candidate_events=5,
        candidate_native_cycle_index=4,candidate_research_cycle_index=7,current_native_execution_eligibility='HOLD',
        native_promotion='HOLD',production_resource_policy='HOLD',historical_parent_retained=True,active_now=False,**FLAGS)
    data['manifest.json']=raw(manifest)
    return data

def measurement(b,manifest):
    x=json.loads(b)
    limits=dict(max_wall_ns=240_000_000_000,max_process_cpu_ns=180_000_000_000,
                max_events=5,max_observations=6,max_epistemic_updates=3)
    need(raw(x)==b and x['schema']=='r34-current-scoped-compute-measurement' and x['manifest_pin']==h(manifest) and
         x['limits']==limits and x['accepted_within_research_limits'] is True and
         x['cpu_scope']=='invoking_python_process_only' and x['wall_scope']=='elapsed_including_worker_waits' and
         x['hard_preemption'] is False and x['persistence_time_included'] is False and
         x['compute_cost_conversion'] is None and x['production_resource_policy']=='HOLD' and flags(x) and
         (x['observed_events'],x['observed_isolated_observations'],x['observed_epistemic_updates'])==(5,6,3) and
         tuple(s['stage'] for s in x['stages'])==STAGES and
         all(type(s[k]) is int and s[k]>=0 for s in x['stages'] for k in ('wall_ns','process_cpu_ns')) and
         all(type(x[k]) is int and 0<sum(s[k] for s in x['stages'])<=x[k]<=limits['max_'+k]
             for k in ('wall_ns','process_cpu_ns')),'r34i_measurement')
    budget=x['historical_mission_budget']
    need(budget['projected_completed_cycles']==4 and budget['newly_accounted_effect_cost']==0 and
         budget['historical_clock_only'] is True and budget['production_clock_validated'] is False and
         budget['production_resource_policy']=='HOLD' and flags(budget),'r34i_historical_budget')

def pinned_bytes(root,expected):
    need(inventory(root)==expected,'r34i_fixed_segment_bytes')
def child(repo,archive,segment,p):
    prev,m=setup(repo);_,d33=paths(repo);base=d33/'r21-r33-independent-normal'
    rb=(d33/'receipt.json').read_bytes();ab=(base/'independent-live-qualification.json').read_bytes()
    cert=prev.certificate(repo,(base/'contract-source.json').read_bytes(),p)
    result=m.recover_segment(rb,ab,m.r33.Store(archive,cert),segment)
    print(raw(result).decode().rstrip('\n'),flush=True)

def run(repo,out):
    prev,m=setup(repo);sandbox,d33=paths(repo)
    rb,sr=fixed(sandbox,SANDBOX,SANDBOX_BLOB,'SCOPED_REASSEMBLY_V9_R21_R34_LIVE_NATIVE_CYCLE_SANDBOX_PASS',138)
    rb33,r33=fixed(d33,R33,R33_BLOB,prev.STATUS,112)
    need(sr['tested_head']=='97bb82dc5cade0e72884dbd038d176a1298a39c2' and sr['run_id']=='48529953985' and
         sr['R33_independent_receipt_sha256']==R33 and sr['normal_optimized_semantic_exact'] is True and
         sr['raw_timing_byte_equality_required'] is False and sr['independent_runner_certified'] is False and
         r33['independent_runner_certified'] is True and sr['current_compute_admission_metered'] is True and
         sr['native_promotion']=='HOLD' and sr['current_native_execution_eligibility']=='HOLD' and
         sr['production_resource_policy']=='HOLD' and flags(sr) and flags(r33),'r34i_fixed_scope')
    base=d33/'r21-r33-independent-normal'
    ab33=(base/'independent-live-qualification.json').read_bytes()
    quals={x['source_plan_pin']:x for x in json.loads(ab33)}
    need(len(quals)==3,'r34i_scope_domain')
    out.mkdir(parents=True,exist_ok=False);references=out/'reference';references.mkdir()
    reports=[];faults=[];late=[]
    rt=Path(m.__file__).resolve().parents[1];script=Path(__file__).resolve()
    def record(p,case,reason,**extra):faults.append(dict(plan_pin=p,case=case,reason=reason,**extra,**FLAGS))
    def rejected(p,case,fn,reason,root):
        before=inventory(root)
        try:fn()
        except ValueError as exc:
            need(reason in str(exc),'r34i_wrong_refusal:'+case+':'+str(exc))
        else:raise ValueError('r34i_fail_open:'+case)
        need(inventory(root)==before,'r34i_refusal_mutation:'+case)
        record(p,case,reason)
    def cold(target,segment,p,reference):
        proc=subprocess.run([sys.executable,'-I','-B',*(['-O'] if sys.flags.optimize else []),'-c',
            'import sys,runpy;sys.path.insert(0,sys.argv[1]);sys.argv=sys.argv[2:];runpy.run_path(sys.argv[0],run_name="__main__")',
            str(rt),str(script),'--child',str(repo),str(target.root),str(segment),p],
            capture_output=True,check=False,timeout=90)
        need(proc.returncode==0,'r34i_cold:'+proc.stderr.decode())
        x=json.loads(proc.stdout)
        need(x['state']==json.loads(reference['state.json']) and x['manifest_pin']==h(reference['manifest.json']) and
             x['historical_only'] is True and x['current_native_execution_eligibility']=='HOLD' and flags(x),
             'r34i_cold_scope')
    def run_live(*args):
        target=args[2];destination=Path(args[-1]);p=target.cert.source_plan_pin
        original=m.r33.inspect_live;observed=[]
        def actual(*a,**kw):
            x=original(*a,**kw);observed.append(x);return x
        with patch.object(m.r33,'inspect_live',side_effect=actual):
            result=m.run_next(*args)
        need(observed==[quals[p],quals[p]],'r34i_real_initial_final_qualification')
        reference=reconstruct(m,target,observed[0])
        need(all((destination/k).read_bytes()==v for k,v in reference.items()),'r34i_actual_reference')
        measurement((destination/'resource-measurement.json').read_bytes(),reference['manifest.json'])
        expected_by={}
        for mode in ('normal','optimized'):
            prefix='r21-r34-'+mode+'/successors/'+p+'/'
            expected={k:sr['files'][prefix+k] for k in FILES};expected_by[mode]=expected
            saved=sandbox/prefix;pinned_bytes(saved,expected)
            need(all((saved/k).read_bytes()==v for k,v in reference.items()),'r34i_sandbox_reference:'+mode)
            measurement((saved/'resource-measurement.json').read_bytes(),reference['manifest.json'])
        fixed_normal=sandbox/'r21-r34-normal/successors'/p
        cold(target,destination,p,reference);cold(target,fixed_normal,p,reference)
        # All historical checks use fixed receipt pins when adversarial bytes are possible.
        with TemporaryDirectory(prefix='r34i-segment-faults-') as t:
            temp=Path(t)
            for name in FILES:
                root=temp/('missing-'+name);shutil.copytree(fixed_normal,root);(root/name).unlink()
                rejected(p,'missing:'+name,lambda:m.recover_segment(rb33,ab33,target,root),'r34_segment_domain',root)
            for name,key in [('origin.json','source_plan_pin'),('state.json','mission_cycle_state_digest'),
                             ('manifest.json','candidate_terminal_digest'),('resource-measurement.json','manifest_pin'),
                             ('events.jsonl','artifact_digest')]:
                root=temp/('modified-'+name);shutil.copytree(fixed_normal,root)
                path=root/name
                if name=='events.jsonl':
                    rows=[json.loads(x) for x in path.read_bytes().splitlines()];rows[0][key]='0'*64
                    path.write_bytes(b''.join(raw(x) for x in rows));reason='r34_event_binding'
                else:
                    x=json.loads(path.read_bytes());x[key]='0'*64;path.write_bytes(raw(x))
                    reason='r34_segment_measurement' if name=='resource-measurement.json' else 'r34_segment_exact'
                rejected(p,'modified:'+name,lambda:m.recover_segment(rb33,ab33,target,root),reason,root)
            other=next(k for k in quals if k!=p)
            root=temp/'cross-scope';shutil.copytree(sandbox/'r21-r34-normal/successors'/other,root)
            rejected(p,'cross_scope_fixed',lambda:pinned_bytes(root,expected_by['normal']),'r34i_fixed_segment_bytes',root)
            # Standalone historical reopen has no external certificate for its new measurement.
            root=temp/'unbound-meter';shutil.copytree(fixed_normal,root)
            path=root/'resource-measurement.json';x=json.loads(path.read_bytes());x['wall_ns']=0;path.write_bytes(raw(x))
            try:m.recover_segment(rb33,ab33,target,root);raw_accepted=True
            except ValueError:raw_accepted=False
            rejected(p,'unbound_meter_fixed',lambda:pinned_bytes(root,expected_by['normal']),'r34i_fixed_segment_bytes',root)
            record(p,'unbound_meter_standalone_observation','external_pin_required',
                   standalone_reopen_accepted=raw_accepted,authority_from_reopen=False)
        if not late:
            with TemporaryDirectory(prefix='r34i-final-fault-') as t:
                root=Path(t)/'archive';shutil.copytree(target.root,root)
                trial=m.r33.Store(root,target.cert);dest=Path(t)/'successor'
                calls=[];resource=root/'resource-evidence.json';b=resource.read_bytes()
                def inject(*a,**kw):
                    x=original(*a,**kw);calls.append(1)
                    if len(calls)==2:resource.write_bytes(bytes([b[0]^1])+b[1:])
                    return x
                baseline=inventory(target.root)
                with patch.object(m.r33,'inspect_live',side_effect=inject):
                    try:m.run_next(*args[:2],trial,*args[3:-1],dest)
                    except ValueError as exc:need('r33_nonprefix:resource-evidence.json' in str(exc),'r34i_late_fault:'+str(exc))
                    else:raise ValueError('r34i_late_fault_open')
                need(calls==[1,1] and not dest.exists() and inventory(target.root)==baseline,'r34i_late_fault_reached')
                late.append(dict(plan_pin=p,case='final_live_archive_divergence',actual_qualification_calls=2,
                    destination_absent=True,reason='r33_nonprefix:resource-evidence.json',**FLAGS))
        d=references/p;d.mkdir()
        for k,v in reference.items():(d/k).write_bytes(v)
        reports.append(dict(plan_pin=p,independent_event_count=5,independent_observations=6,
            independent_belief_updates=3,real_initial_final_qualifications=2,cold_reopens=2,
            fixed_sandbox_measurements=2,fresh_measurement_checked=True,
            exact_reference_members=pins(reference),old_archive_unchanged=True,**FLAGS))
        return result
    # Re-use the fixed orchestration, not the R34 semantic or fold for expected results.
    src=repo/'research/minimal_core/integration/probe_live_native_cycle_v9_r21_r34.py'
    original=src.read_bytes();code=original.decode()
    anchor="        dest=out/'successors'/p;result=m.run_next(*args,dest)\n"
    need(code.count(anchor)==1,'r34i_orchestration_anchor')
    code=code.replace(anchor,"        dest=out/'successors'/p;result=r34i_run_live(*args,dest)\n")
    env=dict(__name__='r34i_orchestration',__file__=str(src),r34i_run_live=run_live)
    exec(compile(code,str(src),'exec'),env);env['run'](repo,out/'fresh')
    need(src.read_bytes()==original and len(reports)==3 and len(faults)==39 and len(late)==1,'r34i_matrix')
    fresh=out/'fresh';r=json.loads((fresh/'result.json').read_bytes())
    for k,v in dict(actual_worker_boots=1,fresh_qualified_candidate_cycles=3,new_candidate_events=15,
                    new_isolated_observations=18,new_epistemic_updates=9,additional_refusals=16).items():
        need(r[k]==v,'r34i_fresh_count:'+k)
    for k in ('continuations.json','refusals.json','result.json'):
        need((fresh/k).read_bytes()==(sandbox/'r21-r34-normal'/k).read_bytes(),'r34i_fresh_semantic:'+k)
    for n,v in [('reference-audit',reports),('additional-fault-observations',faults),('late-fault-refusal',late)]:
        (out/(n+'.json')).write_bytes(raw(v))
    result=dict(status=STATUS,R34_sandbox_files_rehashed=138,R33_independent_files_rehashed=112,
        actual_worker_boots=1,independent_reference_cycles=3,independent_native_events=15,
        independent_isolated_observations=18,independent_belief_updates=9,real_initial_final_qualifications=6,
        actual_cold_reopens=6,fixed_sandbox_measurements_audited=6,fresh_measurements_audited=3,
        original_refusals_replayed=16,additional_fixed_or_structural_refusals=36,
        standalone_meter_observations=3,late_fault_refusals=1,exact_reference_match=True,
        old_archive_unchanged=True,standalone_reopen_not_authentication=True,
        standalone_meter_acceptances=sum(x.get('standalone_reopen_accepted') is True for x in faults),
        new_segment_interruption_repair_certified=False,production_clock_validated=False,
        whole_worker_cpu_metered=False,selected_mode='sequential',
        current_compute_admission_metered=True,native_promotion='HOLD',
        current_native_execution_eligibility='HOLD',production_resource_policy='HOLD',
        canonical_mission_kernel_repaired=False,full_integration=False,formal_descent=False,active_now=False,**FLAGS)
    (out/'independent-result.json').write_bytes(raw(result));print(STATUS,flush=True)
if __name__=='__main__':
    if sys.argv[1]=='--child':child(Path(sys.argv[2]).resolve(),Path(sys.argv[3]).resolve(),Path(sys.argv[4]).resolve(),sys.argv[5])
    else:run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())

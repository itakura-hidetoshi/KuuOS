"""R34: scoped live continuation of the R33 Native v0.22 archive.
Create a new non-effect Native candidate cycle, not a production activation.
Keep the R33 endpoint immutable; save the new cycle as a separate segment.
The old receipt is historical comparison evidence, never a reusable ticket.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from copy import deepcopy
from dataclasses import asdict
from pathlib import Path
from tempfile import TemporaryDirectory
import json

from runtime import kuuos_autonomous_mission_cycle_store_v0_22 as r33
from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import current
from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import raw,h,pin,FLAGS
from runtime.kuuos_observation_belief_state_kernel_v0_21 import (
    build_observation,apply_observation,validate_belief_state)

r31=r33.r31
r32=r33.r32
SCHEMA='kuuos_native_v022_live_continuation_candidate_r34'
RECEIPT='daf06acf1e5fdb82d1a6c8e14f34fde52878d21a76e17a1f162ee5255c42ff13'
BLOB='3a0ab05d285461a11de72ac4c3c0a1d77fddcc90'
AUDIT='c4207e1e97e3e0bc1b707ca9e92060693986178f3387dc3b30616bc690551a98'
STEM='r21-r33-independent-'
CHECKS=tuple(r31.CHECKS)+('ordered_surface_predecessor',)
STAGES=('parent_certificate','current_source_qualification','observe_native_store',
        'verify_learn_replan','final_current_source_qualification')
MEMBERS=('origin.json','events.jsonl','state.json')
FILES=(*MEMBERS,'manifest.json','resource-measurement.json')
class ContinuationHold(ValueError):pass
def need(ok,why):
    if not ok:raise ContinuationHold(why)
def noauthority(x):return all(x.get(k) is False for k in FLAGS)
def fixed(rb,ab,target):
    need(type(rb) is bytes and h(rb)==RECEIPT and r32.blob(rb)==BLOB,'r34_R33_receipt')
    r=json.loads(rb)
    need(r['status']=='SCOPED_REASSEMBLY_V9_R21_R33_NATIVE_MIGRATION_STORE_INDEPENDENT_PASS' and
         r['run_id']=='48525489230' and r['tested_head']=='83e56247623623fe57473b50a3c9ab5137e4eee9' and
         r['independent_runner_certified'] is True and r['normal_optimized_exact'] is True and
         r['sandbox_files_rehashed']==112 and len(r['files'])==112 and r['real_interrupted_repairs']==30 and
         r['cold_reopens']==30 and r['idempotent_repairs']==30 and r['additional_refusals']==68 and
         r['native_promotion']=='HOLD' and r['current_native_execution_eligibility']=='HOLD' and
         r['production_resource_policy']=='HOLD' and noauthority(r),'r34_R33_scope')
    need(type(ab) is bytes and h(ab)==AUDIT and all(
         r['files'][STEM+mode+'/independent-live-qualification.json']==AUDIT
         for mode in ('normal','optimized')),'r34_R33_audit')
    rows=json.loads(ab);need(type(rows) is list and len(rows)==3 and raw(rows)==ab,'r34_R33_audit_domain')
    by={x['source_plan_pin']:x for x in rows}
    need(type(target) is r33.Store and len(by)==3 and target.cert.source_plan_pin in by,'r34_target_scope')
    p=target.cert.source_plan_pin;m,c,expected=r33.validate(target.cert)
    for mode in ('normal','optimized'):
        prefix=STEM+mode+'/stores/'+p+'/'
        need(all(r['files'].get(prefix+k)==h(v) for k,v in expected.items()) and
             r['files'].get(prefix+r33.LOCK)==h(b''),'r34_parent_member:'+mode)
    q=by[p]
    need(q['candidate_terminal_digest']==c['state']['mission_cycle_state_digest'] and
         q['manifest_pin']==h(expected['manifest.json']) and q['source_scope_pin']==m['scope_pin'] and
         q['observation_not_capability'] is True and q['current_native_execution_eligibility']=='HOLD' and
         noauthority(q),'r34_parent_binding')
    return m,c,expected,q

def snapshot(target,expected):
    with target._locked():
        observed=target._observe(expected);need(observed==expected,'r34_parent_incomplete')
        return observed
def pins(d):return {k:h(v) if v is not None else None for k,v in d.items()}
def read(root,expected):
    return {k:r33.r26._read(root/k,len(v)) for k,v in expected.items()}
def observe(target,expected):
    """Exercise actual R33 recovery code on isolated copies of freshly read bytes."""
    full=snapshot(target,expected);samples=[]
    with TemporaryDirectory(prefix='r34-native-observation-') as tmp:
        for case in ('exact_prefix','same_length_divergence','missing_predecessor'):
            root=Path(tmp)/case;st=r33.Store(root,target.cert);st.initialize()
            for k,v in full.items():r33.r24._exclusive(root/k,v)
            key='native-events.jsonl';b=full[key]
            if case=='exact_prefix':
                (root/key).write_bytes(b[:len(b)//2])
                for k in r33.ORDER[r33.ORDER.index(key)+1:]:(root/k).unlink()
                trials=(('recover',False,False,'r33_incomplete_endpoint'),
                        ('repair',True,True,''),('reobserve',False,True,''))
            elif case=='same_length_divergence':
                (root/key).write_bytes(bytes([b[0]^1])+b[1:])
                trials=(('recover',False,False,'r33_nonprefix:'+key),
                        ('repair',True,False,'r33_nonprefix:'+key))
            else:
                (root/'native-initial.json').unlink()
                trials=(('repair',True,False,'r33_surface_order:'+key),)
            for op,repair,ok,reason in trials:
                before=read(root,full);result=None;error=''
                try:result=st.recover(repair=repair)
                except ValueError as exc:error=str(exc)
                after=read(root,full)
                need((result is not None)==ok and error==reason,'r34_observation:'+case+':'+op)
                if ok:
                    need(after==full and result['surface_pins']==pins(full) and
                         result['appended_bytes']=={k:len(v)-len(before[k] or b'') for k,v in full.items()} and
                         result['historical_only'] is True and result['current_eligibility']=='HOLD' and
                         noauthority(result),'r34_observation_exact')
                else:need(after==before,'r34_refusal_mutation')
                samples.append(dict(case=case,operation=op,accepted=ok,reason=error,before=pins(before),
                    after=pins(after),archive_result_pin=pin(result) if result is not None else None,**FLAGS))
    need(len(samples)==6 and snapshot(target,expected)==full,'r34_observation_source_changed')
    return samples

def learn(c,verification,samples,contract,mission,scope,p):
    parent=c['events'][2]['payload']['belief'];original=parent['snapshot'];state=deepcopy(original)
    need(state['revision']==16 and not validate_belief_state(state,contract,mission),'r34_belief_parent')
    chart=state['chart_id'];t=state['updated_at_ms'];updates=[]
    for i,(name,prop,relation,source) in enumerate((
        ('suffix','The scoped R33 Native archive permits exact ordered suffix recovery','supports',samples[1]),
        ('length','Equal byte length proves integrity of a scoped R33 Native archive','opposes',samples[3]),
        ('order','A later Native Store surface can precede its required predecessor','opposes',samples[5])),1):
        obs=build_observation(contract=contract,mission_state=mission,chart_id=chart,
            observation_id=chart+'/r34/'+p+'/'+name,claim_id='r34-'+name,proposition=prop,relation=relation,
            source_id=chart+'/r34-isolated-native-store',source_kind='isolated_runtime',
            raw_artifact_digest=pin(source),provenance_digests=[RECEIPT,pin(parent),pin(verification),scope],
            observed_at_ms=t+i,valid_until_ms=t+1000,confidence=1.0,inference_rule_digest=pin(verification))
        z=apply_observation(contract=contract,mission_state=mission,belief_state=state,observation=obs)
        need(z['status']=='APPLIED','r34_belief_apply');state=z['result_state'];updates.append(dict(observation=obs,result=z))
    again=apply_observation(contract=contract,mission_state=mission,belief_state=state,observation=updates[-1]['observation'])
    need(state['revision']==19 and not validate_belief_state(state,contract,mission) and
         state['observation_history'][:len(original['observation_history'])]==original['observation_history'] and
         again['status']=='REPLAYED' and again['result_state']==state and
         not any(state['non_authority'].values()),'r34_belief_replay')
    return dict(source_belief_pin=pin(parent),events=updates,snapshot=state,replay_exact=True,**FLAGS)

def fold(initial,payloads,offered=None):
    """Pure replay of this one successor segment; not an admission function."""
    need(len(payloads)==5 and initial['version']==r31.STATE and initial['route']==r31.OBSERVATION and
         initial['mission_cycle_state_digest']==r31.state_pin(initial) and
         initial['current_phase']=='plan' and initial['event_count']==18 and initial['extension_event_count']==5 and
         initial['cycle_index']==3 and initial['research_cycle_index']==6 and
         initial['active_learning_pin'] is None and noauthority(initial),'r34_fold_parent')
    st=deepcopy(initial);events=[]
    for i,payload in enumerate(payloads):
        phase=r31.next_phase(st['route'],st['current_phase'])
        need(noauthority(payload) and phase!='act','r34_route')
        if phase=='observe':
            need(payload['source_plan_pin']==st['current_plan_pin'] and
                 payload['parent_terminal_digest']==st['mission_cycle_state_digest'],'r34_observe_binding')
        if phase=='verify':
            need(payload['verdict']=='passed' and payload['observations_pin']==st['artifact_digests']['observe'] and
                 payload['applied_learning_pin']==st['pending_learning_pin'] and
                 payload['checks']==list(CHECKS),'r34_verify_binding')
        if phase=='learn':
            l=payload['learning']
            need(l['verification_pin']==st['artifact_digests']['verify'] and l['belief_pin']==pin(payload['belief']) and
                 l['previous_learning_pin']==st['consumed_learning_pin'] and l['future_only'] is True and
                 l['active_now'] is False and l['active_from_native_cycle']==4 and
                 l['active_from_research_cycle']==7,'r34_learn_binding')
        if phase=='replan':
            need(payload['source_learning_artifact_pin']==st['artifact_digests']['learn'] and
                 payload['requested_native_cycle']==4 and payload['requested_research_cycle']==7,'r34_replan_binding')
        if phase=='plan':
            need(payload['source_replan_pin']==st['artifact_digests']['replan'] and
                 payload['future_learning_pin']==pin(payloads[2]['learning']) and
                 payload['requested_native_cycle']==4 and payload['requested_research_cycle']==7 and
                 payload['requires_fresh_qualification'] is True,'r34_plan_binding')
        ev=dict(version=r31.EVENT,mission_id=st['mission_id'],lineage_id=st['lineage_id'],
            contract_digest=st['contract_digest'],source_mission_state_digest=st['mission_state_digest'],
            source_cycle_state_digest=st['mission_cycle_state_digest'],route=r31.OBSERVATION,
            cycle_index=st['cycle_index'],research_cycle_index=st['research_cycle_index'],
            from_phase=st['current_phase'],to_phase=phase,artifact_kind=r31.legacy_types.ARTIFACT_KIND[phase],
            artifact_digest=pin(payload),payload=payload,metadata={'effectful':False},
            event_index=st['event_count']+1,previous_extension_event_digest=st['last_extension_event_digest'],
            non_authority=r31.legacy_types.copy_non_authority(),**FLAGS)
        ev['mission_cycle_event_digest']=r31.event_pin(ev)
        if offered is not None:need(len(offered)==5 and raw(offered[i])==raw(ev),'r34_event_binding')
        st=deepcopy(st);st.update(current_phase=phase,event_count=st['event_count']+1,
            phase_index=st['phase_index']+1,extension_event_count=st['extension_event_count']+1,
            last_extension_event_digest=ev['mission_cycle_event_digest'])
        st['artifact_digests'][phase]=pin(payload)
        if phase=='verify':st['consumed_learning_pin']=st['pending_learning_pin']
        if phase=='replan':
            st['cycle_index']+=1;st['completed_cycles']+=1;st['research_cycle_index']+=1
        if phase=='plan':
            st['current_plan_pin']=pin(payload);st['pending_learning_pin']=payload['future_learning_pin']
        st=r31._sealed(st);events.append(ev)
    need(st['event_count']==23 and st['extension_event_count']==10 and st['cycle_index']==4 and
         st['completed_cycles']==4 and st['research_cycle_index']==7 and st['current_phase']=='plan' and
         st['active_learning_pin'] is None,'r34_terminal')
    return events,st

def semantic(m,c,expected,q,samples,contract,mission):
    parent=c['state'];plan=c['events'][4]['payload'];old=c['events'][2]['payload']['learning']
    need(parent['current_plan_pin']==pin(plan) and parent['pending_learning_pin']==pin(old) and
         plan['future_learning_pin']==pin(old) and plan['route']==r31.OBSERVATION and
         old['required_checks']==list(CHECKS) and old['active_from_native_cycle']==3 and
         old['active_from_research_cycle']==6 and old['future_only'] is True and old['active_now'] is False and
         plan['requires_fresh_qualification'] is True and noauthority(plan),'r34_pending_learning')
    need([(x['case'],x['operation'],x['accepted']) for x in samples]==[
        ('exact_prefix','recover',False),('exact_prefix','repair',True),('exact_prefix','reobserve',True),
        ('same_length_divergence','recover',False),('same_length_divergence','repair',False),
        ('missing_predecessor','repair',False)] and all(noauthority(x) for x in samples),'r34_sample_domain')
    observation=dict(source_plan_pin=pin(plan),parent_terminal_digest=parent['mission_cycle_state_digest'],
        parent_manifest_pin=h(expected['manifest.json']),current_source_observation=q,samples=samples,**FLAGS)
    verification=dict(verdict='passed',observations_pin=pin(observation),applied_learning_pin=pin(old),
        qualification_pin=pin(q),checks=list(CHECKS),refused_observation_pins=[pin(x) for x in samples if not x['accepted']],**FLAGS)
    belief=learn(c,verification,samples,contract,mission,m['scope_pin'],m['route_source_plan_pin'])
    learning=dict(verification_pin=pin(verification),belief_pin=pin(belief),previous_learning_pin=pin(old),
        condition='current_qualified_exact_native_archive_and_counterevidence',required_checks=list(CHECKS),
        active_from_native_cycle=4,active_from_research_cycle=7,future_only=True,active_now=False,
        past_records_changed=False,**FLAGS)
    lp=dict(learning=learning,belief=belief,**FLAGS)
    rp=dict(source_learning_artifact_pin=pin(lp),requested_native_cycle=4,requested_research_cycle=7,
        route=r31.OBSERVATION,future_only=True,active_now=False,**FLAGS)
    np=dict(source_replan_pin=pin(rp),future_learning_pin=pin(learning),requested_native_cycle=4,
        requested_research_cycle=7,route=r31.OBSERVATION,requires_fresh_qualification=True,
        steps=[dict(step='reobserve',effectful=False,checks=list(CHECKS)),
               dict(step='verify',effectful=False,depends_on=['reobserve'])],active_now=False,**FLAGS)
    events,state=fold(parent,[observation,verification,lp,rp,np])
    need(fold(parent,[e['payload'] for e in events],events)==(events,state),'r34_exact_replay')
    return events,state

def segment(m,c,expected,q,events,state):
    origin=dict(schema=SCHEMA,parent_receipt_sha256=RECEIPT,source_plan_pin=m['route_source_plan_pin'],
        scope_pin=m['scope_pin'],parent_manifest_pin=h(expected['manifest.json']),
        parent_terminal_digest=c['state']['mission_cycle_state_digest'],
        parent_event_bytes_sha256=h(expected['native-events.jsonl']),current_source_observation_pin=pin(q),**FLAGS)
    data=dict(zip(MEMBERS,(raw(origin),b''.join(raw(x) for x in events),raw(state)),strict=True))
    manifest=dict(schema=SCHEMA,member_pins=pins(data),parent_receipt_sha256=RECEIPT,
        source_plan_pin=m['route_source_plan_pin'],scope_pin=m['scope_pin'],candidate_terminal_digest=state['mission_cycle_state_digest'],
        new_candidate_events=5,candidate_native_cycle_index=4,candidate_research_cycle_index=7,
        current_native_execution_eligibility='HOLD',native_promotion='HOLD',production_resource_policy='HOLD',
        historical_parent_retained=True,active_now=False,**FLAGS)
    data['manifest.json']=raw(manifest);return data

def run_next(rb,ab,target,journal,rb27,ab27,source,boundary,bridge,live,directory,record_pin,destination,*,limits=r32.CAP):
    """Actual scoped, non-effect research computation under the live owner gate.
    No caller-supplied payload or reusable execution credential is admitted."""
    meter=r32.Meter(limits);dest=Path(destination);args=(target,journal,rb27,ab27,source,boundary,bridge,live,directory,record_pin)
    need(not dest.exists() and not dest.is_symlink(),'r34_destination_exists')
    r33.r24._dir(dest.parent)
    for other in (target.root,journal.root,source.root,Path(directory)):
        a=dest.resolve();b=Path(other).resolve()
        need(a!=b and not a.is_relative_to(b) and not b.is_relative_to(a),'r34_destination_alias')
    m,c,expected,reference=meter.step('parent_certificate',lambda:fixed(rb,ab,target))
    contract=json.loads(target.cert.contract);mission=json.loads(target.cert.legacy_genesis)['mission_state']
    need(live.contract==target.cert.contract and raw(mission)==live.mission,'r34_contract_scope')
    budget=r32.mission_budget(contract,mission,c['legacy_anchor'],effect_cost=0.0,additional_cycles=2)
    with current(bridge.owner,bridge.port) as (hist,_,ready):
        q=meter.step('current_source_qualification',lambda:r33.inspect_live(*args))
        need(q==reference,'r34_current_observation')
        samples=meter.step('observe_native_store',lambda:observe(target,expected))
        events,state=meter.step('verify_learn_replan',lambda:semantic(m,c,expected,q,samples,contract,mission))
        meter.counts(len(events),len(samples),len(events[2]['payload']['belief']['events']))
        def final():
            after=r33.inspect_live(*args)
            with current(bridge.owner,bridge.port) as (now,_,fresh):
                need(after==q and hist==now and ready['cycle']['point']==fresh['cycle']['point'] and
                     snapshot(target,expected)==expected,'r34_final_source_changed')
        meter.step('final_current_source_qualification',final)
        data=segment(m,c,expected,q,events,state)
        measurement=dict(schema='r34-current-scoped-compute-measurement',**meter.check(),
            observed_events=5,observed_isolated_observations=6,observed_epistemic_updates=3,
            accepted_within_research_limits=True,manifest_pin=h(data['manifest.json']),
            historical_mission_budget=budget,persistence_time_included=False,
            compute_cost_conversion=None,production_resource_policy='HOLD',**FLAGS)
        # New immutable candidate directory. R33 files and lock are untouched.
        dest.mkdir(exist_ok=False)
        for k,v in data.items():r33.r24._exclusive(dest/k,v)
        r33.r24._exclusive(dest/'resource-measurement.json',raw(measurement))
        r33.r24._sync_dir(dest);r33.r24._sync_dir(dest.parent)
        need(snapshot(target,expected)==expected,'r34_parent_changed_after_persist')
    return dict(schema=SCHEMA,manifest_pin=h(data['manifest.json']),new_events=5,
        new_observations=6,epistemic_updates=3,candidate_native_cycle_index=4,candidate_research_cycle_index=7,
        fresh_current_source_observed=True,current_compute_admission_metered=True,
        current_native_execution_eligibility='HOLD',native_promotion='HOLD',production_resource_policy='HOLD',**FLAGS)

def recover_segment(rb,ab,target,destination):
    """Historical re-open only. No repair of a torn new segment is claimed."""
    m,c,expected,q=fixed(rb,ab,target);need(snapshot(target,expected)==expected,'r34_parent_reopen')
    root=Path(destination);r33.r24._dir(root)
    need(set(x.name for x in root.iterdir())==set(FILES),'r34_segment_domain')
    d={k:r33.r26._read(root/k,4_000_000) for k in FILES}
    need(all(type(x) is bytes for x in d.values()),'r34_segment_incomplete')
    events=[json.loads(l) for l in d['events.jsonl'].splitlines(keepends=True)]
    replay,state=fold(c['state'],[e['payload'] for e in events],events)
    need(events==replay and events[0]['payload']['current_source_observation']==q,'r34_segment_qualification')
    data=segment(m,c,expected,q,replay,state)
    need(all(d[k]==v for k,v in data.items()),'r34_segment_exact')
    meas=json.loads(d['resource-measurement.json']);limits=r32.Limits(**meas['limits']);r32.validate_limits(limits)
    need(raw(meas)==d['resource-measurement.json'] and meas['manifest_pin']==h(data['manifest.json']) and
         meas['accepted_within_research_limits'] is True and tuple(x['stage'] for x in meas['stages'])==STAGES and
         all(type(meas[k]) is int and 0<=meas[k]<=getattr(limits,'max_'+k) for k in ('wall_ns','process_cpu_ns')) and
         (meas['observed_events'],meas['observed_isolated_observations'],meas['observed_epistemic_updates'])==(5,6,3) and
         noauthority(meas),'r34_segment_measurement')
    return dict(schema=SCHEMA,manifest_pin=h(data['manifest.json']),state=state,historical_only=True,
        current_native_execution_eligibility='HOLD',native_promotion='HOLD',**FLAGS)

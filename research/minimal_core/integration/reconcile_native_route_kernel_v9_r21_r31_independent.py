"""R31 independent Native route reconstruction and legacy compatibility.
The positive reconstruction uses actual R30 store observations, the v0.21
kernel and epistemic kernel, not R31 construct/fold or saved R31 payloads.
No host invocation, production promotion or recursive parent worker replay.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
from copy import deepcopy
from unittest.mock import patch
from hashlib import sha256,sha1
import json,shutil,sys
STATUS='SCOPED_REASSEMBLY_V9_R21_R31_NATIVE_ROUTE_KERNEL_INDEPENDENT_PASS'
R31='304e62171d64331302240c4fea1fe018691034f0112db670b73af5c2843c9308'
R30='2ec0277e6f8f0877b22f13c526fa379c2c62789a8748fbf45347cf2e787093d2'
R29='1c0e879e2d94d574e2e718a076e81748c7f6e743e6e622b2da66f642a97aec2d'
STATE='kuuos_autonomous_mission_cycle_state_v0_22'
EVENT='kuuos_autonomous_mission_cycle_event_v0_22'
ROUTE='OBSERVATION_PLAN'
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,
           native_mission_event=False,production_activation=False)
CHECKS=['current_owner_qualification','fixed_receipt_and_scope','exact_ledger_bytes',
        'append_exact_suffix_only','reobserve_terminal','retain_counterevidence']
SURFACES=('genesis.json','events.jsonl','state.json','journal.lock')
def need(ok,why):
    if not ok:raise ValueError(why)
def h(b):return sha256(b).hexdigest()
def blob(b):return sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)+'\n').encode()
def pin(x):return h(raw(x))
def digest(x,field):return h(raw({k:v for k,v in x.items() if k!=field})[:-1])
def inventory(d):return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*') if p.is_file()}
def nonauthority(x):return all(x.get(k) is False for k in FLAGS)
def fixed(d,sp,bp,status,count):
    b=(d/'receipt.json').read_bytes();r=json.loads(b);f=inventory(d);del f['receipt.json']
    need(h(b)==sp and blob(b)==bp and r['status']==status and len(f)==count and f==r['files'],
         'r31i_fixed:'+d.name)
    return b,r
def read(root):return {n:(root/n).read_bytes() if (root/n).is_file() else None for n in SURFACES}
def pins(x):return {k:h(v) if v is not None else None for k,v in x.items()}

def measure(journal,row):
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r30 as store
    base=read(journal.root);full={k:base[k] for k in SURFACES[:-1]}
    need(all(type(v) is bytes for v in base.values()) and base['journal.lock']==b'' and
         full['events.jsonl']==b''.join(raw(x) for x in row['events']) and
         full['state.json']==raw(row['state']),'r31i_source_bytes')
    g=json.loads(full['genesis.json'])
    need(g['source_plan_pin']==row['genesis']['source_plan_pin'] and
         g['R29_product_pin']==pin(row) and g['ledger_sha256']==h(full['events.jsonl']) and
         g['state_pin']==pin(row['state']),'r31i_source_genesis')
    p=row['genesis']['source_plan_pin'];ledger=full['events.jsonl']
    partial=dict(base,**{'events.jsonl':ledger[:len(ledger)//2],'state.json':None})
    bad=dict(base,**{'events.jsonl':bytes([ledger[0]^1])+ledger[1:]})
    order=dict(base,**{'genesis.json':full['genesis.json'][:-1]})
    tests=[('exact_prefix','recover',partial,partial,False,'r30_incomplete_endpoint'),
           ('exact_prefix','repair',partial,base,True,''),
           ('exact_prefix','reobserve',base,base,True,''),
           ('same_length_divergence','recover',bad,bad,False,'r30_nonprefix:events.jsonl'),
           ('same_length_divergence','repair',bad,bad,False,'r30_nonprefix:events.jsonl'),
           ('out_of_order','repair',order,order,False,'r30_surface_order:events.jsonl')]
    samples=[]
    with TemporaryDirectory(prefix='r31i-observations-') as td:
        roots={}
        for label,setup in [('exact_prefix',partial),('same_length_divergence',bad),('out_of_order',order)]:
            root=Path(td)/label;shutil.copytree(journal.root,root);roots[label]=root
            for name,value in setup.items():
                if value is None:(root/name).unlink()
                elif value!=base[name]:(root/name).write_bytes(value)
        for label,operation,want_before,want_after,accepted,reason in tests:
            root=roots[label];st=store.Store(root,journal.cert);before=read(root);z=None;error=''
            try:z=st.recover(repair=operation=='repair')
            except ValueError as exc:error=str(exc)
            after=read(root)
            need(before==want_before and after==want_after and (z is not None) is accepted and error==reason,
                 'r31i_actual_observation:'+label+':'+operation)
            if accepted:
                exp=dict(schema='r21-r30-fresh-cycle-persistence-v1',
                    status='APPENDED' if operation=='repair' else 'RECOVERED',source_plan_pin=p,
                    surface_pins=pins(full),appended_bytes={k:len(full[k])-len(before[k] or b'') for k in full},
                    terminal_pin=pin(row['state']),research_cycle_index=5,research_event_count=5,native_cycle_index=2,
                    exact_endpoint=True,retained_prefix=True,historical_only=True,current_eligibility='HOLD',
                    native_promotion='HOLD',active_now=False,**FLAGS)
                need(z==exp,'r31i_observed_receipt')
            samples.append(dict(case=label,operation=operation,before=pins(before),after=pins(after),
                accepted=accepted,reason=error,result=z,**FLAGS))
    need(read(journal.root)==base and len(samples)==6,'r31i_retained_bytes')
    return samples

def epistemic(row,verification,samples,contract,mission,scope,p):
    from runtime.kuuos_observation_belief_state_kernel_v0_21 import (
        build_observation,apply_observation,validate_belief_state)
    source=row['events'][2]['payload']['belief'];original=source['snapshot'];state=deepcopy(original)
    need(state['revision']==13 and not validate_belief_state(state,contract,mission),'r31i_prior_belief')
    chart=state['chart_id'];t=state['updated_at_ms'];events=[]
    claims=[
        ('suffix','The certified R30 journal can be recovered by appending its exact missing ordered suffix','supports',1),
        ('length','Equal ledger length is sufficient for the certified R30 journal endpoint','opposes',3),
        ('order','A later R30 journal surface may precede completion of its required predecessor','opposes',5)]
    for i,(key,proposition,relation,n) in enumerate(claims,1):
        obs=build_observation(contract=contract,mission_state=mission,chart_id=chart,
            observation_id=chart+'/r31/'+p+'/'+key,claim_id='r31-'+key,proposition=proposition,relation=relation,
            source_id=chart+'/r31-isolated-native-journal',source_kind='isolated_runtime',
            raw_artifact_digest=pin(samples[n]),provenance_digests=[R30,pin(source),pin(verification),scope],
            observed_at_ms=t+i,valid_until_ms=t+1000,confidence=1.0,inference_rule_digest=pin(verification))
        result=apply_observation(contract=contract,mission_state=mission,belief_state=state,observation=obs)
        need(result['status']=='APPLIED','r31i_belief_update')
        state=result['result_state'];events.append(dict(observation=obs,result=result))
    duplicate=apply_observation(contract=contract,mission_state=mission,belief_state=state,observation=events[-1]['observation'])
    need(duplicate['status']=='REPLAYED' and duplicate['result_state']==state and state['revision']==16 and
         not validate_belief_state(state,contract,mission) and not any(state['non_authority'].values()) and
         state['observation_history'][:len(original['observation_history'])]==original['observation_history'],
         'r31i_belief_replay')
    return dict(source_belief_pin=pin(source),events=events,snapshot=state,replay_exact=True,**FLAGS)

def reconstruct(row,qualification,anchor,commits,contract,mission,samples):
    from runtime.kuuos_autonomous_mission_cycle_types_v0_21 import NON_AUTHORITY_FLAGS
    g=row['genesis'];p=g['source_plan_pin'];old=row['events'][2]['payload']['learning'];plan0=row['events'][4]['payload']
    need(g['native_anchor_pin']==pin(anchor) and qualification['source_scope_pin']==g['scope_pin'] and
         qualification['journal_terminal_pin']==pin(row['state']) and qualification['next_plan_pin']==pin(plan0) and
         old['required_checks']==CHECKS and old['active_from_cycle']==5 and old['future_only'] is True and
         old['active_now'] is False and qualification['cycle5_execution_eligibility']=='HOLD',
         'r31i_source_relation')
    observe=dict(samples=samples,**FLAGS)
    verify=dict(verdict='passed',observations_pin=pin(observe),qualification_pin=pin(qualification),
        applied_learning_pin=pin(old),checks=list(CHECKS),checks_observed=True,
        refused_observation_pins=[pin(x) for x in samples if x['accepted'] is False],
        exact_suffix_observation_pin=pin(samples[1]),terminal_observation_pin=pin(samples[2]),**FLAGS)
    belief=epistemic(row,verify,samples,contract,mission,g['scope_pin'],p)
    learning=dict(verification_pin=pin(verify),belief_pin=pin(belief),previous_learning_pin=pin(old),
        condition='exact_ordered_surfaces_and_suffix',required_checks=CHECKS+['ordered_surface_predecessor'],
        future_only=True,active_now=False,active_from_native_cycle=3,active_from_research_cycle=6,
        past_records_changed=False,native_learn_receipt=False,**FLAGS)
    learn=dict(learning=learning,belief=belief,**FLAGS)
    replan=dict(source_learning_artifact_pin=pin(learn),requested_native_cycle=3,requested_research_cycle=6,
        route=ROUTE,future_only=True,active_now=False,**FLAGS)
    plan=dict(source_replan_pin=pin(replan),future_learning_pin=pin(learning),requested_native_cycle=3,
        requested_research_cycle=6,route=ROUTE,requires_fresh_qualification=True,
        steps=[dict(step='reobserve',effectful=False,checks=learning['required_checks']),
               dict(step='verify',effectful=False,depends_on=['reobserve'])],active_now=False,**FLAGS)
    cp=pin(commits);start=dict(version=STATE,mission_id=contract['mission_id'],lineage_id=contract['lineage_id'],
        contract_digest=contract['mission_contract_digest'],mission_state_digest=mission['mission_state_digest'],
        route=ROUTE,legacy_anchor_digest=anchor['mission_cycle_state_digest'],legacy_commit_chain_pin=cp,
        legacy_event_count=13,legacy_completed_cycles=2,source_plan_pin=p,source_scope_pin=g['scope_pin'],
        source_qualification_pin=pin(qualification),source_research_terminal_pin=pin(row['state']),
        current_plan_pin=pin(plan0),pending_learning_pin=pin(old),consumed_learning_pin=None,
        cycle_index=2,completed_cycles=2,event_count=13,phase_index=13,current_phase='plan',
        research_cycle_index=5,extension_event_count=0,last_extension_event_digest=None,
        artifact_digests={'plan':pin(plan0)},active_learning_pin=None,
        historical_cumulative_cost=anchor['cumulative_cost'],accounted_effect_cost=0.0,
        compute_cost_metered=False,non_authority=dict(NON_AUTHORITY_FLAGS),**FLAGS)
    start['mission_cycle_state_digest']=digest(start,'mission_cycle_state_digest');state=deepcopy(start)
    events=[];phases=('plan','observe','verify','learn','replan','plan')
    for i,(left,right,payload) in enumerate(zip(phases[:-1],phases[1:],[observe,verify,learn,replan,plan],strict=True),1):
        need(state['current_phase']==left and state['event_count']==13+i-1 and nonauthority(payload),'r31i_phase')
        event=dict(version=EVENT,mission_id=start['mission_id'],lineage_id=start['lineage_id'],
            contract_digest=start['contract_digest'],source_mission_state_digest=start['mission_state_digest'],
            source_cycle_state_digest=state['mission_cycle_state_digest'],route=ROUTE,
            cycle_index=2 if i<5 else 3,research_cycle_index=5 if i<5 else 6,
            from_phase=left,to_phase=right,artifact_kind=right if right!='observe' else 'observation',
            artifact_digest=pin(payload),payload=payload,metadata={'effectful':False},
            event_index=13+i,previous_extension_event_digest=state['last_extension_event_digest'],
            non_authority=dict(NON_AUTHORITY_FLAGS),**FLAGS)
        event['artifact_kind']={'observe':'observation','verify':'verification','learn':'learning',
            'replan':'replan','plan':'plan'}[right]
        event['mission_cycle_event_digest']=digest(event,'mission_cycle_event_digest')
        state=dict(state,current_phase=right,event_count=13+i,phase_index=13+i,extension_event_count=i,
            last_extension_event_digest=event['mission_cycle_event_digest'],
            artifact_digests=dict(state['artifact_digests'],**{right:pin(payload)}),
            cycle_index=3 if i>=4 else 2,completed_cycles=3 if i>=4 else 2,
            research_cycle_index=6 if i>=4 else 5)
        if right=='verify':state['consumed_learning_pin']=pin(old)
        if right=='plan':
            state['current_plan_pin']=pin(plan);state['pending_learning_pin']=pin(learning)
        state['mission_cycle_state_digest']=digest(state,'mission_cycle_state_digest')
        events.append(event)
    need(state['event_count']==18 and state['cycle_index']==3 and state['research_cycle_index']==6 and
         state['active_learning_pin'] is None and state['compute_cost_metered'] is False,'r31i_terminal')
    return dict(version=STATE,legacy_anchor=anchor,legacy_commits_pin=cp,initial=start,events=events,state=state,
        new_observations=6,epistemic_updates=3,consumed_research_learning_pin=pin(old),exact_legacy_history=True,
        legacy_replayed_events=13,new_native_candidate_events=5,fresh_source_qualification=True,
        original_journal_unchanged=True,native_promotion='HOLD',active_now=False,formal_descent=False,
        full_integration=False,**FLAGS)

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration';sys.path.append(str(repo))
    for k in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/k))
    from runtime import kuuos_autonomous_mission_cycle_kernel_v0_22 as m
    from runtime import kuuos_autonomous_mission_cycle_kernel_v0_21 as legacy
    from runtime import kuuos_autonomous_mission_cycle_types_v0_21 as types
    from runtime import kuuos_autonomous_mission_cycle_store_v0_21 as legacy_store
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import current
    from run_generation import build_loop
    need(m.FLAGS==FLAGS,'r31i_flags')
    s=e/'reassembly-v9-r21-native-route-kernel-r31'
    sb,sr=fixed(s,R31,'4dd78d5a80f3eaa2fea9010aef29a736637dea77',
        'SCOPED_REASSEMBLY_V9_R21_R31_NATIVE_ROUTE_KERNEL_SANDBOX_PASS',42)
    d=e/'reassembly-v9-r21-fresh-cycle-persistence-r30-independent'
    rb,pr=fixed(d,R30,'3a9133e232f6735ae82b857d1e55547c9c80e4b9',
        'SCOPED_REASSEMBLY_V9_R21_R30_FRESH_CYCLE_PERSISTENCE_INDEPENDENT_PASS',44)
    par=e/'reassembly-v9-r21-fresh-cycle-r29-independent'
    rb29,p29=fixed(par,R29,'ae75bb6376b54ffe9ef6c09e9f48f58cddb55a59',
        'SCOPED_REASSEMBLY_V9_R21_R29_FRESH_CYCLE_INDEPENDENT_PASS',18)
    need(sr['run_id']=='48514373834' and sr['tested_head']=='4802fb2e7bb597bf8980602d7285fbc9cf243093' and
         sr['R30_independent_receipt_sha256']==R30 and sr['independent_runner_certified'] is False and
         sr['normal_optimized_exact'] is True and pr['independent_runner_certified'] is True and
         p29['independent_runner_certified'] is True and sr['native_promotion']=='HOLD' and nonauthority(sr),
         'r31i_receipt_scope')
    ab=(d/'r21-r30-independent-normal/independent-live-qualification.json').read_bytes()
    ab29=(par/'r21-r29-independent-normal/independent-fresh-cycles.json').read_bytes()
    need(h(ab)=='6a1edd5a98c20fc46ada635a1d1c623084c99801c55a39cf25c5832c7692698d' and
         h(ab29)=='cf95529bae626415a1b946d8835fb90549963cb2ae28887d14ef39b1785d3ec3',
         'r31i_parent_audits')
    quals={x['source_plan_pin']:x for x in json.loads(ab)}
    rows={x['genesis']['source_plan_pin']:x for x in json.loads(ab29)}
    need(len(rows)==len(quals)==3 and set(rows)==set(quals),'r31i_domain')
    for phase,successor in types.NEXT_PHASE.items():need(m.next_phase(m.EFFECT,phase)==successor,'r31i_legacy_graph')
    for left,right in zip(('plan','observe','verify','learn','replan'),('observe','verify','learn','replan','plan'),strict=True):
        need(m.next_phase(m.OBSERVATION,left)==right,'r31i_observation_graph')
    out.mkdir(parents=True,exist_ok=False);journals=out/'journals';journals.mkdir()
    products=[];faults=[];saved={};comparisons=[]
    def deny(p,case,fn,why,roots=()):
        before=[inventory(x) for x in roots]
        try:fn()
        except ValueError as exc:
            reason=str(exc);need(why in reason,'r31i_wrong_refusal:'+case+':'+reason)
        else:raise ValueError('r31i_fail_open:'+case)
        need(before==[inventory(x) for x in roots],'r31i_denial_mutation:'+case)
        faults.append(dict(plan_pin=p,case=case,reason=why,**FLAGS))
    deny(None,'unknown_route',lambda:m.next_phase('unknown','plan'),'r31_route')
    deny(None,'observation_act',lambda:m.next_phase(m.OBSERVATION,'act'),'r31_phase_for_route')
    with TemporaryDirectory(prefix='r31i-historical-genesis-') as t:
        loop,_=build_loop(Path(t)/'historical','inconclusive','INCONCLUSIVE','INDETERMINATE',
                          'reobservation','observation_policy')
        initial=json.loads(loop.first_cycle.initial)
    def hook(r27,a27,p,source,boundary,bridge,live,old_ticket,directory,q,z):
        row=rows[p];root=journals/p;shutil.copytree(d/'r21-r30-independent-normal/journals'/p,root)
        st=m.r30.Store(root,m.r30.load(rb29,ab29,p));need(st.recover()['current_eligibility']=='HOLD','r31i_archival')
        args=(rb,ab,st,r27,a27,source,boundary,bridge,live,directory,q,initial)
        qa=(st,r27,a27,source,boundary,bridge,live,directory,q)
        roots=(root,source.root,Path(directory));baseline=[inventory(x) for x in roots]
        with current(bridge.owner,bridge.port) as (hist,_,ready):
            qualification=m.r30.qualify(*qa)
            need(qualification==quals[p] and nonauthority(qualification),'r31i_live_qualification')
            witness=m.r16.read_r12(bridge,*live.chain[:4],m.r16.R12_WITNESS)['witness']
            need(h(witness)==m.r16.R12_WITNESS,'r31i_native_witness')
            w=json.loads(witness);commits=w['mission_commits'];contract=json.loads(live.contract);mission=json.loads(live.mission)
            state=deepcopy(initial);act=None;proof=[]
            need(len(commits)==13 and state['event_count']==0 and
                 not legacy.validate_mission_cycle_state(state,contract,mission),'r31i_legacy_initial')
            for commit in commits:
                old=deepcopy(state);event=commit['event'];ms=commit['mission_state']
                need(not legacy_store._validate_store_commit(commit) and
                     commit['source_state_digest']==old['mission_cycle_state_digest'] and
                     commit['event_digest']==event['mission_cycle_event_digest'],'r31i_commit')
                ref=legacy.apply_mission_cycle_event(contract=contract,mission_state=ms,cycle_state=old,event=event)
                candidate=m.apply_legacy(contract,ms,old,event)
                need(ref==candidate and ref['status']=='APPLIED' and
                     ref['result_state_digest']==commit['result_state_digest'] and
                     raw(ref['mission_usage_delta'])==raw(commit['mission_usage_delta']),'r31i_legacy_equivalence')
                state=ref['result_state']
                repeat=legacy.apply_mission_cycle_event(contract=contract,mission_state=ms,cycle_state=state,event=event)
                need(repeat==m.apply_legacy(contract,ms,state,event) and repeat['status']=='REPLAYED' and
                     repeat['result_state']==state and repeat['mission_usage_delta']=={'cost':0.0,'completed_cycles':0},
                     'r31i_legacy_idempotence')
                proof.append(dict(event_digest=event['mission_cycle_event_digest'],
                    state_digest=state['mission_cycle_state_digest'],usage=ref['mission_usage_delta'],replay_exact=True))
                if event['to_phase']=='act' and act is None:act=(old,ms,event)
            need(act is not None and raw(state)==source.cert.anchor and state==w['mission_snapshot'] and
                 state['cycle_index']==2 and state['event_count']==13 and state['current_phase']=='plan','r31i_anchor')
            samples=measure(st,row)
            product=reconstruct(row,qualification,state,commits,contract,mission,samples)
            after=m.r30.qualify(*qa)
            with current(bridge.owner,bridge.port) as (now,_,fresh):
                need(after==qualification and now==hist and ready['cycle']['point']==fresh['cycle']['point'] and
                     baseline==[inventory(x) for x in roots],'r31i_final_reobservation')
        def alter(i,v):
            a=list(args);a[i]=v;return m.construct(*a)
        deny(p,'wrong_R30_receipt',lambda:alter(0,rb+b' '),'r31_R30_receipt',roots)
        deny(p,'mixed_R29_R30_audit',lambda:alter(1,ab29),'r31_R30_audit',roots)
        other=next(k for k in rows if k!=p);cross=m.r30.Store(root,m.r30.load(rb29,ab29,other))
        deny(p,'cross_scope_certificate',lambda:alter(2,cross),'r31_scope',roots)
        old,ms,act_event=act
        missing=deepcopy(act_event);missing['metadata']={}
        missing['mission_cycle_event_digest']=types.event_digest(missing)
        deny(p,'legacy_act_missing_receipts',lambda:m.apply_legacy(contract,ms,old,missing),
             'act_action_receipt_digest_missing;act_lower_authority_receipt_digest_missing;act_licensed_effect_receipt_required',roots)
        costly=deepcopy(act_event);costly['cost']=float(contract['resource_envelope']['max_total_cost'])+1.0
        costly['mission_cycle_event_digest']=types.event_digest(costly)
        deny(p,'legacy_budget_exceeded',lambda:m.apply_legacy(contract,ms,old,costly),'mission_total_budget_exceeded',roots)
        ev=product['events'];payloads=[x['payload'] for x in ev];start=product['initial']
        deny(p,'legacy_reject_non_effect_event',lambda:m.apply_legacy(contract,mission,state,ev[0]),'r31_legacy_phase',roots)
        changes=[
            (1,lambda x:x.update(verdict='failed'),'false_verification','r31_verify_binding'),
            (2,lambda x:x['learning'].update(active_from_native_cycle=2),'retroactive_learning','r31_learn_binding'),
            (3,lambda x:x.update(source_learning_artifact_pin='0'*64),'wrong_replan_link','r31_replan_binding'),
            (4,lambda x:x.update(source_replan_pin='0'*64),'wrong_plan_link','r31_plan_binding')]
        for index,change,case,why in changes:
            modified=deepcopy(payloads);change(modified[index])
            deny(p,case,lambda:m._fold(start,modified),why,roots)
        offered=deepcopy(ev)
        if products:offered[0]=deepcopy(products[-1]['events'][0])
        else:offered[0]['route']='LEGACY_EFFECT_CYCLE'
        deny(p,'mixed_offered_event',lambda:m._fold(start,payloads,offered),'r31_event_binding',roots)
        deny(p,'archival_qualification_as_ticket',lambda:boundary.read_retained(bridge,live,4,qualification,directory,q),
             'r21_stale_or_wrong_live_ticket',roots)
        altered=deepcopy(commits);altered[0]['mission_usage_delta']['cost']+=1.0
        altered[0]['mission_cycle_store_commit_digest']=types.store_commit_digest(altered[0])
        deny(p,'rehashed_wrong_legacy_usage',lambda:m.replay_legacy(contract,mission,initial,altered),'r31_legacy_usage',roots)
        with TemporaryDirectory(prefix='r31i-fault-') as td:
            partial=Path(td)/'partial';shutil.copytree(root,partial)
            f=partial/'state.json';f.write_bytes(f.read_bytes()[:-1])
            bad=m.r30.Store(partial,st.cert)
            deny(p,'incomplete_source',lambda:alter(2,bad),'r30_incomplete_endpoint',(partial,*roots))
        if not products:
            real=m.r30.qualify;native_learn=m.learn;calls=[];learned=[]
            def diverge(*a,**kw):
                val=real(*a,**kw);calls.append(1)
                return dict(val,next_plan_pin='0'*64) if len(calls)==2 else val
            def track(*a,**kw):
                val=native_learn(*a,**kw);learned.append(len(val['events']));return val
            with patch.object(m.r30,'qualify',side_effect=diverge),patch.object(m,'learn',side_effect=track):
                deny(p,'post_learning_qualification_mismatch',lambda:m.construct(*args),'r31_final_reobservation',roots)
            need(calls==[1,1] and learned==[3],'r31i_final_fault_reached')
        need(baseline==[inventory(x) for x in roots],'r31i_original_bytes')
        products.append(product);comparisons.append(dict(plan_pin=p,commits=proof,**FLAGS));saved[p]=(args,roots)
    def stale(case,p,why):
        args,roots=saved[p];deny(p,case,lambda:m.construct(*args),why,roots)
    source=c/'integration/probe_live_archival_connection_v9_r21_r28.py';original=source.read_bytes();code=original.decode()
    anchors=[
        ('            observations.append(z);return ticket\n',
         '            r31i_hook(rb,ab,p,st,bounds[mp],bridges[mp],lives[mp],ticket,records,q,z)\n'),
        ("            deny('old_scope_after_shrink',lambda:call(pa,ta),'r28_scope_not_current')\n",
         "            r31i_stale('old_scope_after_shrink',pa,'r28_scope_not_current')\n"
         "            r31i_stale('removed_scope_after_shrink',pb,'HOLD:inactive_context')\n"),
        ("            deny('revoked_scope',lambda:call(ps,ts),'r28_scope_not_current')\n",
         "            r31i_stale('revoked_scope',ps,'HOLD:bridge_revoked_dependency')\n"),
        ("            deny('stopped_worker',lambda:call(ps,ts),'HOLD:inactive_generation')\n",
         "            r31i_stale('stopped_worker',ps,'HOLD:inactive_generation')\n")]
    for anchor,added in anchors:
        need(code.count(anchor)==1,'r31i_hook_anchor');code=code.replace(anchor,added+anchor)
    env=dict(__name__='r31i_parent',__file__=str(source),r31i_hook=hook,r31i_stale=stale)
    with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r31i_no_host')) as forbidden:
        exec(compile(code,str(source),'exec'),env);env['run'](repo,out/'replay');forbidden.assert_not_called()
    need(source.read_bytes()==original and inventory(out/'replay')==inventory(d/'r21-r30-independent-normal/replay'),
         'r31i_parent_replay')
    need(len(products)==3 and len(faults)==49 and len(comparisons)==3 and
         sum(len(x['commits']) for x in comparisons)==39 and
         {x['initial']['source_plan_pin'] for x in products}==set(rows),'r31i_counts')
    for p in rows:need(inventory(journals/p)==inventory(d/'r21-r30-independent-normal/journals'/p),'r31i_archival')
    actual=raw(products)
    (out/'independent-native-cycles.json').write_bytes(actual)
    (out/'legacy-equivalence.json').write_bytes(raw(comparisons))
    (out/'additional-refusals.json').write_bytes(raw(faults))
    for mode in ('normal','optimized'):
        need(actual==(s/('r21-r31-'+mode)/'native-candidate-cycles.json').read_bytes(),
             'r31i_independent_product_mismatch:'+mode)
    result=dict(status=STATUS,sandbox_files_rehashed=42,R30_independent_members_rehashed=44,R29_independent_members_rehashed=18,
        actual_worker_boots=1,legacy_native_replayed_events=39,legacy_idempotent_replays=39,
        independent_native_candidate_cycles=3,independent_native_candidate_events=15,
        independent_isolated_observations=18,independent_native_epistemic_updates=9,research_learning_consumptions=3,
        additional_refusals=49,legacy_missing_receipt_refusals=3,legacy_budget_refusals=3,
        exact_sandbox_reconstruction=True,legacy_route_preserved=True,common_tail_checked=True,
        non_effect_route_constructed=True,exact_parent_replay=True,original_journals_unchanged=True,
        final_fault_after_learning=True,compute_cost_metered=False,legacy_native_cycle_index=2,
        candidate_native_cycle_index=3,legacy_native_event_count=13,candidate_native_event_count=18,
        source_research_cycle_index=5,successor_research_cycle_index=6,selected_mode='sequential',
        all_modes_certified=False,recursive_parent_worker_replay=False,native_promotion='HOLD',
        canonical_mission_kernel_repaired=False,formal_descent=False,full_integration=False,active_now=False,**FLAGS)
    (out/'independent-result.json').write_bytes(raw(result));print(STATUS,flush=True)
if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())

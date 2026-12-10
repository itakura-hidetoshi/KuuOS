"""R29 independent focused live reconstruction; compare saved output only afterwards.
No recursive worker replay, no caller payload authority, no Native promotion.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
from copy import deepcopy
from unittest.mock import patch
from hashlib import sha256,sha1
import json,shutil,sys

STATUS='SCOPED_REASSEMBLY_V9_R21_R29_FRESH_CYCLE_INDEPENDENT_PASS'
SB='4f324589ff7f7f81aecd2ae64e96481aa55302d9ce7ea56763d1d5dabf399226'
PARENT='d9b71372268e23fc05b4c915003863647aafd2d438f2119ee8b63366e2bb67af'
SCHEMA='r21-r29-fresh-non-effect-cycle-v1'
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,
           native_mission_event=False,production_activation=False)
CHECKS=['current_owner_qualification','fixed_receipt_and_scope','exact_ledger_bytes',
        'append_exact_suffix_only','reobserve_terminal','retain_counterevidence']
def need(v,why):
    if not v:raise ValueError(why)
def h(b):return sha256(b).hexdigest()
def blob(b):return sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)+'\n').encode()
def pin(x):return h(raw(x))
def inventory(d):return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*') if p.is_file()}
def fixed(d,bp,sp,status,count):
    b=(d/'receipt.json').read_bytes();r=json.loads(b);f=inventory(d);del f['receipt.json']
    need(blob(b)==bp and h(b)==sp and r['status']==status and len(f)==count and f==r['files'],'r29i_fixed:'+d.name)
    return b,r
def surface(st):return {k:(st.root/k).read_bytes() for k in ('genesis.json','events.jsonl','journal.lock')}
def pins(x):return {k:h(v) for k,v in x.items()}
def nonauthority(x):return all(x.get(k) is False for k in FLAGS)

def independent_measure(store,args):
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r24 import Store
    baseline=surface(store);full=store.cert.events;cut=len(full)//2
    need(baseline['events.jsonl']==full and 0<cut<len(full),'r29i_endpoint')
    good=full[:cut];bad=bytes([full[0]^1])+full[1:]
    need(len(bad)==len(full) and bad!=full,'r29i_distinct')
    f=pins(baseline);g=dict(f,**{'events.jsonl':h(good)});b=dict(f,**{'events.jsonl':h(bad)})
    state=json.loads(store.cert.candidate)['state']
    trials=[('exact_prefix','recover',g,g,False,'r24_incomplete_endpoint'),
            ('exact_prefix','complete',g,f,True,''),
            ('recovered_prefix','recover',f,f,True,''),
            ('divergent_same_length','recover',b,b,False,'r24_nonprefix_ledger'),
            ('divergent_same_length','complete',b,b,False,'r24_nonprefix_ledger')]
    samples=[];verdicts=[]
    with TemporaryDirectory(prefix='r29-independent-') as td:
        root=Path(td);stores={}
        for name,data in [('prefix',good),('divergent',bad)]:
            p=root/name;shutil.copytree(store.root,p);s=Store(p,store.cert);s.l.write_bytes(data);stores[name]=s
        for i,(label,op,before,after,ok,reason) in enumerate(trials):
            s=stores['divergent' if i>=3 else 'prefix']
            initial=pins(surface(s));result=None;accepted=True;error=''
            try:result=getattr(s,op)(*args)
            except ValueError as ex:accepted=False;error=str(ex)
            terminal=pins(surface(s))
            need(initial==before and terminal==after and accepted is ok and error==reason,'r29i_observation:'+label+':'+op)
            if ok:
                need(result['state']==state and result['ledger_sha256']==h(full) and result['certified_endpoint_exact'] is True
                     and nonauthority(result) and result['active_now'] is False,'r29i_recovered')
                if op=='complete':
                    need(result['status']=='APPENDED' and result['before_sha256']==h(good) and
                         result['suffix_sha256']==h(full[cut:]) and result['appended_bytes']==len(full)-cut and
                         result['prefix_retained'] is True,'r29i_suffix')
                else:need(result['status']=='RECOVERED','r29i_recover')
            else:need(result is None,'r29i_denial')
            sample=dict(case=label,operation=op,before=initial,after=terminal,accepted=accepted,reason=error,result=result,**FLAGS)
            samples.append(sample)
            verdicts.append(dict(case=label,operation=op,observation_pin=pin(sample),expected_accepted=ok,verified=True))
        need(stores['prefix'].l.read_bytes()==full and stores['divergent'].l.read_bytes()==bad,'r29i_trial_bytes')
    need(surface(store)==baseline,'r29i_original')
    verify=dict(verdict='passed',observations_pin=pin(samples),results=verdicts,
        divergent_same_length_counterevidence=pin(samples[3]),prefix_counterevidence=pin(samples[0]),
        all_checks_passed=True,**FLAGS)
    return samples,verify

def independent_belief(cert,live,verification,scope,p):
    from runtime.kuuos_observation_belief_state_kernel_v0_21 import build_observation,apply_observation,validate_belief_state
    contract=json.loads(live.contract);mission=json.loads(live.mission)
    original=json.loads(cert.belief)['snapshot'];state=deepcopy(original)
    need(not validate_belief_state(state,contract,mission),'r29i_initial_belief')
    rows=[('prefix','A proper byte prefix is sufficient for the certified journal endpoint','opposes',verification['results'][0]['observation_pin']),
          ('suffix','Appending the exact missing suffix recovers this certified endpoint','supports',verification['results'][1]['observation_pin']),
          ('same_count','Equal ledger byte length is sufficient for the certified journal endpoint','opposes',verification['results'][3]['observation_pin'])]
    events=[];chart=state['chart_id'];start=state['updated_at_ms'];vp=pin(verification)
    for i,(key,prop,relation,source) in enumerate(rows,1):
        obs=build_observation(contract=contract,mission_state=mission,chart_id=chart,
            observation_id=chart+'/r29/'+p+'/'+key,claim_id='r29-'+key,
            proposition=prop,relation=relation,source_id=chart+'/r29-isolated-journal',
            source_kind='isolated_runtime',raw_artifact_digest=source,
            provenance_digests=[PARENT,vp,h(cert.belief),pin(scope)],
            observed_at_ms=start+i,valid_until_ms=start+1000,confidence=1.0,inference_rule_digest=vp)
        z=apply_observation(contract=contract,mission_state=mission,belief_state=state,observation=obs)
        need(z['status']=='APPLIED','r29i_apply');state=z['result_state'];events.append(dict(observation=obs,result=z))
    z=apply_observation(contract=contract,mission_state=mission,belief_state=state,observation=events[-1]['observation'])
    need(z['status']=='REPLAYED' and z['result_state']==state and not validate_belief_state(state,contract,mission)
        and state['revision']==original['revision']+3==13 and not any(state['non_authority'].values())
        and state['observation_history'][:len(original['observation_history'])]==original['observation_history'],'r29i_belief')
    return dict(source_belief_pin=h(cert.belief),events=events,snapshot=state,replay_exact=True,**FLAGS)

def independent_chain(p,store,boundary,live,z,samples,verification):
    cert=boundary._cert;c=json.loads(store.cert.candidate);scope=c['scope'];s=c['state']
    need(h(store.cert.plan)==p and s['candidate_phase']=='plan' and s['candidate_cycle_index']==4
         and s['active_learning_pin'] is None and z['scope_pin']==pin(scope),'r29i_predecessor')
    genesis=dict(schema=SCHEMA,route='OBSERVATION_PLAN',source_plan_pin=p,
        R28_receipt_pin=PARENT,R28_observation_pin=pin(z),scope_pin=pin(scope),
        source_candidate_terminal_pin=pin(s),source_candidate_cycle=4,
        native_anchor_pin=z['native_anchor_pin'],native_cycle_index=2,
        predecessor_event_pin=s['last_event_pin'],learning_source_pin=h(cert.learning),**FLAGS)
    belief=independent_belief(cert,live,verification,scope,p)
    learning=dict(schema=SCHEMA,source_verification_pin=pin(verification),source_belief_pin=pin(belief),
        previous_learning_pin=h(cert.learning),condition='exact_certified_endpoint_not_equal_length_or_prefix',
        required_checks=list(CHECKS),active_from_cycle=5,future_only=True,active_now=False,
        past_records_changed=False,native_learn_receipt=False,**FLAGS)
    replan=dict(route='OBSERVATION_PLAN',source_learning_pin=pin(learning),requested_research_cycle=5,
        source_cycle=4,observation_targets=list(CHECKS),native_promotion='HOLD',future_only=True,active_now=False,**FLAGS)
    plan=dict(route='OBSERVATION_PLAN',requested_research_cycle=5,source_replan_pin=pin(replan),
        steps=[dict(step='reobserve',effectful=False,checks=list(CHECKS)),
               dict(step='verify',effectful=False,depends_on=['reobserve'])],
        active_learning_pin=None,active_now=False,requires_fresh_qualification=True,**FLAGS)
    payloads=[dict(samples=samples),verification,dict(learning=learning,belief=belief),replan,plan]
    phases=['plan','observe','verify','learn','replan','plan']
    st=dict(schema=SCHEMA,genesis_pin=pin(genesis),route='OBSERVATION_PLAN',cycle_index=4,
        phase='plan',event_count=0,last_event_pin=None,artifacts={},active_learning_pin=None,**FLAGS)
    events=[]
    for i,(left,right,payload) in enumerate(zip(phases[:-1],phases[1:],payloads,strict=True),1):
        need(st['phase']==left and st['event_count']==i-1,'r29i_transition')
        event=dict(schema=SCHEMA,route='OBSERVATION_PLAN',source_state_pin=pin(st),
            previous=st['last_event_pin'],cycle_index=4,from_phase=left,to_phase=right,payload=payload,**FLAGS)
        event['event_pin']=pin(event)
        st=dict(st,phase=right,last_event_pin=event['event_pin'],event_count=i,
                cycle_index=5 if i==5 else 4,artifacts=dict(st['artifacts'],**{right:pin(payload)}))
        events.append(event)
    need(st['cycle_index']==5 and st['active_learning_pin'] is None and st['phase']=='plan','r29i_terminal')
    return dict(schema=SCHEMA,genesis=genesis,events=events,state=st,
        new_observation_count=len(samples),epistemic_updates=3,original_journal_unchanged=True,
        current_scope_reobserved=True,future_plan_constructed=True,native_promotion='HOLD',
        native_cycle5_activated=False,active_now=False,**FLAGS)

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo))
    for p in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/p))
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r29 as m
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r28 as r28
    need(m.FLAGS==FLAGS,'r29i_flags')
    d=e/'reassembly-v9-r21-fresh-cycle-r29'
    _,sr=fixed(d,'8c079021bf8812a74bbd539e99c0e4c480c231b8',SB,
        'SCOPED_REASSEMBLY_V9_R21_R29_FRESH_CYCLE_SANDBOX_PASS',18)
    need(sr['run_id']=='48505250733' and sr['tested_head']=='74094c29ac086b19a96f718f483eeb3a7721920f'
         and sr['independent_runner_certified'] is False and sr['normal_optimized_exact'] is True
         and sr['native_promotion']=='HOLD' and nonauthority(sr),'r29i_sb_scope')
    parent=e/'reassembly-v9-r21-live-archival-connection-r28-independent'
    rb28,pr=fixed(parent,'4acdfe9869d2c469ca4be0e487776af1eb79cb54',PARENT,
        'SCOPED_REASSEMBLY_V9_R21_R28_INDEPENDENT_PASS',20)
    ab28=(parent/'r21-r28-independent-normal/independent-observations.json').read_bytes()
    need(pr['run_id']=='48504203915' and pr['independent_runner_certified'] is True
         and pr['native_promotion']=='HOLD' and pr['files']['r21-r28-independent-normal/independent-observations.json']==h(ab28),
         'r29i_parent')
    rows={x['plan_pin']:x for x in json.loads(ab28)}
    need(len(rows)==3 and all(nonauthority(x) and x['observation_not_capability'] is True for x in rows.values()),'r29i_domain')
    sd=e/'reassembly-v9-r21-live-archival-connection-r28'
    sb,ps=fixed(sd,'247470115f4a091e6f81489d0fb31b25e0a12146',
        'e88e0eebe9b657801183388a7eac8e46988ea4a5e76e529e88b8111cd89e8b59',
        'SCOPED_REASSEMBLY_V9_R21_R28_LIVE_ARCHIVAL_CONNECTION_SANDBOX_PASS',12)
    need(pr['sandbox_receipt_sha256']==h(sb),'r29i_parent_sandbox')
    out.mkdir(parents=True,exist_ok=False);products=[];faults=[];previous=[]
    def hook(rb,ab,p,store,boundary,bridge,live,ticket,directory,q,z):
        baseline=(inventory(store.root),inventory(Path(directory)))
        args=(boundary,bridge,live,ticket,directory,q)
        full=(rb28,ab28,rb,ab,p,store,*args)
        need(z==rows[p] and z['current_eligibility']=='OBSERVED_RESEARCH_ONLY','r29i_current')
        samples,verification=independent_measure(store,args)
        product=independent_chain(p,store,boundary,live,z,samples,verification)
        need(r28.observe(rb,ab,p,store,*args)==z and baseline==(inventory(store.root),inventory(Path(directory))),'r29i_final')
        def deny(case,fn,why):
            try:fn()
            except ValueError as ex:need(why in str(ex),'r29i_wrong_denial:'+case+':'+str(ex))
            else:raise ValueError('r29i_fail_open:'+case)
            need(baseline==(inventory(store.root),inventory(Path(directory))),'r29i_denial_mutated')
            faults.append(dict(plan_pin=p,case=case,reason=why,**FLAGS))
        def alter(i,v):
            a=list(full);a[i]=v;return m.construct(*a)
        other=next(k for k in rows if k!=p)
        deny('cross_scope_plan_with_same_store',lambda:alter(4,other),'r28_plan_pin')
        deny('mixed_parent_reconstruction',lambda:alter(3,ab28),'r28_R27_reconstruction')
        deny('mixed_parent_receipt',lambda:alter(0,rb),'r29_R28_receipt')
        if previous:bad_ticket=previous[-1]
        else:
            bad_ticket=deepcopy(ticket);bad_ticket['mac']='0'*64
        deny('cross_scope_or_forged_ticket',lambda:alter(9,bad_ticket),'r21_stale_or_wrong_live_ticket')
        changed=deepcopy(samples);changed[0]['accepted']=True
        deny('contradictory_observation_verdict',lambda:m.verify(changed,store.cert,surface(store)),'r29_measurement_mismatch')
        events=product['events'];payloads=[x['payload'] for x in events];changed=deepcopy(events)
        if products:changed[1]=deepcopy(products[-1]['events'][1])
        else:changed[1]['payload']['observations_pin']='0'*64
        deny('mixed_event_fixed_payload',lambda:m.fold(product['genesis'],payloads,changed),'r29_event_binding')
        if not products:
            actual=r28.observe;epistemic=m.epistemic;calls=[];learned=[]
            def divergent(*a,**kw):
                v=actual(*a,**kw);calls.append(1)
                return dict(v,current_cycle_point='0'*64) if len(calls)==2 else v
            def track(*a,**kw):
                v=epistemic(*a,**kw);learned.append(len(v['events']));return v
            with patch.object(r28,'observe',side_effect=divergent),patch.object(m,'epistemic',side_effect=track):
                deny('final_qualification_failure_after_learning',lambda:m.construct(*full),'r29_final_reobservation')
            need(calls==[1,1] and learned==[3],'r29i_final_fault_reached')
        products.append(product);previous.append(deepcopy(ticket))
    source=c/'integration/probe_live_archival_connection_v9_r21_r28.py';original=source.read_bytes()
    code=original.decode();anchor='            observations.append(z);return ticket\n'
    need(code.count(anchor)==1,'r29i_hook')
    code=code.replace(anchor,'            r29i_hook(rb,ab,p,st,bounds[mp],bridges[mp],lives[mp],ticket,records,q,z)\n'+anchor)
    env=dict(__name__='r29i_parent',__file__=str(source),r29i_hook=hook)
    with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r29i_no_host')) as forbidden:
        exec(compile(code,str(source),'exec'),env);env['run'](repo,out/'replay');forbidden.assert_not_called()
    need(source.read_bytes()==original and inventory(out/'replay')==inventory(sd/'r21-r28-normal'),'r29i_parent_replay')
    need(len(products)==3 and len(faults)==19 and {x['genesis']['source_plan_pin'] for x in products}==set(rows),'r29i_counts')
    # Saved candidate output is a comparison target only, not a reconstruction input.
    actual=raw(products)
    (out/'independent-fresh-cycles.json').write_bytes(actual)
    (out/'additional-refusals.json').write_bytes(raw(faults))
    for mode in ('normal','optimized'):
        expected=(d/('r21-r29-'+mode)/'fresh-cycles.json').read_bytes()
        need(actual==expected,'r29i_independent_product_mismatch:'+mode)
    result=dict(status=STATUS,sandbox_files_rehashed=18,R28_independent_members_rehashed=20,
        R28_sandbox_members_rehashed=12,actual_worker_boots=1,independent_research_cycles=3,
        independent_research_events=15,independent_isolated_observations=15,independent_native_epistemic_updates=9,
        independent_future_plans=3,additional_refusals=19,final_fault_after_learning=True,
        exact_sandbox_reconstruction=True,exact_R28_focused_replay=True,original_journal_unchanged=True,
        selected_mode='sequential',all_modes_certified=False,historical_native_cycle_index=2,
        successor_research_cycle_index=5,recursive_parent_worker_replay=False,native_promotion='HOLD',
        native_cycle5_activated=False,canonical_mission_kernel_repaired=False,active_now=False,
        full_integration=False,formal_descent=False,**FLAGS)
    (out/'independent-result.json').write_bytes(raw(result));print(STATUS,flush=True)
if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())

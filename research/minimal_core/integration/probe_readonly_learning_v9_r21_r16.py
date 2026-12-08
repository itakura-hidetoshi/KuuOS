"""R16 sandbox: actual read-only recovery, evidence and future-only learning.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from copy import deepcopy
import json,sys,tempfile

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo));sys.path.insert(0,str(c/'r52'));sys.path.insert(0,str(c/'r10'));sys.path.insert(0,str(c/'integration'))
    from reconcile_derived_cycle_v9_r21_r10_independent_r2 import need,h,blob,seal,raw,inventory,receipt,expand_archive,decode_image
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r16 as r16
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r12 import organization,read_product as read_r12
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r13 import read_product as read_r13,R12_WITNESS
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r15 import read_product as read_r15
    from runtime.kuuos_minimal_core_reassembly_v9_r16 import persist
    r15=e/'reassembly-v9-r21-native-consumption-r15-independent'
    rr=receipt(r15,'5eb7d169954041741b8566826c4e82cfa571dd95','SCOPED_REASSEMBLY_V9_R21_R15_INDEPENDENT_PASS',26)
    need(rr['run_id']=='48082468763' and rr['tested_head']=='cbdb63bb952db7635b2ae6c60d73814280e4fc3c' and
         rr['independent_native_plan_commits']==56 and rr['independent_adapter_commits']==4 and
         rr['independent_concurrent_requests']==8 and rr['independent_decoded_objects']==108 and
         rr['sandbox_product_bytes_exact'] and len(rr['original_refusals'])==72 and
         len(rr['additional_refusals'])==60,'R15_independent_scope')
    fixed=r15/'r21-r15-independent-normal/live'
    need(inventory(fixed)==inventory(r15/'r21-r15-independent-optimized/live'),'R15_fixed_live')
    rows15={q['mode']:q for q in rr['rows']}
    need(set(rows15)=={'sequential','batch','seed','direct'},'mode_domain')
    out.mkdir(parents=True,exist_ok=False)
    states={};rows=[];neg=[]
    def deny(fn,reason,label):
        try:fn()
        except ValueError as ex:need(reason in str(ex),label+':'+str(ex));neg.append([label,reason])
        else:raise ValueError(label+':unexpected_success')
    def call(bridge,x,chain=None,s15=None,d=None,pin=None,expected=None):
        return r16.read_product(bridge,x['chain'] if chain is None else chain,
            x['s15'] if s15 is None else s15,x['p15'],x['expected15'],x['contract'],x['mission'],
            x['store'] if d is None else d,x['pin'] if pin is None else pin,
            x['expected'] if expected is None else expected)
    def initial(mode,a,b,reference,x15):
        chain=x15['chain'];s15=x15['store'];p15=x15['pin'];expected15=x15['expected']
        contract=json.loads(reference['source-inconclusive/mission/contract.json'])
        mission=json.loads(reference['source-inconclusive/mission/state.json'])
        need(p15==rows15[mode]['product_pin'] and
             (s15/(p15+'.json')).read_bytes()==(fixed/mode/(p15+'.json')).read_bytes(),'R15_fixed_product')
        d=out/mode;d.mkdir()
        with tempfile.TemporaryDirectory(prefix='r16-readonly-') as tmp:
            pin,r=r16.build((a,b),chain,s15,p15,expected15,contract,mission,mode,d,Path(tmp))
        expected=r['entries'][a.pin]['roots']['learning']
        x=dict(chain=chain,s15=s15,p15=p15,expected15=expected15,contract=contract,mission=mission,
            store=d,pin=pin,expected=expected,record=r,org=None,stages=[])
        data=call(a,x);need(call(b,x)==data,'R16_distinct_binding_content')
        obs,ver,belief,learning=(json.loads(data[k]) for k in ('observation','verification','belief','learning'))
        parent=read_r12(a,*chain[:4],R12_WITNESS);prior=read_r13(a,*chain[:7]);source=read_r15(a,chain,s15,p15,expected15)
        need(source==x15['data'] and obs['act_constructor_obstruction']=='source_plan_not_effect_candidate' and
             [q['local_verdict'] for q in ver['results']]==['PASSED','FAILED'] and
             ver['native_recovery_return_state_correct'] and ver['native_snapshot_byte_check_insufficient'] and
             belief['snapshot']['revision']==2 and learning['active_from_cycle']==3 and
             learning['future_only'] and not learning['active_now'] and not learning['native_learn_receipt'],
             'R16_scoped_results')
        for label,field,val in [('wrong_plan','plan_digest','0'*64),('authority','authority',True),
                               ('wrong_parent','parent_roots',{})]:
            changed=deepcopy(obs);changed[field]=val
            deny(lambda:r16.verify(parent,prior,source,contract,mission,changed),'r16_observation_binding',mode+':'+label)
        changed=deepcopy(obs);changed['changed']['snapshot_bytes']=changed['clean']['snapshot_bytes']
        deny(lambda:r16.verify(parent,prior,source,contract,mission,changed),'r16_exact_challenge',mode+':lost_counterexample')
        changed=deepcopy(ver);changed['results'][1]['local_verdict']='PASSED'
        deny(lambda:r16.learn(parent,prior,source,contract,mission,obs,changed),'r16_verification_exact_binding',mode+':false_pass')
        deny(lambda:call(a,x,expected='0'*64),'r16_entry_binding',mode+':wrong_learning_pin')
        with tempfile.TemporaryDirectory(prefix='r16-negative-') as tmp:
            bad=Path(tmp)
            deny(lambda:call(a,x,d=bad),'bridge_manifest_object',mode+':missing')
            (bad/(pin+'.json')).write_bytes(raw(r)+b' ')
            deny(lambda:call(a,x,d=bad),'bridge_manifest_bytes',mode+':corrupt')
            for name,field in [('parent','parent_product'),('ancestor','ancestor_product')]:
                z=deepcopy(r);z['entries'][a.pin][field]='0'*64;q=persist(bad,z)
                deny(lambda:call(a,x,d=bad,pin=q),'r16_entry_binding',mode+':'+name)
            z=deepcopy(r);z['entries'][a.pin]=z['entries'][b.pin];q=persist(bad,z)
            deny(lambda:call(a,x,d=bad,pin=q),'r16_entry_binding',mode+':swapped')
            q=persist(bad,{**r,'creation_sha256':'0'*64})
            deny(lambda:call(a,x,d=bad,pin=q),'r16_creation_lineage',mode+':wrong_creation')
        decoded,n=decode_image(expand_archive(r),{mp+'/'+k:p for mp,v in r['entries'].items() for k,p in v['roots'].items()})
        need(n==r['distillation']['objects'] and len(decoded)==8 and all(
            decoded[mp+'/'+k]==data[k] for mp in r['entries'] for k in data),'R16_independent_decode')
        x.update(data=data,summary=dict(observation_pin=h(data['observation']),
            verification_pin=h(data['verification']),belief_pin=h(data['belief']),learning_pin=h(data['learning']),
            clean_snapshot_pin=ver['results'][0]['raw_snapshot_sha256'],
            changed_snapshot_pin=ver['results'][1]['raw_snapshot_sha256'],
            native_recovery_pin=ver['results'][1]['recovered_sha256'],
            counterevidence=learning['counterevidence_sha256'],active_from_cycle=3,
            act_obstruction=obs['act_constructor_obstruction'],independent_objects=n))
        states[mode]=x
    def phase_hook(phase,mode,a,b,chain,s15,oracle):
        x=states[mode];d=x['store']
        if phase=='recovered':
            d=out/(mode+'-recovered');d.mkdir()
            need(persist(d,json.loads((x['store']/(x['pin']+'.json')).read_bytes()))==x['pin'],'R16_cold_copy')
        decisions=[];eligible={}
        for bridge,o in zip((a,b),oracle,strict=True):
            view='view/cycle-combined'
            if view in o['allowed']:
                need(call(bridge,x,chain=chain,s15=s15,d=d)==x['data'],'R16_live_exact')
                result='OBSERVED_R16_READONLY_LEARNING';eligible[bridge.pin]=True
            else:
                result=dict(o['denied'])[view]
                try:call(bridge,x,chain=chain,s15=s15,d=d)
                except ValueError as ex:need(str(ex)==result,'R16_live_reason')
                else:raise ValueError('R16_unexpected_read')
                eligible[bridge.pin]=False
            decisions.append([bridge.pin,result])
        org,ev=organization(x['org'],eligible,'r21-r16/'+mode+'/'+phase)
        x['org']=org;x['stages'].append(dict(phase=phase,decisions=decisions,organization=ev))
        need((d/(x['pin']+'.json')).read_bytes()==raw(x['record']),'R16_record_immutable')
        if phase=='recovered':
            r=x['record'];rows.append(dict(mode=mode,product_pin=x['pin'],parent_product=x['p15'],ancestor_product=x['chain'][8],
                source_bytes=r['source_bytes'],archive_bytes=len(raw(r['archive'])),record_bytes=len(raw(r)),
                summary=x['summary'],stages=x['stages'],cold_copy_exact=True))
        print('PASS R21 R16 '+mode+' '+phase,flush=True)
    def frozen(mode,label,a,b):
        x=states[mode]
        for bridge in (a,b):deny(lambda:call(bridge,x),'live_policy_frozen',mode+':frozen:'+label+':'+bridge.pin)
    def dead(mode,a,b):
        x=states[mode]
        for bridge in (a,b):deny(lambda:call(bridge,x),'inactive_generation',mode+':dead:'+bridge.pin)
    src=c/'integration/probe_native_consumption_v9_r21_r15.py';before=src.read_bytes()
    need(blob(before)=='4be6eb91baf7d0032496e9b0924437b734e032a0','R15_probe_pin')
    code=before.decode()
    for anchor,addition in [
        ('\n        states[mode]=x\n','        r16_initial(mode,a,b,reference,x)'),
        ("\n        x['org']=org;x['stages'].append(dict(phase=phase,decisions=decisions,organization=ev))\n",
         '        r16_phase(phase,mode,a,b,chain,d,oracle)'),
        ("\n        for bridge in (a,b):deny(lambda:call(bridge,x),'live_policy_frozen',mode+':frozen:'+label+':'+bridge.pin)\n",
         '        r16_frozen(mode,label,a,b)'),
        ("\n        for bridge in (a,b):deny(lambda:call(bridge,x),'inactive_generation',mode+':dead:'+bridge.pin)\n",
         '        r16_dead(mode,a,b)')]:
        need(code.count(anchor)==1,'R16_exact_hook_anchor');code=code.replace(anchor,anchor+addition+'\n')
    scope=dict(__name__='r16_live_regression',__file__=str(src),r16_initial=initial,r16_phase=phase_hook,r16_frozen=frozen,r16_dead=dead)
    exec(compile(code,str(src),'exec'),scope)
    with tempfile.TemporaryDirectory(prefix='r16-r15-regression-') as tmp:
        live=Path(tmp)/'r15';scope['run'](repo,live);inv=inventory(live)
        need(inv==inventory(fixed),'R15_actual_regression_exact')
        actual=json.loads((live/'result.json').read_bytes())
    need(src.read_bytes()==before and len(rows)==4 and actual['R14_regression_exact'] and actual['R13_regression_exact'] and
        actual['R9_oracle_exact'] and actual['actual_R9_worker_deaths']==4 and len(actual['explicit_refusals'])==72,'R16_R15_regression')
    decisions=[q for row in rows for stage in row['stages'] for q in stage['decisions']]
    reads=sum(q[1]=='OBSERVED_R16_READONLY_LEARNING' for q in decisions)
    need((len(decisions),reads,len(neg))==(32,12,72),'R16_counts')
    report=dict(status='SCOPED_REASSEMBLY_V9_R21_R16_READONLY_LEARNING_PASS',
        actual_isolated_native_recoveries=16,independent_evidence_verdicts=16,
        clean_snapshot_passes=8,changed_snapshot_counterexamples=8,
        effect_only_act_constructor_refusals=8,native_epistemic_observations=16,
        native_epistemic_replays=8,future_only_learning_candidates=8,
        independent_decoded_roots=32,independent_decoded_objects=sum(q['summary']['independent_objects'] for q in rows),
        binding_decisions=32,qualified_reads=reads,lifecycle_refusals=32-reads,explicit_refusals=neg,
        R15_regression_exact=True,R15_regression_inventory_sha256=h(raw(inv)),
        R14_regression_exact=True,R13_regression_exact=True,R9_oracle_exact=True,
        actual_R9_worker_deaths=4,cold_record_copies=4,rows=rows,
        scoped_readonly_evidence=True,scoped_native_epistemic_updates=True,scoped_future_learning=True,
        independent_runner_certified=False,canonical_compiler_repaired=False,production_activation=False,
        new_mission_cycle_completed=False,new_mission_event_issued=False,new_act_receipt_issued=False,
        new_native_effect_verify_receipt_issued=False,new_native_learn_receipt_issued=False,
        external_supervisor_loss_recovered=False,execution_permission=False,production_authority=False,
        formal_descent=False,full_integration=False,source_retirement=False)
    (out/'result.json').write_bytes(raw(report));print(report['status'],flush=True)
if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())

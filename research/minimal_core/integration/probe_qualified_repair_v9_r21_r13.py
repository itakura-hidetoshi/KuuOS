"""R13 sandbox: enforce learned retry gate and validate dual-Wa candidate.
Use retained independent R11/R12 products, R9 live oracle, native PlanStore.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from copy import deepcopy
from unittest.mock import patch
import json,sys,tempfile

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo));sys.path.insert(0,str(c/'r52'));sys.path.insert(0,str(c/'r10'));sys.path.insert(0,str(c/'integration'))
    from reconcile_derived_cycle_v9_r21_r10_independent_r2 import need,h,blob,seal,raw,inventory,receipt
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r13 import (
        build,read_product,run_candidate,organization,OLD_BLOB,NEW_BLOB,R12_WITNESS,compiler)
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r12 import read_product as read_r12
    from runtime.kuuos_minimal_core_reassembly_v9_r16 import persist
    from run_generation import build_loop,PASS
    from closed_loop_replay import audit_loop
    r9=e/'reassembly-v9-r21-derived-bridge-r9-independent'
    rr9=receipt(r9,'69b6ab6a8d50ad3d9c448065435a9a50af85ea0e','SCOPED_REASSEMBLY_V9_R21_R9_INDEPENDENT_PASS',52)
    r11=e/'reassembly-v9-r21-historical-learning-r11-independent'
    rr11=receipt(r11,'6a54ba8fa7e43b67a1382569f9ff92af21d0c916','SCOPED_REASSEMBLY_V9_R21_R11_INDEPENDENT_PASS',22)
    r12=e/'reassembly-v9-r21-reobservation-feedback-r12-independent'
    rr12=receipt(r12,'d2d344a0217d2545ae6537ad9ddb3aa252c0e992','SCOPED_REASSEMBLY_V9_R21_R12_INDEPENDENT_PASS',38)
    need(rr12['run_id']=='48056843869' and rr12['tested_head']=='685643086542bc759343e7c700af72d66b9ca93a' and
         rr12['raw_diagnostic_bytes_exact'] and rr12['sandbox_product_bytes_exact'],'R12_fixed_identity')
    sd11=r11/'r21-r11-independent-normal';sd12=r12/'r21-r12-independent-normal'
    need(inventory(sd11)==inventory(r11/'r21-r11-independent-optimized') and
         inventory(sd12)==inventory(r12/'r21-r12-independent-optimized'),'parent_normal_optimized')
    p11={x['mode']:x['product_pin'] for x in rr11['rows']}
    p12={x['mode']:x for x in rr12['rows']}
    need(set(p11)==set(p12)=={'sequential','batch','seed','direct'},'parent_modes')
    out.mkdir(parents=True,exist_ok=False)
    states={};rows=[];neg=[]
    def deny(fn,reason,label):
        try:fn()
        except ValueError as ex:need(reason in str(ex),label+':'+str(ex));neg.append([label,reason])
        else:raise ValueError(label+':unexpected_success')
    def call(bridge,store,x):
        return read_product(bridge,x['s11'],x['p11'],x['s12'],x['p12'],store,x['pin'],x['expected'])
    def hook(phase,mode,a,b,reference,oracle):
        if phase=='initial':
            d=out/mode;d.mkdir()
            s11=sd11/mode;s12=sd12/mode;q11=p11[mode];q12=p12[mode]['product_pin']
            old11=(s11/(q11+'.json')).read_bytes();old12=(s12/(q12+'.json')).read_bytes()
            need(h(old11)==q11 and h(old12)==q12 and p12[mode]['parent_product']==q11,'parent_product_pins')
            parent=read_r12(a,s11,q11,s12,q12,R12_WITNESS)
            need(parent==read_r12(b,s11,q11,s12,q12,R12_WITNESS),'qualified_parent_content')
            with tempfile.TemporaryDirectory(prefix='r13-native-') as tmp:
                t=Path(tmp)
                loop,_=build_loop(t/'original','inconclusive','INCONCLUSIVE','INDETERMINATE',
                                  'reobservation','observation_policy')
                need(audit_loop(loop)['status']==PASS,'actual_baseline')
                previous=json.loads(loop.upper[-1].snapshot);oldwa=json.loads(loop.upper[2].snapshot)
                need(raw(previous)==reference['source-inconclusive/PlanOS/snapshot.json'] and
                     raw(oldwa)==reference['source-inconclusive/DecisionOSWa/snapshot.json'],'fixed_native_sources')
                # Rejected identity cannot invoke even the candidate compiler.
                with patch.object(compiler,'compile_candidate',side_effect=AssertionError('unexpected_compiler')) as fn:
                    deny(lambda:run_candidate(parent,OLD_BLOB,previous,oldwa,t/'old'),
                         'HOLD:unmodified_compiler_retry',mode+':unmodified')
                    deny(lambda:run_candidate(parent,'0'*40,previous,oldwa,t/'unknown'),
                         'HOLD:unvalidated_compiler_identity',mode+':unknown')
                    changed=json.loads(parent['feedback']);changed['projection']['proposal']['avoid_unmodified_retry']=False
                    deny(lambda:run_candidate({**parent,'feedback':raw(changed)},NEW_BLOB,previous,oldwa,t/'wrong-rule'),
                         'r13_learned_gate',mode+':wrong_rule')
                    fn.assert_not_called()
                pin,r=build((a,b),loop,s11,q11,s12,q12,d,t/'products')
                expected=r['entries'][a.pin]['roots']['compiler']
                x=dict(store=d,pin=pin,record=r,expected=expected,s11=s11,p11=q11,s12=s12,p12=q12,org=None,stages=[])
                product=call(a,d,x)
                need(call(b,d,x)==product,'distinct_binding_same_content')
                doc=json.loads(product['compiler']);result=doc['result']
                # A compiler return is not a validation receipt. Wrong new Wa
                # fails in the separate validation phase, before reobservation.
                bad=deepcopy(result);bad['new_wa_digest']=oldwa['wa_state_digest']
                with patch.object(compiler,'compile_candidate',return_value=bad) as fn:
                    deny(lambda:run_candidate(parent,NEW_BLOB,previous,oldwa,t/'bad-validation'),
                         'r13_separate_source_validation',mode+':failed_validation')
                    fn.assert_called_once()
            v=json.loads(product['validation']);o=json.loads(product['reobservation'])
            rp=json.loads(parent['witness'])['replan']['snapshot'];plan=result['plan_trace']['snapshot']
            need(o['classification']=='SCOPED_ROUTE_COMPATIBILITY_OBSERVED' and
                 v['request']['previous_compiler_blob']==OLD_BLOB and v['request']['candidate_blob']==NEW_BLOB and
                 v['request']['original_diagnostic']==h(parent['observation']) and
                 v['native_plan_commits']==len(doc['ledger'])==7 and v['route_compatible'] and
                 plan['route']=='OBSERVATION_PLAN' and plan['next_plan_basis_digest']==rp['next_plan_basis_digest'] and
                 all(not z['effectful'] for z in plan['steps']) and
                 not result['canonical_compiler_receipt_issued'] and not result['single_use_consumption_certified'] and
                 not result['plan_phase_activation_issued'] and not o['execution_permission'],'observed_candidate_scope')
            deny(lambda:read_product(a,s11,q11,s12,q12,d,pin,'0'*64),'r13_entry_binding',mode+':wrong_compiler')
            with tempfile.TemporaryDirectory(prefix='r13-negative-') as tmp:
                bad=Path(tmp)
                deny(lambda:call(a,bad,x),'bridge_manifest_object',mode+':missing')
                (bad/(pin+'.json')).write_bytes(raw(r)+b' ')
                deny(lambda:call(a,bad,x),'bridge_manifest_bytes',mode+':corrupt')
                swapped={**r['entries'],a.pin:r['entries'][b.pin]}
                wrong=deepcopy(r['entries']);wrong[a.pin]['parent_product']='0'*64
                wronga=deepcopy(r['entries']);wronga[a.pin]['ancestor_product']='0'*64
                for name,entries in [('swapped',swapped),('parent',wrong),('ancestor',wronga)]:
                    q=persist(bad,{**r,'entries':entries})
                    deny(lambda:read_product(a,s11,q11,s12,q12,bad,q,expected),'r13_entry_binding',mode+':'+name)
            need((s11/(q11+'.json')).read_bytes()==old11 and (s12/(q12+'.json')).read_bytes()==old12,'ancestor_immutable')
            x.update(product=product,observed=dict(new_plan_digest=plan['plan_state_digest'],
                new_plan_basis=plan['plan_basis_digest'],replan_basis=plan['next_plan_basis_digest'],
                historical_wa=result['old_wa_digest'],successor_wa=result['new_wa_digest'],
                compiler_result_pin=expected,local_validation_pin=h(product['validation']),
                actual_reobservation_pin=h(product['reobservation']),native_plan_commits=v['native_plan_commits']))
            states[mode]=x
        x=states[mode];d=x['store'];pin=x['pin']
        if phase=='recovered':
            d=out/(mode+'-recovered');d.mkdir()
            need(persist(d,json.loads((x['store']/(pin+'.json')).read_bytes()))==pin,'cold_copy')
        decisions=[];eligible={}
        for bridge,o in zip((a,b),oracle,strict=True):
            view='view/cycle-combined'
            if view in o['allowed']:
                need(call(bridge,d,x)==x['product'],'R13_live_exact')
                decision='OBSERVED_R13_COMPATIBILITY';eligible[bridge.pin]=True
            else:
                decision=dict(o['denied'])[view]
                try:call(bridge,d,x)
                except ValueError as ex:need(str(ex)==decision,'R13_live_refusal_reason')
                else:raise ValueError('unexpected_read')
                eligible[bridge.pin]=False
            decisions.append([bridge.pin,decision])
        org,ev=organization(x['org'],eligible,'r21-r13/'+mode+'/'+phase)
        need(org.values==dict(archive_retained=1,authority_granted=0,root_count=6,
                 **{'binding/'+k:int(v) for k,v in eligible.items()}),'R13_organization')
        x['org']=org;x['stages'].append(dict(phase=phase,decisions=decisions,organization=ev))
        need((d/(pin+'.json')).read_bytes()==raw(x['record']),'R13_immutable')
        if phase=='recovered':
            r=x['record'];rows.append(dict(mode=mode,product_pin=pin,parent_product=x['p12'],ancestor_product=x['p11'],
                observation=x['observed'],source_bytes=r['source_bytes'],archive_bytes=len(raw(r['archive'])),
                record_bytes=len(raw(r)),stages=x['stages'],cold_copy_exact=True))
        print('PASS R21 R13 '+mode+' '+phase,flush=True)
    def fenced(mode,label,a,b):
        x=states[mode]
        for bridge in (a,b):deny(lambda:call(bridge,x['store'],x),'live_policy_frozen',mode+':frozen:'+label+':'+bridge.pin)
    def dead(mode,a,b):
        x=states[mode]
        for bridge in (a,b):deny(lambda:call(bridge,x['store'],x),'inactive_generation',mode+':dead:'+bridge.pin)
    src=c/'integration/reconcile_derived_bridge_v9_r21_r9_independent.py';before=src.read_bytes()
    need(blob(before)=='e3af891938b5f6ca35809cba5e5a05dfd5327cc0','R9_oracle_pin')
    code=before.decode()
    for anchor,hook_code in [
        ("                deny(mode+':cross_manifest_ticket'","                r13_hook('initial',mode,ba,bb,ref,(a0,b0))"),
        ("                deny(mode+':a_stale'","                r13_hook('shrunk',mode,ba,bb,ref,(a1,b1))"),
        ("                deny(mode+':revoked_generation'","                r13_hook('revoked',mode,ba,bb,ref,(a2,b2))"),
        ("                need(a3==a2 and b3==b2","                r13_hook('recovered',mode,ba,bb,ref,(a3,b3))"),
        ("                fenced(label,port,w,same_a,oldkey)","                r13_fenced(mode,label,ba,bb)"),
        ("                deny(mode+':dead_a'","                r13_dead(mode,ba,bb)")]:
        need(code.count(anchor)==1,'oracle_hook_anchor');code=code.replace(anchor,hook_code+'\n'+anchor)
    scope=dict(__name__='r13_oracle',__file__=str(src),r13_hook=hook,r13_fenced=fenced,r13_dead=dead)
    exec(compile(code,str(src),'exec'),scope)
    with tempfile.TemporaryDirectory(prefix='r13-r9-') as tmp:
        d=Path(tmp)/'r9';scope['run'](repo,d)
        need(inventory(d)==inventory(r9/'r21-r9-independent-normal'),'R9_actual_exact')
    need(src.read_bytes()==before and len(rows)==4,'scope')
    decisions=[z for row in rows for s in row['stages'] for z in s['decisions']]
    reads=sum(z[1]=='OBSERVED_R13_COMPATIBILITY' for z in decisions)
    need((len(decisions),reads,len(neg))==(32,12,64),'R13_counts')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R13_QUALIFIED_REPAIR_PASS',
        R9_fixed_members=52,R11_independent_members=22,R12_independent_members=38,
        local_candidate_validations=8,actual_compatible_reobservations=8,native_plan_store_replays=8,
        native_plan_replay_commits=56,distinct_bound_products=8,retained_root_addresses=24,
        unmodified_retry_refusals=4,failed_validation_refusals=4,
        lifecycle_decisions=32,qualified_reads=12,lifecycle_refusals=20,explicit_refusals=neg,
        actual_R9_worker_deaths=4,cold_record_copies=4,rows=rows,R9_oracle_exact=True,
        scoped_retry_gate_enforced=True,scoped_dual_wa_compatibility=True,
        independent_runner_certified=False,canonical_compiler_repaired=False,
        canonical_compiler_receipt_issued=False,single_use_consumption_certified=False,
        new_act_receipt_issued=False,new_verify_verdict_issued=False,native_new_mission_cycle_completed=False,
        external_supervisor_loss_recovered=False,execution_permission=False,production_authority=False,
        formal_descent=False,full_integration=False,source_retirement=False)
    (out/'result.json').write_bytes(raw(result));print(result['status'],flush=True)
if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())

"""R12 sandbox: execute native read-only diagnostic, learn from result.
Reuse the fixed R9 lifecycle; qualify the independently certified R11 product.
No production operation, fresh ActOS receipt or native new mission cycle.
"""
from pathlib import Path
import json,sys,tempfile
from copy import deepcopy

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo));sys.path.insert(0,str(c/'r52'));sys.path.insert(0,str(c/'r10'));sys.path.insert(0,str(c/'integration'))
    from reconcile_derived_cycle_v9_r21_r10_independent_r2 import need,h,blob,seal,raw,inventory,receipt
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r12 import (
        build,read_product,feedback,organization,R11_WITNESS,OB,WA_OB)
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r11 import read_product as read_r11,inputs
    from runtime.kuuos_minimal_core_reassembly_v9_r16 import persist
    from run_generation import build_loop,PASS
    from closed_loop_replay import audit_loop
    r9=e/'reassembly-v9-r21-derived-bridge-r9-independent'
    rr9=receipt(r9,'69b6ab6a8d50ad3d9c448065435a9a50af85ea0e',
                'SCOPED_REASSEMBLY_V9_R21_R9_INDEPENDENT_PASS',52)
    r11=e/'reassembly-v9-r21-historical-learning-r11-independent'
    rr11=receipt(r11,'6a54ba8fa7e43b67a1382569f9ff92af21d0c916',
                 'SCOPED_REASSEMBLY_V9_R21_R11_INDEPENDENT_PASS',22)
    need(rr11['run_id']=='48053022699' and rr11['tested_head']=='8e2b6ce06ce0a1d586fe5d399aa05f5d31bacf49',
         'fixed_R11_identity')
    sd=r11/'r21-r11-independent-normal'
    need(inventory(sd)==inventory(r11/'r21-r11-independent-optimized'),'R11_exact')
    parents={r['mode']:r for r in rr11['rows']}
    need(set(parents)=={'sequential','batch','seed','direct'},'parent_modes')
    out.mkdir(parents=True,exist_ok=False)
    states={};rows=[];neg=[]
    def deny(fn,reason,label):
        try:fn()
        except ValueError as ex:
            need(reason in str(ex),label+':'+str(ex));neg.append([label,reason])
        else:raise ValueError(label+':unexpected_success')
    def call(b,d,x):return read_product(b,x['parent_store'],x['parent_pin'],d,x['pin'],x['expected'])
    def hook(phase,mode,a,b,reference,oracle):
        if phase=='initial':
            d=out/mode;d.mkdir()
            pp=parents[mode]['product_pin'];parent_store=sd/mode
            old=(parent_store/(pp+'.json')).read_bytes()
            need(h(old)==pp,'fixed_parent_product')
            parent=read_r11(a,parent_store,pp,R11_WITNESS)
            need(parent==read_r11(b,parent_store,pp,R11_WITNESS),'R11_content')
            _,_,verify,l=inputs(a)
            need(raw(verify)==reference['source-inconclusive/VerifyOS/snapshot.json'] and
                 raw(l)==reference['source-inconclusive/LearnOS/snapshot.json'],'R18_source_bytes')
            with tempfile.TemporaryDirectory(prefix='r12-native-') as tmp:
                t=Path(tmp)
                loop,_=build_loop(t/'original','inconclusive','INCONCLUSIVE','INDETERMINATE',
                                  'reobservation','observation_policy')
                need(audit_loop(loop)['status']==PASS,'actual_baseline')
                pin,r=build((a,b),loop,parent_store,pp,d,t/'products')
            expected=r['entries'][a.pin]['roots']['witness']
            x=dict(store=d,pin=pin,record=r,expected=expected,parent_store=parent_store,
                   parent_pin=pp,org=None,stages=[])
            p=call(a,d,x);need(call(b,d,x)==p,'same_content_distinct_binding')
            observation=json.loads(p['observation']);f=json.loads(p['feedback'])['projection']
            s=json.loads(p['learn'])['snapshot'];w=json.loads(p['witness'])
            prior=json.loads(parent['learn'])['snapshot'];pw=json.loads(parent['witness'])
            need(observation['observations']==[
                dict(check='old_wa_adapter',outcome='RETURNED',result_digest=h(seal(None))),
                dict(check='new_wa_adapter',outcome='REJECTED',reason=WA_OB),
                dict(check='legacy_initial_plan',outcome='REJECTED',reason=OB)] and
                observation['classification']=='REPRODUCED_SCOPED_OBSTRUCTION','actual_diagnostic')
            need(f['fresh_diagnostic']==observation and f['fresh_diagnostic_sha256']==h(seal(observation)) and
                 f['proposal']['avoid_unmodified_retry'] is True and
                 s['learning_delta']['after_candidate_digest']==h(seal(f['proposal'])) and
                 s['learning_delta']['change_rationale_digest']==h(seal(f)) and
                 s['learning_delta_digest']!=prior['learning_delta_digest'] and
                 w['replan']['genesis']['source_learning_delta']==s['learning_delta'] and
                 w['receipt']['replan_basis_digest']!=pw['receipt']['replan_basis_digest'] and
                 s['source_verify_state_digest']==prior['source_verify_state_digest'] and
                 not w['receipt']['execution_permission'] and
                 all(not q['effectful'] for q in w['plan']['snapshot']['steps']),'actual_feedback_delta')
            need((d/'observations/0.json').read_bytes()==p['observation']==(d/'observations/1.json').read_bytes(),
                 'raw_diagnostics_retained')
            deny(lambda:feedback(parent,{**observation,'classification':'HOLD:changed_diagnostic'},verify),
                 'HOLD:changed_diagnostic',mode+':changed_diagnostic')
            deny(lambda:feedback(parent,{**observation,'source_witness_sha256':'0'*64},verify),
                 'r12_feedback_binding',mode+':wrong_diagnostic_source')
            altered=deepcopy(observation);altered['observations'][0]['outcome']='REJECTED'
            deny(lambda:feedback(parent,altered,verify),'r12_feedback_binding',mode+':wrong_diagnostic_result')
            deny(lambda:read_product(a,parent_store,pp,d,pin,'0'*64),'r12_entry_binding',mode+':wrong_witness')
            with tempfile.TemporaryDirectory(prefix='r12-negative-') as tmp:
                bad=Path(tmp)
                deny(lambda:call(a,bad,x),'bridge_manifest_object',mode+':missing')
                (bad/(pin+'.json')).write_bytes(raw(r)+b' ')
                deny(lambda:call(a,bad,x),'bridge_manifest_bytes',mode+':corrupt')
                wrong={**r['entries'],a.pin:r['entries'][b.pin]}
                q=persist(bad,{**r,'entries':wrong})
                deny(lambda:read_product(a,parent_store,pp,bad,q,expected),'r12_entry_binding',mode+':swapped')
                wrong=deepcopy(r['entries']);wrong[a.pin]['parent_product']='0'*64
                q=persist(bad,{**r,'entries':wrong})
                deny(lambda:read_product(a,parent_store,pp,bad,q,expected),'r12_entry_binding',mode+':wrong_parent')
            need((parent_store/(pp+'.json')).read_bytes()==old,'parent_immutable')
            x.update(product=p,learning=dict(old_delta=prior['learning_delta_digest'],new_delta=s['learning_delta_digest'],
                old_basis=pw['receipt']['replan_basis_digest'],new_basis=w['receipt']['replan_basis_digest'],
                diagnostic_sha256=h(p['observation']),diagnostic=observation,feedback_proposal=f['proposal'],
                current_verify_digest=s['source_verify_state_digest']))
            states[mode]=x
        x=states[mode];d=x['store'];pin=x['pin']
        if phase=='recovered':
            d=out/(mode+'-recovered');d.mkdir()
            need(persist(d,json.loads((x['store']/(pin+'.json')).read_bytes()))==pin,'cold_copy')
        decisions=[];eligible={}
        for bridge,o in zip((a,b),oracle,strict=True):
            view='view/cycle-combined'
            if view in o['allowed']:
                need(call(bridge,d,x)==x['product'],'R12_live_feedback_exact')
                decision='OBSERVED_R12_FEEDBACK';eligible[bridge.pin]=True
            else:
                decision=dict(o['denied'])[view]
                try:call(bridge,d,x)
                except ValueError as ex:need(str(ex)==decision,'R12_live_refusal_reason')
                else:raise ValueError('unexpected_read')
                eligible[bridge.pin]=False
            decisions.append([bridge.pin,decision])
        org,ev=organization(x['org'],eligible,'r21-r12/'+mode+'/'+phase)
        need(org.values==dict(archive_retained=1,authority_granted=0,root_count=8,
                **{'binding/'+k:int(v) for k,v in eligible.items()}),'R12_organization')
        x['org']=org;x['stages'].append(dict(phase=phase,decisions=decisions,organization=ev))
        need((d/(pin+'.json')).read_bytes()==raw(x['record']),'R12_immutable')
        if phase=='recovered':
            r=x['record']
            rows.append(dict(mode=mode,product_pin=pin,parent_product=x['parent_pin'],witness_pin=x['expected'],
                 learning=x['learning'],source_bytes=r['source_bytes'],archive_bytes=len(raw(r['archive'])),
                 record_bytes=len(raw(r)),stages=x['stages'],cold_copy_exact=True))
        print('PASS R21 R12 '+mode+' '+phase,flush=True)
    def fenced(mode,label,a,b):
        x=states[mode]
        for bridge in (a,b):
            deny(lambda:call(bridge,x['store'],x),'live_policy_frozen',mode+':frozen:'+label+':'+bridge.pin)
    def dead(mode,a,b):
        x=states[mode]
        for bridge in (a,b):
            deny(lambda:call(bridge,x['store'],x),'inactive_generation',mode+':dead:'+bridge.pin)
    src=c/'integration/reconcile_derived_bridge_v9_r21_r9_independent.py';before=src.read_bytes()
    need(blob(before)=='e3af891938b5f6ca35809cba5e5a05dfd5327cc0','R9_oracle_pin')
    code=before.decode()
    for anchor,hook_code in [
        ("                deny(mode+':cross_manifest_ticket'","                r12_hook('initial',mode,ba,bb,ref,(a0,b0))"),
        ("                deny(mode+':a_stale'","                r12_hook('shrunk',mode,ba,bb,ref,(a1,b1))"),
        ("                deny(mode+':revoked_generation'","                r12_hook('revoked',mode,ba,bb,ref,(a2,b2))"),
        ("                need(a3==a2 and b3==b2","                r12_hook('recovered',mode,ba,bb,ref,(a3,b3))"),
        ("                fenced(label,port,w,same_a,oldkey)","                r12_fenced(mode,label,ba,bb)"),
        ("                deny(mode+':dead_a'","                r12_dead(mode,ba,bb)")]:
        need(code.count(anchor)==1,'oracle_hook_anchor');code=code.replace(anchor,hook_code+'\n'+anchor)
    scope=dict(__name__='r12_oracle',__file__=str(src),r12_hook=hook,r12_fenced=fenced,r12_dead=dead)
    exec(compile(code,str(src),'exec'),scope)
    with tempfile.TemporaryDirectory(prefix='r12-r9-') as tmp:
        d=Path(tmp)/'r9';scope['run'](repo,d)
        need(inventory(d)==inventory(r9/'r21-r9-independent-normal'),'R9_actual_exact')
    need(src.read_bytes()==before and len(rows)==4,'scope')
    decisions=[z for row in rows for s in row['stages'] for z in s['decisions']]
    reads=sum(z[1]=='OBSERVED_R12_FEEDBACK' for z in decisions)
    need((len(decisions),reads,len(neg))==(32,12,56),'R12_counts')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R12_REOBSERVATION_FEEDBACK_PASS',
        R9_fixed_members=52,R11_independent_members=22,actual_read_only_diagnostics=8,
        actual_native_compiler_checks=24,native_learning_forks=8,native_successors=8,
        distinct_bound_products=8,retained_root_addresses=32,lifecycle_decisions=32,
        qualified_reads=12,lifecycle_refusals=20,explicit_refusals=neg,actual_R9_worker_deaths=4,
        cold_record_copies=4,rows=rows,R9_oracle_exact=True,
        finite_read_only_feedback_connected=True,compiler_repaired=False,new_act_receipt_issued=False,
        new_verify_verdict_issued=False,native_new_mission_cycle_completed=False,
        external_supervisor_loss_recovered=False,execution_permission=False,production_authority=False,
        formal_descent=False,full_integration=False,source_retirement=False)
    (out/'result.json').write_bytes(raw(result));print(result['status'],flush=True)
if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())

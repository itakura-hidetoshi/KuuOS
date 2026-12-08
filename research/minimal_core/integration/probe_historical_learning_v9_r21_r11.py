"""R11 finite semantic learning sandbox on retained R9/R10 history.
Only the synthetic fixture LearnOS branch changes; source histories remain
immutable. R9's independent lifecycle supplies the live eligibility oracle.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from hashlib import sha256,sha1
from copy import deepcopy
import json,sys,tempfile

def need(ok,k):
    if not ok:raise ValueError(k)
def h(b):return sha256(b).hexdigest()
def blob(b):return sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def raw(x):return json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode()+b'\n'
def inventory(d,exclude=()):
    return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*')
            if p.is_file() and p.relative_to(d).as_posix() not in exclude}
def receipt(d,pin,status,n):
    b=(d/'receipt.json').read_bytes();r=json.loads(b)
    need(blob(b)==pin and r['status']==status,'receipt:'+d.name)
    actual=inventory(d,('receipt.json',))
    need(actual==r['files'] and len(actual)==n,'saved_members:'+d.name)
    return r

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo));sys.path.insert(0,str(c/'r52'));sys.path.insert(0,str(c/'r10'))
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r11 import (
        build,read_product,inputs,semantic,organization,OBSTRUCTION)
    from runtime.kuuos_minimal_core_reassembly_v9_r16 import persist
    from run_generation import build_loop,PASS
    from closed_loop_replay import audit_loop
    r9=e/'reassembly-v9-r21-derived-bridge-r9-independent'
    rr9=receipt(r9,'69b6ab6a8d50ad3d9c448065435a9a50af85ea0e',
                'SCOPED_REASSEMBLY_V9_R21_R9_INDEPENDENT_PASS',52)
    r10=e/'reassembly-v9-r21-derived-cycle-r10-independent'
    rr10=receipt(r10,'e073b88a3641e4561a8b489ab72519ca22b7abff',
                  'SCOPED_REASSEMBLY_V9_R21_R10_INDEPENDENT_PASS',22)
    need(rr10['run_id']=='48049933239' and rr10['tested_head']=='202a8210d0a5c2817f75710de87b050f356ff60c' and
         rr10['repaired_R1_representation_boundary'] and len(rr10['representation_regressions'])==16,
         'R10_independent_scope')
    need(inventory(r10/'r21-r10-independent-normal')==inventory(r10/'r21-r10-independent-optimized'),
         'R10_independent_normal_optimized')
    out.mkdir(parents=True,exist_ok=False)
    state={};rows=[];neg=[]
    def deny(fn,reason,label):
        try:fn()
        except ValueError as ex:
            need(reason in str(ex),label+':'+str(ex));neg.append([label,reason])
        else:raise ValueError(label+':unexpected_success')
    def call(b,d,pin,expected):return read_product(b,d,pin,expected)
    def hook(phase,mode,a,b,reference,oracle):
        baseline=reference['next-inconclusive-reobserve/successor/witness.json']
        need(h(baseline)=='ae1ff6bcb5d161f8f0472178f72a999daf85997165a2a86ec8975e5f71a6cd4d',
             'R18_fixed_baseline')
        if phase=='initial':
            d=out/mode;d.mkdir()
            _,s,v,l=inputs(a)
            need(s['projection']['old_document_sha256']=='aaea6388cbb5f1baa2e1f75cf399e0fd0181d1ce38fe53d0c7968b23c74d6c1a' and
                 s['projection']['source_verify_sha256']=='a639db01967020d7a9de802c869411c7bef367acc7f88a12d5e5ad4bb0b313d3',
                 'fixed_observed_semantic_inputs')
            need(raw(l)==reference['source-inconclusive/LearnOS/snapshot.json']==
                 reference['next-inconclusive-reobserve/source/learn.json'] and
                 raw(v)==reference['source-inconclusive/VerifyOS/snapshot.json'],'actual_R19_input_bytes')
            with tempfile.TemporaryDirectory(prefix='r11-native-') as tmp:
                t=Path(tmp)
                loop,_=build_loop(t/'original','inconclusive','INCONCLUSIVE','INDETERMINATE',
                                  'reobservation','observation_policy')
                need(audit_loop(loop)['status']==PASS,'R18_original_loop')
                pin,r=build((a,b),loop,d,t/'products',baseline)
            p=r['entries'][a.pin]['roots']['witness']
            need(p!=h(baseline) and r['entries'][b.pin]['roots']['witness']==p,'different_native_product')
            product=call(a,d,pin,p);need(call(b,d,pin,p)==product,'same_content_distinct_binding')
            learned=json.loads(product['learn'])['snapshot'];w=json.loads(product['witness'])
            need(json.loads(product['semantic'])==s and
                 learned['learning_delta_digest']!=l['learning_delta_digest'] and
                 w['replan']['genesis']['source_learning_delta']==learned['learning_delta'] and
                 not w['receipt']['execution_permission'],'actual_changed_delta_and_successor')
            # Counterfactual omissions are pure tests only, not admitted memories.
            removed=deepcopy(s['old_document'])
            removed['legacy_prefix_evidence']=[x for x in removed['legacy_prefix_evidence']
                if 'compiler:'+OBSTRUCTION not in x['errors']]
            deny(lambda:semantic(removed,v,l),'NO_DATA:matching_historical_obstruction',mode+':ablation')
            deny(lambda:semantic({**s['old_document'],'old_authority_transferred':True},v,l),
                 'historical_nonpromotion',mode+':authority')
            deny(lambda:semantic(s['old_document'],{**v,'route':'VERIFICATION_PASSED'},l),
                 'current_verify_scope',mode+':verify_mismatch')
            deny(lambda:call(a,d,pin,'0'*64),'r11_entry_binding',mode+':wrong_witness')
            with tempfile.TemporaryDirectory(prefix='r11-negative-') as tmp:
                bad=Path(tmp)
                deny(lambda:call(a,bad,pin,p),'bridge_manifest_object',mode+':missing')
                (bad/(pin+'.json')).write_bytes(raw(r)+b' ')
                deny(lambda:call(a,bad,pin,p),'bridge_manifest_bytes',mode+':corrupt')
                q=persist(bad,{**r,'entries':{**r['entries'],a.pin:r['entries'][b.pin]}})
                deny(lambda:call(a,bad,q,p),'r11_entry_binding',mode+':swapped')
            state[mode]=dict(store=d,pin=pin,record=r,expected=p,product=product,
                org=None,stages=[],learning=dict(old_delta=l['learning_delta_digest'],
                new_delta=learned['learning_delta_digest'],old_basis=json.loads(baseline)['receipt']['replan_basis_digest'],
                new_basis=w['receipt']['replan_basis_digest'],matched_old_rows=len(s['projection']['historical_rows']),
                historical_row_digests=s['projection']['historical_row_digests'],
                native_route=learned['route'],successor_route=w['receipt']['route'],
                current_verify_digest=v['verify_state_digest'],learn_store_commits=len(json.loads(product['learn'])['ledger'])))
        x=state[mode];d=x['store'];pin=x['pin'];r=x['record'];p=x['expected']
        if phase=='recovered':
            d=out/(mode+'-recovered');d.mkdir()
            need(persist(d,json.loads((x['store']/(pin+'.json')).read_bytes()))==pin,'cold_record_copy')
        decisions=[];eligible={}
        for bridge,observed in zip((a,b),oracle,strict=True):
            view='view/cycle-combined'
            if view in observed['allowed']:
                need(call(bridge,d,pin,p)==x['product'],'qualified_new_native_bytes')
                decision='OBSERVED_R11_NEXT_CYCLE';eligible[bridge.pin]=True
            else:
                decision=dict(observed['denied'])[view]
                try:call(bridge,d,pin,p)
                except ValueError as ex:need(str(ex)==decision,'R11_refusal_reason:'+str(ex))
                else:raise ValueError('unexpected_R11_read')
                eligible[bridge.pin]=False
            decisions.append([bridge.pin,decision])
        org,ev=organization(x['org'],eligible,'r21-r11/'+mode+'/'+phase)
        need(org.values==dict(archive_retained=1,authority_granted=0,root_count=6,
             **{'binding/'+k:int(v) for k,v in eligible.items()}),'R11_organization')
        x['org']=org;x['stages'].append(dict(phase=phase,decisions=decisions,organization=ev))
        need((d/(pin+'.json')).read_bytes()==raw(r),'R11_immutable_product')
        if phase=='recovered':
            rows.append(dict(mode=mode,product_pin=pin,witness_pin=p,learning=x['learning'],
                distinct_bindings=2,source_bytes=r['source_bytes'],archive_bytes=len(raw(r['archive'])),
                record_bytes=len(raw(r)),stages=x['stages'],cold_copy_exact=True))
        print('PASS R21 R11 '+mode+' '+phase,flush=True)
    def fenced(mode,label,a,b):
        x=state[mode]
        for bridge in (a,b):
            deny(lambda:call(bridge,x['store'],x['pin'],x['expected']),'live_policy_frozen',
                 mode+':frozen:'+label+':'+bridge.pin)
    def dead(mode,a,b):
        x=state[mode]
        for bridge in (a,b):
            deny(lambda:call(bridge,x['store'],x['pin'],x['expected']),'inactive_generation',
                 mode+':dead:'+bridge.pin)
    source=c/'integration/reconcile_derived_bridge_v9_r21_r9_independent.py';before=source.read_bytes()
    need(blob(before)=='e3af891938b5f6ca35809cba5e5a05dfd5327cc0','R9_oracle_pin')
    code=before.decode()
    for anchor,hook_code in [
        ("                deny(mode+':cross_manifest_ticket'","                r11_hook('initial',mode,ba,bb,ref,(a0,b0))"),
        ("                deny(mode+':a_stale'","                r11_hook('shrunk',mode,ba,bb,ref,(a1,b1))"),
        ("                deny(mode+':revoked_generation'","                r11_hook('revoked',mode,ba,bb,ref,(a2,b2))"),
        ("                need(a3==a2 and b3==b2","                r11_hook('recovered',mode,ba,bb,ref,(a3,b3))"),
        ("                fenced(label,port,w,same_a,oldkey)","                r11_fenced(mode,label,ba,bb)"),
        ("                deny(mode+':dead_a'","                r11_dead(mode,ba,bb)")]:
        need(code.count(anchor)==1,'R9_hook_anchor')
        code=code.replace(anchor,hook_code+'\n'+anchor)
    scope=dict(__name__='r11_oracle',__file__=str(source),r11_hook=hook,r11_fenced=fenced,r11_dead=dead)
    exec(compile(code,str(source),'exec'),scope)
    with tempfile.TemporaryDirectory(prefix='r11-r9-') as tmp:
        d=Path(tmp)/'r9';scope['run'](repo,d)
        need(inventory(d)==inventory(r9/'r21-r9-independent-normal'),'R9_exact')
    need(source.read_bytes()==before and len(rows)==4,'R11_scope')
    decisions=[z for row in rows for s in row['stages'] for z in s['decisions']]
    reads=sum(z[1]=='OBSERVED_R11_NEXT_CYCLE' for z in decisions)
    need((len(decisions),reads,len(neg))==(32,12,52),'R11_counts')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R11_HISTORICAL_LEARNING_PASS',
        actual_native_learning_forks=8,actual_native_successors=8,distinct_bound_products=8,
        lifecycle_decisions=len(decisions),qualified_reads=reads,lifecycle_refusals=len(decisions)-reads,
        explicit_refusals=neg,R9_fixed_members=52,R10_independent_members=22,
        actual_R9_worker_deaths=4,cold_record_copies=4,rows=rows,R9_oracle_exact=True,
        finite_historical_counterevidence_learning=True,semantic_current_verdict_promotion=False,
        arbitrary_old_domain_learning=False,external_supervisor_loss_recovered=False,
        execution_permission=False,production_authority=False,formal_descent=False,
        full_integration=False,source_retirement=False)
    (out/'result.json').write_bytes(raw(result))
    print(result['status'],flush=True)
if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())

"""R15 native receipt/adapter consumption and scoped activation regression.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from copy import deepcopy
import json,sys,tempfile
from unittest.mock import patch

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo));sys.path.insert(0,str(c/'r52'));sys.path.insert(0,str(c/'r10'));sys.path.insert(0,str(c/'integration'))
    from reconcile_derived_cycle_v9_r21_r10_independent_r2 import need,h,blob,seal,raw,inventory,receipt,expand_archive,decode_image
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r15 as r15
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r12 import organization
    from runtime.kuuos_minimal_core_reassembly_v9_r16 import persist
    from runtime.kuuos_plan_os_next_cycle_store_v0_3 import NextCycleAdapterStore,NextCycleAdapterStoreError,build_initial_adapter_store_state
    from runtime.kuuos_plan_os_next_cycle_types_v0_3 import next_cycle_compiler_receipt_digest
    r14=e/'reassembly-v9-r21-generated-repair-r14-independent'
    rr=receipt(r14,'dca84e6405ea8ca2a66a197cbf76cb4007900ebf','SCOPED_REASSEMBLY_V9_R21_R14_INDEPENDENT_PASS',26)
    need(rr['run_id']=='48071526704' and rr['tested_head']=='6b6b862beca11a3d767b3325c40e72be8a273356' and
         rr['independent_shadow_checks']==32 and rr['independent_decoded_objects']==60 and
         rr['independent_organization_cycles']==24 and len(rr['additional_refusals'])==48 and
         len(rr['original_refusals'])==64 and rr['sandbox_product_bytes_exact'],'R14_independent_scope')
    fixed=r14/'r21-r14-independent-normal/live'
    need(inventory(fixed)==inventory(r14/'r21-r14-independent-optimized/live'),'R14_fixed_live')
    rows14={q['mode']:q for q in rr['rows']}
    need(set(rows14)=={'sequential','batch','seed','direct'},'mode_domain')
    out.mkdir(parents=True,exist_ok=False)
    states={};rows=[];neg=[]
    def deny(fn,reason,label):
        try:fn()
        except (ValueError,NextCycleAdapterStoreError) as ex:
            need(reason in str(ex),label+':'+str(ex));neg.append([label,reason])
        else:raise ValueError(label+':unexpected_success')
    def call(bridge,x,chain=None,d=None,pin=None,expected=None):
        return r15.read_product(bridge,x['chain'] if chain is None else chain,
            x['store'] if d is None else d,x['pin'] if pin is None else pin,
            x['expected'] if expected is None else expected)
    def cold(image,root):
        root.mkdir(parents=True,exist_ok=False);s=NextCycleAdapterStore(root)
        s.genesis_path.write_bytes(raw(image['genesis']))
        s.ledger_path.write_bytes(b''.join(raw(q) for q in image['ledger']))
        s.snapshot_path.write_bytes(raw(image['snapshot']))
        need(s.recover()==image['snapshot'] and s.ledger_commit_count()==1 and
             r15.adapter_image(s)==image,'R15_cold_adapter')
        return s
    def initial(mode,a,b,reference,x13,x14):
        previous=json.loads(reference['source-inconclusive/PlanOS/snapshot.json'])
        oldwa=json.loads(reference['source-inconclusive/DecisionOSWa/snapshot.json'])
        chain=(x14['s11'],x14['p11'],x14['s12'],x14['p12'],x13['store'],x14['p13'],x14['expected13'],
               x14['store'],x14['pin'],x14['expected'])
        need(x14['pin']==rows14[mode]['product_pin'] and
             (x14['store']/(x14['pin']+'.json')).read_bytes()==(fixed/mode/(x14['pin']+'.json')).read_bytes(),'R14_fixed_product')
        d=out/mode;d.mkdir()
        with tempfile.TemporaryDirectory(prefix='r15-native-') as tmp:
            t=Path(tmp);adapter=NextCycleAdapterStore(t/'adapter')
            adapter.initialize(build_initial_adapter_store_state(adapter_id='r21-r15/'+mode,now_ms=300000))
            with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('R15_no_host')) as forbidden:
                pin,r,statuses=r15.build((a,b),previous,oldwa,chain,d,t/'plans',adapter)
                forbidden.assert_not_called()
            expected=r['entries'][a.pin]['roots']['compiler_receipt']
            x=dict(chain=chain,store=d,pin=pin,expected=expected,record=r,org=None,stages=[])
            data=call(a,x);need(call(b,x)==data and statuses==['COMMITTED','REPLAYED'],'R15_shared_native_receipt')
            tr,rc,ad,act=(json.loads(data[k]) for k in ('transport','compiler_receipt','adapter_image','activation'))
            old=adapter.ledger_path.read_bytes();snap=adapter.snapshot_path.read_bytes()
            need(r15.adapter_image(adapter)==ad and ad['snapshot']['committed_records']==1 and
                tr['inverse_exact'] and len(tr['changes'])==2 and
                rc['compiled_plan_route']=='OBSERVATION_PLAN' and act['receipt']['route']=='OBSERVATION_PLAN' and
                not act['production_activation'],'R15_native_scope')
            altered=deepcopy(rc);altered['compiled_plan_state_digest']='0'*64
            deny(lambda:r15.consume_exact(adapter,rc,altered),'r15_receipt_exact_binding',mode+':tampered_replay')
            altered['next_cycle_compiler_receipt_digest']=next_cycle_compiler_receipt_digest(altered)
            deny(lambda:adapter.commit(altered),'adapter_replan_receipt_already_consumed',mode+':duplicate_replan')
            altered=deepcopy(rc);altered['replan_phase_receipt_digest']='0'*64
            altered['next_cycle_compiler_receipt_digest']=next_cycle_compiler_receipt_digest(altered)
            deny(lambda:adapter.commit(altered),'adapter_next_plan_basis_already_consumed',mode+':duplicate_basis')
            need(adapter.ledger_path.read_bytes()==old and adapter.snapshot_path.read_bytes()==snap,'R15_rejections_immutable')
            adapter.snapshot_path.write_bytes(b'{"corrupt":true}\n')
            deny(lambda:adapter.recover(),'adapter_snapshot_ledger_mismatch',mode+':corrupt_snapshot')
            need(adapter.repair_snapshot()==ad['snapshot'] and adapter.snapshot_path.read_bytes()==snap,'R15_snapshot_repair')
            s=cold(ad,t/'cold')
            need(r15.consume_exact(s,rc,rc)['status']=='REPLAYED' and s.ledger_path.read_bytes()==old,'R15_cold_idempotent')
            bad=cold(ad,t/'bad')
            bad.ledger_path.write_bytes(old+b'\n')
            deny(lambda:bad.recover(),'adapter_ledger_blank_line',mode+':corrupt_ledger')
        deny(lambda:call(a,x,expected='0'*64),'r15_entry_binding',mode+':wrong_receipt_pin')
        with tempfile.TemporaryDirectory(prefix='r15-negative-') as tmp:
            bad=Path(tmp)
            deny(lambda:call(a,x,d=bad),'bridge_manifest_object',mode+':missing')
            (bad/(pin+'.json')).write_bytes(raw(r)+b' ')
            deny(lambda:call(a,x,d=bad),'bridge_manifest_bytes',mode+':corrupt')
            for name,field in [('parent','parent_product'),('ancestor','ancestor_product')]:
                z=deepcopy(r);z['entries'][a.pin][field]='0'*64;q=persist(bad,z)
                deny(lambda:call(a,x,d=bad,pin=q),'r15_entry_binding',mode+':'+name)
            z=deepcopy(r);z['entries'][a.pin]=z['entries'][b.pin];q=persist(bad,z)
            deny(lambda:call(a,x,d=bad,pin=q),'r15_entry_binding',mode+':swapped')
            q=persist(bad,{**r,'creation_sha256':'0'*64})
            deny(lambda:call(a,x,d=bad,pin=q),'r15_creation_lineage',mode+':wrong_creation')
        decoded,n=decode_image(expand_archive(r),{mp+'/'+k:p for mp,v in r['entries'].items() for k,p in v['roots'].items()})
        need(n==r['distillation']['objects'] and len(decoded)==8 and all(
            decoded[mp+'/'+k]==data[k] for mp in r['entries'] for k in data),'R15_independent_decode')
        x.update(data=data,summary=dict(compiler_receipt_pin=h(data['compiler_receipt']),
            compiler_receipt_digest=rc['next_cycle_compiler_receipt_digest'],
            historical_packet_digest=tr['historical_packet']['materialization_packet_digest'],
            successor_packet_digest=tr['successor_packet']['materialization_packet_digest'],
            activation_pin=h(data['activation']),activation_digest=act['receipt']['plan_activation_receipt_digest'],
            adapter_image_pin=h(data['adapter_image']),adapter_state_digest=ad['snapshot']['adapter_store_state_digest'],
            native_commits=1,exact_replays=3,transported_steps=len(tr['changes']),independent_objects=n))
        states[mode]=x
    def phase_hook(phase,mode,a,b,s13,s14,oracle):
        x=states[mode];d=x['store'];chain=list(x['chain']);chain[4]=s13;chain[7]=s14;chain=tuple(chain)
        if phase=='recovered':
            d=out/(mode+'-recovered');d.mkdir()
            need(persist(d,json.loads((x['store']/(x['pin']+'.json')).read_bytes()))==x['pin'],'R15_cold_copy')
            with tempfile.TemporaryDirectory(prefix='r15-recovered-adapter-') as tmp:
                # Offline replay cannot grant a revoked reader any authority.
                image=json.loads(x['data']['adapter_image']);s=cold(image,Path(tmp)/'store')
                rc=json.loads(x['data']['compiler_receipt'])
                need(r15.consume_exact(s,rc,rc)['status']=='REPLAYED' and s.ledger_commit_count()==1,'R15_recovered_consumption')
        decisions=[];eligible={}
        for bridge,o in zip((a,b),oracle,strict=True):
            view='view/cycle-combined'
            if view in o['allowed']:
                need(call(bridge,x,chain=chain,d=d)==x['data'],'R15_live_exact')
                result='OBSERVED_R15_CONSUMED_RECEIPT';eligible[bridge.pin]=True
            else:
                result=dict(o['denied'])[view]
                try:call(bridge,x,chain=chain,d=d)
                except ValueError as ex:need(str(ex)==result,'R15_live_reason')
                else:raise ValueError('R15_unexpected_read')
                eligible[bridge.pin]=False
            decisions.append([bridge.pin,result])
        org,ev=organization(x['org'],eligible,'r21-r15/'+mode+'/'+phase)
        x['org']=org;x['stages'].append(dict(phase=phase,decisions=decisions,organization=ev))
        need((d/(x['pin']+'.json')).read_bytes()==raw(x['record']),'R15_record_immutable')
        if phase=='recovered':
            r=x['record'];rows.append(dict(mode=mode,product_pin=x['pin'],parent_product=x['chain'][8],ancestor_product=x['chain'][5],
                source_bytes=r['source_bytes'],archive_bytes=len(raw(r['archive'])),record_bytes=len(raw(r)),
                summary=x['summary'],stages=x['stages'],cold_copy_exact=True,adapter_cold_replay_exact=True))
        print('PASS R21 R15 '+mode+' '+phase,flush=True)
    def frozen(mode,label,a,b):
        x=states[mode]
        for bridge in (a,b):deny(lambda:call(bridge,x),'live_policy_frozen',mode+':frozen:'+label+':'+bridge.pin)
    def dead(mode,a,b):
        x=states[mode]
        for bridge in (a,b):deny(lambda:call(bridge,x),'inactive_generation',mode+':dead:'+bridge.pin)
    src=c/'integration/probe_generated_repair_v9_r21_r14.py';before=src.read_bytes()
    need(blob(before)=='ee1e42db4d8ff52378069afa36aded81b0cdfa31','R14_probe_pin')
    code=before.decode()
    for anchor,addition in [
        ('\n        states[mode]=x\n','        r15_initial(mode,a,b,reference,x13,x)'),
        ("\n        x['org']=org;x['stages'].append(dict(phase=phase,decisions=decisions,organization=ev))\n",
         '        r15_phase(phase,mode,a,b,s13,d,oracle)'),
        ("\n        for bridge in (a,b):deny(lambda:call(bridge,x,x13['store'],x['store']),\n            'live_policy_frozen',mode+':frozen:'+label+':'+bridge.pin)\n",'        r15_frozen(mode,label,a,b)'),
        ("\n        for bridge in (a,b):deny(lambda:call(bridge,x,x13['store'],x['store']),\n            'inactive_generation',mode+':dead:'+bridge.pin)\n",'        r15_dead(mode,a,b)')]:
        need(code.count(anchor)==1,'R15_exact_hook_anchor');code=code.replace(anchor,anchor+addition+'\n')
    scope=dict(__name__='r15_live_regression',__file__=str(src),r15_initial=initial,r15_phase=phase_hook,r15_frozen=frozen,r15_dead=dead)
    exec(compile(code,str(src),'exec'),scope)
    with tempfile.TemporaryDirectory(prefix='r15-r14-regression-') as tmp:
        live=Path(tmp)/'r14';scope['run'](repo,live);inv=inventory(live)
        need(inv==inventory(fixed),'R14_actual_regression_exact')
        actual=json.loads((live/'result.json').read_bytes())
    need(src.read_bytes()==before and len(rows)==4 and actual['R13_regression_exact'] and actual['R9_oracle_exact'] and
        actual['actual_R9_worker_deaths']==4 and len(actual['explicit_refusals'])==64,'R15_R14_regression')
    decisions=[q for row in rows for stage in row['stages'] for q in stage['decisions']]
    reads=sum(q[1]=='OBSERVED_R15_CONSUMED_RECEIPT' for q in decisions)
    need((len(decisions),reads,len(neg))==(32,12,72) and len({q['summary']['compiler_receipt_digest'] for q in rows})==1 and
        sum(q['summary']['native_commits'] for q in rows)==4,'R15_counts')
    report=dict(status='SCOPED_REASSEMBLY_V9_R21_R15_NATIVE_CONSUMPTION_PASS',
        native_compiler_receipt_constructions=8,native_plan_replay_commits=56,materialization_step_transports=16,
        native_adapter_commits=4,second_binding_replays=4,cold_adapter_replays=8,scoped_plan_activation_constructions=8,
        independent_decoded_roots=32,independent_decoded_objects=sum(q['summary']['independent_objects'] for q in rows),
        binding_decisions=32,qualified_reads=reads,lifecycle_refusals=32-reads,explicit_refusals=neg,
        R14_regression_exact=True,R14_regression_inventory_sha256=h(raw(inv)),R13_regression_exact=True,
        R9_oracle_exact=True,actual_R9_worker_deaths=4,cold_record_copies=4,rows=rows,
        scoped_native_compiler_receipt=True,scoped_native_single_use=True,scoped_native_activation=True,
        independent_runner_certified=False,canonical_compiler_repaired=False,production_activation=False,
        new_mission_cycle_completed=False,new_act_receipt_issued=False,new_verify_verdict_issued=False,
        external_supervisor_loss_recovered=False,execution_permission=False,production_authority=False,
        formal_descent=False,full_integration=False,source_retirement=False)
    (out/'result.json').write_bytes(raw(report));print(report['status'],flush=True)
if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())

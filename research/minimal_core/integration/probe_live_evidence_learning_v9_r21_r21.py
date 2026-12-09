"""R21 R21 sandbox: connect R20 to the actual retained R16 live regression.
Execute the historical worker/owner lifecycle rather than manufacturing
an activity bit. The fixed probe is augmented in memory at unique anchors;
its exact output inventory and original source bytes remain unchanged.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from copy import deepcopy
from dataclasses import replace
from unittest.mock import patch
import json,sys,tempfile

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo))
    for p in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/p))
    from reconcile_derived_cycle_v9_r21_r10_independent_r2 import need,h,raw,receipt,blob,inventory
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r19_r2 as r19
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r20 as r20
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r21 as r21
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import FLAGS,pin
    specs=[
      ('R18','reassembly-v9-r18-learn-next-cycle-independent','0c05f3d562713f1ec0df6a431592dc7a495557ca','SCOPED_REASSEMBLY_V9_R18_INDEPENDENT_PASS',29,'47960422793'),
      ('R9','reassembly-v9-r21-derived-bridge-r9-independent','69b6ab6a8d50ad3d9c448065435a9a50af85ea0e','SCOPED_REASSEMBLY_V9_R21_R9_INDEPENDENT_PASS',52,'48039902850'),
      ('R10','reassembly-v9-r21-derived-cycle-r10-independent','e073b88a3641e4561a8b489ab72519ca22b7abff','SCOPED_REASSEMBLY_V9_R21_R10_INDEPENDENT_PASS',22,'48049933239'),
      ('R11','reassembly-v9-r21-historical-learning-r11-independent','6a54ba8fa7e43b67a1382569f9ff92af21d0c916','SCOPED_REASSEMBLY_V9_R21_R11_INDEPENDENT_PASS',22,'48053022699'),
      ('R12','reassembly-v9-r21-reobservation-feedback-r12-independent','d2d344a0217d2545ae6537ad9ddb3aa252c0e992','SCOPED_REASSEMBLY_V9_R21_R12_INDEPENDENT_PASS',38,'48056843869'),
      ('R13','reassembly-v9-r21-qualified-repair-r13-independent','cea68fd7acb9792339ecb574d6f736a4620fca44','SCOPED_REASSEMBLY_V9_R21_R13_INDEPENDENT_PASS',24,'48063582101'),
      ('R14','reassembly-v9-r21-generated-repair-r14-independent','dca84e6405ea8ca2a66a197cbf76cb4007900ebf','SCOPED_REASSEMBLY_V9_R21_R14_INDEPENDENT_PASS',26,'48071526704'),
      ('R15','reassembly-v9-r21-native-consumption-r15-independent','5eb7d169954041741b8566826c4e82cfa571dd95','SCOPED_REASSEMBLY_V9_R21_R15_INDEPENDENT_PASS',26,'48082468763'),
      ('R16','reassembly-v9-r21-readonly-learning-r16-independent','56d20c8106a5f11c060d02ce070fb18333f9dcc5','SCOPED_REASSEMBLY_V9_R21_R16_INDEPENDENT_PASS',26,'48155587163'),
      ('R17','reassembly-v9-r21-learned-strict-recovery-r17-independent','9dfff4dd17317c6e630402fc9fa9027cbad37117','SCOPED_REASSEMBLY_V9_R21_R17_INDEPENDENT_PASS',6,'48165365539'),
      ('S17','reassembly-v9-r21-learned-strict-recovery-r17','dc99ef4b1e815b40485a899dbacd87617f828a39','SCOPED_REASSEMBLY_V9_R21_R17_STRICT_RECOVERY_SANDBOX_PASS',6,'48164435821'),
      ('S18','reassembly-v9-r21-non-effect-cycle-r18','5338b32df0c9dcfa551af75c799faacac8916077','SCOPED_REASSEMBLY_V9_R21_R18_NON_EFFECT_CYCLE_SANDBOX_PASS',54,'48168029738'),
      ('I18','reassembly-v9-r21-non-effect-cycle-r18-independent','8a44731d5164e8fbf101ba59cf64e499d13a2f6e','SCOPED_REASSEMBLY_V9_R21_R18_INDEPENDENT_PASS',86,'48169184587'),
      ('S19','reassembly-v9-r21-endpoint-recovery-r19-r2','2a189ed99ca86f05ec1834a4d3da0ac715347442','SCOPED_REASSEMBLY_V9_R21_R19_ENDPOINT_SANDBOX_PASS',102,'48175517182'),
      ('I19','reassembly-v9-r21-endpoint-recovery-r19-r2-independent-r2','9caa017eb2c0506e05b50c32895e58060bdcd139','SCOPED_REASSEMBLY_V9_R21_R19_R2_INDEPENDENT_PASS',118,'48183757042'),
      ('S20','reassembly-v9-r21-evidence-bound-learning-r20','d8e1794b206da34ab482d0597c16d183c3cd1d63','SCOPED_REASSEMBLY_V9_R21_R20_EVIDENCE_BOUND_LEARNING_SANDBOX_PASS',118,'48185025604'),
      ('I20','reassembly-v9-r21-evidence-bound-learning-r20-independent','fda6799999f64bd9d32effd470bd5ea0fc2ad9f6','SCOPED_REASSEMBLY_V9_R21_R20_INDEPENDENT_PASS',150,'48188071273')]
    dirs={};parents={}
    for name,d,b,status,n,rid in specs:
        dirs[name]=e/d;r=receipt(e/d,b,status,n)
        need(r['run_id']==rid,'r21_parent_run:'+name);parents[name]=r
    ir20=parents['I20'];ir20bytes=(dirs['I20']/'receipt.json').read_bytes()
    need(h(ir20bytes)==r21.RECEIPT_SHA256 and ir20['independent_runner_certified'] is True and
         ir20['independent_binding_audits']==8 and ir20['independent_native_updates']==24 and
         ir20['independent_additional_refusals']==112 and ir20['independent_post_admission_fault_tests']==16,
         'r21_independent_R20_scope')
    ir19=parents['I19'];ir19bytes=(dirs['I19']/'receipt.json').read_bytes()
    ir18bytes=(dirs['I18']/'receipt.json').read_bytes()
    def identical(d,a,b):
        x=(d/a).read_bytes();need(x==(d/b).read_bytes(),'r21_parent_normal_optimized:'+a);return x
    def member(d,stem,mode,m,name):
        p=f'/{mode}/{m}/{name}'
        return identical(d,stem+'normal'+p,stem+'optimized'+p)
    def old_member(mode,m,name):return member(dirs['I18'],'r21-r18-independent-',mode,m,name)
    def r19_member(mode,m,name):return member(dirs['I19'],'r21-r19-r2-independent-',mode,m,name)
    def r20_member(mode,m,name):return member(dirs['I20'],'r21-r20-independent-',mode,m,name)
    sr19={(q['mode'],q['manifest']):q for q in json.loads(identical(dirs['S19'],
        'r21-r19-normal/result.json','r21-r19-optimized/result.json'))['bindings']}
    roots16={(q['mode'],q['manifest']):q for q in parents['R16']['audits']}
    bindings20={(q['mode'],q['manifest']):q for q in ir20['bindings']}
    r16rows={q['mode']:q for q in parents['R16']['rows']}
    want={(q['mode'],s['phase'],m):reason for q in r16rows.values()
          for s in q['stages'] for m,reason in s['decisions']}
    need(set(sr19)==set(roots16)==set(bindings20) and len(bindings20)==8 and len(want)==32,
         'r21_fixed_binding_domain')
    need(sum(reason=='OBSERVED_R16_READONLY_LEARNING' for reason in want.values())==12,
         'r21_expected_live_partition')
    saved_live=dirs['R16']/'r21-r16-independent-normal/live'
    need(inventory(saved_live)==inventory(dirs['R16']/'r21-r16-independent-optimized/live'),
         'r21_fixed_R16_live_inventory')
    out.mkdir(parents=True,exist_ok=False);record_root=out/'records';record_root.mkdir()
    bindings={};stages=[];negatives=[];unavailable=[];good_records=[]
    def denial(fn,why,label,target,exact=False):
        before=inventory(target)
        with patch.object(r20,'learn',side_effect=AssertionError('r21_learning_before_live_admission')) as forbidden:
            try:fn()
            except ValueError as ex:
                need((str(ex)==why if exact else why in str(ex)),'r21_wrong_refusal:'+label+':'+str(ex))
                reason=str(ex)
            else:raise ValueError('r21_fail_open:'+label)
            forbidden.assert_not_called()
        need(inventory(target)==before,'r21_denial_record_mutation')
        return dict(case=label,reason=reason,native_learning_called=False,record_store_unchanged=True)
    def make_live(x,chain=None,s15=None,d=None):
        return r21.LiveR16(tuple(x['chain'] if chain is None else chain),
            Path(x['s15'] if s15 is None else s15),x['p15'],x['expected15'],
            Path(x['store'] if d is None else d),x['pin'],x['expected'],raw(x['contract']),raw(x['mission']))
    def initialize(mode,a,b,x):
        p=x['pin'];fixed=r16rows[mode]
        need(p==fixed['product_pin'] and (x['store']/(p+'.json')).read_bytes()==
             (saved_live/mode/(p+'.json')).read_bytes(),'r21_live_R16_product_pin')
        need({a.pin,b.pin}=={m for md,m in bindings20 if md==mode},'r21_distinct_live_bindings')
        for bridge in (a,b):
            m=bridge.pin;key=(mode,m);r=roots16[key]
            need(r['product_pin']==p and r['parent_product']==x['p15'] and
                 r['roots']=={k:h(v) for k,v in x['data'].items()},'r21_current_R16_initial_roots')
            gb,lb,sbstate=(old_member(mode,m,k) for k in ('genesis.json','events.jsonl','state.json'))
            ep=r19.load_endpoint(ir18bytes,mode,m,gb,lb,sbstate)
            need(json.loads(gb)['source_roots']==r['roots'],'r21_endpoint_R16_roots')
            ctx,obs,belief,learning,ce,challenge=(r19_member(mode,m,k) for k in r20.MEMBERS)
            src=r20.load_source(ep,ir19bytes,raw(sr19[key]['selection']),ctx,obs,belief,learning,ce,challenge)
            cert=r21.load_certified(src,ir20bytes,*(r20_member(mode,m,k+'.json') for k in r21.KEYS))
            target=record_root/mode/m;target.mkdir(parents=True)
            bindings[key]=dict(boundary=r21.Boundary(cert),cert=cert,directory=target,
                initial_live=make_live(x),initial_ticket=None,initial_pin=None)
    def phase(phase,mode,a,b,chain,s15,d,oracle,x):
        live=make_live(x,chain,s15,d)
        for bridge,o in zip((a,b),oracle,strict=True):
            key=(mode,bridge.pin);y=bindings[key];boundary=y['boundary'];target=y['directory'];m=bridge.pin
            allowed='view/cycle-combined' in o['allowed']
            reason='OBSERVED_R16_READONLY_LEARNING' if allowed else dict(o['denied'])['view/cycle-combined']
            need(want[(mode,phase,m)]==reason,'r21_live_R16_oracle')
            if not allowed:
                denied=denial(lambda:boundary.issue(bridge,live,4),reason,'issue_inactive',target,True)
                need(y['initial_ticket'] is not None,'r21_initial_ticket_missing')
                # Even the retained record and its old ticket cannot bypass the live boundary.
                # Stale ticket or inactive-generation denial is acceptable for this path;
                # the actual source-specific refusal is required at fresh issue above.
                stale=denial(lambda:boundary.read_retained(bridge,live,4,y['initial_ticket'],target,y['initial_pin']),
                    'r21_stale_or_wrong_live_ticket','retained_old_generation',target,True)
                stages.append(dict(mode=mode,manifest=m,phase=phase,decision='HOLD',
                    current_source_reason=reason,refusals=[denied,stale],**FLAGS))
                continue
            if phase=='initial':
                for cycle in (3,5,True):
                    negatives.append(dict(mode=mode,manifest=m,**denial(
                        lambda:boundary.issue(bridge,live,cycle),'r21_future_cycle_scope','future_cycle:'+str(cycle),target,True)))
                other=next(mm for md,mm in bindings if md==mode and mm!=m)
                negatives.append(dict(mode=mode,manifest=m,**denial(
                    lambda:bindings[(mode,other)]['boundary'].issue(bridge,live,4),'r21_live_source_binding','wrong_binding',target,True)))
                negatives.append(dict(mode=mode,manifest=m,**denial(
                    lambda:boundary.issue(bridge,replace(live,product_expected='0'*64),4),
                    'r21_live_source_binding','wrong_live_root',target,True)))
            else:
                need(phase=='shrunk' and y['initial_ticket'] is not None,'r21_unexpected_eligible_phase')
                negatives.append(dict(mode=mode,manifest=m,**denial(
                    lambda:boundary.materialize(bridge,live,4,y['initial_ticket'],target),
                    'r21_stale_or_wrong_live_ticket','old_tip_after_shrink',target,True)))
            ticket=boundary.issue(bridge,live,4)
            if phase=='initial':
                forged=deepcopy(ticket);forged['mac']='0'*64
                negatives.append(dict(mode=mode,manifest=m,**denial(
                    lambda:boundary.materialize(bridge,live,4,forged,target),
                    'r21_stale_or_wrong_live_ticket','forged_ticket',target,True)))
                # Incarnation-local credentials are not restored with a disk object.
                fresh=r21.Boundary(y['cert'])
                negatives.append(dict(mode=mode,manifest=m,**denial(
                    lambda:fresh.materialize(bridge,live,4,ticket,target),
                    'r21_stale_or_wrong_live_ticket','different_boundary_ticket',target,True)))
            with patch.object(r20,'learn',wraps=r20.learn) as actual_learning:
                result=boundary.materialize(bridge,live,4,ticket,target)
                need(actual_learning.call_count==1,'r21_actual_learning_call')
            need(result['status']=='MATERIALIZED' and result['record_pin']==pin(result['record']) and
                 result['record']['scope']==ticket['body'] and
                 result['record']['outputs']=={k:h(getattr(y['cert'],k)) for k in r21.KEYS} and
                 result['record']['future_eligible_in_requested_research_cycle'] is True and
                 result['record']['active_now'] is False and result['record']['native_cycle4_activated'] is False and
                 all(result['record'][k] is False for k in FLAGS),'r21_materialization_scope')
            q=result['record_pin'];before=inventory(target)
            need(boundary.read_retained(bridge,live,4,ticket,target,q)==raw(result['record']) and
                 inventory(target)==before,'r21_retained_read_exact')
            again=boundary.materialize(bridge,live,4,ticket,target)
            need(again['status']=='REPLAYED' and again['record_pin']==q and again['record']==result['record'] and
                 inventory(target)==before,'r21_idempotent_materialization')
            if phase=='initial':
                y['initial_ticket']=ticket;y['initial_pin']=q
            else:
                need(q!=y['initial_pin'] and ticket['body']['current_tip']!=y['initial_ticket']['body']['current_tip'] and
                     ticket['body']['fixed_learning_pin']==y['initial_ticket']['body']['fixed_learning_pin'],
                     'r21_same_learning_new_context')
            good_records.append(dict(mode=mode,manifest=m,phase=phase,record_pin=q))
            stages.append(dict(mode=mode,manifest=m,phase=phase,decision='ELIGIBLE_RESEARCH_ONLY',record_pin=q,
                scope=result['record']['scope'],replayed_exact=True,retained_read_exact=True,actual_learning=True,**FLAGS))
    def unavailable_hook(mode,label,a,b,why):
        for bridge in (a,b):
            key=(mode,bridge.pin);y=bindings[key];target=y['directory'];boundary=y['boundary'];live=y['initial_live']
            need(y['initial_ticket'] is not None,'r21_unavailable_before_initial')
            for name,fn in (('issue',lambda:boundary.issue(bridge,live,4)),
                ('materialize',lambda:boundary.materialize(bridge,live,4,y['initial_ticket'],target)),
                ('read',lambda:boundary.read_retained(bridge,live,4,y['initial_ticket'],target,y['initial_pin']))):
                unavailable.append(dict(mode=mode,manifest=bridge.pin,boundary=label,
                    **denial(fn,why,name,target,True)))
    def frozen(mode,label,a,b):unavailable_hook(mode,'frozen:'+label,a,b,'HOLD:live_policy_frozen')
    def dead(mode,a,b):unavailable_hook(mode,'dead',a,b,'HOLD:inactive_generation')
    # Execute the actual R16 lifecycle, adding only callbacks in an ephemeral
    # compiled string. Parent product, worker-death and policy results must
    # retain their exact independently certified inventory.
    p=c/'integration/probe_readonly_learning_v9_r21_r16.py';before=p.read_bytes()
    need(blob(before)=='ce98f317b28621b44e1b6c0226f60dac79e02d4b','r21_R16_probe_pin')
    code=before.decode()
    for anchor,addition in [
        ('\n        states[mode]=x\n','        r21_initial(mode,a,b,x)'),
        ("\n        x['org']=org;x['stages'].append(dict(phase=phase,decisions=decisions,organization=ev))\n",
         '        r21_phase(phase,mode,a,b,chain,s15,d,oracle,x)'),
        ("\n        for bridge in (a,b):deny(lambda:call(bridge,x),'live_policy_frozen',mode+':frozen:'+label+':'+bridge.pin)\n",
         '        r21_frozen(mode,label,a,b)'),
        ("\n        for bridge in (a,b):deny(lambda:call(bridge,x),'inactive_generation',mode+':dead:'+bridge.pin)\n",
         '        r21_dead(mode,a,b)')]:
        need(code.count(anchor)==1,'r21_unique_R16_hook');code=code.replace(anchor,anchor+addition+'\n')
    scope=dict(__name__='r21_live_R16_replay',__file__=str(p),r21_initial=initialize,
        r21_phase=phase,r21_frozen=frozen,r21_dead=dead)
    exec(compile(code,str(p),'exec'),scope)
    with tempfile.TemporaryDirectory(prefix='r21-r16-live-') as tmp:
        live=Path(tmp)/'live';scope['run'](repo,live)
        inv=inventory(live);need(inv==inventory(saved_live),'r21_actual_R16_regression_exact')
        parent_result=json.loads((live/'result.json').read_bytes())
    need(p.read_bytes()==before and parent_result['R15_regression_exact'] and parent_result['R14_regression_exact'] and
         parent_result['R13_regression_exact'] and parent_result['R9_oracle_exact'] and parent_result['actual_R9_worker_deaths']==4,
         'r21_actual_core_regression')
    need(len(bindings)==8 and len(stages)==32 and len(good_records)==12 and
         sum(q['decision']=='HOLD' for q in stages)==20 and len(negatives)==60,'r21_scope_counts')
    need(len(unavailable)>0 and {q['mode'] for q in unavailable if q['boundary']=='dead'}==set(r16rows) and
         all(not q['native_learning_called'] and q['record_store_unchanged'] for q in unavailable+negatives),
         'r21_unavailable_boundaries')
    for y in bindings.values():
        need(y['initial_pin'] is not None and (y['directory']/(y['initial_pin']+'.json')).is_file(),
             'r21_historical_record_retained')
    need(len(inventory(record_root))==12,'r21_exact_record_count')
    (out/'live-stages.json').write_bytes(raw(stages))
    (out/'explicit-refusals.json').write_bytes(raw(negatives))
    (out/'unavailable-boundaries.json').write_bytes(raw(unavailable))
    (out/'parent-live-inventory.json').write_bytes(raw(inv))
    report=dict(status='SCOPED_REASSEMBLY_V9_R21_R21_LIVE_EVIDENCE_LEARNING_SANDBOX_PASS',
        parent_files_rehashed=sum(q[4] for q in specs),binding_count=len(bindings),
        actual_R16_live_regression_exact=True,R16_live_inventory_sha256=pin(inv),
        actual_R15_R14_R13_R9_regressions_exact=True,actual_parent_worker_deaths=parent_result['actual_R9_worker_deaths'],
        live_binding_decisions=len(stages),eligible_research_materializations=len(good_records),
        lifecycle_refusals=sum(q['decision']=='HOLD' for q in stages),retained_record_read_refusals=20,
        explicit_refusals=len(negatives),unavailable_boundary_refusals=len(unavailable),
        durable_research_records=len(inventory(record_root)),idempotent_materializations=len(good_records),
        exact_retained_reads=len(good_records),same_learning_new_contexts=4,
        no_learning_on_refusal=True,incarnation_local_ticket_not_persisted=True,
        requested_research_cycle=4,future_eligibility_only=True,active_now=False,native_cycle4_activated=False,
        global_latest_endpoint_proven=False,arbitrary_live_observation_authenticity_proven=False,
        canonical_mission_kernel_repaired=False,new_native_mission_event_issued=False,new_native_learn_receipt_issued=False,
        formal_descent=False,full_integration=False,source_retirement=False,records=good_records,**FLAGS)
    (out/'result.json').write_bytes(raw(report));print(report['status'],flush=True)

if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())

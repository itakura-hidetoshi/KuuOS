"""R21 R21 independent live-learning audit: fixed receipt, live replay,
and additional post-admission faults, without modifying historical sources.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from collections import Counter
from hashlib import sha256
from unittest.mock import patch
import json,sys

def need(ok,reason):
    if not ok:
        raise ValueError(reason)

def h(b):
    return sha256(b).hexdigest()

def raw(x):
    return (json.dumps(x,sort_keys=True,separators=(',',':'))+'\n').encode()

def inventory(d):
    return {p.relative_to(d).as_posix():h(p.read_bytes())
            for p in d.rglob('*') if p.is_file()}

def run(repo,out):
    c=repo/'research/minimal_core/integration'
    saved=repo/'research/minimal_core/evidence/integration/reassembly-v9-r21-live-evidence-learning-r21'
    rb=(saved/'receipt.json').read_bytes()
    need(h(rb)=='9fdb9b7fbf6e8e09c34d6262e867800adabef39c36344b878d20e5d0057e2b07','independent_sandbox_receipt_pin')
    r=json.loads(rb)
    need(r['tested_head']=='d84c634dc71fd455b460fd4c53ea811e946986d3' and
         r['run_id']=='48219352870' and r['independent_runner_certified'] is False and
         r['status']=='SCOPED_REASSEMBLY_V9_R21_R21_LIVE_EVIDENCE_LEARNING_SANDBOX_PASS','independent_sandbox_scope')
    files=inventory(saved)
    del files['receipt.json']
    need(len(files)==38 and files==r['files'],'independent_sandbox_inventory')
    normal=saved/'r21-r21-normal';optimized=saved/'r21-r21-optimized'
    need(inventory(normal)==inventory(optimized),'independent_sandbox_normal_optimized')
    out.mkdir(parents=True,exist_ok=False)
    faults=[]
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r21 as r21
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r20 as r20
    original_learn=r20.learn
    original_read=r21._read_live

    def refuse(fn,reason):
        try:
            fn()
        except ValueError as ex:
            need(str(ex)==reason,'independent_wrong_refusal:'+str(ex))
        else:
            raise ValueError('independent_fail_open:'+reason)

    def record_fault(bridge,phase,label):
        faults.append(dict(binding=bridge.pin,phase=phase,case=label,
                           refused=True,record_store_unchanged=True))

    def before_materialization(boundary,bridge,live,ticket,target,phase):
        before=inventory(target)
        def changed_learning(*a,**kw):
            docs=original_learn(*a,**kw)
            return dict(docs,learning=dict(docs['learning'],independent_fault=True))
        with patch.object(r20,'learn',side_effect=changed_learning) as learn:
            refuse(lambda:boundary.materialize(bridge,live,4,ticket,target),'r21_actual_R20_reobservation')
            need(learn.call_count==1,'independent_learning_fault_not_reached')
        need(inventory(target)==before,'independent_learning_fault_mutation')
        record_fault(bridge,phase,'post_admission_learning_output_mismatch')

        calls=[]
        def changed_live_read(*a,**kw):
            result=original_read(*a,**kw)
            calls.append(1)
            return result if len(calls)==1 else dict(result,independent_fault=b'changed')
        with patch.object(r21,'_read_live',side_effect=changed_live_read),patch.object(r20,'learn',wraps=original_learn) as learn:
            refuse(lambda:boundary.materialize(bridge,live,4,ticket,target),'r21_post_learning_live_reobservation')
            need(len(calls)==2 and learn.call_count==1,'independent_post_learning_fault_not_reached')
        need(inventory(target)==before,'independent_post_learning_fault_mutation')
        record_fault(bridge,phase,'post_learning_live_reobservation_mismatch')

    def after_materialization(boundary,bridge,live,ticket,target,q,phase):
        before=inventory(target)
        p=target/(q+'.json')
        exact=p.read_bytes()
        need(h(exact)==q,'independent_before_corruption_pin')
        with patch.object(r20,'learn',side_effect=AssertionError('independent_read_must_not_learn')) as learn:
            refuse(lambda:boundary.read_retained(bridge,live,4,ticket,target,'0'*64),'r21_retained_scope')
            need(learn.call_count==0 and inventory(target)==before,'independent_wrong_pin_side_effect')
            record_fault(bridge,phase,'wrong_retained_record_pin')
            try:
                p.write_bytes(exact+b'corruption')
                corrupted=inventory(target)
                refuse(lambda:boundary.read_retained(bridge,live,4,ticket,target,q),'r21_retained_record_bytes')
                need(learn.call_count==0 and inventory(target)==corrupted,'independent_corrupt_read_side_effect')
            finally:
                p.write_bytes(exact)
        need(inventory(target)==before,'independent_corruption_restore')
        record_fault(bridge,phase,'corrupted_retained_record')

    source=c/'probe_live_evidence_learning_v9_r21_r21.py'
    src=source.read_bytes()
    code=src.decode()
    for anchor,addition in [
        ('            ticket=boundary.issue(bridge,live,4)\n',
         '            independent_before(boundary,bridge,live,ticket,target,phase)\n'),
        ("            q=result['record_pin'];before=inventory(target)\n",
         '            independent_after(boundary,bridge,live,ticket,target,q,phase)\n')]:
        need(code.count(anchor)==1,'independent_unique_probe_anchor')
        code=code.replace(anchor,anchor+addition)
    scope=dict(__name__='r21_independent_live_replay',__file__=str(source),
               independent_before=before_materialization,independent_after=after_materialization)
    exec(compile(code,str(source),'exec'),scope)
    replay=out/'replay'
    scope['run'](repo,replay)
    need(source.read_bytes()==src,'independent_source_unchanged')
    need(inventory(replay)==inventory(normal),'independent_exact_live_replay')

    stages=json.loads((replay/'live-stages.json').read_bytes())
    expected=Counter({('initial','ELIGIBLE_RESEARCH_ONLY'):8,('shrunk','ELIGIBLE_RESEARCH_ONLY'):4,
                      ('shrunk','HOLD'):4,('revoked','HOLD'):8,('recovered','HOLD'):8})
    need(Counter((x['phase'],x['decision']) for x in stages)==expected,'independent_stage_partition')
    keys={(x['mode'],x['manifest']) for x in stages}
    need(len(keys)==8 and all(len({x['phase'] for x in stages if (x['mode'],x['manifest'])==k})==4
                             for k in keys),'independent_binding_phase_domain')
    eligible={(x['manifest'],x['phase']) for x in stages if x['decision']=='ELIGIBLE_RESEARCH_ONLY'}
    need(len(eligible)==12 and len(faults)==48 and
         {(x['binding'],x['phase']) for x in faults}==eligible and
         all(v==4 for v in Counter((x['binding'],x['phase']) for x in faults).values()),
         'independent_additional_fault_domain')
    for x in faults:
        need(x['refused'] and x['record_store_unchanged'],'independent_additional_fault_result')
    neg=json.loads((replay/'explicit-refusals.json').read_bytes())
    un=json.loads((replay/'unavailable-boundaries.json').read_bytes())
    need(len(neg)==60 and len(un)==72 and all(x['native_learning_called'] is False and
         x['record_store_unchanged'] is True for x in neg+un),'independent_refusal_domain')
    records=list((replay/'records').rglob('*.json'))
    need(len(records)==12,'independent_record_domain')
    for p in records:
        b=p.read_bytes();d=json.loads(b)
        need(h(b)==p.stem and 'mac' not in d and 'mac' not in d['scope'] and
             d['scope']['binding']==p.parent.name and d['scope']['requested_research_cycle']==4 and
             d['retained_not_authority'] is True and d['native_cycle4_activated'] is False and
             all(d[k] is False for k in ('authority','execution_permission','host_invoked','production_activation')),
             'independent_record_binding_and_scope')
    (out/'additional-faults.json').write_bytes(raw(faults))
    (out/'independent-result.json').write_bytes(raw(dict(
        status='SCOPED_REASSEMBLY_V9_R21_R21_INDEPENDENT_PASS',sandbox_files_rehashed=len(files),
        exact_live_replay=True,live_decisions=len(stages),eligible_records=len(records),
        explicit_refusals=len(neg),unavailable_refusals=len(un),additional_faults=len(faults),
        actual_worker_deaths=r['actual_parent_worker_deaths'],
        parent_files_rehashed=r['parent_files_rehashed'],future_eligibility_only=True,
        active_now=False,native_cycle4_activated=False,new_native_mission_event_issued=False,
        new_native_learn_receipt_issued=False,formal_descent=False,full_integration=False,
        production_activation=False,authority=False,execution_permission=False,host_invoked=False)))
    print('SCOPED_REASSEMBLY_V9_R21_R21_INDEPENDENT_PASS',flush=True)

if __name__=='__main__':
    run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())

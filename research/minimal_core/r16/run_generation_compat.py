"""Offline original-runtime R10 synthetic fixture runner."""
from __future__ import annotations
from copy import deepcopy
from pathlib import Path
from unittest.mock import patch
import argparse,json,sys,tempfile,traceback
sys.path.insert(0,str(Path(__file__).resolve().parent))
from dependency_guard import install,assert_detached
install()
from generation_base_r16 import construct,audit_generation,seal,unpack,digest,PASS,BLOCKED,NO_DATA
from fixture_support import (R8_BLOBS,R7_BLOBS,R5_BLOBS,R6_BLOBS,
    copy_runtime,ENTRY_BLOBS,TREE,PIN,verify_repository,assert_active_imports)
from run_original_closed_loop import build_loop

def assessment(loop,kind,*,favor_hold=False,appeal=False,veto=False):
    from runtime.v02_decision_os_plural_harmony_appeal import _appeal,_veto
    ids=['r10-hold'] if kind=='hold' else ['r10-'+kind,'r10-hold']
    scores={x:([.86,.94,.04,.10] if x==('r10-hold' if favor_hold else 'r10-'+kind) else [.12,.18,.50,.60]) for x in ids}
    spec=dict(scores=scores,weak_dialogue_ids=['r10-repair'] if kind=='repair' else [],
        minimum_override=.95 if favor_hold or kind=='hold' else None,appeals=[],vetoes=[])
    if appeal:
        x=_appeal(appeal_id='r10-appeal',stakeholder_id='patient',target_option_id='r10-'+kind,materiality=.8,protected=True)
        spec['appeals'].append(x)
    if veto:
        p=unpack(loop.upper[1].snapshot,'old_plural')
        x=next(x for x in p['stakeholders'] if x['stakeholder_id']=='patient')
        spec['vetoes'].append(dict(stakeholder_id='patient',claim=_veto('r10-hold',x['protected_constraint_digests'][0],'r10-veto')))
    return spec

def exercise(root):
    cases=[];witnesses={}
    def emit(row):
        cases.append(row);print(json.dumps(row,sort_keys=True),flush=True)
    def positive(name,loop,spec,route,selected,*,veto=0,appeal=0):
        try:
            with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r10_no_host')) as forbidden:
                w=construct(loop,spec,root/name);z=audit_generation(loop,spec,seal(w));forbidden.assert_not_called()
            r=z['receipt']
            ok=z['status']==PASS and r is not None and r['route']==route and r['selected_candidate_id']==selected
            ok=ok and len(r['veto_records'])==veto and len(r['appeal_history'])==appeal
            ok=ok and len(w['mission_commits'])==13 and w['replan']['events'][4]['target_phase']=='deliberate'
            ok=ok and r['replan_basis_digest']==w['mission_commits'][-2]['event']['artifact_digest']==w['mission_commits'][-1]['event']['artifact_digest']
            ok=ok and r['previous_wa_state_digest']!=r['new_wa_state_digest'] and not r['authority_granted'] and not r['execution_permission']
            emit(dict(name=name,expected=PASS,status=z['status'],ok=bool(ok),receipt=r,errors=z['errors'],missing=z['missing'],
                transitions={k:len(w[k]['events']) for k in ('decision','plural','wa','replan','plan')},witness_sha256=digest(seal(w))))
            witnesses[name]=(loop,spec,w)
        except Exception as exc:
            emit(dict(name=name,expected=PASS,status=BLOCKED,ok=False,error=str(exc),traceback=traceback.format_exc()))
    def negative(name,loop,spec,raw,expected,reason):
        try:
            with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r10_no_host_audit')) as forbidden:
                z=audit_generation(loop,spec,raw);forbidden.assert_not_called()
            ok=z['status']==expected and any(reason in x for x in z['errors']+z['missing']) and not z['authority_granted'] and not z['execution_permission']
            emit(dict(name=name,expected=expected,ok=ok,**z))
        except Exception as exc:emit(dict(name=name,expected=expected,status=BLOCKED,ok=False,error=str(exc),traceback=traceback.format_exc()))
    variants=[('divergent','DIVERGENT','FAILED','repair','plan_assumption','repair'),
        ('inconclusive','INCONCLUSIVE','INDETERMINATE','reobservation','observation_policy','reobserve'),
        ('conflicted','CONFLICTED','INDETERMINATE','reobservation','observation_policy','reobserve'),
        ('matched','MATCHED','PASSED','hold','no_change','hold')]
    for name,o,v,learning,scope,kind in variants:
        try:
            loop,_=build_loop(root/('source-'+name),name,o,v,learning,scope)
        except Exception as exc:
            emit(dict(name=name+'-source',status=BLOCKED,ok=False,error=str(exc),traceback=traceback.format_exc()));continue
        if kind=='repair':
            positive(name+'-repair',loop,assessment(loop,kind,veto=True),'REPAIR_PLAN','r10-repair',veto=1)
            positive(name+'-hold',loop,assessment(loop,kind,favor_hold=True),'HOLD','r10-hold')
        elif kind=='reobserve':
            positive(name+'-reobserve',loop,assessment(loop,kind,appeal=True),'OBSERVATION_PLAN','r10-reobserve',appeal=1)
            positive(name+'-hold',loop,assessment(loop,kind,favor_hold=True),'HOLD','r10-hold')
        else:positive(name+'-hold',loop,assessment(loop,kind),'HOLD','r10-hold')
    if {'divergent-repair','divergent-hold','conflicted-reobserve'}<=set(witnesses):
        loop,spec,w=witnesses['divergent-repair'];_,hs,hold=witnesses['divergent-hold'];ol,os,other=witnesses['conflicted-reobserve']
        emit(dict(name='same-constrained-field-different-selection',expected=PASS,status=PASS,
            ok=seal(w['constrained'])==seal(hold['constrained']) and w['receipt']['selected_candidate_id']!=hold['receipt']['selected_candidate_id'],
            constrained_sha256=digest(seal(w['constrained']))))
        negative('missing-generation',loop,spec,None,NO_DATA,'generation_witness_missing')
        negative('missing-assessment',loop,None,seal(w),NO_DATA,'assessment_missing')
        negative('cross-assessment-witness',loop,hs,seal(w),BLOCKED,'generation_exact_native_image')
        negative('cross-lineage-witness',loop,spec,seal(other),BLOCKED,'generation_exact_native_image')
        for name,path,val in [
            ('decision-receipt-substitution',('decision_receipt','decision_os_state_digest'),'fabricated'),
            ('new-wa-substitution',('receipt','new_wa_state_digest'),w['receipt']['previous_wa_state_digest']),
            ('veto-erasure',('receipt','veto_records'),[]),
            ('counterevidence-erasure',('receipt','source_counterevidence_digests'),[]),
            ('debt-erasure',('receipt','open_debts'),[]),
            ('wrong-cycle',('receipt','active_from_cycle'),1),
            ('fake-authority',('receipt','authority_granted'),True),
            ('fake-canonical-compiler',('receipt','canonical_compiler_receipt_issued'),True),
            ('wrong-mission-basis',('receipt','replan_basis_digest'),digest(loop.debt)),
            ('old-option-materialization',('plan','snapshot','source_wa_state_digest'),w['receipt']['previous_wa_state_digest'])]:
            z=deepcopy(w);q=z
            for k in path[:-1]:q=q[k]
            q[path[-1]]=val
            if name=='counterevidence-erasure' and not w['receipt']['source_counterevidence_digests']:
                q[path[-1]]=['fabricated']
            negative(name,loop,spec,seal(z),BLOCKED,'generation_exact_native_image')
        z=deepcopy(other);z['receipt']['appeal_history']=[]
        negative('appeal-erasure',ol,os,seal(z),BLOCKED,'generation_exact_native_image')
    else:emit(dict(name='negative-probes-unavailable',status=NO_DATA,ok=False))
    ok=len(cases)==23 and len({x['name'] for x in cases})==len(cases) and all(x['ok'] for x in cases)
    return dict(status=PASS if ok else BLOCKED,cases=len(cases),failed_cases=[x['name'] for x in cases if not x['ok']],
        native_paths=sum(x.get('expected')==PASS and 'transitions' in x and x['ok'] for x in cases),
        statuses={s:sum(x['status']==s for x in cases) for s in (PASS,BLOCKED,NO_DATA)},
        native_transitions={k:sum(x.get('transitions',{}).get(k,0) for x in cases if x['ok']) for k in ('decision','plural','wa','replan','plan')},
        scope='synthetic native preselection deliberation and restricted research compiler; no trusted issuer, real execution, canonical compiler, single-use consumption, historical nonempty dissent retargeting or Lean refinement')
def main():
    p=argparse.ArgumentParser();p.add_argument('--repo',type=Path,required=True);p.add_argument('--run-original-fixtures',action='store_true');a=p.parse_args()
    if not a.run_original_fixtures:return 2
    if any(k=='runtime' or k.startswith('runtime.') for k in sys.modules):raise RuntimeError('runtime_loaded_before_pin_verification')
    profile=verify_repository(a.repo);assert_active_imports(a.repo,profile['grave_paths'])
    with tempfile.TemporaryDirectory(prefix='kuuos-r10-original-') as tmp:
        root=Path(tmp);n=copy_runtime(a.repo,root,entries={**ENTRY_BLOBS,**R5_BLOBS,**R6_BLOBS,**R7_BLOBS,**R8_BLOBS})
        if n!=2099:raise RuntimeError('runtime_blob_count')
        sys.dont_write_bytecode=True;sys.path.insert(0,str(root))
        result=exercise(root/'fixtures')
        assert_active_imports(a.repo,profile['grave_paths'])
        result.update(commit=PIN,tree=TREE,runtime_blobs_verified=n,grave_active_imports=0,grave_paths=len(profile['grave_paths']),dependency_boundary=assert_detached())
        print(json.dumps(result,sort_keys=True),flush=True)
        return 0 if result['status']==PASS else 1
if __name__=='__main__':raise SystemExit(main())

"""R5 original synthetic fixture runner; requires the complete pinned Git tree.
No external effect, no real registry, no production signing. Run offline.
Only new temporary fixture stores are written; original checkout is read-only.
"""
from __future__ import annotations
from pathlib import Path
from dataclasses import asdict, replace
import argparse, json, subprocess, sys, tempfile, shutil
sys.path.insert(0,str(Path(__file__).resolve().parent))
from store_replay import (StoreTrace, audit_store, original_api, original_backend,
                          InitRequest, seal, unpack, PASS, BLOCKED, NO_DATA, PIN)
from run_original_integration import copy_runtime, ENTRY_BLOBS, TREE

EXTRA_BLOBS={
    'runtime/kuuos_observe_os_store_v0_1.py':'7c6433b04fe83da4ac669a93d85f447591117897',
    'runtime/kuuos_verify_os_store_v0_1.py':'6f08033b55fdde4d36cf2cb491da48cc4c40d00d',
    'runtime/kuuos_learn_os_store_v0_1.py':'1a462212f9488c2b3dc2ca2ec96efcd7a20e0713',
    'runtime/kuuos_observe_os_types_v0_1.py':'2bed5ca44ad3de69daa0ac0d2cc3c462ea30c0c9',
    'runtime/kuuos_verify_os_types_v0_1.py':'2889e0963f2171842e49ec477eec23e3a705eb6c',
    'runtime/kuuos_learn_os_types_v0_1.py':'3e74b2e672064c435ff785e03ea85b8c6ab5f5eb',
    'runtime/v01_observe_os_effect_grounded_observation.py':'a0a48a8b03049f23f727abf2c768ee18dd1f3bf8',
    'runtime/v01_verify_os_evidence_bound_verification.py':'9788b37afb4ee452aefdecb83d74774ac68c96b2',
    'runtime/v01_learn_os_future_only_evidence_learning.py':'7598baf82572c5d59b6ee915f07265904db9a895',
}


def exact_line(path):
    raw=path.read_bytes()
    if not raw.endswith(b'\n'):raise RuntimeError('original_store_line_terminator_missing:'+path.name)
    return raw[:-1]


def capture(store, edge, source, args):
    # Read full original event packets from the committed ledger, not the summary.
    genesis=exact_line(store.genesis_path)
    snapshot=exact_line(store.snapshot_path)
    raw=store.ledger_path.read_bytes()
    if not raw.endswith(b'\n'):raise RuntimeError('original_ledger_incomplete')
    return StoreTrace(InitRequest(*edge,seal(source),genesis,seal(args)),tuple(raw[:-1].split(b'\n')),snapshot)


def exercise(root):
    from runtime.v017_host_adapter_fixtures import registry, success_executor
    from runtime.kuuos_observe_os_fixture_v0_1 import source_act_state, prepared_assessed_state
    from runtime.v01_observe_os_effect_grounded_observation import _finish as finish_observe
    from runtime.kuuos_verify_os_fixture_v0_1 import prepared_corroborated_state
    from runtime.v01_verify_os_evidence_bound_verification import _finish as finish_verify
    from runtime.kuuos_learn_os_fixture_v0_1 import prepared_gated_state
    from runtime.v01_learn_os_future_only_evidence_learning import _finish as finish_learn
    if registry()!={'fixture.success':success_executor}:raise RuntimeError('non_fixture_registry')
    backend=replace(original_backend(),mode='pinned_original_runtime_store_replay');apis={s:original_api(s) for s in ('observe','verify','learn')}
    cases=[];tested_native=set();trace_steps=0
    def record(name,q,stem,expected,case,**extra):
        r=audit_store(q,backend,apis[stem]);ok=(r.status==expected and not r.authority_granted and r.admission_status==NO_DATA)
        row={'name':name,'stem':stem,'case':case,'expected':expected,'ok':ok,**asdict(r),**extra}
        cases.append(row);print(json.dumps(row,ensure_ascii=False,sort_keys=True),flush=True)
        return r
    def audit(name,store,edge,source,args,final,stem):
        nonlocal trace_steps
        q=capture(store,edge,source,args);api=apis[stem]
        if q.snapshot!=seal(final):raise RuntimeError('fixture_snapshot_image_mismatch')
        r=record(name,q,stem,PASS,'complete');trace_steps+=r.checked_steps
        record(name,replace(q,commits=q.commits[:-1]),stem,NO_DATA,'missing_suffix')
        forged=unpack(q.snapshot,'snapshot');forged['event_history'][0]['artifact_digest']='r5-substitution'
        # Use an unaltered digest field, exactly the original recover() comparison.
        # Native recover returns the reconstructed true state; this does NOT claim
        # that it returns the tampered snapshot. R5 checks the stronger equality.
        if stem not in tested_native:
            clone=root/('snapshot-probe-'+stem);shutil.copytree(store.root,clone)
            other=type(store)(clone);other.snapshot_path.write_bytes(seal(forged)+b'\n')
            native=seal(other.recover(require_snapshot_match=True))==q.snapshot
            record(name,replace(q,snapshot=seal(forged)),stem,BLOCKED,'unchanged_digest_snapshot',native_recovery_returned_original=native)
            cd=stem+'_store_commit_digest';rows=[];previous=''
            for index,raw in enumerate(q.commits):
                c=unpack(raw,'commit');c['predecessor_commit_digest']=previous
                if index==0:c['commit_index']=999
                c[cd]=api.commit_digest(c);previous=c[cd];rows.append(seal(c))
            clone=root/('ledger-probe-'+stem);shutil.copytree(store.root,clone)
            other=type(store)(clone);other.ledger_path.write_bytes(b'\n'.join(rows)+b'\n')
            native2=seal(other.recover(require_snapshot_match=True))==q.snapshot
            record(name,replace(q,commits=tuple(rows)),stem,BLOCKED,'resealed_commit_index',native_recovery_returned_original=native2)
            tested_native.add(stem)
        if stem=='learn' and source.get('corrective_action_required') is True and 'correction' not in r.open_debts:
            raise RuntimeError('source_corrective_debt_lost')
        if stem=='learn' and source.get('reobservation_required') is True and 'reobservation' not in r.open_debts:
            raise RuntimeError('source_reobservation_debt_lost')
        return r
    # Create the source effect with the original *local synthetic* fixture only.
    # The auditing path never calls ActOS invoke or any external connector.
    act=source_act_state(root/'fixture-act')
    for obs_verdict,verify_verdict,kind,scope in (
        ('MATCHED','PASSED','reinforcement','belief_candidate'),
        ('DIVERGENT','FAILED','repair','plan_assumption'),
        ('INCONCLUSIVE','INDETERMINATE','reobservation','observation_policy'),
        ('CONFLICTED','INDETERMINATE','reobservation','observation_policy')):
        label=obs_verdict.lower();o_id='r5-'+label+'-observe';v_id='r5-'+label+'-verify'
        os,ob=prepared_assessed_state(root=root/(label+'-observe'),observe_id=o_id,act_state=act,conflict=obs_verdict=='CONFLICTED')
        ob,_=finish_observe(store=os,state=ob,verdict=obs_verdict,tick=10)
        audit(label,os,('ActOS','ObserveOS'),act,{'observe_id':o_id,'now_ms':98_000},ob,'observe')
        vs,v=prepared_corroborated_state(root=root/(label+'-verify'),verify_id=v_id,observe_state=ob,admissible=verify_verdict!='INDETERMINATE',falsifier_triggered=verify_verdict=='FAILED')
        v,_=finish_verify(store=vs,state=v,verdict=verify_verdict,criterion_satisfied=verify_verdict=='PASSED',tick=10)
        audit(label,vs,('ObserveOS','VerifyOS'),ob,{'verify_id':v_id,'now_ms':110_000},v,'verify')
        for lk,ls in ((kind,scope),('hold','no_change')):
            l_id='r5-'+label+'-'+lk
            store,l=prepared_gated_state(root=root/l_id,learn_id=l_id,verify_state=v,learning_kind=lk,target_scope=ls)
            l,_=finish_learn(store=store,state=l,tick=10)
            audit(l_id,store,('VerifyOS','LearnOS'),v,{'learn_id':l_id,'now_ms':200_000},l,'learn')
    counts={name:sum(c['case']==name for c in cases) for name in ('complete','missing_suffix','unchanged_digest_snapshot','resealed_commit_index')}
    native=[c['native_recovery_returned_original'] for c in cases if 'native_recovery_returned_original' in c]
    ok=(counts=={'complete':16,'missing_suffix':16,'unchanged_digest_snapshot':3,'resealed_commit_index':3}
        and trace_steps==84 and all(c['ok'] for c in cases) and len(native)==6 and all(native))
    return {'status':PASS if ok else BLOCKED,'counts':counts,'complete_transitions':trace_steps,
            'case_count':len(cases),'native_recovery_counterexamples':native,
            'scope':'original synthetic fixtures, original stores and replay kernels, no external effects or authority'}


def main():
    p=argparse.ArgumentParser();p.add_argument('--repo',type=Path,required=True);p.add_argument('--run-original-fixtures',action='store_true');a=p.parse_args()
    if not a.run_original_fixtures:
        print(json.dumps({'status':NO_DATA,'reason':'fixture_execution_not_requested'}));return 2
    if any(k=='runtime' or k.startswith('runtime.') for k in sys.modules):raise RuntimeError('runtime_loaded_before_pin_verification')
    try:
        with tempfile.TemporaryDirectory(prefix='kuuos-r5-original-') as tmp:
            root=Path(tmp);n=copy_runtime(a.repo,root,entries={**ENTRY_BLOBS,**EXTRA_BLOBS})
            sys.dont_write_bytecode=True;sys.path.insert(0,str(root))
            result=exercise(root/'fixtures');result.update(commit=PIN,tree=TREE,runtime_blobs_verified=n)
            print(json.dumps(result,ensure_ascii=False,sort_keys=True));return 0 if result['status']==PASS else 1
    except (OSError,subprocess.CalledProcessError) as exc:
        print(json.dumps({'status':NO_DATA,'reason':'pinned_source_or_fixture_unavailable','detail':str(exc)}));return 2

if __name__=='__main__':raise SystemExit(main())

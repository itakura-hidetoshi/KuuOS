"""R17 detached successor counterexamples, mapped by historical obligation.
The original R9 receipt schema is never accepted as a new R16 generation.
"""
from __future__ import annotations
from copy import deepcopy
from pathlib import Path
from unittest.mock import patch
import argparse,json,sys,tempfile,traceback
sys.path.insert(0,str(Path(__file__).resolve().parent))
from partial_evidence import audit_partial,construct,seal,unpack,digest,source_checkpoint,PASS,BLOCKED,NO_DATA,assert_detached
from fixture_support import assessment,copy_runtime,ENTRY_BLOBS,R5_BLOBS,R6_BLOBS,R7_BLOBS,R8_BLOBS,TREE,PIN,verify_repository,assert_active_imports
from run_original_closed_loop import build_loop

R9='research/minimal_core/evidence/r9/r1-ci-47530872619-job-145707551837.json'
def run(root,repo):
    rows=[];built={}
    history=json.loads((repo/R9).read_bytes())
    old={x['name']:x for x in history['cases']}
    def emit(x):rows.append(x);print(json.dumps(x,sort_keys=True),flush=True)
    def require(ok,label):
        if not ok:raise AssertionError(label)
    def source(name,o,v,l,s,k,hold=False):
        loop,_=build_loop(root/('source-'+name),name,o,v,l,s)
        spec=assessment(loop,k,favor_hold=hold,veto=k=='repair' and not hold,appeal=k=='reobserve' and not hold)
        with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r17_no_new_host')) as f:
            w=construct(loop,spec,root/('generation-'+name));f.assert_not_called()
        built[name]=(loop,spec,w,source_checkpoint(loop))
    source('repair','DIVERGENT','FAILED','repair','plan_assumption','repair')
    source('other','CONFLICTED','INDETERMINATE','reobservation','observation_policy','reobserve')
    source('hold','CONFLICTED','INDETERMINATE','reobservation','observation_policy','reobserve',True)
    loop,spec,w,pin=built['repair'];ol,os,ow,op=built['other'];hl,hs,hw,hp=built['hold']
    def set_at(x,path,val):
        q=x
        for k in path[:-1]:q=q[k]
        q[path[-1]]=deepcopy(val)
    def probe(name,key,path,val,needle,*,extra=None,expected=None,historical=True):
        loop,spec,w,pin=built[key]
        z=deepcopy(w);set_at(z,path,val)
        if extra is not None:
            for pp,vv in extra:set_at(z,pp,vv)
        expected=old[name]['expected'] if historical else expected
        try:
            with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r17_no_new_host')) as f:
                a=audit_partial(loop,spec,seal(z),pin);f.assert_not_called()
            ok=a['status']==expected and a['receipt'] is None and a['admission_status']==NO_DATA and not a['authority_granted'] and not a['execution_permission']
            ok=ok and any(needle in x for x in (a['errors'] if expected==BLOCKED else a['missing']))
            emit(dict(name=name,expected=expected,ok=bool(ok),historical_case=historical,
                obligation_relation='analogous_successor_boundary_not_schema_equivalence',**a))
        except Exception as e:emit(dict(name=name,expected=expected,status=BLOCKED,ok=False,error=str(e),traceback=traceback.format_exc()))
    # Exact missing subtrees are not classified as contradictions; present
    # contradictory material dominates missing data and can never be accepted.
    probe('missing-fresh-stages','repair',('decision',),None,'decision',extra=[(('plural',),None),(('wa',),None)])
    probe('wrong-stage-order','repair',('decision',),w['wa'],'decision',extra=[(('wa',),w['decision'])])
    probe('old-wa-reused','repair',('wa',),unpack(loop.upper[2].snapshot,'old_wa'),'wa/')
    for stem in ('decision','plural','wa'):
        probe('other-'+stem,'repair',(stem,),ow[stem],stem+'/')
    probe('missing-wa-commit','repair',('wa','events'),w['wa']['events'][:-1],'wa/events:suffix')
    probe('missing-new-wa-receipt','repair',('wa_activation',),None,'wa_activation')
    probe('old-wa-receipt','repair',('wa_activation',),unpack(loop.wa_activation,'old_wa_activation'),'wa_activation/')
    probe('other-wa-receipt','repair',('wa_activation',),ow['wa_activation'],'wa_activation/')
    probe('missing-bridge','repair',('phase_receipt',),None,'phase_receipt')
    probe('other-bridge','repair',('phase_receipt',),ow['phase_receipt'],'phase_receipt/')
    probe('old-wa-authority-promotion','repair',('receipt','previous_wa_role'),'current_authority','receipt/previous_wa_role')
    probe('candidate-map-substitution','repair',('decision','snapshot','options',0,'description_digest'),'other','decision/snapshot/options/0/description_digest')
    # Debt inventories are complete claims, unlike event-trace prefixes.
    probe('bridge-debt-erasure','repair',('historical_debt','open_debts'),[],'historical_debt/open_debts:length')
    probe('missing-new-plan','repair',('plan',),None,'plan')
    probe('old-plan-reused','repair',('plan',),unpack(loop.upper[-1].snapshot,'old_plan'),'plan/')
    probe('other-plan','repair',('plan',),ow['plan'],'plan/')
    probe('missing-plan-commit','repair',('plan','events'),w['plan']['events'][:-1],'plan/events:suffix')
    probe('missing-proposal','repair',('receipt',),None,'receipt')
    probe('repair-debt-erasure','repair',('receipt','open_debts'),[x for x in w['receipt']['open_debts'] if x!='correction'],'receipt/open_debts:length')
    probe('hold-debt-erasure','hold',('receipt','open_debts'),[x for x in hw['receipt']['open_debts'] if x!='reobservation'],'receipt/open_debts:length')
    probe('proposal-authority-escalation','repair',('receipt','execution_permission'),True,'receipt/execution_permission')
    probe('counterfeit-canonical-compiler','repair',('receipt','canonical_compiler_receipt_issued'),True,'receipt/canonical_compiler_receipt_issued')
    probe('hold-activation-escalation','hold',('receipt','plan_phase_activation_issued'),True,'receipt/plan_phase_activation_issued')
    probe('missing-does-not-hide-conflict','repair',('wa',),None,'receipt/authority_granted',
        extra=[(('receipt','authority_granted'),True)],historical=False,expected=BLOCKED)
    probe('extra-unknown-field-rejected','repair',('fabricated',),True,'fabricated:extra',historical=False,expected=BLOCKED)
    for key in ('repair','other','hold'):
        l,s,ww,p=built[key]
        with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r17_no_new_host')) as f:
            a=audit_partial(l,s,seal(ww),p);f.assert_not_called()
        ok=a['status']==PASS and a['receipt']==ww['receipt'] and a['admission_status']==NO_DATA and not a['authority_granted']
        emit(dict(name='complete-'+key,expected=PASS,ok=ok,historical_case=False,**a))
    with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r17_no_new_host')) as f:
        z=audit_partial(loop,spec,seal(w),'0'*64);f.assert_not_called()
    emit(dict(name='wrong-trusted-checkpoint',expected=BLOCKED,ok=z['status']==BLOCKED and 'trusted_source_checkpoint_mismatch' in z['errors'],historical_case=False,**z))
    historical=[x for x in rows if x.get('historical_case')]
    remaining=[n for n in old if old[n]['status']!=PASS and n not in {x['name'] for x in historical}]
    require(set(remaining)=={'previous-prefix-missing-compiler-receipt','previous-prefix-conflict','already-compiled-prefix'},'historical_inventory')
    ok=len(rows)==31 and len(historical)==25 and len({x['name'] for x in rows})==31 and all(x['ok'] for x in rows)
    return dict(status=PASS if ok else BLOCKED,cases=len(rows),historical_analogues=len(historical),failed_cases=[x['name'] for x in rows if not x['ok']],
        remaining_legacy_obligations=remaining,old_schema_equivalence=NO_DATA,
        retirement='HOLD',new_retired_paths=0,dependency_boundary=assert_detached(),scope='detached R16 partial evidence audit only; no active policy or authority change')
def main():
    p=argparse.ArgumentParser();p.add_argument('--repo',type=Path,required=True);args=p.parse_args();repo=args.repo.resolve()
    if any(k=='runtime' or k.startswith('runtime.') for k in sys.modules):raise RuntimeError('runtime_loaded_before_pin_verification')
    profile=verify_repository(repo);assert_active_imports(repo,profile['grave_paths'])
    with tempfile.TemporaryDirectory(prefix='kuuos-r17-') as tmp:
        root=Path(tmp);n=copy_runtime(repo,root,entries={**ENTRY_BLOBS,**R5_BLOBS,**R6_BLOBS,**R7_BLOBS,**R8_BLOBS})
        if n!=2099:raise RuntimeError('runtime_blob_count')
        sys.dont_write_bytecode=True;sys.path.insert(0,str(root))
        out=run(root/'fixtures',repo);assert_active_imports(repo,profile['grave_paths'])
        out.update(commit=PIN,tree=TREE,runtime_blobs_verified=n,grave_active_imports=0)
        print(json.dumps(out,sort_keys=True),flush=True)
        return 0 if out['status']==PASS else 1
if __name__=='__main__':raise SystemExit(main())

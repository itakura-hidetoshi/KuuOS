"""R12 independent finite launch-isolation oracle and byte reconciliation.

Expected read scopes, plans and worker identities are derived from the
original R6/R7/R10 inputs, not the R12 result or the candidate launcher.
The saved overlap witness is a controlled interception, not an observed
historical real-worker crash. No global concurrency theorem is claimed.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import ast,json,sys,shutil
from pathlib import Path
from . import reassemble_bound_organization_v9_r11_r2_independent as r11
from . import reassembly_frontier as f
from research.minimal_core.memoryos.inputs import CORE,h,seal,blob,need

TESTED='df19864124510afd7d872347cbf2929bf6c61e9c'
TESTED_TREE='98702c9be9ba3d66548d2460d92f440064fef3e5'
SAVED='d54e32863317f92349c6b0841d72fc516a01e7a1'
SAVED_TREE='e3d1bc6a3d41b31216b376b4a754ee23259614c7'
PARENT='dff0ec5d51bc25e7a031fb706fe4edf0bcbc9738'
PRE=CORE/'evidence/integration/reassembly-v9-r12-concurrent-worker'
RECEIPT='f1238661d63c2fd2d200e9d0e387ffd888d00927'
STATUS='SCOPED_REASSEMBLY_V9_R12_CONCURRENT_LAUNCH_PASS'
INDEPENDENT='SCOPED_REASSEMBLY_V9_R12_INDEPENDENT_PASS'
GROUPS=((1,2,6),(3,4,5))
LIMITS=('actual_inflight_death_recovered','authority','complete_runtime_dependency_proof','execution_permission','full_integration','global_old_route_revocation','lean_executed','new_concurrent_adoption_certified','production_authority','same_owner_thread_safety','source_retirement')

def read(p):return json.loads(Path(p).read_bytes())
def digest(v):return h(seal(v))
def write(p,v):
    with Path(p).open('xb') as z:z.write(seal(v)+b'\n')
def inventory(p):
    p=Path(p)
    need(p.is_dir() and not p.is_symlink(),'inventory_root')
    entries=list(p.rglob('*'))
    need(all(not q.is_symlink() and (q.is_file() or q.is_dir()) for q in entries),'safe_inventory')
    return {q.relative_to(p).as_posix():h(q.read_bytes()) for q in sorted(entries) if q.is_file()}
def det(p):
    return {k:v for k,v in inventory(p).items() if Path(k).name!='timing.json'}
def canonical(p):
    b=Path(p).read_bytes();v=json.loads(b)
    need(b==seal(v)+b'\n','canonical:'+str(p))
    return v

def verify_saved():
    need(f.object_tree(TESTED)==TESTED_TREE and f.object_tree(SAVED)==SAVED_TREE,'R12_trees')
    need(f.git('rev-parse',SAVED+'^').decode().strip()==TESTED and f.git('rev-parse',TESTED+'^').decode().strip()==PARENT,'R12_lineage')
    need(blob(PRE/'receipt.json')==RECEIPT,'R12_receipt_pin')
    pins={
      CORE/'memoryos/isolated_worker_v9_r12.py':'2b70cd4b9b399e8800450bc1fb918f123aab8004',
      CORE/'integration/reassemble_concurrent_worker_v9_r12.py':'6c876e796535f93a4b934fe64bb14fefcb406aee',
      CORE/'memoryos/hierarchical_worker.py':'50851ee6d41779c59f3c8ad7a9473c95fd304ff4',
      CORE/'memoryos/indexed_worker.py':'2223797a6567536993b62b44e8fa34385b243612',
      f.REPO/'.github/workflows/minimal-core-memoryos-reassembly-v9-r12-concurrent-worker.yml':'b61203433774e00184d19161ca55d15233e9d5e9',
    }
    need(all(blob(p)==v for p,v in pins.items()),'fixed_candidate_and_service_sources')
    rec=read(PRE/'receipt.json');a=inventory(PRE);a.pop('receipt.json')
    need(a==rec['files'] and len(a)==133,'all_133_saved_hashes')
    need(rec['tested_head']==TESTED and rec['run_id']=='47921584253' and rec['status']==STATUS and rec['normal_optimized_equal'] is True and rec['timing_equality_claimed'] is False,'sandbox_identity')
    need(len(det(PRE/'normal'))==31 and det(PRE/'normal')==det(PRE/'optimized'),'31_saved_deterministic_outputs')
    need(all(rec[k] is False for k in LIMITS),'retained_limits')
    # Structural check on the exact candidate source, not a security proof.
    tree=ast.parse((CORE/'memoryos/isolated_worker_v9_r12.py').read_bytes())
    targets=[k.value for n in ast.walk(tree) if isinstance(n,ast.Call) for k in n.keywords if k.arg=='target']
    need(len(targets)==1 and ast.unparse(targets[0])=='hierarchy.serve','explicit_child_target')
    need(not any(isinstance(n,ast.With) for n in ast.walk(tree)),'no_context_patch_in_launcher')
    print('PASS R12 all 133 saved hashes and fixed source/tree identities',flush=True)
    return rec

def expected_inputs():
    ro,ready,scans=r11.r10.read_oracle()
    plans,_,_=r11.r10.planning_oracle(ro,scans)
    mixed={x['stage']:x['plan'] for x in plans if x['label']=='mixed-scope'}
    need(len(ready)==len(scans)==len(mixed)==6,'six_original_scopes')
    need(len({r['state']['term'] for r in ready})==6,'distinct_scope_terms')
    workers=[dict(stage=i,ready_sha256=digest(rd),readout_sha256=s['readout_sha256'],archive_roots=s['archive_read'],synthetic_refusals=920,stopped=True,authority=False) for i,(rd,s) in enumerate(zip(ready,scans,strict=True),1)]
    need([w['archive_roots'] for w in workers]==[25,17,15,17,17,0],'original_scope_cardinalities')
    refusals=[dict(source=i,target=j,result=['error','Held','HOLD:stale_coordinator_evidence']) for group in GROUPS for i in group if scans[i-1]['archive_read'] for j in group if j!=i]
    survivors=[dict(stopped=g[0],survivor=j,scope_unchanged=True) for g in GROUPS for j in g[1:]]
    stopped=[dict(stage=g[0],result=['error','Missing','NO_DATA:worker_unavailable']) for g in GROUPS]
    need(len(refusals)==10 and len(survivors)==4 and len(stopped)==2,'finite_cross_scope_domain')
    return ready,scans,mixed,workers,refusals,survivors,stopped

def reconcile(folder,o):
    folder=Path(folder)
    ready,scans,mixed,workers,refusals,survivors,stopped=o
    need(canonical(folder/'cross-scope.json')==refusals,'all_cross_scope_refusals')
    need(canonical(folder/'survivors.json')==survivors,'all_survivors')
    need(canonical(folder/'stopped-ports.json')==stopped,'all_stopped_ports')
    for g in GROUPS:
        need(canonical(folder/('group-'+str(g[0])+'.json'))==dict(workers=list(g),simultaneous_confirmed=True,authority=False),'simultaneous_group')
    overlap=dict(observations=[['A_inside',True],['B_inside',True],['B_after_A',False],['after_both',True]],intercepted_constructor=True,old_real_worker_failure_claimed=False,restored=True,authority=False)
    need(canonical(folder/'original-overlap.json')==overlap,'controlled_overlap_witness')
    resid=[]
    for i,(rd,s) in enumerate(zip(ready,scans,strict=True),1):
        d=folder/'workers'/str(i)
        boot,stop,hier,cost,t=(canonical(d/n) for n in ('boot.json','stop.json','hierarchy.json','cost-planning.json','timing.json'))
        p=mixed[i]
        need(boot['ready_sha256']==stop['ready_sha256']==digest(rd) and boot['representation']==stop['representation']=='indexed','worker_ready_identity')
        need(all(v['authority'] is False for v in (boot,stop,hier,cost)),'worker_nonpromotion')
        sel=boot['selection']
        need(sel['accepted']==s['archive_accepted'] and sel['scope']==s['scope']['bundle'] and sel['choice']==p['choice']==cost['choice'] and sel['legacy_archive_collected'] is True and sel['cache_authority'] is False,'original_scope_and_plan')
        need(all(hier[k]==v for k,v in p['route'].items()) and hier['actual_calls']=={k:hier['calls'][k] for k in ('trace_opens','atlas_opens','fresh_calls')},'original_planning_route')
        need(hier['after_planning']==dict(trace_payload_bytes=0,atlas_payload_bytes=0) and hier['actual_restores']==cost['actual_restores']==dict(history_restores=0,trace_restores=0),'retired_planning')
        stats=stop['stats']
        need(stats['budget']==p['choice']['budget'] and 0<=stats['resident_bytes']<=stats['peak_resident_bytes']<=stats['budget'],'resident_budget')
        if not s['archive_read']:need(stats['resident_bytes']==stats['budget']==0 and all(v==0 for v in stop['read_work'].values()),'empty_scope_dormant')
        need(set(t)=={'cost_plan_ns'} and type(t['cost_plan_ns']) is int and t['cost_plan_ns']>0,'actual_timing')
        resid.append(dict(stage=i,budget=stats['budget'],resident_bytes=stats['resident_bytes'],read_work=stop['read_work']))
    r=canonical(folder/'result.json')
    expected=dict(status=STATUS,workers=workers,simultaneous_groups=2,peak_confirmed_workers=3,cross_scope_refusals=len(refusals),survivor_reobservations=len(survivors),stopped_port_refusals=len(stopped),synthetic_refusals=6*920,parent_module_unchanged=True,prior_binding_checks=6*920,prior_gates=37)
    expected.update({k:False for k in LIMITS})
    need(r==expected,'exact_R12_result')
    need(len(inventory(folder))==37 and len(det(folder))==31,'worker_evidence_domain')
    return dict(workers=workers,groups=[list(g) for g in GROUPS],cross_scope_refusals=refusals,survivors=survivors,stopped_ports=stopped,controlled_overlap=overlap,residency=resid,authority=False,full_integration=False)

def prior_replay(folder):
    _,fixed=r11.verify_prior()
    q=r11.reconcile(folder,fixed,r11.oracle())
    need(q==read(PRE/'prior-reconciled/structural-reconciliation.json'),'all_R11_relation')
    want=r11.deterministic(r11.PRE);actual=r11.inventory(folder)
    need(len(want)==39 and all(actual[k]==v for k,v in want.items()),'all_R11_39_deterministic')
    return q

def verify():
    rec=verify_saved();o=expected_inputs()
    a=reconcile(PRE/'normal',o)
    need(a==reconcile(PRE/'optimized',o),'saved_scope_reconciliation')
    for k,v in read(PRE/'normal/result.json').items():need(rec[k]==v,'receipt_result_binding:'+k)
    q=prior_replay(PRE/'prior-reconciled')
    need(q['stage_binding_checks']==5520 and q['gate_observations']==37 and q['all_transition_digests_recomputed'] is True,'R11_retention')
    print('PASS independent R12 original six scopes, ten cross refusals, four survivor observations and two stopped ports; R11 retained',flush=True)
    return a,q

def compare(normal,optimized,prior_folder,out):
    normal,optimized,prior_folder,out=map(Path,(normal,optimized,prior_folder,out))
    relation,previous=verify()
    need(det(normal)==det(optimized)==det(PRE/'normal'),'31_reexecuted_deterministic_files')
    o=expected_inputs()
    need(reconcile(normal,o)==reconcile(optimized,o)==relation,'independent_runtime_relation')
    need(prior_replay(prior_folder)==previous,'independent_R11_replay')
    out.mkdir(parents=True,exist_ok=False)
    shutil.copytree(normal,out/'normal');shutil.copytree(optimized,out/'optimized')
    shutil.copytree(prior_folder,out/'prior-reconciled')
    write(out/'structural-reconciliation.json',relation)
    summary=dict(status=INDEPENDENT,sandbox_run='47921584253',sandbox_head=TESTED,sandbox_saved_head=SAVED,sandbox_receipt_blob=RECEIPT,sandbox_evidence_files=133,deterministic_files=31,prior_deterministic_files=39,prior_binding_checks=5520,prior_gates=37,normal_optimized_sandbox_equal=True,timing_equality_claimed=False,relation=relation)
    summary.update({k:False for k in LIMITS})
    write(out/'independent-comparison.json',summary)
    print(INDEPENDENT,flush=True)
if __name__=='__main__':
    if sys.argv[1:]==['verify']:verify()
    elif len(sys.argv)==6 and sys.argv[1]=='compare':compare(*sys.argv[2:])
    else:raise ValueError('usage: verify or compare NORMAL OPTIMIZED PRIOR OUT')

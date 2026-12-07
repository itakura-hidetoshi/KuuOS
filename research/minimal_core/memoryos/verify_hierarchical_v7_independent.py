"""Independent v7 finite hierarchical activity certification.

Revalidate all ordinary evidence, replay the fixed implementation on a
separate runner, compare deterministic bytes, retain measured timings.
No new rights, general speedup, live migration, or Lean claim.
"""
import json,shutil,sys
from collections import Counter
from pathlib import Path
from .inputs import HERE,h,blob,need
from . import verify_hierarchical_v7 as v7
PRE=HERE/'evidence/adaptive-v7'
RECEIPT='d076e355aeb76d49264440d014a605c919f129e4'
RESULT='023aacf76481dd70dc6fa058fae6edeb0f33a9e5d68b71786c8b9188e261e6a7'
CANDIDATE='b2be4dea2b0588b0edfcc740d546eee634f256fa'
TIMINGS=('timing.json','reuse-timing.json')
def load(p):return json.loads(p.read_bytes())
def inventory(p):
    return {str(x.relative_to(p)):h(x.read_bytes()) for x in sorted(p.rglob('*')) if x.is_file()}
def deterministic(p):
    return {k:v for k,v in inventory(p).items() if Path(k).name not in (*TIMINGS,'receipt.json') and not k.startswith('optimized-timings/')}
def verify_prior():
    v7.verify_prior()
    need(blob(PRE/'receipt.json')==RECEIPT,'v7_receipt_blob')
    rec=load(PRE/'receipt.json')
    need(rec['tested_head']==CANDIDATE and rec['run_id']=='47774484558','v7_sandbox_identity')
    need(rec['normal_optimized_deterministic_equal'] is True and rec['timing_equality_claimed'] is False,'timing_boundary')
    actual=inventory(PRE);actual.pop('receipt.json')
    need(actual==rec['files'] and len(actual)==157 and actual['result.json']==RESULT,'v7_complete_evidence')
    need(len(deterministic(PRE))==89,'v7_deterministic_inventory')
    return rec
def compare(normal,optimized,out):
    rec=verify_prior()
    a,z=deterministic(normal),deterministic(optimized)
    need(a==z==deterministic(PRE),'independent_deterministic_evidence')
    r=load(normal/'result.json')
    need(r['status']=='SCOPED_ADAPTIVE_V7_HIERARCHY_PASS','v7_status')
    need(r['v6_deterministic_files']==45 and r['v5_worker_comparisons']==32 and r['worker_pairs']==8,'prior_regression')
    need(r['retained_cost_objections']==12 and r['retired_trace_collected'] is True and r['retired_atlas_collected'] is True,'prior_objections_and_collection')
    need(r['calibration']['measurements']==20 and r['calibration']['source_files']==4 and r['calibration']['scopes']==5 and r['calibration']['exact'] is True,'historical_calibration')
    need(len(r['cases'])==24 and len({x['label'] for x in r['cases']})==24,'local_cases')
    for x in r['cases']:
        need(x['exact'] is True and x['authority'] is False and x['actual_restores']=={'history_restores':0,'trace_restores':0},'local_exact_boundary')
        need(x['actual_calls']=={k:x['calls'][k] for k in x['actual_calls']},'local_actual_calls')
    need(set(r['rejected_faults'])=={'wrong_source','wrong_inventory','unknown_root','duplicate_root','negative_profile','boolean_forecast','large_forecast','missing_trace','corrupt_trace','missing_atlas','corrupt_atlas'} and len(r['rejected_faults'])==11,'fault_inventory')
    rows=r['worker_routes']
    need(len(rows)==10 and len({x['worker'] for x in rows})==10,'worker_inventory')
    need(Counter(x['route'] for x in rows)==Counter(atlas_reuse=6,indexed_fresh=1,empty_dormant=3),'worker_routes')
    totals={k:sum(x['actual_calls'][k] for x in rows) for k in ('trace_opens','atlas_opens','fresh_calls')}
    need(totals==dict(trace_opens=7,atlas_opens=6,fresh_calls=1),'worker_measured_calls')
    for x in rows:
        need(x['after_planning']=={'trace_payload_bytes':0,'atlas_payload_bytes':0} and x['authority'] is False,'worker_retirement')
        need(x['actual_restores']=={'history_restores':0,'trace_restores':0},'worker_restores')
        need(x['retirement_counts']['trace_opens']==x['retirement_counts']['trace_retires'] and x['retirement_counts']['atlas_opens']==x['retirement_counts']['atlas_retires'],'retirement_balance')
    need(all(r[k] is False for k in ('full_integration','production_authority','lean_executed')),'authority_boundary')
    need(not out.exists(),'independent_evidence_exists')
    shutil.copytree(normal,out)
    for x in optimized.rglob('*.json'):
        if x.name in TIMINGS:
            dest=out/'optimized-timings'/x.relative_to(optimized);dest.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(x,dest)
    summary=dict(status='SCOPED_ADAPTIVE_V7_INDEPENDENT_PASS',sandbox_head=CANDIDATE,sandbox_receipt_blob=RECEIPT,sandbox_evidence_files=len(rec['files']),deterministic_files=len(a),normal_optimized_sandbox_equal=True,timing_equality_claimed=False,result_sha256=h((normal/'result.json').read_bytes()),local_cases=24,new_fault_refusals=11,worker_routes=dict(Counter(x['route'] for x in rows)),worker_measured_calls=totals,retained_cost_objections=12,v6_deterministic_files=45,full_integration=False,production_authority=False,lean_executed=False)
    (out/'independent-comparison.json').write_text(json.dumps(summary,sort_keys=True,indent=2)+'\n')
    print(json.dumps(summary,sort_keys=True))
if __name__=='__main__':
    if sys.argv[1]=='verify':print('PASS all 157 v7 evidence hashes and retained v6/v5 inputs',verify_prior()['tested_head'])
    elif sys.argv[1]=='compare':compare(*map(Path,sys.argv[2:]))
    else:raise ValueError('unknown_command')

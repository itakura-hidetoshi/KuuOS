"""Independent v6 R2 evaluation of preserved R1 counterexamples and all evidence."""
import json,shutil,sys
from pathlib import Path
from .inputs import HERE,blob,h,need
from . import verify_plan_atlas_v6_r2 as r2
PRE=HERE/'evidence/adaptive-v6-r2'
RECEIPT='76e06b5cc90dee85fb9a25b2960340268fcaa1b5'
RESULT='bc35627ad1c9345298c009bac84eb2a2d12b8f09ec39a8f66a5a5a1ff864fe2b'
CANDIDATE='04f6c3f8393318eaacfaac1ebf924313871996bc'
TIMINGS=('timing.json','reuse-timing.json')
def inventory(p):
    return {str(x.relative_to(p)):h(x.read_bytes()) for x in sorted(p.rglob('*')) if x.is_file()}
def load(p):return json.loads(p.read_bytes())
def deterministic(p):
    return {k:v for k,v in inventory(p).items() if Path(k).name not in (*TIMINGS,'receipt.json') and not k.startswith('optimized-timings/')}
def verify_prior():
    r2.verify_prior()
    need(blob(PRE/'receipt.json')==RECEIPT,'r2_receipt_blob')
    rec=load(PRE/'receipt.json')
    need(rec['tested_head']==CANDIDATE and rec['run_id']=='47771729749','r2_identity')
    need(rec['normal_optimized_deterministic_equal'] is True and rec['timing_equality_claimed'] is False,'timing_boundary')
    actual=inventory(PRE);actual.pop('receipt.json')
    need(actual==rec['files'] and len(actual)==89 and actual['result.json']==RESULT,'r2_complete_evidence')
    need(len(deterministic(PRE))==45,'deterministic_inventory')
    return rec
def compare(normal,optimized,out):
    rec=verify_prior()
    a,z=deterministic(normal),deterministic(optimized)
    need(a==z==deterministic(PRE),'independent_deterministic_evidence')
    v=load(normal/'result.json')
    need(v['status']=='SCOPED_ADAPTIVE_V6_R2_IMMUTABLE_ATLAS_PASS','r2_status')
    need(v['r1_alias_counterexamples']==5 and sorted(x['roots'] for x in v['alias_isolation'])==[0,3,15,17,25],'alias_inventory')
    need(all(x['r1_alias_reproduced'] is True and x['r2_return_isolated'] is True and x['r2_snapshot_isolated'] is True for x in v['alias_isolation']),'alias_repair')
    need(v['r1_relabel_counterexample'] is True and v['r1_extra_domain_counterexamples']==2,'prior_counterexamples')
    need(set(v['rejected_new_faults'])=={'relabel_cold','relabel_warm','extra_size','extra_path','wrong_byte_count','instance_method_shadow','r1_atlas_reuse'} and len(v['rejected_new_faults'])==7,'fault_inventory')
    need(v['r1_deterministic_files']==44 and v['r1_result_sha256']==r2.RESULT,'r1_regression')
    need(v['worker_pairs']==8 and v['actual_spawn_hits']==10,'worker_coverage')
    need(v['atlas']['exact'] is True and v['atlas']['audit_rows']==37 and v['atlas']['atlas_bytes']==8378 and v['atlas']['expanded_plan_bytes']==40316,'atlas')
    old=load(normal/'regression/result.json')
    need(old['retained_cost_objections']==12 and len(old['misses'])==4 and len(old['rejected_faults'])==10,'predecessor_obligations')
    need(all(x['actual_fresh_calls']==0 and x['authority'] is False for x in old['spawn_reuse']),'spawn_hits')
    need(all(v[k] is False for k in ('full_integration','production_authority','lean_executed')),'scope_boundary')
    need(not out.exists(),'independent_evidence_exists')
    shutil.copytree(normal,out)
    for x in optimized.rglob('*.json'):
        if x.name in TIMINGS:
            dest=out/'optimized-timings'/x.relative_to(optimized);dest.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(x,dest)
    summary=dict(status='SCOPED_ADAPTIVE_V6_R2_INDEPENDENT_PASS',sandbox_head=CANDIDATE,sandbox_receipt_blob=RECEIPT,sandbox_evidence_files=len(rec['files']),deterministic_files=len(a),normal_optimized_sandbox_equal=True,timing_equality_claimed=False,result_sha256=h((normal/'result.json').read_bytes()),r1_deterministic_files=44,alias_counterexamples=5,new_fault_refusals=7,retained_cost_objections=12,actual_spawn_hits=10,full_integration=False,production_authority=False,lean_executed=False)
    (out/'independent-comparison.json').write_text(json.dumps(summary,sort_keys=True,indent=2)+'\n')
    print(json.dumps(summary,sort_keys=True))
if __name__=='__main__':
    if sys.argv[1]=='verify':print('PASS all 89 R2 evidence hashes and retained R1/v5 inputs',verify_prior()['tested_head'])
    elif sys.argv[1]=='compare':compare(*map(Path,sys.argv[2:]))
    else:raise ValueError('unknown_command')

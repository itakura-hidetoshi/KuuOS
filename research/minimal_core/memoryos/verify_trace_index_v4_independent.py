"""Independent verification of fixed Adaptive v4 Sandbox evidence."""
import hashlib,json,shutil,sys
from pathlib import Path
from .inputs import HERE,blob,h,need

PRE=HERE/'evidence/adaptive-v4'
RECEIPT='f29a95d4013adbd54f743656a70e3611117c1aec'
RESULT='3d85c875b208e143652269278c10a6d30387f6af49a036d76fd11cb2172ad62a'
CANDIDATE='8e629a00b982ffc801e1c79bd280d1156b8d507d'
TIMINGS={'timing.json','read-timing.json'}
def inventory(p):
    return {str(x.relative_to(p)):h(x.read_bytes()) for x in sorted(p.rglob('*')) if x.is_file()}
def load(p):return json.loads(p.read_bytes())
def deterministic(p):
    return {k:v for k,v in inventory(p).items() if Path(k).name not in TIMINGS and k!='receipt.json' and not k.startswith('optimized-timings/')}
def verify_prior():
    need(blob(PRE/'receipt.json')==RECEIPT,'sandbox_receipt_blob')
    rec=load(PRE/'receipt.json')
    need(rec['tested_head']==CANDIDATE and rec['run_id']=='47767267978','sandbox_identity')
    need(rec['normal_optimized_deterministic_equal'] is True and rec['timing_equality_claimed'] is False,'sandbox_timing_boundary')
    actual=inventory(PRE);actual.pop('receipt.json')
    need(actual==rec['files'] and len(actual)==75 and actual['result.json']==RESULT,'sandbox_all_evidence_bytes')
    return rec
def compare(normal,optimized,out):
    rec=verify_prior()
    a,z=deterministic(normal),deterministic(optimized)
    need(a==z==deterministic(PRE),'independent_deterministic_evidence')
    result=load(normal/'result.json')
    need(result['status']=='SCOPED_ADAPTIVE_V4_INDEX_PASS' and result['v3_result_byte_equal'] is True,'independent_status')
    need(len(result['actual_worker_planning'])==10 and all(x['indexed_training_restores']==0 for x in result['actual_worker_planning']),'independent_worker_counts')
    need(sum(x['modeled_training_requests'] for x in result['actual_worker_planning'])==405,'independent_modeled_count')
    need(len(result['rejected_faults'])==18 and result['r52_worker_pairs']==8 and len(result['plan_comparisons'])==5,'independent_coverage')
    need(result['full_integration'] is False and result['production_authority'] is False,'authority_boundary')
    need(result['certification']['observed_events']==654 and result['certification']['observed_templates']==118,'independent_trace')
    need(not out.exists(),'independent_evidence_already_exists')
    shutil.copytree(normal,out)
    for x in optimized.rglob('*.json'):
        if x.name in TIMINGS:
            p=out/'optimized-timings'/x.relative_to(optimized);p.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(x,p)
    summary=dict(status='SCOPED_ADAPTIVE_V4_INDEPENDENT_PASS',sandbox_head=CANDIDATE,sandbox_receipt_blob=RECEIPT,sandbox_evidence_files=len(rec['files']),deterministic_files=len(a),normal_optimized_sandbox_equal=True,timing_equality_claimed=False,result_sha256=h((normal/'result.json').read_bytes()),full_integration=False,production_authority=False,lean_executed=False)
    (out/'independent-comparison.json').write_text(json.dumps(summary,sort_keys=True,indent=2)+'\n')
    print(json.dumps(summary,sort_keys=True))
if __name__=='__main__':
    if sys.argv[1]=='verify':print('PASS retained Sandbox receipt and all 75 evidence file hashes',verify_prior()['tested_head'])
    elif sys.argv[1]=='compare':compare(*map(Path,sys.argv[2:]))
    else:raise ValueError('unknown_command')

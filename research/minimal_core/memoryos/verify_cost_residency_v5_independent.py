"""Independent Adaptive v5 rerun, including non-dominance and cost objections."""
import json,shutil,sys
from pathlib import Path
from .inputs import HERE,blob,h,need
from . import verify_cost_residency_v5 as v5
PRE=HERE/'evidence/adaptive-v5'
RECEIPT='1b680ef29a050473c1f2e0093ace22dc62e593ce'
RESULT='f8e52507c8567f1986796adb15d88dc21214a730b4025a6234038a583910aaa7'
CANDIDATE='923d1c4a8dfc0bf9523d70c6ed8a22dd9c3ef053'
def inventory(p):
    return {str(x.relative_to(p)):h(x.read_bytes()) for x in sorted(p.rglob('*')) if x.is_file()}
def load(p):return json.loads(p.read_bytes())
def deterministic(p):
    return {k:v for k,v in inventory(p).items() if Path(k).name not in ('timing.json','receipt.json') and not k.startswith('optimized-timings/')}
def verify_prior():
    v5.verify_prior()
    need(blob(PRE/'receipt.json')==RECEIPT,'sandbox_receipt_blob')
    rec=load(PRE/'receipt.json')
    need(rec['tested_head']==CANDIDATE and rec['run_id']=='47769105484','sandbox_identity')
    need(rec['normal_optimized_deterministic_equal'] is True and rec['timing_equality_claimed'] is False,'sandbox_timing_boundary')
    actual=inventory(PRE);actual.pop('receipt.json')
    need(actual==rec['files'] and len(actual)==55 and actual['result.json']==RESULT,'sandbox_all_evidence_bytes')
    return rec
def compare(normal,optimized,out):
    rec=verify_prior()
    a,z=deterministic(normal),deterministic(optimized)
    need(a==z==deterministic(PRE),'independent_deterministic_evidence')
    result=load(normal/'result.json')
    need(result['status']=='SCOPED_ADAPTIVE_V5_COST_PASS','independent_status')
    need(len(result['worker_plans'])==10 and all(x['actual_restores']=={'history_restores':0,'trace_restores':0} for x in result['worker_plans']),'independent_worker_counts')
    need(len(result['rejected_faults'])==23 and result['worker_pairs']==8 and len(result['profile_comparisons'])==25,'independent_coverage')
    need(result['full_integration'] is False and result['production_authority'] is False and result['lean_executed'] is False,'authority_boundary')
    cert=result['certification']
    need(cert['roots']==25 and cert['observed_events']==654 and cert['observed_templates']==118,'independent_trace')
    rows=result['profile_comparisons']
    profiles={'default','short_memory','reuse','search_expensive','zero_capacity'}
    need({(x['roots'],x['profile']) for x in rows}=={(n,p) for n in (0,3,15,17,25) for p in profiles},'profile_cross_product')
    objections=[];default_deltas=[]
    for x in rows:
        p=x['plan'];q=p['profile'];old,new=x['v4_heldout'],x['v5_heldout']
        need(x['exact_root_bytes'] is True and new['peak_resident_bytes']<=q['capacity'],'exact_root_and_budget')
        need(p['planning_cost']==q['planning']*p['planning_proxy_units'] and p['total_modeled_cost']==p['workload_cost']+p['planning_cost'],'cost_arithmetic')
        need(p['workload_cost']<=p['cold_workload_cost'],'workload_no_worse_than_cold')
        if p['total_modeled_cost']>p['cold_workload_cost']:
            objections.append(dict(roots=x['roots'],profile=x['profile'],total=p['total_modeled_cost'],cold=p['cold_workload_cost'],excess=p['total_modeled_cost']-p['cold_workload_cost'],comparison='cold_workload_without_planning_not_equal_total_baseline'))
        if x['roots'] and x['profile']=='search_expensive':
            need(p['examined']==1 and len(p['skipped'])==8 and x['budget']==0,'expensive_search_stop')
        if x['profile']=='default':
            default_deltas.append(dict(roots=x['roots'],decode_calls=new['template_decodes']-old['template_decodes'],decode_bytes=new['decoded_template_bytes']-old['decoded_template_bytes'],peak_payload=new['peak_resident_bytes']-old['peak_resident_bytes'],configuration_checks=new['configuration_size_checks']-old['configuration_size_checks']))
    need(len(objections)==12,'retained_cost_objections')
    full=next(x for x in default_deltas if x['roots']==25)
    need(full==dict(roots=25,decode_calls=40,decode_bytes=-78657,peak_payload=-9,configuration_checks=-12),'retained_tradeoff')
    need(result['recovery']['exact_prior_observations'] is True and result['recovery']['old_term_refused'] is True,'recovery')
    need(not out.exists(),'independent_evidence_already_exists')
    shutil.copytree(normal,out)
    for x in optimized.rglob('timing.json'):
        p=out/'optimized-timings'/x.relative_to(optimized);p.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(x,p)
    (out/'cost-objections.json').write_text(json.dumps(dict(default_heldout_deltas=default_deltas,total_exceeds_cold_workload=objections,scope='modeled comparisons, not calibrated timing; baseline excludes its own planning; no universal improvement',authority=False),sort_keys=True,indent=2)+'\n')
    summary=dict(status='SCOPED_ADAPTIVE_V5_INDEPENDENT_PASS',sandbox_head=CANDIDATE,sandbox_receipt_blob=RECEIPT,sandbox_evidence_files=len(rec['files']),deterministic_files=len(a),normal_optimized_sandbox_equal=True,timing_equality_claimed=False,result_sha256=h((normal/'result.json').read_bytes()),retained_cost_objections=len(objections),full_integration=False,production_authority=False,lean_executed=False)
    (out/'independent-comparison.json').write_text(json.dumps(summary,sort_keys=True,indent=2)+'\n')
    print(json.dumps(summary,sort_keys=True))
if __name__=='__main__':
    if sys.argv[1]=='verify':print('PASS retained Sandbox receipt and all 55 evidence file hashes',verify_prior()['tested_head'])
    elif sys.argv[1]=='compare':compare(*map(Path,sys.argv[2:]))
    else:raise ValueError('unknown_command')

"""Independent v9 R1 fixed full-stage frontier and native comparison.

Previous local recovery receipts are retained and reconciled separately:
historical exact reconstruction is not current availability or full replay.
"""
import json,shutil,sys
from pathlib import Path
from collections import Counter
from hashlib import sha256,sha1
from . import verify_reassembly_v9 as v9
f=v9.f
PRE=f.CORE/'evidence/integration/reassembly-v9-r1'
RECEIPT='e0c3f501b7319fa6bbf0a3b06e6ce8387e677cfc'
RESULT='7b65583f175ae7ddef6b90633a579116a1f230683ffcaec383eccf4917c2655d'
CANDIDATE='9adc696bfab8f60552697c45f76f3e5b32a2be09'
TIMINGS=('timing.json','reuse-timing.json')
CAP=f.CORE/'recovery_capsules/20261207_restart_v1'
LOCAL_PIN='003db35074e0d769fb488e20428202c07d45176f'
RESTART_PIN='4dc49808cccd1003e7abf773203283081aa75c15'
def read(p):return json.loads(p.read_bytes())
def inventory(p):
    return {str(x.relative_to(p)):f.h(x.read_bytes()) for x in sorted(p.rglob('*')) if x.is_file()}
def deterministic(p):
    return {k:v for k,v in inventory(p).items() if Path(k).name not in (*TIMINGS,'receipt.json') and not k.startswith('optimized-timings/')}
def recovery_history():
    f.need(f.blob(CAP/'prior_local_recovery_receipt.json')==LOCAL_PIN and f.blob(CAP/'restart_manifest.json')==RESTART_PIN,'prior_recovery_identity')
    old=read(CAP/'prior_local_recovery_receipt.json');restart=read(CAP/'restart_manifest.json')
    f.need(old['status']=='LOCAL_EXACT_DATA_RECOVERY_PARTIAL_NOT_INTEGRATION' and old['new_ci'] is False and old['new_github_commit'] is False and old['lean_executed'] is False,'historical_local_scope')
    f.need([x['stage'] for x in restart['stage_obligations']]==list(range(1,57)) and all(x['allow_omit'] is False for x in restart['stage_obligations']),'restart_scope')
    entries=old['entries'];want=restart['expected_recovered_outputs']
    f.need(len(entries)==len(want)==4,'recovery_entry_count')
    expected={
      27:('context_image.json',580555,'0c96c904ad2a7a0331445f23bc3527c10fa4109ce410fdd3e734eb25a452e7dd','b68934a83ecb2624f6f2a6b400d3c872c6be58cf'),
      29:('r29_segments.jsonl',528143,'15677f5cc35e6c870a2678d93c48b9aa5d2292731b4c47975f6f0b809fda6d13','851242657ac241657e3b3796bbb2d33089a56435'),
      30:('shared_atlas.json',404097,'5eae70f36d48b587fb386536a4ea0b3542a7ca4f683fa643550d1839a826f7ae','1fc1e1e8d1514f028d6da3a190f4c786d5468ac6'),
      26:('r26_131_values_candidate.json',76265,'315525aec3b44572507ad4d79f17735b9a38b1862ebff7d52a95563c5b0bbf5b','4bf47173378af5e52be719317b11afbf8cf352d0')}
    f.need(set(x['stage'] for x in entries)==set(expected),'recovery_stages')
    retained=f.tree_map(f.BASE,'research/minimal_core')
    result=[]
    for x in entries:
        n=x['stage'];name,size,digest,oid=expected[n];exact=n!=26
        f.need((x['path'],x['bytes'],x['sha256'],x['git_blob'],x['exact_original_hash_match'])==(name,size,digest,oid,exact),'historical_recovery_entry')
        w=next(y for y in want if y['stage']==n)
        f.need((w['path'],w['bytes'],w['sha256'],w['blob'],w['exact_original'])==(name,size,digest,oid,exact),'restart_expected_output')
        paths=sorted(p for p,(_,b) in retained.items() if b==oid)
        for p in paths:f.need(f.h((f.REPO/p).read_bytes())==digest,'retained_recovery_bytes')
        result.append(dict(stage=n,name=name,bytes=size,sha256=digest,blob=oid,historical_exact_output=exact,pinned_parent_paths=paths,current_parent_bytes_available=bool(paths),full_original_run_certified=False,authority=False))
    f.need(old['production_authority'] is False and restart['full_reassembly'] is False,'recovery_boundary')
    return dict(status='HOLD_ORIGINAL_FULL_REPLAY',prior_local_receipt_blob=LOCAL_PIN,restart_manifest_blob=RESTART_PIN,entries=result,prior_remaining=old['remaining'],all_stage_obligations=56,production_authority=False,full_integration=False,scope='historical local recovery record versus fixed parent Git bytes; no claim of regenerated output or current blob availability outside this tree')
def verify_prior():
    v9.verify()
    f.need(f.blob(PRE/'receipt.json')==RECEIPT,'v9_sandbox_receipt_blob')
    rec=read(PRE/'receipt.json')
    f.need(rec['tested_head']==CANDIDATE and rec['run_id']=='47789687765','v9_sandbox_identity')
    f.need(rec['normal_optimized_deterministic_equal'] is True and rec['timing_equality_claimed'] is False,'timing_boundary')
    actual=inventory(PRE);actual.pop('receipt.json')
    f.need(actual==rec['files'] and len(actual)==33 and actual['result.json']==RESULT,'v9_complete_evidence')
    f.need(len(deterministic(PRE))==31,'v9_deterministic_inventory')
    recovery_history()
    return rec
def compare(normal,optimized,out):
    rec=verify_prior();a,z=deterministic(normal),deterministic(optimized)
    f.need(a==z==deterministic(PRE),'independent_deterministic_evidence')
    r=read(normal/'result.json');frontier=read(normal/'frontier.json')
    f.need(r['status']=='SCOPED_REASSEMBLY_V9_FRONTIER_PASS' and r['main_integration']=='HOLD','v9_status')
    f.need(frontier==v9.verify(),'frontier_byte_recheck')
    f.need(r['stages']==56 and r['source_inventory']==344 and r['workflow_inventory']==82 and r['retained_parent_files']==2541 and r['frontier_refusals']==8 and r['original_obstructions']==11,'stage_obligations')
    f.need(r['r16_units']==55 and r['r16_cases']==104 and r['r17_historical_units']==17 and r['r17_historical_cases']==35 and r['r17_successor_probes']==31,'historical_coverage')
    f.need(r['native_constructor_cases']==24 and r['native_constructor_results_equal'] is True and r['native_constructor_differences']==[] and r['loaded_runtime_differences']==[],'native_comparison')
    f.need(frontier['original_runtime_files']==2099 and frontier['main_runtime_files']==2100 and len(frontier['runtime_delta']['added'])==1 and not frontier['runtime_delta']['changed'] and not frontier['runtime_delta']['removed'],'fixed_runtime_delta')
    f.need(r['main_v01_units']==13 and r['main_v01_native_counts']==dict(DecisionOS=9,PlanOS=7,ActOS=6,ObserveOS=6,VerifyOS=5,LearnOS=5),'main_v01_coverage')
    e16,e17=read(v9.R16_E),read(v9.R17_E)
    for p in (normal,optimized):
        for d,e,names in [('r16',e16,('lifecycle.json','generation-compat.jsonl','native-compat.jsonl','typed-cases.jsonl','reconciliation.json')),('r17',e17,('historical-r9.jsonl','partial-cases.jsonl','reconciliation.json'))]:
            for n in names:f.need(f.h((p/d/n).read_bytes())==e['artifact']['member_sha256'][n],'historical_member:'+d+'/'+n)
        old=read(p/'historical-native.json');now=read(p/'main-native.json')
        f.need(old['commit']==f.HIST and now['commit']==f.MAIN and old['tree']==f.HIST_TREE and now['tree']==f.MAIN_TREE,'native_identity')
        f.need(len(old['results'])==len(now['results'])==24 and old['results']==now['results'] and old['loaded_runtime_blobs']==now['loaded_runtime_blobs'] and len(old['loaded_runtime_blobs'])==78,'native_exact')
        f.need(all(x['authority_granted'] is False and x['admission_status']=='NO_DATA' for x in old['results']),'no_admission')
    f.need(all(r[k] is False for k in ('full_integration','production_authority','execution_permission','operational_successor_authorized','lean_executed')),'scope_boundary')
    f.need(not out.exists(),'independent_evidence_exists')
    shutil.copytree(normal,out)
    for x in optimized.rglob('*.json'):
        if x.name in TIMINGS:
            dest=out/'optimized-timings'/x.relative_to(optimized);dest.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(x,dest)
    history=recovery_history()
    f.write(out/'past-recovery-reconciliation.json',history)
    summary=dict(status='SCOPED_REASSEMBLY_V9_R1_INDEPENDENT_PASS',sandbox_head=CANDIDATE,sandbox_receipt_blob=RECEIPT,sandbox_evidence_files=len(rec['files']),deterministic_files=len(a),normal_optimized_sandbox_equal=True,timing_equality_claimed=False,result_sha256=f.h((normal/'result.json').read_bytes()),stages=56,retained_parent_files=2541,original_files=344,workflows=82,original_obstructions=11,r16_units=55,r16_cases=104,r17_historical_units=17,r17_historical_cases=35,r17_successor_probes=31,native_constructor_cases=24,native_constructor_results_equal=True,loaded_runtime_blobs_equal=78,main_v01_units=13,historical_local_exact_outputs=3,historical_local_nonoriginal_candidates=1,current_parent_recovered_output_count=sum(x['current_parent_bytes_available'] for x in history['entries']),full_integration=False,production_authority=False,execution_permission=False,lean_executed=False)
    (out/'independent-comparison.json').write_text(json.dumps(summary,sort_keys=True,indent=2)+'\n')
    print(json.dumps(summary,sort_keys=True))
if __name__=='__main__':
    if sys.argv[1]=='verify':print('PASS all 33 v9 evidence hashes, retained stage inventory and prior local recovery identities',verify_prior()['tested_head'])
    elif sys.argv[1]=='compare':compare(*map(Path,sys.argv[2:]))
    else:raise ValueError('unknown_command')

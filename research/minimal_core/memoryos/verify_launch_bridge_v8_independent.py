"""Independent v8 R1 reproduction of scoped R53-R56 shadow comparisons.

The retained historical launch identities remain comparison fixtures, never
operational authorization of the alternative implementation.
"""
import json,shutil,sys
from collections import Counter
from pathlib import Path
from .inputs import HERE,h,blob,need
from . import verify_launch_bridge_v8 as v8
PRE=HERE/'evidence/adaptive-v8-r1'
RECEIPT='cc3138d68b705efeda5a1fe88f35e95c6a80200a'
RESULT='aa6970ed2c1cd8efd93add4286402044ed58886b31865bb9d300c79340a33703'
CANDIDATE='a4954707154b80f74fadd3bcda6c34063e4fa402'
TIMINGS=('timing.json','reuse-timing.json')
def load(p):return json.loads(p.read_bytes())
def inventory(p):
    return {str(x.relative_to(p)):h(x.read_bytes()) for x in sorted(p.rglob('*')) if x.is_file()}
def deterministic(p):
    return {k:v for k,v in inventory(p).items() if Path(k).name not in (*TIMINGS,'receipt.json') and not k.startswith('optimized-timings/')}
def verify_prior():
    v8.verify_prior()
    need(blob(PRE/'receipt.json')==RECEIPT,'v8_sandbox_receipt_blob')
    rec=load(PRE/'receipt.json')
    need(rec['tested_head']==CANDIDATE and rec['run_id']=='47777240339','v8_sandbox_identity')
    need(rec['normal_optimized_deterministic_equal'] is True and rec['timing_equality_claimed'] is False,'timing_boundary')
    actual=inventory(PRE);actual.pop('receipt.json')
    need(actual==rec['files'] and len(actual)==277 and actual['result.json']==RESULT,'v8_complete_evidence')
    need(len(deterministic(PRE))==197,'v8_deterministic_inventory')
    return rec
def compare(normal,optimized,out):
    rec=verify_prior()
    a,z=deterministic(normal),deterministic(optimized)
    need(a==z==deterministic(PRE),'independent_deterministic_evidence')
    r=load(normal/'result.json')
    need(r['status']=='SCOPED_ADAPTIVE_V8_R53_R56_SHADOW_PASS','v8_status')
    need(r['parent_v7_result']==v8.V7_RESULT and r['retained_cost_objections']==12,'parent_obligations')
    need(r['source_pins']==v8.bridge.verify_sources() and r['bridge_blob']==blob(Path(v8.bridge.__file__)),'bridge_source_identity')
    need(r['historical']==r['shadow'] and [x['stage'] for x in r['historical']]==[53,54,55,56],'historical_shadow_exact')
    need([x['checks'] for x in r['historical']]==[12,9,8,10] and [x['refusals'] for x in r['historical']]==[29,27,27,24],'historical_check_inventory')
    need([len(x['replay_files']) for x in r['historical']]==[5,3,3,3],'ordinary_replay_inventory')
    need(len(r['r52_members'])==5,'r52_member_inventory')
    for root in (normal,optimized):
        for x in r['historical']:
            stage=x['stage'];history=root/'recovered'/f'r{stage}';shadow=root/'shadow'/f'r{stage}'
            expected=v8.receipt(stage)['result']['result_sha256']
            need(h((history/'result.json').read_bytes())==h((shadow/'result.json').read_bytes())==expected==x['result_sha256'],'historical_oracle_exact')
            need(v8.replay_hashes(stage,history/'replay')==v8.replay_hashes(stage,shadow/'replay')==x['replay_files'],'historical_members_exact')
    launches=r['actual_launches']
    need(len(launches)==40 and len({(x['stage'],x['diagnostic']) for x in launches})==40,'unique_actual_launches')
    need(Counter(x['stage'] for x in launches)==Counter({53:12,54:8,55:8,56:12}),'launch_coverage')
    need(Counter(x['route'] for x in launches)==Counter(atlas_reuse=16,empty_dormant=24),'activity_coverage')
    for root in (normal,optimized):
        observed=[]
        for stage in (53,54,55,56):
            observed.extend(v8.verify_launches(stage,root/'shadow'/f'r{stage}'/'replay',root/'diagnostics'/f'r{stage}'))
        need(observed==launches,'actual_diagnostic_recheck')
    need(all(x['stopped'] is True and x['authority'] is False for x in launches),'actual_stop_and_authority')
    need(all(r[k] is False for k in ('operational_successor_authorized','actual_inflight_death_recovered','global_old_route_revocation','full_integration','production_authority','execution_permission','lean_executed')),'retained_boundary')
    need(all(r[k] is True for k in ('fixture_substitution','pending_request_recovery_blocked','raw_host_obstruction')),'retained_obstruction')
    need(not out.exists(),'independent_evidence_exists')
    shutil.copytree(normal,out)
    for x in optimized.rglob('*.json'):
        if x.name in TIMINGS:
            dest=out/'optimized-timings'/x.relative_to(optimized);dest.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(x,dest)
    summary=dict(status='SCOPED_ADAPTIVE_V8_R1_INDEPENDENT_PASS',sandbox_head=CANDIDATE,sandbox_receipt_blob=RECEIPT,sandbox_evidence_files=len(rec['files']),deterministic_files=len(a),normal_optimized_sandbox_equal=True,timing_equality_claimed=False,result_sha256=h((normal/'result.json').read_bytes()),historical_stages=4,historical_checks=39,historical_refusals=107,ordinary_replay_members=14,actual_launches=40,worker_routes=dict(Counter(x['route'] for x in launches)),retained_cost_objections=12,fixture_substitution=True,operational_successor_authorized=False,actual_inflight_death_recovered=False,pending_request_recovery_blocked=True,raw_host_obstruction=True,global_old_route_revocation=False,full_integration=False,production_authority=False,execution_permission=False,lean_executed=False)
    (out/'independent-comparison.json').write_text(json.dumps(summary,sort_keys=True,indent=2)+'\n')
    print(json.dumps(summary,sort_keys=True))
if __name__=='__main__':
    if sys.argv[1]=='verify':print('PASS all 277 v8 evidence hashes and retained predecessor identities',verify_prior()['tested_head'])
    elif sys.argv[1]=='compare':compare(*map(Path,sys.argv[2:]))
    else:raise ValueError('unknown_command')

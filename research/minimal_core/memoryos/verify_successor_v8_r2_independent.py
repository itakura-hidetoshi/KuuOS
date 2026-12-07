"""Independent v8 R2 generation-7 fixture and profile certification.
The new profile is distinct; the fresh local R37 transfer is not operational
authorization or an old live credential continuation.
"""
import json,shutil,sys
from collections import Counter
from pathlib import Path
from .inputs import HERE,h,blob,seal,need
from . import verify_successor_v8_r2 as r2
PRE=HERE/'evidence/adaptive-v8-r2'
RECEIPT='5b5d6828fe06ff5718f463be8591f2c19c09951f'
RESULT='45fa260b161be13adaf0a6fab6a26766d238635f6909877f3e784f2e59c3b6ac'
CANDIDATE='6f556900dff742ecad1bebb4d9df5670b4a4bcfb'
PROFILE='23cee19a77ce9f26fef8360d6c48fa03f94faeed19a56e3af6170d12be742b4b'
GRAVE='056a6738070568230243f3ec2189f5b42c8c6e6c90d7b2daee801c50e69b24d2'
TERM='ee970dda2f600923cbbd9540cd4a563220b0036b7cff9fb434f4e97fa8d90dea'
TIMINGS=('timing.json','reuse-timing.json')
def load(p):return json.loads(p.read_bytes())
def inventory(p):
    return {str(x.relative_to(p)):h(x.read_bytes()) for x in sorted(p.rglob('*')) if x.is_file()}
def deterministic(p):
    return {k:v for k,v in inventory(p).items() if Path(k).name not in (*TIMINGS,'receipt.json') and not k.startswith('optimized-timings/')}
def verify_prior():
    r2.verify_prior()
    need(blob(PRE/'receipt.json')==RECEIPT,'r2_sandbox_receipt_blob')
    rec=load(PRE/'receipt.json')
    need(rec['tested_head']==CANDIDATE and rec['run_id']=='47782880340','r2_sandbox_identity')
    need(rec['normal_optimized_deterministic_equal'] is True and rec['timing_equality_claimed'] is False,'timing_boundary')
    actual=inventory(PRE);actual.pop('receipt.json')
    need(actual==rec['files'] and len(actual)==104 and actual['result.json']==RESULT,'r2_complete_evidence')
    need(len(deterministic(PRE))==72,'r2_deterministic_inventory')
    return rec
def compare(normal,optimized,out):
    rec=verify_prior()
    a,z=deterministic(normal),deterministic(optimized)
    need(a==z==deterministic(PRE),'independent_deterministic_evidence')
    r=load(normal/'result.json')
    need(r['status']=='SCOPED_ADAPTIVE_V8_R2_NEW_PROFILE_PASS' and r['prior_r1_result']==r2.R1_RESULT,'r2_status')
    need(len(r['checks'])==len(set(r['checks']))==16 and len(r['refusals'])==len(set(r['refusals']))==41,'check_inventory')
    need(r['profile']==r2.sp.identity(r2.MANIFEST_PIN) and r['profile']['sha256']==PROFILE and r['manifest_blob']==r2.MANIFEST_PIN,'profile_identity')
    need(r['lifecycle_generation']==7 and r['grave_tip']==GRAVE and r['transfer_tip']==TERM and r['inherited_retired']==16 and r['newly_retired']==1,'lifecycle_identity')
    need(all(r[k] is True for k in ('old_credential_revoked','raw_host_obstruction','fixture_only')),'fixture_obstruction')
    need(r['retained_cost_objections']==12,'cost_objections')
    need(all(r[k] is False for k in ('fixture_substitution_of_old_profile','operational_successor_authorized','r55_r56_new_profile_connected','actual_inflight_death_recovered','global_old_route_revocation','full_integration','production_authority','execution_permission','lean_executed')),'authority_boundary')
    for folder in (normal,optimized):
        profile=load(folder/'profile.json');basis=load(folder/'basis.json');mem=load(folder/'memorial.json');meta=load(folder/'archive-identity.json')
        journal=(folder/'journal.jsonl').read_bytes()
        need(profile==r['profile'] and basis['successor_entries']==[profile] and mem['generation']==7,'profile_basis')
        need(meta['terminal_tip']==GRAVE and meta['basis_sha256']==h(r2.core.seal(basis)) and meta['archive_sha256']==h(journal) and meta['rows']==len(journal.splitlines())==10,'archive_identity')
        archive=dict(mode='new',basis=basis,policy=meta['policy'],keyprefix=meta['keyprefix'],raw=journal,tip=meta['terminal_tip'],memorial=mem,archive_sha256=meta['archive_sha256'],rows=meta['rows'])
        replay=r2.r22.restore(archive)
        need(replay['state']['phase']=='GRAVE' and replay['state']['memorial']==mem and replay['admission_allowed'] is False,'actual_read_only_replay')
        need(mem['ancestor_memorial']==basis['ancestor_memorial'] and mem['prior_retired']==basis['prior_retired'] and len(mem['prior_retired'])==16 and mem['retired']==basis['old_targets'] and len(mem['retired'])==1,'retirement_lineage')
        need(mem['non_resurrection'] is True and mem['read_only'] is True and mem['old_authority_transferred'] is False and mem['repository_deleted'] is False,'retirement_boundary')
        transfer=load(folder/'transfer.json')
        need(len(transfer)==2 and h(seal(transfer[0]))==r['old_fixture_term']==transfer[1]['parent'] and h(seal(transfer[1]))==TERM,'transfer_chain')
        need(transfer[1]['new']==r2.sp.transfer_name(profile,GRAVE,transfer[1]['parent'],transfer[1]['state']) and transfer[0]['state']==transfer[1]['state'],'transfer_profile_binding')
        c=load(folder/'comparisons.json')
        need(c['baseline']==c['diagnostic']==c['credentialed'] and len(c['baseline'])==8 and c['raw_host']==c['leased']==c['baseline'][-1],'comparison_identity')
        rows=r['actual_workers'];need(len(rows)==16 and len({x['worker'] for x in rows})==16,'worker_inventory')
        need(Counter(x['route'] for x in rows)==Counter(atlas_reuse=8,empty_dormant=8),'worker_routes')
        for x,want in zip(rows,c['baseline']*2,strict=True):
            d=folder/'workers'/x['worker']
            boot,stop,plan,route=[load(d/n) for n in ('boot.json','stop.json','cost-planning.json','hierarchy.json')]
            need(boot['ready_sha256']==stop['ready_sha256']==x['ready_sha256']==want['ready_sha256'] and x['read_sha256']==want['read_sha256'],'worker_ready_read')
            need(len(boot['selection']['accepted'])==x['roots']==want['allowed'] and plan['choice']==boot['selection']['choice'],'worker_choice')
            need(route['route']==x['route'] and route['actual_calls']==x['actual_calls'] and route['after_planning']=={'trace_payload_bytes':0,'atlas_payload_bytes':0},'worker_dormancy')
            need(all(v['authority'] is False for v in (x,boot,stop,plan,route)),'worker_authority')
    need(not out.exists(),'independent_evidence_exists')
    shutil.copytree(normal,out)
    for x in optimized.rglob('*.json'):
        if x.name in TIMINGS:
            dest=out/'optimized-timings'/x.relative_to(optimized);dest.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(x,dest)
    summary=dict(status='SCOPED_ADAPTIVE_V8_R2_INDEPENDENT_PASS',sandbox_head=CANDIDATE,sandbox_receipt_blob=RECEIPT,sandbox_evidence_files=len(rec['files']),deterministic_files=len(a),normal_optimized_sandbox_equal=True,timing_equality_claimed=False,result_sha256=h((normal/'result.json').read_bytes()),checks=16,refusals=41,actual_workers=16,lifecycle_generation=7,profile_sha256=PROFILE,grave_tip=GRAVE,transfer_tip=TERM,inherited_retired=16,newly_retired=1,retained_cost_objections=12,old_credential_revoked=True,raw_host_obstruction=True,fixture_only=True,operational_successor_authorized=False,r55_r56_new_profile_connected=False,actual_inflight_death_recovered=False,global_old_route_revocation=False,full_integration=False,production_authority=False,execution_permission=False,lean_executed=False)
    (out/'independent-comparison.json').write_text(json.dumps(summary,sort_keys=True,indent=2)+'\n')
    print(json.dumps(summary,sort_keys=True))
if __name__=='__main__':
    if sys.argv[1]=='verify':print('PASS all 104 R2 evidence hashes and retained R1 independent identities',verify_prior()['tested_head'])
    elif sys.argv[1]=='compare':compare(*map(Path,sys.argv[2:]))
    else:raise ValueError('unknown_command')

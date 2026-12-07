"""Adaptive v8 R1: recover ordinary R53-R56 evidence and scoped v7 bridge.

All original source and receipts stay immutable. Original execution is
replayed before testing the alternate worker. The comparison is not a new
GRAVE, credential issuance, or operational successor authorization.
"""
import json,sys,tempfile
from pathlib import Path
from collections import Counter
from .inputs import HERE,CORE,h,blob,seal,need
from . import verify_hierarchical_v7_independent as v7i,verify_selective as v1
from . import launch_bridge as bridge

PRE=HERE/'evidence/adaptive-v7-independent'
V7_RECEIPT='01d971f88b18bd30cd76986ebee501625823430f'
V7_RESULT='023aacf76481dd70dc6fa058fae6edeb0f33a9e5d68b71786c8b9188e261e6a7'
RECEIPTS={
    52:('independent-ci-47637699199-job-146044597961.json','e71e3d7873aa6cc31684911859d40a1fa6f3b9c3'),
    53:('independent-ci-47640625301-job-146053945402.json','7324355835e8c640d355ca4dc56c6b8cd195760d'),
    54:('independent-ci-47644723543-job-146066898071.json','0c5dcc7000bd64cc9f673d81b492546d124eaffc'),
    55:('independent-ci-47646779896-job-146073446111.json','147039fbdc17dded038626381d5d05ef29b6a8b8'),
    56:('independent-ci-47647971380-job-146077215617.json','93a844d43c00be3398c7482a2628a85c7446d9ad'),
}
def read(p):return json.loads(Path(p).read_bytes())
def raw(v):return seal(v)+b'\n'
def write(p,v):Path(p).write_bytes(raw(v))
def receipt(stage):
    name,pin=RECEIPTS[stage];p=CORE/'evidence'/f'r{stage}'/name
    need(blob(p)==pin,'historical_receipt:'+str(stage))
    v=read(p)
    need(v['status']==f'R{stage}_INDEPENDENT_MATCH_SCOPED_ONLY' and v['independent']['conclusion']=='success','historical_receipt_status')
    return v
def replay_hashes(stage,directory):
    e=receipt(stage);members=e['independent']['artifact']['members']
    expected={k[len('normal-replay/'):]:v for k,v in members.items() if k.startswith('normal-replay/')}
    d=Path(directory)
    actual={str(x.relative_to(d)):h(x.read_bytes()) for x in d.rglob('*') if x.is_file()}
    need(actual==expected,'historical_replay_members:'+str(stage))
    return actual
def verify_prior():
    v7i.verify_prior()
    need(blob(PRE/'receipt.json')==V7_RECEIPT,'v7_independent_receipt')
    rec=read(PRE/'receipt.json')
    need(rec['tested_head']=='29827bb9313d813fc5c5ce0f2fcc99ba0f23f0c0' and rec['status']=='SCOPED_ADAPTIVE_V7_INDEPENDENT_PASS','v7_independent_identity')
    actual={str(x.relative_to(PRE)):h(x.read_bytes()) for x in PRE.rglob('*') if x.is_file() and x.name!='receipt.json'}
    need(actual==rec['files'] and len(actual)==158 and actual['result.json']==V7_RESULT,'v7_independent_bytes')
    need(rec['retained_cost_objections']==12,'retained_v5_objections')
    bridge.verify_sources()
    for n in RECEIPTS:receipt(n)
    return rec

def run_stage(stage,inputs,out,diagnostic=None):
    out.mkdir(parents=True,exist_ok=False)
    replay=out/'replay'
    result=bridge.run_stage(stage,(*inputs,replay),diagnostic)
    rec=receipt(stage);expected=rec['result']['result_sha256']
    payload=raw(result)
    need(h(payload)==expected,'historical_result:'+str(stage))
    (out/'result.json').write_bytes(payload)
    members=replay_hashes(stage,replay)
    need(result['production_authority'] is False and result['execution_permission'] is False and result['global_old_route_revocation'] is False and result['lean_executed'] is False,'historical_authority_boundary')
    print('PASS historical oracle',stage,expected,len(members),'alternate' if diagnostic is not None else 'original',flush=True)
    return dict(stage=stage,result_sha256=expected,replay_files=members,checks=len(result['checks']),refusals=len(result['rejections']))

def expected_launches(stage,output,diagnostic):
    if stage==53:
        c=read(output/'comparison.json')
        return [(diagnostic,c['post_close']+c['post_grave'])]
    if stage==54:return [(diagnostic,read(output/'comparisons.json'))]
    if stage==55:return [(diagnostic,read(output/'consumer.json')['actual'])]
    c=read(output/'comparisons.json');obs=read(output/'observations.json')
    return [(diagnostic/z['transcript_tip'],c[name]) for z,name in zip(obs['ready'],('first','before_death','recovered'),strict=True)]

def verify_launches(stage,output,diagnostic):
    observed=[]
    groups=expected_launches(stage,output,diagnostic)
    if stage==56:
        need({p.name for p in diagnostic.iterdir()}=={p.name for p,_ in groups},'generation_diagnostic_inventory')
    for directory,expected in groups:
        dirs=sorted(directory.iterdir())
        need(len(dirs)==len(expected) and [d.name for d in dirs]==[f'{i:03d}' for i in range(1,len(expected)+1)],'actual_launch_inventory')
        for d,want in zip(dirs,expected,strict=True):
            need({x.name for x in d.iterdir()}=={'boot.json','cost-planning.json','hierarchy.json','stop.json','timing.json'},'actual_diagnostic_inventory')
            boot,plan,route,stop=[read(d/name) for name in ('boot.json','cost-planning.json','hierarchy.json','stop.json')]
            n=want['allowed'];need(n in (0,25),'historical_scope')
            need(want['stopped'] and boot['ready_sha256']==stop['ready_sha256']==want['ready_sha256'],'actual_worker_ready_stop')
            need(boot['representation']==stop['representation']=='indexed' and boot['authority'] is False and stop['authority'] is False,'actual_representation')
            sel=boot['selection'];need(len(sel['accepted'])==n and sel['legacy_archive_collected'] and sel['cache_authority'] is False,'actual_adoption')
            need(plan['choice']==sel['choice'] and plan['actual_restores']=={'history_restores':0,'trace_restores':0} and plan['authority'] is False,'actual_plan')
            need(route['route']==('atlas_reuse' if n else 'empty_dormant') and route['roots']==n,'actual_route')
            need(route['actual_calls']==dict(trace_opens=int(bool(n)),atlas_opens=int(bool(n)),fresh_calls=0),'actual_layer_calls')
            need(route['after_planning']=={'trace_payload_bytes':0,'atlas_payload_bytes':0} and route['authority'] is False,'actual_layer_retirement')
            need(stop['stats']['resident_bytes']<=sel['choice']['budget'],'resident_bound')
            if not n:need(stop['stats']['resident_bytes']==0 and stop['read_work']['root_requests']==0,'empty_worker')
            observed.append(dict(stage=stage,diagnostic=str(d.relative_to(diagnostic)),mode=want['mode'],incarnation=want['incarnation'],roots=n,route=route['route'],actual_calls=route['actual_calls'],ready_sha256=want['ready_sha256'],read_sha256=want['read_sha256'],stopped=True,authority=False))
    return observed

def run(out):
    out=Path(out);out.mkdir(parents=True,exist_ok=False);verify_prior()
    repo=HERE.parents[2];b,pin,pins,inv=v1.inputs()
    r21=HERE/'data/r21';r42=HERE/'data/r42/normal-archive'
    r52=HERE/'evidence/adaptive-v2/r52-replay'
    previous=replay_hashes(52,r52);need(len(previous)==5,'r52_members')
    recovered=out/'recovered';shadow=out/'shadow';diagnostics=out/'diagnostics'
    for p in (recovered,shadow,diagnostics):p.mkdir()
    historical=[];connected=[];launches=[]
    with tempfile.TemporaryDirectory(prefix='adaptive-v8-r23-') as tmp:
        r23=v1.make_directory(Path(tmp)/'r23',b,pin,pins,inv)
        args=(repo,r21,r23,r42,r52)
        for stage in (53,54,55,56):
            root=recovered/f'r{stage}'
            historical.append(run_stage(stage,args,root))
            # Inputs to the next stage are the actual replayed original
            # bytes, checked against the historical independent receipt.
            args=(*args,root/'replay')
        args=(repo,r21,r23,r42,r52)
        for stage in (53,54,55,56):
            root=shadow/f'r{stage}';diag=diagnostics/f'r{stage}'
            connected.append(run_stage(stage,args,root,diag))
            need((root/'result.json').read_bytes()==(recovered/f'r{stage}'/'result.json').read_bytes(),'shadow_result_exact')
            need(replay_hashes(stage,root/'replay')==replay_hashes(stage,recovered/f'r{stage}'/'replay'),'shadow_member_exact')
            launches.extend(verify_launches(stage,root/'replay',diag))
            # Use ORIGINAL receipt-bound inputs in every shadow, never
            # promote shadow replay to newly issued lifecycle authority.
            args=(*args,recovered/f'r{stage}'/'replay')
    need(historical==connected,'all_historical_and_shadow_results')
    need(Counter(x['stage'] for x in launches)==Counter({53:12,54:8,55:8,56:12}),'all_actual_launches')
    need(Counter(x['route'] for x in launches)==Counter(atlas_reuse=16,empty_dormant=24),'all_actual_routes')
    need(bridge.r53.common.CommonWorker is bridge.ORIGINAL_WORKER and bridge.r55.serve is bridge.ORIGINAL_R55_SERVE and bridge.r56.group_entry is bridge.ORIGINAL_GROUP_ENTRY,'original_entries_restored')
    verify_prior()
    old56=read(recovered/'r56/result.json')
    need(old56['actual_inflight_death_recovered'] is False and old56['pending_request_recovery_blocked'] is True and old56['raw_host_obstruction'] is True,'remaining_obstruction')
    result=dict(status='SCOPED_ADAPTIVE_V8_R53_R56_SHADOW_PASS',parent_v7_result=V7_RESULT,historical=historical,shadow=connected,r52_members=previous,actual_launches=launches,source_pins=bridge.verify_sources(),bridge_blob=blob(Path(bridge.__file__)),retained_cost_objections=12,fixture_substitution=True,operational_successor_authorized=False,actual_inflight_death_recovered=False,pending_request_recovery_blocked=True,raw_host_obstruction=True,global_old_route_revocation=False,full_integration=False,production_authority=False,execution_permission=False,lean_executed=False,scope='exact historical R53-R56 replay and isolated v7 worker differential within original gate fixtures; no new profile authorization, live migration or total trust reset solution')
    write(out/'result.json',result)
    print('SCOPED_ADAPTIVE_V8_R53_R56_SHADOW_PASS',len(historical),len(launches),flush=True)
if __name__=='__main__':
    if sys.argv[1]=='verify':verify_prior();print('PASS v7 independent 158 retained hashes and R52-R56 source/receipt pins')
    else:run(Path(sys.argv[1]))

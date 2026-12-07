"""Independent R3 scoped IPC, fresh generation term and retained recovery.

Re-run the exact R3 candidate on another runner. Compare deterministic
evidence and independently check journal/term/worker relationships.
The withheld reply fixture is not an observation of arbitrary in-flight
death and does not permit recovery or repeated execution.
"""
import json,shutil,sys,tempfile
from collections import Counter
from pathlib import Path
from types import SimpleNamespace
from .inputs import HERE,h,blob,seal,need
from . import verify_successor_v8_r3 as r3
port=r3.port
PRE=HERE/'evidence/adaptive-v8-r3'
RECEIPT='4eaeb56d474980f745e5dd2310752161838b83a5'
RESULT='677e8b07a782d8e70c615882de13d0c386178789366afdbce3795eed733fb1a8'
CANDIDATE='dfbc89f07e2552420dbfd2599d982500a13ac511'
TIMINGS=('timing.json','reuse-timing.json')
def read(p):return json.loads(p.read_bytes())
def inventory(p):
    return {str(x.relative_to(p)):h(x.read_bytes()) for x in sorted(p.rglob('*')) if x.is_file()}
def deterministic(p):
    return {k:v for k,v in inventory(p).items() if Path(k).name not in (*TIMINGS,'receipt.json') and not k.startswith('optimized-timings/')}
def verify_prior():
    r3.verify_prior()
    need(blob(PRE/'receipt.json')==RECEIPT,'r3_sandbox_receipt_blob')
    rec=read(PRE/'receipt.json')
    need(rec['tested_head']==CANDIDATE and rec['run_id']=='47785281568','r3_sandbox_identity')
    need(rec['normal_optimized_deterministic_equal'] is True and rec['timing_equality_claimed'] is False,'timing_boundary')
    actual=inventory(PRE);actual.pop('receipt.json')
    need(actual==rec['files'] and len(actual)==152 and actual['result.json']==RESULT,'r3_complete_evidence')
    need(len(deterministic(PRE))==110,'r3_deterministic_inventory')
    return rec
def reconcile(folder,inputs,result):
    wire=read(folder/'wire-result.json');recovery=read(folder/'recovery-result.json');ambiguous=read(folder/'ambiguous-result.json')
    scopes={purpose:port.setup(inputs,r3.PORT_PIN,purpose) for purpose in ('wire','recovery','ambiguous')}
    baseline=scopes['wire']['baseline']
    need(all(x['baseline']==baseline for x in scopes.values()),'same_original_oracle')
    need(wire['consumer']['actual']==baseline and wire['consumer']['denials']==result['consumer_refusals'] and len(wire['consumer']['checks'])==5,'consumer_exact')
    need(wire['consumer']['final']==dict(wire['ready']['port'],completed=8,denied=30) and wire['stop']['status']==wire['consumer']['final'] and wire['stop']['group_nonrunning'] is True,'consumer_stop')
    need(recovery['comparisons']==[baseline[:4],baseline[4:],baseline[4:]],'recovery_oracle')
    need([v['incarnations'] for v in recovery['ready']]==[1,3,4] and len(recovery['stops'])==2,'recovery_inventory')
    for ready,stop in zip((recovery['ready'][0],recovery['ready'][2]),recovery['stops'],strict=True):
        need(stop==dict(reservation=ready['transcript_tip'],incarnation=ready['incarnations'],status=dict(ready['port'],completed=4),group_nonrunning=True),'normal_stop_binding')
    dead=recovery['ready'][1]
    need(recovery['death']==dict(incarnation=3,reserved_tip=dead['transcript_tip'],term=dead['state']['term'],exitcode=-9,group_nonrunning=True,ready_observed=True),'idle_death_binding')
    need(ambiguous['host_pending'] is True and ambiguous['host_completed']==0 and ambiguous['observer_stopped_result']==baseline[-1],'withheld_reply')
    need(ambiguous['observer_status']==dict(ambiguous['ready']['port'],completed=1),'observer_not_owner')
    need(all(ambiguous[k] is False for k in ('retry','recovery','actual_inflight_death')) and ambiguous['fixture_teardown_only'] is True,'unresolved_boundary')
    groups={'wire':[(wire['ready'],baseline,True)],'recovery':list(zip(recovery['ready'],recovery['comparisons'],(True,False,True),strict=True)),'ambiguous':[(ambiguous['ready'],[baseline[-1]],False)]}
    rows=[];terms=set();generations=set()
    for purpose,group in groups.items():
        s=scopes[purpose]
        raw=(folder/(purpose+'-reservations.jsonl')).read_bytes()
        lines=raw.splitlines();tip=h(lines[-1])
        _,_,n=port.checked(raw,s['domain'],s['scope'],tip)
        need(n==(4 if purpose=='recovery' else 1),'reservation_count')
        expected_ids={r['transcript_tip'] for r,_,_ in group}
        if purpose=='recovery':
            unlaunched=h(lines[2]);need(recovery['unlaunched']==unlaunched and unlaunched not in expected_ids,'unlaunched_identity')
            need(expected_ids=={h(lines[i]) for i in (1,3,4)},'actual_reservations')
        else:need(expected_ids=={tip},'actual_reservation')
        diagnostic=folder/purpose
        need({x.name for x in diagnostic.iterdir()}==expected_ids,'generation_inventory')
        owner=SimpleNamespace(diagnostics=diagnostic,fixed=s,purpose=purpose)
        for ready,expected,stopped in group:
            gen=ready['transcript_tip'];term=ready['state']['term'];number=ready['incarnations']
            need(ready['port']==port.ready_image(s,gen,number,r3.PORT_PIN) and gen==h(lines[number]) and term==ready['port']['term'],'generation_term_binding')
            need(gen not in generations and term not in terms and term not in (port.HISTORICAL_TERM,port.v8.bridge.r55.TERM,gen),'generation_term_separation')
            terms.add(term);generations.add(gen)
            rows.extend(r3.observe_generation(folder,owner,ready,expected,stopped))
            if stopped:
                state=read(diagnostic/gen/'stop-status.json')
                need(state==(wire['stop']['status'] if purpose=='wire' else next(x['status'] for x in recovery['stops'] if x['reservation']==gen)),'saved_stop_binding')
    need(rows==result['actual_workers'] and len(rows)==21 and len(terms)==len(generations)==5,'actual_nested_inventory')
    need(read(folder/'obstruction.json')==baseline[-1],'retained_raw_host_obstruction')
    return dict(actual_workers=len(rows),distinct_outer_terms=len(terms),actual_reservations=len(generations))
def compare(normal,optimized,out):
    rec=verify_prior();a,z=deterministic(normal),deterministic(optimized)
    need(a==z==deterministic(PRE),'independent_deterministic_evidence')
    result=read(normal/'result.json')
    need(result['status']=='SCOPED_ADAPTIVE_V8_R3_NEW_PORT_RECOVERY_PASS','r3_status')
    need(result['parent_r2_result']==port.RESULT and result['profile_sha256']==port.prior2.PROFILE and result['grave_tip']==port.GRAVE and result['port_blob']==r3.PORT_PIN,'profile_source_binding')
    for k,n in (('checks',18),('refusals',36),('consumer_refusals',30)):
        need(len(result[k])==len(set(result[k]))==n,'check_inventory:'+k)
    need(result['recovery_reservations']==4 and result['recovery_generations']==[1,3,4] and result['unlaunched_reservations']==[2] and result['idle_deaths']==1 and result['actual_outer_generations']==5,'recovery_summary')
    need(Counter(x['purpose'] for x in result['actual_workers'])==Counter(wire=8,recovery=12,ambiguous=1) and Counter(x['route'] for x in result['actual_workers'])==Counter(atlas_reuse=8,empty_dormant=13),'worker_coverage')
    need(result['retained_cost_objections']==12,'retained_objections')
    need(all(result[k] is True for k in ('fixture_only','withheld_reply_fixture','pending_request_recovery_blocked','old_credential_revoked','raw_host_obstruction','r55_r56_new_profile_connected')),'retained_scope')
    need(all(result[k] is False for k in ('actual_inflight_death_recovered','global_old_route_revocation','operational_successor_authorized','full_integration','production_authority','execution_permission','lean_executed')),'authority_boundary')
    b,pin,pins,inv=r3.v1.inputs();repo=HERE.parents[2];r1=HERE/'evidence/adaptive-v8-r1-independent/recovered'
    with tempfile.TemporaryDirectory(prefix='v8-r3-independent-reconcile-') as tmp:
        r23=r3.v1.make_directory(Path(tmp)/'r23',b,pin,pins,inv)
        inputs=(repo,HERE/'data/r21',r23,HERE/'data/r42/normal-archive',HERE/'evidence/adaptive-v2/r52-replay',r1/'r53/replay',r1/'r54/replay')
        need(reconcile(normal,inputs,result)==reconcile(optimized,inputs,result)==dict(actual_workers=21,distinct_outer_terms=5,actual_reservations=5),'independent_relational_recheck')
    need(not out.exists(),'independent_evidence_exists')
    shutil.copytree(normal,out)
    for x in optimized.rglob('*.json'):
        if x.name in TIMINGS:
            dest=out/'optimized-timings'/x.relative_to(optimized);dest.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(x,dest)
    summary=dict(status='SCOPED_ADAPTIVE_V8_R3_INDEPENDENT_PASS',sandbox_head=CANDIDATE,sandbox_receipt_blob=RECEIPT,sandbox_evidence_files=len(rec['files']),deterministic_files=len(a),normal_optimized_sandbox_equal=True,timing_equality_claimed=False,result_sha256=h((normal/'result.json').read_bytes()),checks=18,refusals=36,consumer_refusals=30,actual_workers=21,actual_outer_generations=5,recovery_reservations=4,recovery_generations=[1,3,4],unlaunched_reservations=[2],idle_deaths=1,worker_routes=dict(Counter(x['route'] for x in result['actual_workers'])),profile_sha256=result['profile_sha256'],grave_tip=result['grave_tip'],port_blob=r3.PORT_PIN,retained_cost_objections=12,withheld_reply_fixture=True,pending_request_recovery_blocked=True,actual_inflight_death_recovered=False,old_credential_revoked=True,raw_host_obstruction=True,r55_r56_new_profile_connected=True,fixture_only=True,global_old_route_revocation=False,operational_successor_authorized=False,full_integration=False,production_authority=False,execution_permission=False,lean_executed=False)
    (out/'independent-comparison.json').write_text(json.dumps(summary,sort_keys=True,indent=2)+'\n')
    print(json.dumps(summary,sort_keys=True))
if __name__=='__main__':
    if sys.argv[1]=='verify':print('PASS all 152 R3 evidence hashes and retained R2 independent identities',verify_prior()['tested_head'])
    elif sys.argv[1]=='compare':compare(*map(Path,sys.argv[2:]))
    else:raise ValueError('unknown_command')

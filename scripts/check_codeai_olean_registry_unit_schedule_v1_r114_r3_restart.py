#!/usr/bin/env python3
"""R114 R3 independent-only restart after an interrupted runner.
Keep the original failed run and its successful sandbox. No Lean source
change, no new sandbox compilation or MCP requests. The original independent
job did not publish a recoverable artifact, so a fresh independent delta
compile is necessary. The failure cause is not inferred.
"""
from __future__ import annotations
import argparse, hashlib, json, os, shutil
from pathlib import Path
from types import SimpleNamespace
import check_codeai_olean_registry_unit_schedule_v1_r114_r3 as r3

HERE=Path(__file__).resolve().parent
EVIDENCE=HERE/'lean_probes/R114_R3_independent_interruption_evidence.json'
EVIDENCE_SHA='2b78d77f2971f0cc0a774a840d8bbb4f91dd17095446e25bb17d20090616d045'
GIB=1024**3

def need(ok,msg):
    if not ok: raise RuntimeError(msg)

def stream_hash(p):
    h=hashlib.sha256()
    with p.open('rb') as f:
        for b in iter(lambda:f.read(1024*1024),b''):h.update(b)
    return h.hexdigest()

def pins():
    need(stream_hash(EVIDENCE)==EVIDENCE_SHA,'R114 interruption evidence exact bytes')
    e=json.loads(EVIDENCE.read_text(encoding='utf-8'))
    for name,h in e['source_pins'].items():
        need(stream_hash(HERE.parent/name)==h,'R114 R3 immutable source '+name)
    cfg=r3.config_check()
    need(cfg['fixed_scope']==e['fixed_scope'] and cfg['expected_after_all_gates_pass']=={'cumulative_audits':913,'complete_proofs':814,'new_mcp':21,'reused_mcp':892},'R114 exact candidate and scope')
    return e

def origin_api(e):
    o=e['origin'];api=r3.v.cache.api
    run=api('actions/runs/'+str(o['run_id']))
    need(run['id']==o['run_id'] and run['head_sha']==o['head'] and run['head_commit']['tree_id']==o['tree'] and run['run_attempt']==o['attempt'] and run['status']=='completed' and run['conclusion']=='failure','R114 original failed workflow unchanged')
    local=api('actions/jobs/'+str(o['sandbox_job_id']))
    ind=api('actions/jobs/'+str(o['independent_job_id']))
    for j,jid,conclusion in ((local,o['sandbox_job_id'],'success'),(ind,o['independent_job_id'],'failure')):
        need(j['id']==jid and j['head_sha']==o['head'] and j['run_id']==o['run_id'] and j['status']=='completed' and j['conclusion']==conclusion,'R114 original job identity')
    need(all(s['status']=='completed' and s['conclusion']=='success' for s in local['steps']),'R114 original successful sandbox steps')
    need({'Verify R114 registry unit schedule','Actual Lean MCP R114 new declarations and exact prior receipt reuse','Run actions/upload-artifact@v4'}<={s['name'] for s in local['steps']},'R114 sandbox gates')
    steps={s['number']:s for s in ind['steps']}
    need(steps[13]['name']=='Run actions/download-artifact@v4' and steps[13]['status']=='completed' and steps[13]['conclusion']=='success' and steps[14]['name']=='Independently verify R114 registry unit schedule','R114 original interruption boundary')
    need(steps[14]['conclusion']!='success' and steps[15]['conclusion']!='success','R114 no original completed independent evidence')
    p=e['sandbox_artifact'];a=api('actions/artifacts/'+str(p['id']))
    need(a['id']==p['id'] and a['name']==p['name'] and a['digest']=='sha256:'+p['sha256'] and a['size_in_bytes']==p['bytes'] and not a['expired'] and a['workflow_run']['id']==o['run_id'] and a['workflow_run']['head_sha']==o['head'],'R114 original sandbox artifact')
    available=api('actions/runs/'+str(o['run_id'])+'/artifacts?per_page=100')
    need(available['total_count']==1 and [x['id'] for x in available['artifacts']]==[p['id']],'R114 independent artifact now present or artifact inventory changed: HOLD')
    return {'original_workflow_conclusion':run['conclusion'],'original_sandbox_conclusion':local['conclusion'],'original_independent_conclusion':ind['conclusion'],'original_independent_step14':{'status':steps[14]['status'],'conclusion':steps[14]['conclusion']},'original_upload_step15':{'status':steps[15]['status'],'conclusion':steps[15]['conclusion']},'original_artifact_ids':[p['id']]}

def free(root,label):
    n=shutil.disk_usage(root).free
    print('KUUOS_R114_RESTART_DISK',json.dumps({'stage':label,'free_bytes':n},sort_keys=True),flush=True)
    return n

def release_local_parents(root,a):
    # These are freshly downloaded, hash-verified, disposable extraction copies.
    # The remote source artifacts and all admitted bytes in out remain untouched.
    need(os.environ.get('GITHUB_ACTIONS')=='true','runner-only cleanup')
    for name,p in (('r113-local',a.r113_local),('r113-independent',a.r113_independent)):
        need(p==root/name and p.resolve()==p and p.parent==root and p.is_dir() and not p.is_symlink(),'exact disposable extraction '+name)
        shutil.rmtree(p)
        need(not p.exists(),'released disposable extraction '+name)

def independent_restart(e):
    r3.activate()
    root=r3.root.resolve()
    need(os.environ.get('GITHUB_ACTIONS')=='true' and Path(os.environ['GITHUB_WORKSPACE']).resolve()==root,'exact disposable runner workspace')
    origin_state=origin_api(e)
    a=SimpleNamespace(r113_local=root/'r113-local',r113_independent=root/'r113-independent',first=root/'first-recall')
    out=root/r3.IMPORT_DIR
    need(all(not p.exists() and not p.is_symlink() for p in (a.r113_local,a.r113_independent,a.first,out)),'fresh isolated paths')
    out.mkdir(parents=True,exist_ok=False)
    ef=out/'r114-r3-independent-interruption';ef.mkdir();r3.copy_file(EVIDENCE,ef/'evidence.json')
    free(root,'before_parent_download')
    r3.fetch_parent(a)
    free(root,'parent_archives_extracted')
    # Keep the original admission logic intact. The only hook is post-admission
    # release of duplicate runner-local input trees. The original direct()
    # reads its admitted parent records and installed modules after this point.
    original_admit=r3.admit
    stages=[]
    def admit_then_release(args,output,scope,bridge,extension):
        result=original_admit(args,output,scope,bridge,extension)
        need(args is a and output==out,'exact admission paths')
        before=free(root,'parent_admission_complete')
        release_local_parents(root,a)
        after=free(root,'disposable_parent_extractions_released')
        need(after>=before and after>=6*GIB,'HOLD insufficient disk after parent admission')
        stages.append({'parent_admission_completed':True,'local_parent_extractions_released':True,'free_bytes_before':before,'free_bytes_after':after})
        return result
    r3.admit=admit_then_release
    try:
        d=r3.direct(a,out)
    finally:
        r3.admit=original_admit
    need(len(stages)==1,'exact post-admission release')
    m=e['sandbox_direct'];mp=e['sandbox_mcp']
    need(r3.digest(d)==m['direct_digest'] and r3.load(out/r3.MANIFEST)==m['manifest'] and d['actual_computations']==m['comparisons'],'R114 new independent direct exact original sandbox')
    need(d['parent_source_recompiled'] is False and d['delta_compilation_count']==1,'R114 independent delta only')
    free(root,'independent_direct_complete')
    verified=r3.recovery.download_exact(e['sandbox_artifact'],a.first)
    free(root,'sandbox_archive_extracted_after_direct')
    sd=r3.load(a.first/'direct.json');sm=r3.load(a.first/'mcp.json')
    need(r3.digest(sd)==m['direct_digest'] and r3.digest(sm)==mp['mcp_digest'] and sm['direct_digest']==m['direct_digest'],'R114 exact successful sandbox receipts')
    need(r3.load(a.first/r3.MANIFEST)==m['manifest'] and sd==d,'R114 original sandbox exact direct result')
    # Full unchanged comparator: historical and new proof terms/types,
    # compiled bytes, all 913 MCP receipts, comparisons and failure evidence.
    r3.independent(d,a.first,out)
    result=r3.load(out/'independent.json')
    need(result['status']=='R114_INDEPENDENT_UNIT_SCHEDULE_GREEN' and result['direct_digest']==m['direct_digest'] and result['mcp_digest']==mp['mcp_digest'],'R114 restarted independent binding')
    need((result['mcp_audits'],result['mcp_new_audits'],result['mcp_reused_audits'],result['imported_complete_proofs'])==(913,21,892,814),'R114 exact audit inventory')
    need(all(result[k] is True for k in ('compiled_file_bytes_equal','raw_type_and_proof_equal','raw_new_proofs_equal','imported_replay_equal','actual_computation_bytes_equal','parent_bytes_preserved','fresh_full_source_mcp_diagnostics')),'R114 exact independent comparisons')
    need(stream_hash(ef/'evidence.json')==EVIDENCE_SHA,'R114 interruption evidence preserved')
    receipt={'schema':'kuuos.codeai.r114.r3.independent-restart.v1','status':'R114_R3_INDEPENDENT_RESTART_GREEN','origin':e['origin'],'origin_reobserved':origin_state,'origin_evidence_sha256':EVIDENCE_SHA,'archive_bytes_verified':{'sandbox':verified},'restart_run_id':int(os.environ['GITHUB_RUN_ID']),'restart_run_attempt':int(os.environ['GITHUB_RUN_ATTEMPT']),'restart_head':os.environ['GITHUB_SHA'],'original_workflow_still_failed':True,'combined_origin_and_restart_required':True,'original_independent_failure_cause':'NO_DATA','original_independent_compilation_reused':False,'sandbox_reexecutions':0,'new_actual_mcp_calls':0,'new_parent_compilations':0,'new_independent_delta_compilations':1,'new_independent_comparison_executions':16,'new_independent_import_replays':1,'sandbox_mcp_receipts_reused':913,'audits':913,'complete_proofs':814,'independent_receipt_sha256':stream_hash(out/'independent.json'),'direct_digest':result['direct_digest'],'mcp_digest':result['mcp_digest'],'imported_replay_digest':d['imported_replay_digest'],'compiled_files':r3.module_files(out/r3.CAP),'disk_stages':stages,'proof_authority':False,'action_authority':False}
    r3.v.save(out/'r114-r3-independent-restart.json',receipt)
    print('KUUOS_R114_R3_INDEPENDENT_RESTART_GREEN',json.dumps(receipt,sort_keys=True),flush=True)

def main():
    p=argparse.ArgumentParser();p.add_argument('--phase',required=True,choices=('preflight','independent'));a=p.parse_args()
    e=pins()
    if a.phase=='preflight':
        print('R114_R3_RESTART_STATIC_PINS_MATCH_ONLY',flush=True);return
    independent_restart(e)

if __name__=='__main__':main()

#!/usr/bin/env python3
"""R110 candidate. Admit R109 original sandbox plus recovered independent receipt; compile only the interval module."""

from __future__ import annotations
import argparse, hashlib, json, re, shutil
from pathlib import Path
HERE = Path(__file__).resolve().parent
FORMAL = HERE/'lean_probes/codeai_registry_context_advance_v1_r3.lean'
TESTS = HERE/'lean_probes/codeai_registry_context_advance_v1_tests_r2.lean'
CONFIG = HERE/'lean_probes/R110_R3_candidate_manifest.json'
CONFIG_SHA = 'd90de2ea1c11deb3ece9fab34f1d9350afca0abd77f3253e3cc32c728b65a639'
MODULE = 'ContextAdvanceR110'
IMPORT_DIR = Path('artifacts/olean-r110')
IMPORT_MODULE = 'artifacts.«olean-r110».ContextAdvanceR110'
SOURCE = MODULE+'.lean'
VIEW = 'McpCapsuleApplication.lean'
VIEW_TEXT = 'import '+IMPORT_MODULE+'\n'
CAP = 'audit-capsule'
MANIFEST = 'r110-audit-capsule.json'
REPLAY = 'r110-imported-replay.json'
RECORD = 'registry-context-advance-v1.json'
COMPUTE = 'context-advance-computation'
PARENT = 'parent-r109-receipts'
PARENT_CAP = 'parent-r109-audit-capsule'
DIAG_FILES = (('error','mcp-diagnostics.json'),('warning','mcp-diagnostics-warning.json'))
DIAG_SOURCE = str(IMPORT_DIR/SOURCE)
VIEW_PATH = str(IMPORT_DIR/VIEW)
PARENT_COUNT, NEW_COUNT, TOTAL, PARENT_RAW, TOTAL_RAW = 818, 18, 836, 719, 737
NEW_SCOPED = {
    "r110_list_prefix_segment": "KuuOSR110.list_prefix_segment",
    "r110_prefix_segment_concat": "KuuOSR110.prefix_segment_concat",
    "r110_concat_schedule_length": "KuuOSR110.concat_schedule_length",
    "r110_segment_count_balance": "KuuOSR110.segment_count_balance",
    "r110_segment_schedule_length": "KuuOSR110.segment_schedule_length",
    "r110_run_prefix_segment": "KuuOSR110.run_prefix_segment",
    "r110_advance_core_canonical": "KuuOSR110.advance_core_canonical",
    "r110_advance_valid": "KuuOSR110.advance_valid",
    "r110_advance_reverse_reject": "KuuOSR110.advance_reverse_reject",
    "r110_advance_bad_reject": "KuuOSR110.advance_bad_reject",
    "r110_advance_some_iff": "KuuOSR110.advance_some_iff",
    "r110_advance_none_iff": "KuuOSR110.advance_none_iff",
    "r110_advance_identity": "KuuOSR110.advance_identity",
    "r110_advance_output_checked": "KuuOSR110.advance_output_checked",
    "r110_advance_count_delta": "KuuOSR110.advance_count_delta",
    "r110_advance_compose": "KuuOSR110.advance_compose",
    "r110_resume_after_advance": "KuuOSR110.resume_after_advance"
}
PARENT_SCOPED = {
    "r109_checkpoint_check_iff_equal": [
        "KuuOSR109.checkpoint_check_iff_equal"
    ],
    "r109_canonical_checkpoint_spec": [
        "KuuOSR109.canonical_checkpoint_spec"
    ],
    "r109_checkpoint_spec_iff_equal": [
        "KuuOSR109.checkpoint_spec_iff_equal"
    ],
    "r109_checkpoint_check_iff_spec": [
        "KuuOSR109.checkpoint_check_iff_spec"
    ],
    "r109_canonical_checkpoint_accepts": [
        "KuuOSR109.canonical_checkpoint_accepts"
    ],
    "r109_checkpoint_reject_iff": [
        "KuuOSR109.checkpoint_reject_iff"
    ],
    "r109_checkpoint_state_mismatch": [
        "KuuOSR109.checkpoint_state_mismatch"
    ],
    "r109_checkpoint_count_mismatch": [
        "KuuOSR109.checkpoint_count_mismatch"
    ],
    "r109_checkpoint_fault_mismatch": [
        "KuuOSR109.checkpoint_fault_mismatch"
    ],
    "r109_checkpoint_count_balance": [
        "KuuOSR109.checkpoint_count_balance"
    ],
    "r109_checkpoint_residual_count": [
        "KuuOSR109.checkpoint_residual_count"
    ],
    "r109_resume_checkpoint_valid": [
        "KuuOSR109.resume_checkpoint_valid"
    ],
    "r109_resume_checkpoint_reject": [
        "KuuOSR109.resume_checkpoint_reject"
    ],
    "r109_resume_some_iff": [
        "KuuOSR109.resume_some_iff"
    ],
    "r109_resume_none_iff": [
        "KuuOSR109.resume_none_iff"
    ],
    "r109_resume_output_clear": [
        "KuuOSR109.resume_output_clear"
    ],
    "r109_resume_output_accepts": [
        "KuuOSR109.resume_output_accepts"
    ],
    "r109_resume_output_gluing": [
        "KuuOSR109.resume_output_gluing"
    ]
}

def need(ok,msg):
    if not ok: raise RuntimeError(msg)

def file_hash(p): return hashlib.sha256(p.read_bytes()).hexdigest()

def config_check(check_parent_sources=True):
    need(file_hash(CONFIG)==CONFIG_SHA,'R110 pinned manifest')
    c=json.loads(CONFIG.read_text(encoding='utf-8'))
    for item,p in zip(c['files'],(FORMAL,TESTS),strict=True):
        need(item=={'name':p.name,'sha256':file_hash(p),'bytes':p.stat().st_size},'R110 exact source '+p.name)
    names=['KuuOSR110.'+n for n in re.findall(r'^theorem ([A-Za-z0-9_]+)',FORMAL.read_text(encoding='utf-8'),re.M)]
    checks=re.findall(r'^\s*\("([a-z0-9_]+)",',TESTS.read_text(encoding='utf-8'),re.M)
    need(names==c['new_theorem_candidates'] and len(set(names))==NEW_COUNT,'R110 declaration inventory')
    need(checks==c['expected_comparison_names'] and len(set(checks))==c['expected_comparison_count']==16,'R110 comparison inventory')
    need(set(c['required_direct_references'])<=set(names),'R110 reference inventory')
    need(FORMAL.read_text(encoding='utf-8').startswith('import '+c['parent']['module']+'\n') and TESTS.read_text(encoding='utf-8').startswith(VIEW_TEXT),'R110 exact imports')
    need(not re.search(r'\b(sorry|admit|axiom)\b',FORMAL.read_text(encoding='utf-8')),'R110 explicit untrusted tokens')
    need(all(x is False for x in c['authority'].values()),'R110 authority boundary')
    if check_parent_sources:
        for n,h in c['parent_source_pins'].items(): need(file_hash(HERE.parent/n)==h,'R109 immutable source '+n)
    return c

def activate():
    global r109,recovery,r81,r76,r63,v,root,load,digest,normalize,fields,cfg,pin,files,history,parents,boundary,checks,copy_file,copy_tree,compare_file,tree_equal
    cfg=config_check();pin=cfg['parent']
    import check_codeai_olean_registry_context_checkpoint_v1_r109_r2 as r109
    r109.activate()
    import check_codeai_olean_registry_context_checkpoint_v1_r109_r2_recovery as recovery
    r81,r76,r63,v=r109.r81,r109.r76,r109.r63,r109.v
    root,load,digest,normalize,fields=r109.root,r109.load,r109.digest,r109.normalize,r109.fields
    copy_file,copy_tree,compare_file,tree_equal=r109.copy_file,r109.copy_tree,r109.compare_file,r109.tree_equal
    files=(*r109.files,r109.RECORD)
    history=(*r109.history,'parent-r109-raw-replay.json')
    parents=(*r109.parents[:-2],PARENT_CAP,'capsule','joint-capsule')
    boundary=tuple(dict.fromkeys((*r109.boundary,'global_termination_proved','monotone_progress_proved')))
    checks=set(cfg['expected_comparison_names'])
    need(r109.cfg['retained_failure_directories']+['r109-r1-failure','r109-r2-infrastructure-failure']==cfg['retained_failure_directories'],'R110 exact failure inventory')
    need(str(r81.r66.PINNED_HEAD)==cfg['fixed_scope']['canonical_head'] and str(r81.r66.PINNED_TREE)==cfg['fixed_scope']['canonical_tree'],'R110 fixed historical root')

def parent_api():
    # The failed original workflow must stay failed. The recovered independent
    # receipt is a separate successful workflow, not a relabeling of that run.
    recovery.origin_api(recovery.pins())
    api=v.cache.api;run=api('actions/runs/'+str(pin['recovery_run_id']))
    need(run['id']==pin['recovery_run_id'] and run['head_sha']==pin['recovery_head'] and run['head_commit']['tree_id']==pin['recovery_tree'] and run['run_attempt']==1 and run['status']=='completed' and run['conclusion']=='success','R109 exact recovered workflow')
    j=api('actions/jobs/'+str(pin['recovery_job_id']))
    need(j['run_id']==pin['recovery_run_id'] and j['head_sha']==pin['recovery_head'] and j['status']=='completed' and j['conclusion']=='success' and all(s['status']=='completed' and s['conclusion']=='success' for s in j['steps']),'R109 exact recovery job')
    need({'Verify exact R2 source and recovery origin pins','Recover independently compiled R109 checkpoint and replay imports only','Run actions/upload-artifact@v4'}<={s['name'] for s in j['steps']},'R109 recovery steps')
    for tag,run_id,head in (('local',pin['run_id'],pin['head']),('independent',pin['recovery_run_id'],pin['recovery_head'])):
        a=api('actions/artifacts/'+str(pin['artifact_'+tag+'_id']))
        need(a['name']==pin['artifact_'+tag+'_name'] and a['digest']=='sha256:'+pin['artifact_'+tag+'_sha256'] and a['size_in_bytes']==pin['artifact_'+tag+'_bytes'] and not a['expired'] and a['workflow_run']['id']==run_id and a['workflow_run']['head_sha']==head,'R109 exact artifact '+tag)

def fetch_parent(a):
    parent_api()
    for tag,path in (('local',a.r109_local),('independent',a.r109_independent)):
        need(path is not None,'required parent artifact path')
        p={k:pin['artifact_'+tag+'_'+k] for k in ('id','name','sha256','bytes')}
        verified=recovery.download_exact(p,path.resolve())
        print('KUUOS_R110_VERIFIED_PARENT_ARCHIVE',json.dumps(verified,sort_keys=True),flush=True)

def infrastructure_evidence(folder):
    e=folder/'evidence.json';lp=folder/'incomplete-CapsuleObservation.log'
    need({p.name for p in folder.iterdir()}=={e.name,lp.name} and all(p.is_file() and not p.is_symlink() for p in (e,lp)),'R109 infrastructure evidence entries')
    need(recovery.stream_hash(e)==pin['r109_r2_infrastructure_failure_evidence_digest'] and recovery.stream_hash(lp)==pin['recovery']['incomplete_import_log']['sha256'] and lp.stat().st_size==pin['recovery']['incomplete_import_log']['bytes'],'R109 preserved incomplete log')

def retain_r110_r1_failure(out):
    fixed=cfg['r110_r1_failure'];p=HERE.parent/fixed['path']
    need(file_hash(p)==fixed['sha256'],'R110 R1 pinned failure evidence')
    e=load(p);api=v.cache.api;run=api('actions/runs/'+str(e['run_id']))
    need(e['run_id']==fixed['run_id'] and run['id']==e['run_id'] and run['head_sha']==e['head'] and run['head_commit']['tree_id']==e['tree'] and run['run_attempt']==e['attempt'] and run['status']=='completed' and run['conclusion']=='failure','R110 R1 exact failed run')
    job=api('actions/jobs/'+str(e['sandbox_job_id']))
    need(job['id']==e['sandbox_job_id'] and job['run_id']==e['run_id'] and job['head_sha']==e['head'] and job['status']=='completed' and job['conclusion']=='failure' and any(s['number']==e['failed_step'] and s['name']==e['failed_step_name'] and s['status']=='completed' and s['conclusion']=='failure' for s in job['steps']),'R110 R1 exact failed Lean step')
    ind=api('actions/jobs/'+str(e['independent_job_id']))
    need(ind['run_id']==e['run_id'] and ind['head_sha']==e['head'] and ind['status']=='completed' and ind['conclusion']=='skipped','R110 R1 independent skipped')
    art=api('actions/artifacts/'+str(e['artifact_id']))
    need(art['id']==fixed['artifact_id']==e['artifact_id'] and art['name']==e['artifact_name'] and art['digest']=='sha256:'+e['artifact_sha256'] and art['size_in_bytes']==e['artifact_bytes'] and not art['expired'] and art['workflow_run']['id']==e['run_id'] and art['workflow_run']['head_sha']==e['head'],'R110 R1 failed artifact metadata')
    folder=out/'r110-r1-failure';folder.mkdir()
    copy_file(p,folder/'evidence.json')

def retain_r110_r2_failure(out):
    fixed=cfg['r110_r2_failure'];p=HERE.parent/fixed['path']
    need(file_hash(p)==fixed['sha256'],'R110 R2 pinned failure evidence')
    e=load(p);api=v.cache.api;run=api('actions/runs/'+str(e['run_id']))
    need(e['run_id']==fixed['run_id'] and run['id']==e['run_id'] and run['head_sha']==e['head'] and run['head_commit']['tree_id']==e['tree'] and run['run_attempt']==e['attempt'] and run['status']=='completed' and run['conclusion']=='failure','R110 R2 exact failed run')
    job=api('actions/jobs/'+str(e['sandbox_job_id']))
    need(job['id']==e['sandbox_job_id'] and job['run_id']==e['run_id'] and job['head_sha']==e['head'] and job['status']=='completed' and job['conclusion']=='failure','R110 R2 exact failed job')
    need(any(s['name']=='Verify R110 registry context advance' and s['status']=='completed' and s['conclusion']=='success' for s in job['steps']),'R110 R2 direct successful')
    need(any(s['number']==e['failed_step'] and s['name']==e['failed_step_name'] and s['status']=='completed' and s['conclusion']=='failure' for s in job['steps']),'R110 R2 exact warning gate failure')
    ind=api('actions/jobs/'+str(e['independent_job_id']))
    need(ind['run_id']==e['run_id'] and ind['head_sha']==e['head'] and ind['status']=='completed' and ind['conclusion']=='skipped','R110 R2 independent skipped')
    art=api('actions/artifacts/'+str(e['artifact_id']))
    need(art['id']==fixed['artifact_id']==e['artifact_id'] and art['name']==e['artifact_name'] and art['digest']=='sha256:'+e['artifact_sha256'] and art['size_in_bytes']==e['artifact_bytes'] and not art['expired'] and art['workflow_run']['id']==e['run_id'] and art['workflow_run']['head_sha']==e['head'],'R110 R2 failed artifact metadata')
    folder=out/'r110-r2-failure';folder.mkdir()
    copy_file(p,folder/'evidence.json')

def failure_digests(out,*records):
    f=r109.failure_digests(out,*records)
    infrastructure_evidence(out/'r109-r2-infrastructure-failure')
    key='r109_r2_infrastructure_failure_evidence_digest';f[key]=pin[key]
    need(set(f)=={n.replace('-','_')+'_evidence_digest' for n in cfg['retained_failure_directories']},'R110 exact 21 failure inventory')
    for k,h in f.items():need(h==pin[k] and all(k not in x or x[k]==h for x in records),'R110 failure binding '+k)
    key='r110_r1_failure_evidence_digest';h=file_hash(out/'r110-r1-failure'/'evidence.json')
    need(h==cfg['r110_r1_failure']['sha256'] and all(key not in x or x[key]==h for x in records),'R110 R1 failure binding')
    f[key]=h
    key='r110_r2_failure_evidence_digest';h=file_hash(out/'r110-r2-failure'/'evidence.json')
    need(h==cfg['r110_r2_failure']['sha256'] and all(key not in x or x[key]==h for x in records),'R110 R2 failure binding')
    f[key]=h
    return f

def historical_raw(out):
    raw={}
    for name in history:
        x=load(out/name);need(set(raw).isdisjoint(x),'historical raw overlap');raw.update(x)
    need(len(raw)==PARENT_RAW,'R109 complete proof inventory');return raw

def module_files(folder):
    allowed=(MODULE+'.olean',MODULE+'.olean.server',MODULE+'.olean.private')
    entries=list(folder.iterdir());actual={p.name for p in entries}
    need(actual in ({allowed[0]},set(allowed)) and all(p.is_file() and not p.is_symlink() for p in entries),'R110 exact module parts')
    return [{'name':n,'sha256':file_hash(folder/n),'bytes':(folder/n).stat().st_size} for n in allowed if n in actual]

def parent_module_files(): return [{'name':'ContextCheckpointR109.olean','sha256':pin['olean_sha256'],'bytes':pin['olean_bytes']}]

def install_parents(out):
    r109.install_parents(out)
    r109.r108.r107.r106.r105.r104.r103.r102.r101.r100.r99.r98.r97.r96.r95.r94.r93.install_delta(r109,out/PARENT_CAP,parent_module_files())

def installed_matches(fs):
    r109.installed_matches(parent_module_files())
    need(module_files(root/'.lake/build/lib/lean'/IMPORT_DIR)==fs,'R110 installed module identity')

def admit(a,out,scope,bridge,extension):
    parent_api();retain_r110_r1_failure(out);retain_r110_r2_failure(out);left,right=a.r109_local,a.r109_independent
    rr=load(right/'r109-r2-recovery.json');need(rr==pin['recovery'],'R109 exact recovery receipt')
    need(recovery.stream_hash(right/'independent.json')==pin['independent_receipt_sha256'],'R109 recovered independent receipt bytes')
    infrastructure_evidence(right/'r109-r2-infrastructure-failure')
    shutil.copytree(right/'r109-r2-infrastructure-failure',out/'r109-r2-infrastructure-failure')
    infrastructure_evidence(out/'r109-r2-infrastructure-failure')
    d,mp,ind=load(left/'direct.json'),load(left/'mcp.json'),load(right/'independent.json')
    need(d==load(right/'direct.json') and mp==load(right/'mcp.json') and digest(d)==pin['direct_digest'] and digest(mp)==pin['mcp_digest'],'R109 exact direct and MCP')
    need(mp['status']=='R109_REAL_MCP_GREEN' and mp['direct_digest']==pin['direct_digest'] and ind['status']=='R109_INDEPENDENT_CONTEXT_CHECKPOINT_GREEN' and ind['direct_digest']==pin['direct_digest'] and ind['mcp_digest']==pin['mcp_digest'],'R109 independent binding')
    need(all(ind[k] is True for k in ('parent_bytes_preserved','raw_new_proofs_equal','actual_computation_bytes_equal','raw_type_and_proof_equal','compiled_file_bytes_equal','imported_replay_equal')) and (ind['mcp_audits'],ind['mcp_new_audits'],ind['mcp_reused_audits'],ind['imported_complete_proofs'])==(818,19,799,719),'R109 independent counts')
    need(d['parent_source_recompiled'] is False and ind['parent_source_recompiled'] is False and d['delta_compilation_count']==ind['independent_delta_compilation_count']==1,'R109 delta-only compilation')
    rows=d['fresh_application']['observations'];need(len(rows)==len({x['name'] for x in rows})==PARENT_COUNT and [{'name':x['name'],'axioms':x['axioms']} for x in rows]==mp['audits'],'R109 audit inventory')
    m1,r1=r109.check_capsule(left,d);m2,r2=r109.check_capsule(right,d)
    need(m1==m2 and digest(m1)==pin['manifest_digest'] and r1==r2 and digest(r1)==pin['replay_digest'] and m1['files']==parent_module_files(),'R109 module pair')
    cov=r109.verify_diagnostics(left,d,mp)
    need(digest(cov)==pin['diagnostics_digest']==ind['diagnostic_coverage_digest'] and mp['reused_audit_count']==799 and mp['new_audit_count']==19 and len(mp['audit_origins'])==PARENT_COUNT and mp['audit_capsule_digest']==pin['manifest_digest'] and mp['imported_replay_digest']==pin['replay_digest'] and mp['fresh_full_source_diagnostics'] is True,'R109 diagnostics and receipts')
    for name in files: compare_file(left/name,right/name);copy_file(left/name,out/name)
    rec=load(out/r109.RECORD)
    need(rec['key']==pin['key']==r63.r62.gate.base.portable.seal(rec)['key'] and len(rec['original_routes'])==2 and len(rec['empty_inventory_holds'])==5,'R109 sealed record')
    need(rec['historical_scope_digest']==r81.SCOPE==digest(scope) and rec['script_bridge_digest']==r81.BRIDGE==digest(bridge) and rec['r69_additive_observation_digest']==r81.EXTENSION==digest(extension),'R109 exact historical scope')
    need({n:digest(x) for n,x in rec['raw_theorems'].items()}==d['raw_theorem_digests'] and all(d.get(k) is False and rec.get(k) is False for k in r109.boundary),'R109 raw proof and boundary')
    need(all(set(names)<=set(rec['raw_theorems']) for names in PARENT_SCOPED.values()) and ind['scoped_inventory_independent_verified'] is True and ind['scoped_theorem_inventory']==rec['scoped_theorem_inventory']==d['scoped_theorem_inventory'],'R109 scoped theorem inventory')
    for folder in cfg['retained_failure_directories']:
        if folder!='r109-r2-infrastructure-failure':copy_tree(left/folder,right/folder,out/folder)
    failure_digests(out,d,rec,ind)
    receipt=out/PARENT;receipt.mkdir()
    copy_file(right/'r109-r2-recovery.json',receipt/'r109-r2-recovery.json')
    for name,src in (('direct.json',left),('mcp.json',left),('independent.json',right)):copy_file(src/name,receipt/name)
    for name in ('formal-source.lean',r109.COMPUTE+'.lean',r109.COMPUTE+'.json','candidate-manifest.json','historical-scope.json','script-bridge.json','script-observation-bridge-r69.json',r109.SOURCE,r109.VIEW,r109.MANIFEST,r109.REPLAY,'CapsuleObservation.lean','mcp-diagnostic-coverage.json','mcp-diagnostics.json','mcp-diagnostics-warning.json',*r109.history):
        compare_file(left/name,right/name);copy_file(left/name,receipt/name)
    for name,field in (('formal-source.lean','formal_source_sha256'),(r109.COMPUTE+'.lean','computation_source_sha256'),('candidate-manifest.json','candidate_manifest_sha256')):need(file_hash(receipt/name)==rec[field],'R109 source lineage '+name)
    need(load(receipt/(r109.COMPUTE+'.json'))==rec['actual_computations'],'R109 computation lineage')
    for label,src in (('sandbox',left),('independent',right)):
        ob=load(src/'main-observations.json');r81.r69.observation_pair_valid(scope,ob['before'],ob['after']);copy_file(src/'main-observations.json',receipt/(label+'-main-observations.json'))
    for j,row in enumerate(rows):
        name=f'mcp-verify-{j}.json';compare_file(left/name,right/name)
        raw=load(left/name);val=v.structured(raw);origin=mp['audit_origins'][j]
        need(raw['result']['isError'] is False and val['warnings']==[] and normalize(val['axioms'])==row['axioms']==mp['audits'][j]['axioms'] and set(row['axioms'])<=set(cfg['fixed_scope']['standard_axioms']) and row['name']==mp['audits'][j]['name']==origin['name'] and origin['receipt_sha256']==file_hash(left/name),'R109 exact MCP '+row['name'])
        copy_file(left/name,receipt/name)
    for folder in r109.parents:copy_tree(left/folder,right/folder,out/folder)
    copy_tree(left/r109.CAP,right/r109.CAP,out/PARENT_CAP)
    for i in range(54,109):
        folder=f'parent-r{i}-receipts';copy_tree(left/folder,right/folder,out/folder)
    previous=d
    for i in range(108,80,-1):
        ancestor=load(out/f'parent-r{i}-receipts'/'direct.json');need(digest(ancestor)==previous['parent_direct_digest'],'historical direct link R'+str(i));previous=ancestor
    for name in r109.history:compare_file(left/name,right/name);copy_file(left/name,out/name)
    v.save(out/'parent-r109-raw-replay.json',rec['raw_theorems'])
    need(len(historical_raw(out))==PARENT_RAW,'R109 retained proof history');install_parents(out)
    return d,mp,rec

def scoped_inventory(parent,newraw):
    need(all(n in newraw for n in NEW_SCOPED.values()),'R110 scoped theorem inventory')
    need(all(set(ns)<=set(parent['raw_theorems']) for ns in PARENT_SCOPED.values()),'R109 scoped theorem inventory')
    return {'historical_flags_not_overwritten':True,'parent_receipt_digest':pin['direct_digest'],'parent_scoped_theorem_names':PARENT_SCOPED,'parent_scoped_theorem_inventory':parent['scoped_theorem_inventory'],'new_scoped_theorem_names':NEW_SCOPED,'fixed_context_only':True,'first_obligation_sufficient':False,'monotone_progress_proved':False,'global_termination_proved':False,'action_authority':False}

def direct(a,out):
    scope=r81.r66.observe_historical_scope();bridge=r81.r68.script_bridge(scope);extension=r81.r69.additive_bridge(scope,bridge);before=r81.r69.observe_live_r3(scope)
    for name,value in (('historical-scope.json',scope),('script-bridge.json',bridge),('script-observation-bridge-r69.json',extension)):v.save(out/name,value)
    pd,pm,parent=admit(a,out,scope,bridge,extension)
    formal=FORMAL.read_text(encoding='utf-8');tests=TESTS.read_text(encoding='utf-8')
    for n,p in (('formal-source.lean',FORMAL),(COMPUTE+'.lean',TESTS),('candidate-manifest.json',CONFIG)):copy_file(p,out/n)
    names=sorted(cfg['new_theorem_candidates']);expected=cfg['required_direct_references'];selected=[{'name':n,'expected_direct_refs':expected.get(n,[])} for n in names]
    source=formal+'\n'+tests[len(VIEW_TEXT):]+'\n'+r76.observer(out,names)+v.suffix(names)
    cap=out/CAP;cap.mkdir();p=out/SOURCE
    log=r81.run_lean_with_diagnostics(['--root='+str(root),'-o',str(cap/(MODULE+'.olean'))],p,source)
    audit=r81.read_direct_with_dependency_diagnostics(log,selected);newraw=r76.raw_audit(log,{x['name']:x for x in audit},names)
    marker='KUUOS_R110_COMPUTE ';values=[json.loads(l[len(marker):]) for l in log.splitlines() if l.startswith(marker)]
    need(len(values)==1 and set(values[0])==checks and all(x is True for x in values[0].values()),'R110 all 16 comparisons');v.save(out/(COMPUTE+'.json'),values)
    fs=module_files(cap);dest=root/'.lake/build/lib/lean'/IMPORT_DIR;dest.mkdir(parents=True,exist_ok=False)
    for item in fs:copy_file(cap/item['name'],dest/item['name'])
    installed_matches(fs)
    rows=sorted(pd['fresh_application']['observations']+audit,key=lambda x:x['name']);need(len(rows)==len({x['name'] for x in rows})==TOTAL,'R110 declaration inventory')
    raw=historical_raw(out);need(set(raw).isdisjoint(newraw),'R110 raw overwrite forbidden');raw.update(newraw);need(len(raw)==TOTAL_RAW,'R110 complete proof inventory')
    imported=VIEW_TEXT+'\n'+r76.observer(out,sorted(raw))+v.suffix([x['name'] for x in rows]);ilog=r81.run_lean_with_diagnostics([],out/'CapsuleObservation.lean',imported)
    obs=r81.read_direct_with_dependency_diagnostics(ilog,[{'name':x['name'],'expected_direct_refs':x['expected_direct_refs']} for x in rows]);need(len(obs)==TOTAL and [x['name'] for x in obs]==[x['name'] for x in rows],'R110 replay inventory')
    for x,y in zip(obs,rows,strict=True):need(all(x[k]==y[k] for k in fields),'R110 kernel replay mismatch '+y['name'])
    iraw=r76.raw_audit(ilog,{x['name']:x for x in obs},raw)
    need({n:r81.canonical_raw(x) for n,x in iraw.items()}=={n:r81.canonical_raw(x) for n,x in raw.items()},'R110 raw replay')
    replay={'observations':[{'name':x['name'],**{k:x[k] for k in fields}} for x in obs],'raw_proof_digests':{n:digest(r81.canonical_raw(x)) for n,x in iraw.items()}}
    v.save(out/REPLAY,replay);(out/VIEW).write_text(VIEW_TEXT,encoding='utf-8')
    mf={'schema':'kuuos.codeai.r110.incremental-compiled-proof.v1','module':IMPORT_MODULE,'module_path':str(IMPORT_DIR/(MODULE+'.olean')),'files':fs,'parent_module':pin['module'],'parent_olean_sha256':pin['olean_sha256'],'parent_independent_run':pin['recovery_run_id'],'parent_imported_replay_digest':pin['replay_digest'],'source_sha256':file_hash(p),'view_sha256':file_hash(out/VIEW),'imported_replay_digest':digest(replay),'imported_audits':TOTAL,'imported_complete_proofs':TOTAL_RAW,'parent_source_recompiled':False,'delta_compilation_count':1,'proof_authority':False,'action_authority':False};v.save(out/MANIFEST,mf)
    after=r81.r69.observe_live_r3(scope);r81.r69.observation_pair_valid(scope,before,after);v.save(out/'main-observations.json',{'before':before,'after':after})
    inherited={k:True for k in r109.r108.r107.r106.r105.r104.r103.r102.r101.r100.r99.r98.r97.r96.r95.r94.r93.INHERITED};need(all(parent.get(k) is True and pd.get(k) is True for k in inherited),'R109 inherited claims')
    limits={k:False for k in boundary};failures=failure_digests(out,pd,parent);qualified=scoped_inventory(parent,newraw)
    rec=r63.r62.gate.base.portable.seal({'schema':'kuuos.codeai.registry-context-advance.v1','parent_key':pin['key'],'parent_direct_digest':pin['direct_digest'],'parent_mcp_digest':pin['mcp_digest'],'parent_manifest_digest':pin['manifest_digest'],'historical_scope_digest':digest(scope),'script_bridge_digest':digest(bridge),'r69_additive_observation_digest':digest(extension),'source_head':cfg['fixed_scope']['canonical_head'],'source_tree':cfg['fixed_scope']['canonical_tree'],'original_routes':parent['original_routes'],'empty_inventory_holds':parent['empty_inventory_holds'],'raw_theorems':newraw,'formal_observations':{x['name']:x for x in audit},'actual_computations':values,'candidate_manifest_sha256':file_hash(CONFIG),'formal_source_sha256':file_hash(FORMAL),'computation_source_sha256':file_hash(TESTS),'scoped_theorem_inventory':qualified,**failures,**inherited,**limits});v.save(out/RECORD,rec)
    d={'status':'R110_DIRECT_CONTEXT_ADVANCE','parent_direct_digest':pin['direct_digest'],'parent_mcp_digest':pin['mcp_digest'],'context_advance_key':rec['key'],'audit_capsule_digest':digest(mf),'imported_replay_digest':digest(replay),'delta_source_sha256':file_hash(p),'new_theorem_names':names,'general_theorems':17,'actual_theorems':1,'actual_computations':values,'raw_theorem_digests':{n:digest(x) for n,x in newraw.items()},'parent_source_recompiled':False,'delta_compilation_count':1,'imported_complete_proofs':TOTAL_RAW,'empty_inventory_hold_count':5,'unobserved_module_count':695,'fresh_application':{'observations':rows,'mcp_source':source},'scoped_theorem_inventory':qualified,**failures,**inherited,**limits}
    v.save(out/'direct.json',d);print('KUUOS_R110_DIRECT',json.dumps({'direct_digest':digest(d),'audits':TOTAL,'complete_proofs':TOTAL_RAW,'comparisons':values,'manifest':mf},sort_keys=True),flush=True);return d

def check_capsule(out,d):
    mf,r,rec=load(out/MANIFEST),load(out/REPLAY),load(out/RECORD);failure_digests(out,d,rec)
    need(d['r110_r1_failure_evidence_digest']==rec['r110_r1_failure_evidence_digest']==cfg['r110_r1_failure']['sha256'],'R110 R1 bound evidence')
    need(d['r110_r2_failure_evidence_digest']==rec['r110_r2_failure_evidence_digest']==cfg['r110_r2_failure']['sha256'],'R110 R2 bound evidence')
    need(d['r109_r2_infrastructure_failure_evidence_digest']==rec['r109_r2_infrastructure_failure_evidence_digest']==pin['r109_r2_infrastructure_failure_evidence_digest'],'R109 infrastructure lineage binding')
    need(load(out/PARENT/'r109-r2-recovery.json')==pin['recovery'],'R109 retained combined receipt')
    need(d['status']=='R110_DIRECT_CONTEXT_ADVANCE' and mf['schema']=='kuuos.codeai.r110.incremental-compiled-proof.v1' and mf['module']==IMPORT_MODULE and mf['module_path']==str(IMPORT_DIR/(MODULE+'.olean')) and mf['files']==module_files(out/CAP),'R110 compiled manifest')
    need(mf['parent_module']==pin['module'] and mf['parent_olean_sha256']==pin['olean_sha256'] and mf['parent_independent_run']==pin['recovery_run_id'] and mf['parent_imported_replay_digest']==pin['replay_digest'],'R110 parent binding')
    need(mf['source_sha256']==file_hash(out/SOURCE)==d['delta_source_sha256'] and (out/SOURCE).read_bytes()==d['fresh_application']['mcp_source'].encode() and (out/VIEW).read_bytes()==VIEW_TEXT.encode() and mf['view_sha256']==file_hash(out/VIEW),'R110 exact source and view')
    need(digest(mf)==d['audit_capsule_digest'] and digest(r)==mf['imported_replay_digest']==d['imported_replay_digest'] and mf['imported_audits']==TOTAL and mf['imported_complete_proofs']==TOTAL_RAW and mf['parent_source_recompiled'] is False and mf['delta_compilation_count']==1 and mf['proof_authority'] is False and mf['action_authority'] is False,'R110 replay scope')
    need(r['observations']==[{'name':x['name'],**{k:x[k] for k in fields}} for x in d['fresh_application']['observations']],'R110 replay rows')
    raw=historical_raw(out);need(set(raw).isdisjoint(rec['raw_theorems']),'R110 no raw overwrite');raw.update(rec['raw_theorems'])
    need(len(raw)==TOTAL_RAW and r['raw_proof_digests']=={n:digest(r81.canonical_raw(x)) for n,x in raw.items()},'R110 raw replay')
    need(rec['key']==d['context_advance_key']==r63.r62.gate.base.portable.seal(rec)['key'] and {n:digest(x) for n,x in rec['raw_theorems'].items()}==d['raw_theorem_digests'] and all(rec[k] is False and d[k] is False for k in boundary),'R110 sealed record')
    need(rec['scoped_theorem_inventory']==d['scoped_theorem_inventory']==scoped_inventory(load(out/r109.RECORD),rec['raw_theorems']),'R110 scoped inventory')
    return mf,r

def diagnostics(client,out,d):
    p=out/SOURCE;need(p.read_bytes()==d['fresh_application']['mcp_source'].encode(),'R110 diagnostic source');receipts=[]
    for severity,name in DIAG_FILES:
        args={'file_path':DIAG_SOURCE,'timeout_s':r81.DIAG_TIMEOUT,'severity':severity};raw=v.call_tool(client,'lean_diagnostic_messages',args);v.save(out/name,raw)
        print('KUUOS_R110_DIAGNOSTIC',json.dumps({'severity':severity,'result':v.structured(raw)},sort_keys=True),flush=True)
        need(r81.complete_diagnostic(raw),'R110 incomplete or non-clean '+severity);receipts.append({'severity':severity,'file':name,'request':args,'raw_sha256':file_hash(out/name)})
    m={'schema':'kuuos.codeai.r110.complete-severity-diagnostics.v1','source_sha256':file_hash(p),'mcp_version':v.EXPECTED_SERVER_VERSION,'full_source':True,'no_line_or_declaration_filter':True,'all_error_and_warning_severities':True,'info_and_hint_not_transferred':True,'timeout_s_per_call':r81.DIAG_TIMEOUT,'client_timeout_s':r81.DIAG_CLIENT_TIMEOUT,'pinned_diagnostics_api_blob':r81.DIAG_API_BLOB,'pinned_diagnostics_processor_blob':r81.DIAG_PROCESS_BLOB,'receipts':receipts};v.save(out/'mcp-diagnostic-coverage.json',m);return m

def verify_diagnostics(first,d,mp):
    m=load(first/'mcp-diagnostic-coverage.json')
    need(m['schema']=='kuuos.codeai.r110.complete-severity-diagnostics.v1' and m['source_sha256']==file_hash(first/SOURCE)==d['delta_source_sha256'] and digest(m)==mp['diagnostic_coverage_digest'] and m['mcp_version']==v.EXPECTED_SERVER_VERSION and m['pinned_diagnostics_api_blob']==r81.DIAG_API_BLOB and m['pinned_diagnostics_processor_blob']==r81.DIAG_PROCESS_BLOB and m['timeout_s_per_call']==r81.DIAG_TIMEOUT and m['client_timeout_s']==r81.DIAG_CLIENT_TIMEOUT and all(m[k] is True for k in ('full_source','no_line_or_declaration_filter','all_error_and_warning_severities','info_and_hint_not_transferred')) and len(m['receipts'])==2,'R110 diagnostic coverage')
    for item,(severity,name) in zip(m['receipts'],DIAG_FILES,strict=True):need(item=={'severity':severity,'file':name,'request':{'file_path':DIAG_SOURCE,'timeout_s':r81.DIAG_TIMEOUT,'severity':severity},'raw_sha256':file_hash(first/name)} and r81.complete_diagnostic(load(first/name)),'R110 diagnostic receipt')
    return m

def mcp(out):
    d=load(out/'direct.json');mf,replay=check_capsule(out,d);installed_matches(mf['files'])
    parent=out/PARENT;pd,pm=load(parent/'direct.json'),load(parent/'mcp.json')
    need(digest(pd)==pin['direct_digest'] and digest(pm)==pin['mcp_digest'] and pm['direct_digest']==pin['direct_digest'] and pm['mcp_version']==v.EXPECTED_SERVER_VERSION,'R110 MCP parent')
    prev={x['name']:(j,x) for j,x in enumerate(pd['fresh_application']['observations'])};need(len(prev)==PARENT_COUNT and set(prev).isdisjoint(d['new_theorem_names']),'R110 MCP disjoint inventory')
    version=v.server_version(['uvx','--from','lean-lsp-mcp=='+v.EXPECTED_SERVER_VERSION,'lean-lsp-mcp'],root)
    client=r81.transport.new_client('KuuOS R110 delta source diagnostics')
    try:coverage=diagnostics(client,out,d)
    finally:client.close()
    client=r81.transport.new_client('KuuOS R110 new compiled theorem audits');rows=[];origins=[]
    try:
        for j,row in enumerate(d['fresh_application']['observations']):
            name=row['name'];dest=out/f'mcp-verify-{j}.json'
            if name in prev:
                k,prior=prev[name];need(prior==row,'R110 exact prior row');copy_file(parent/f'mcp-verify-{k}.json',dest);raw=load(dest)
                origin={'name':name,'mode':'exact_reused','origin_run':pin['run_id'],'origin_job':pin['sandbox_job_id'],'parent_audit_index':k,'prior_origin':pm['audit_origins'][k],'receipt_sha256':file_hash(dest)}
            else:
                need(name in d['new_theorem_names'],'R110 new audit identity');installed_matches(mf['files']);args={'file_path':VIEW_PATH,'theorem_name':name,'scan_source':False}
                print('KUUOS_R110_VERIFY_START',json.dumps(args,sort_keys=True),flush=True);raw=client.request('tools/call',{'name':'lean_verify','arguments':args});v.save(dest,raw)
                origin={'name':name,'mode':'fresh_actual_mcp','receipt_sha256':file_hash(dest),'request':args,'audit_capsule_digest':digest(mf),'audit_view_sha256':mf['view_sha256']}
            val=v.structured(raw);ax=normalize(val['axioms']);need(raw['result']['isError'] is False and val['warnings']==[] and ax==row['axioms'] and set(ax)<=set(cfg['fixed_scope']['standard_axioms']),'R110 MCP axiom audit '+name)
            rows.append({'name':name,'axioms':ax});origins.append(origin)
    finally:client.close()
    reused=sum(x['mode']=='exact_reused' for x in origins);fresh=len(origins)-reused;need((reused,fresh,len(rows))==(PARENT_COUNT,NEW_COUNT,TOTAL),'R110 MCP counts');installed_matches(mf['files'])
    result={'status':'R110_REAL_MCP_GREEN','direct_digest':digest(d),'audits':rows,'audit_origins':origins,'parent_mcp_digest':pin['mcp_digest'],'reused_audit_count':reused,'new_audit_count':fresh,'fresh_full_source_diagnostics':True,'diagnostic_scope':'full_source_error_and_warning','diagnostic_source_scope':'new_delta_module_with_certified_parent_import','diagnostic_coverage_digest':digest(coverage),'mcp_version':v.EXPECTED_SERVER_VERSION,'version_output':version,'audit_transport':'incremental_compiled_import_exact_replay','audit_capsule_digest':digest(mf),'audit_view_sha256':mf['view_sha256'],'imported_replay_digest':digest(replay)};v.save(out/'mcp.json',result)
    print('KUUOS_R110_MCP',json.dumps({'mcp_digest':digest(result),'audited':TOTAL,'new_actual_mcp_audits':NEW_COUNT,'reused_actual_mcp_audits':PARENT_COUNT},sort_keys=True),flush=True)

def independent(d,first,out):
    a,mp=load(first/'direct.json'),load(first/'mcp.json');mf,replay=check_capsule(out,d);prior,preplay=check_capsule(first,a)
    need(a==d and prior==mf and preplay==replay and mp['status']=='R110_REAL_MCP_GREEN' and mp['direct_digest']==digest(d) and mp['parent_mcp_digest']==pin['mcp_digest'] and mp['reused_audit_count']==PARENT_COUNT and mp['new_audit_count']==NEW_COUNT and mp['fresh_full_source_diagnostics'] is True and mp['diagnostic_scope']=='full_source_error_and_warning' and mp['diagnostic_source_scope']=='new_delta_module_with_certified_parent_import' and mp['audit_transport']=='incremental_compiled_import_exact_replay' and mp['audit_capsule_digest']==digest(prior) and mp['audit_view_sha256']==prior['view_sha256'] and mp['imported_replay_digest']==digest(replay) and mp['mcp_version']==v.EXPECTED_SERVER_VERSION,'R110 independent receipt binding')
    coverage=verify_diagnostics(first,d,mp)
    for name in ('mcp-diagnostic-coverage.json','mcp-diagnostics.json','mcp-diagnostics-warning.json'):copy_file(first/name,out/name)
    parent=out/PARENT;pd,pm=load(parent/'direct.json'),load(parent/'mcp.json');rows=d['fresh_application']['observations'];origins=mp['audit_origins'];need(len(mp['audits'])==len(origins)==len(rows)==TOTAL,'R110 independent MCP inventory')
    reused=fresh=0
    for j,row in enumerate(rows):
        p=first/f'mcp-verify-{j}.json';raw=load(p);val=v.structured(raw);origin=origins[j]
        need(raw['result']['isError'] is False and val['warnings']==[] and normalize(val['axioms'])==row['axioms']==mp['audits'][j]['axioms'] and set(row['axioms'])<=set(cfg['fixed_scope']['standard_axioms']) and row['name']==mp['audits'][j]['name']==origin['name'] and origin['receipt_sha256']==file_hash(p),'R110 independent MCP receipt')
        if origin['mode']=='exact_reused':
            k=origin['parent_audit_index'];need(0<=k<PARENT_COUNT and origin['origin_run']==pin['run_id'] and origin['origin_job']==pin['sandbox_job_id'] and pd['fresh_application']['observations'][k]==row and origin['prior_origin']==pm['audit_origins'][k],'R110 exact prior origin');compare_file(parent/f'mcp-verify-{k}.json',p);reused+=1
        else:
            need(origin['mode']=='fresh_actual_mcp' and row['name'] in d['new_theorem_names'] and origin['request']=={'file_path':VIEW_PATH,'theorem_name':row['name'],'scan_source':False} and origin['audit_capsule_digest']==digest(prior) and origin['audit_view_sha256']==prior['view_sha256'],'R110 fresh origin');fresh+=1
        copy_file(p,out/p.name)
    need((reused,fresh)==(PARENT_COUNT,NEW_COUNT),'R110 exact independent MCP count');copy_file(first/'mcp.json',out/'mcp.json')
    scope=load(out/'historical-scope.json')
    for folder in (out,first):
        ob=load(folder/'main-observations.json');r81.r69.observation_pair_valid(scope,ob['before'],ob['after'])
    for name in (*files,RECORD,'direct.json','historical-scope.json','script-bridge.json','script-observation-bridge-r69.json','formal-source.lean',COMPUTE+'.lean',COMPUTE+'.json','candidate-manifest.json',SOURCE,VIEW,MANIFEST,REPLAY,'CapsuleObservation.lean',*history):compare_file(out/name,first/name)
    for folder in (CAP,*parents,*('parent-r'+str(i)+'-receipts' for i in range(54,110)),*cfg['retained_failure_directories'],'r110-r1-failure','r110-r2-failure'):tree_equal(out/folder,first/folder)
    installed_matches(mf['files'])
    result={k:x for k,x in d.items() if k!='fresh_application'}
    result.update({'status':'R110_INDEPENDENT_CONTEXT_ADVANCE_GREEN','direct_digest':digest(d),'mcp_digest':digest(mp),'mcp_audits':TOTAL,'mcp_new_audits':NEW_COUNT,'mcp_reused_audits':PARENT_COUNT,'diagnostic_coverage_digest':digest(coverage),'fresh_full_source_mcp_diagnostics':True,'parent_bytes_preserved':True,'raw_new_proofs_equal':True,'raw_type_and_proof_equal':True,'compiled_file_bytes_equal':True,'imported_replay_equal':True,'actual_computation_bytes_equal':True,'parent_source_recompiled':False,'independent_delta_compilation_count':1,'scoped_inventory_independent_verified':True})
    v.save(out/'independent.json',result);print('KUUOS_R110_INDEPENDENT',json.dumps(result,sort_keys=True),flush=True)

def main():
    parser=argparse.ArgumentParser();parser.add_argument('--phase',choices=('candidate-preflight','preflight','fetch-parent','direct','mcp','independent'),required=True);parser.add_argument('--out',type=Path)
    for x in ('r109-local','r109-independent','first'):parser.add_argument('--'+x,type=Path)
    a=parser.parse_args()
    if a.phase in ('candidate-preflight','preflight'):
        c=config_check(a.phase=='preflight');print(json.dumps({'status':'STATIC_SOURCE_HASH_MATCH_ONLY','theorem_candidates':len(c['new_theorem_candidates']),'comparison_candidates':len(c['expected_comparison_names']),'parent_source_hashes_checked':a.phase=='preflight','lean_executed':False},sort_keys=True));return
    activate()
    if a.phase=='fetch-parent':fetch_parent(a);return
    need(a.out is not None,'required --out');out=a.out.resolve();need(out==root/IMPORT_DIR,'R110 exact isolated runner path')
    if a.phase=='mcp':mcp(out);return
    need(a.r109_local is not None and a.r109_independent is not None,'required R109 parent pair')
    if a.phase=='independent':need(a.first is not None,'required sandbox receipt')
    out.mkdir(parents=True,exist_ok=False);d=direct(a,out)
    if a.phase=='independent':independent(d,a.first,out)

if __name__=='__main__':main()

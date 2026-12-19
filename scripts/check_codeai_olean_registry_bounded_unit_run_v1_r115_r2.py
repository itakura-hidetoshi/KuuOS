#!/usr/bin/env python3
"""R115 candidate. Admit original R114 R3 sandbox and exact independent restart; compile only bounded unit-run delta."""

from __future__ import annotations
import argparse, hashlib, json, re, shutil, os
from pathlib import Path
HERE = Path(__file__).resolve().parent
FORMAL = HERE/'lean_probes/codeai_registry_bounded_unit_run_v1_r2.lean'
TESTS = HERE/'lean_probes/codeai_registry_bounded_unit_run_v1_tests.lean'
CONFIG = HERE/'lean_probes/R115_R2_candidate_manifest.json'
CONFIG_SHA = '520e8a8fd1d24b6c13e2dc69ea222e2f741562e6c09b8f410149889acae97c60'
MODULE = 'BoundedUnitRunR115'
IMPORT_DIR = Path('artifacts/olean-r115')
IMPORT_MODULE = 'artifacts.«olean-r115».BoundedUnitRunR115'
SOURCE = MODULE+'.lean'
VIEW = 'McpCapsuleApplication.lean'
VIEW_TEXT = 'import '+IMPORT_MODULE+'\n'
CAP = 'audit-capsule'
MANIFEST = 'r115-audit-capsule.json'
REPLAY = 'r115-imported-replay.json'
RECORD = 'registry-bounded-unit-run-v1.json'
COMPUTE = 'bounded-unit-run-computation'
PARENT = 'parent-r114-receipts'
PARENT_CAP = 'parent-r114-audit-capsule'
DIAG_FILES = (('error','mcp-diagnostics.json'),('warning','mcp-diagnostics-warning.json'))
DIAG_SOURCE = str(IMPORT_DIR/SOURCE)
VIEW_PATH = str(IMPORT_DIR/VIEW)
PARENT_COUNT, NEW_COUNT, TOTAL, PARENT_RAW, TOTAL_RAW = 913, 18, 931, 814, 832
NEW_SCOPED = {
    "r115_min_unit_succ": "KuuOSR115.min_unit_succ",
    "r115_unit_false_length": "KuuOSR115.unit_false_length",
    "r115_length_zero_not_ready": "KuuOSR115.length_zero_not_ready",
    "r115_certified_remaining_length": "KuuOSR115.certified_remaining_length",
    "r115_run_units_zero": "KuuOSR115.run_units_zero",
    "r115_run_units_stopped": "KuuOSR115.run_units_stopped",
    "r115_run_units_index": "KuuOSR115.run_units_index",
    "r115_run_units_length": "KuuOSR115.run_units_length",
    "r115_run_units_finish": "KuuOSR115.run_units_finish",
    "r115_run_units_stop_iff": "KuuOSR115.run_units_stop_iff",
    "r115_run_units_checkpoint": "KuuOSR115.run_units_checkpoint",
    "r115_run_units_tail": "KuuOSR115.run_units_tail",
    "r115_run_units_batch": "KuuOSR115.run_units_batch",
    "r115_run_all_index": "KuuOSR115.run_all_index",
    "r115_run_all_stopped": "KuuOSR115.run_all_stopped",
    "r115_run_all_next_none": "KuuOSR115.run_all_next_none",
    "r115_run_all_final": "KuuOSR115.run_all_final"
}
PARENT_SCOPED = {
    "r114_unit_split_head": [
        "KuuOSR114.unit_split_head"
    ],
    "r114_unit_split_tail": [
        "KuuOSR114.unit_split_tail"
    ],
    "r114_unit_ready_iff_length": [
        "KuuOSR114.unit_ready_iff_length"
    ],
    "r114_unit_not_ready_empty": [
        "KuuOSR114.unit_not_ready_empty"
    ],
    "r114_unit_head_count": [
        "KuuOSR114.unit_head_count"
    ],
    "r114_unit_partition": [
        "KuuOSR114.unit_partition"
    ],
    "r114_unit_tail_count": [
        "KuuOSR114.unit_tail_count"
    ],
    "r114_unit_tail_decreases": [
        "KuuOSR114.unit_tail_decreases"
    ],
    "r114_unit_core_exact": [
        "KuuOSR114.unit_core_exact"
    ],
    "r114_advance_unit_matches": [
        "KuuOSR114.advance_unit_matches"
    ],
    "r114_advance_unit_tail": [
        "KuuOSR114.advance_unit_tail"
    ],
    "r114_advance_unit_count": [
        "KuuOSR114.advance_unit_count"
    ],
    "r114_advance_unit_progress": [
        "KuuOSR114.advance_unit_progress"
    ],
    "r114_certified_unit_ready_iff_budget": [
        "KuuOSR114.certified_unit_ready_iff_budget"
    ],
    "r114_next_unit_accept": [
        "KuuOSR114.next_unit_accept"
    ],
    "r114_next_unit_reject": [
        "KuuOSR114.next_unit_reject"
    ],
    "r114_next_unit_none_iff": [
        "KuuOSR114.next_unit_none_iff"
    ],
    "r114_next_unit_progress": [
        "KuuOSR114.next_unit_progress"
    ],
    "r114_unit_finish_invariant": [
        "KuuOSR114.unit_finish_invariant"
    ],
    "r114_stopped_finish_exact": [
        "KuuOSR114.stopped_finish_exact"
    ]
}

def need(ok,msg):
    if not ok: raise RuntimeError(msg)

def file_hash(p): return hashlib.sha256(p.read_bytes()).hexdigest()

def config_check(check_parent_sources=True):
    need(file_hash(CONFIG)==CONFIG_SHA,'R115 pinned manifest')
    c=json.loads(CONFIG.read_text(encoding='utf-8'))
    for item,p in zip(c['files'],(FORMAL,TESTS),strict=True):
        need(item=={'name':p.name,'sha256':file_hash(p),'bytes':p.stat().st_size},'R115 exact source '+p.name)
    names=['KuuOSR115.'+n for n in re.findall(r'^theorem ([A-Za-z0-9_]+)',FORMAL.read_text(encoding='utf-8'),re.M)]
    checks=re.findall(r'^\s*\("([a-z0-9_]+)",',TESTS.read_text(encoding='utf-8'),re.M)
    need(names==c['new_theorem_candidates'] and len(set(names))==NEW_COUNT,'R115 declaration inventory')
    need(checks==c['expected_comparison_names'] and len(set(checks))==c['expected_comparison_count']==16,'R115 comparison inventory')
    need(set(c['required_direct_references'])<=set(names),'R115 reference inventory')
    need(FORMAL.read_text(encoding='utf-8').startswith('import '+c['parent']['module']+'\n') and TESTS.read_text(encoding='utf-8').startswith(VIEW_TEXT),'R115 exact imports')
    need(not re.search(r'\b(sorry|admit|axiom)\b',FORMAL.read_text(encoding='utf-8')),'R115 explicit untrusted tokens')
    need(all(x is False for x in c['authority'].values()),'R115 authority boundary')
    if check_parent_sources:
        for n,h in c['parent_source_pins'].items(): need(file_hash(HERE.parent/n)==h,'R114 immutable source '+n)
    return c

def activate():
    global r114,restart,recovery,r81,r76,r63,v,root,load,digest,normalize,fields,cfg,pin,files,history,parents,boundary,checks,copy_file,copy_tree,compare_file,tree_equal
    cfg=config_check();pin=cfg['parent']
    import check_codeai_olean_registry_unit_schedule_v1_r114_r3 as r114
    import check_codeai_olean_registry_unit_schedule_v1_r114_r3_restart as restart
    r114.activate()
    recovery=r114.recovery
    r81,r76,r63,v=r114.r81,r114.r76,r114.r63,r114.v
    root,load,digest,normalize,fields=r114.root,r114.load,r114.digest,r114.normalize,r114.fields
    copy_file,copy_tree,compare_file,tree_equal=r114.copy_file,r114.copy_tree,r114.compare_file,r114.tree_equal
    files=(*r114.files,r114.RECORD)
    history=(*r114.history,'parent-r114-raw-replay.json')
    parents=(*r114.parents[:-2],PARENT_CAP,'capsule','joint-capsule')
    boundary=tuple(dict.fromkeys((*r114.boundary,'global_termination_proved','monotone_progress_proved')))
    checks=set(cfg['expected_comparison_names'])
    need(r114.cfg['retained_failure_directories']+r114.cfg['new_failure_directories']+['r114-r3-independent-interruption']==cfg['retained_failure_directories'],'R115 exact failure inventory')
    need(str(r81.r66.PINNED_HEAD)==cfg['fixed_scope']['canonical_head'] and str(r81.r66.PINNED_TREE)==cfg['fixed_scope']['canonical_tree'],'R115 fixed historical root')

def parent_api():
    r114.parent_api()
    restart.origin_api(restart.pins())
    api=v.cache.api;run=api('actions/runs/'+str(pin['restart_run_id']))
    need(run['id']==pin['restart_run_id'] and run['head_sha']==pin['restart_head'] and run['head_commit']['tree_id']==pin['restart_tree'] and run['run_attempt']==1 and run['status']=='completed' and run['conclusion']=='success','R114 restarted workflow')
    j=api('actions/jobs/'+str(pin['restart_job_id']))
    need(j['id']==pin['restart_job_id'] and j['run_id']==pin['restart_run_id'] and j['head_sha']==pin['restart_head'] and j['status']=='completed' and j['conclusion']=='success' and all(s['status']=='completed' and s['conclusion']=='success' for s in j['steps']),'R114 restart job')
    need({'Verify immutable R114 R3 source and interruption evidence','Restart independent R114 R3 only using exact original sandbox artifact','Run actions/upload-artifact@v4'}<={s['name'] for s in j['steps']},'R114 restart gates')
    for tag,rid,head in (('local',pin['run_id'],pin['head']),('independent',pin['restart_run_id'],pin['restart_head'])):
        x=api('actions/artifacts/'+str(pin['artifact_'+tag+'_id']))
        need(x['id']==pin['artifact_'+tag+'_id'] and x['name']==pin['artifact_'+tag+'_name'] and x['digest']=='sha256:'+pin['artifact_'+tag+'_sha256'] and x['size_in_bytes']==pin['artifact_'+tag+'_bytes'] and not x['expired'] and x['workflow_run']['id']==rid and x['workflow_run']['head_sha']==head,'R114 exact artifact '+tag)

def fetch_parent(a):
    parent_api()
    for tag,path in (('local',a.r114_local),('independent',a.r114_independent)):
        need(path is not None,'required parent artifact path')
        p={k:pin['artifact_'+tag+'_'+k] for k in ('id','name','sha256','bytes')}
        verified=recovery.download_exact(p,path.resolve())
        print('KUUOS_R115_VERIFIED_PARENT_ARCHIVE',json.dumps(verified,sort_keys=True),flush=True)

def retain_r115_r1_failure(out):
    fixed=cfg['r115_r1_failure'];p=HERE.parent/fixed['path']
    need(file_hash(p)==fixed['sha256'],'R115 R1 pinned failure evidence')
    e=load(p);api=v.cache.api;run=api('actions/runs/'+str(e['run_id']))
    need(e['run_id']==fixed['run_id'] and run['id']==e['run_id'] and run['head_sha']==e['head'] and run['head_commit']['tree_id']==e['tree'] and run['run_attempt']==e['attempt'] and run['status']=='completed' and run['conclusion']=='failure','R115 R1 exact failed run')
    job=api('actions/jobs/'+str(e['sandbox_job_id']))
    need(job['id']==e['sandbox_job_id'] and job['run_id']==e['run_id'] and job['head_sha']==e['head'] and job['status']=='completed' and job['conclusion']=='failure','R115 R1 exact failed job')
    need(any(s['number']==e['failed_step'] and s['name']==e['failed_step_name'] and s['status']=='completed' and s['conclusion']=='failure' for s in job['steps']),'R115 R1 exact failed Lean step')
    need(all(any(s['number']==i and s['status']=='completed' and s['conclusion']=='success' for s in job['steps']) for i in (11,12,16)),'R115 R1 parent and artifact steps')
    ind=api('actions/jobs/'+str(e['independent_job_id']))
    need(ind['id']==e['independent_job_id'] and ind['run_id']==e['run_id'] and ind['head_sha']==e['head'] and ind['status']=='completed' and ind['conclusion']=='skipped','R115 R1 independent skipped')
    art=api('actions/artifacts/'+str(e['artifact_id']))
    need(art['id']==fixed['artifact_id']==e['artifact_id'] and art['name']==e['artifact_name'] and art['digest']=='sha256:'+e['artifact_sha256'] and art['size_in_bytes']==e['artifact_bytes'] and not art['expired'] and art['workflow_run']['id']==e['run_id'] and art['workflow_run']['head_sha']==e['head'],'R115 R1 failed artifact metadata')
    folder=out/'r115-r1-failure';folder.mkdir()
    copy_file(p,folder/'evidence.json')

def failure_digests(out,*records):
    f=r114.failure_digests(out,*records)
    folder=out/'r114-r3-independent-interruption';e=folder/'evidence.json'
    need({p.name for p in folder.iterdir()}=={'evidence.json'} and e.is_file() and not e.is_symlink(),'R114 interruption evidence')
    k='r114_r3_independent_interruption_evidence_digest';f[k]=recovery.stream_hash(e)
    need(set(f)=={n.replace('-','_')+'_evidence_digest' for n in cfg['retained_failure_directories']},'R115 exact 26 failure inventory')
    for k,h in f.items():need(h==pin[k] and all(k not in x or x[k]==h for x in records),'R115 fixed failure '+k)
    key='r115_r1_failure_evidence_digest';h=file_hash(out/'r115-r1-failure'/'evidence.json')
    need(h==cfg['r115_r1_failure']['sha256'] and all(key not in x or x[key]==h for x in records),'R115 R1 failure binding')
    f[key]=h
    return f

def release_parent_extractions(a):
    need(os.environ.get('GITHUB_ACTIONS')=='true' and Path(os.environ['GITHUB_WORKSPACE']).resolve()==root.resolve(),'runner-only release')
    before=shutil.disk_usage(root).free
    for name,p in (('r114-local',a.r114_local),('r114-independent',a.r114_independent)):
        need(p.resolve()==root.resolve()/name and p.is_dir() and not p.is_symlink(),'exact disposable extraction '+name)
        shutil.rmtree(p)
        need(not p.exists(),'released '+name)
    after=shutil.disk_usage(root).free
    need(after>=before and after>=6*1024**3,'HOLD insufficient free disk after verified parent admission')
    print('KUUOS_R115_PARENT_RELEASE',json.dumps({'free_bytes_before':before,'free_bytes_after':after},sort_keys=True),flush=True)


def historical_raw(out):
    raw={}
    for name in history:
        x=load(out/name);need(set(raw).isdisjoint(x),'historical raw overlap');raw.update(x)
    need(len(raw)==PARENT_RAW,'R114 complete proof inventory');return raw

def module_files(folder):
    allowed=(MODULE+'.olean',MODULE+'.olean.server',MODULE+'.olean.private')
    entries=list(folder.iterdir());actual={p.name for p in entries}
    need(actual in ({allowed[0]},set(allowed)) and all(p.is_file() and not p.is_symlink() for p in entries),'R115 exact module parts')
    return [{'name':n,'sha256':file_hash(folder/n),'bytes':(folder/n).stat().st_size} for n in allowed if n in actual]

def parent_module_files(): return [{'name':'UnitScheduleR114.olean','sha256':pin['olean_sha256'],'bytes':pin['olean_bytes']}]

def install_parents(out):
    r114.install_parents(out)
    r114.r113.r112.r111.r110.r109.r108.r107.r106.r105.r104.r103.r102.r101.r100.r99.r98.r97.r96.r95.r94.r93.install_delta(r114,out/PARENT_CAP,parent_module_files())

def installed_matches(fs):
    r114.installed_matches(parent_module_files())
    need(module_files(root/'.lake/build/lib/lean'/IMPORT_DIR)==fs,'R115 installed module identity')

def admit(a,out,scope,bridge,extension):
    parent_api();retain_r115_r1_failure(out);left,right=a.r114_local,a.r114_independent
    need(load(right/'r114-r3-independent-restart.json')==pin['restart'],'R114 exact restart receipt')
    need(recovery.stream_hash(right/'independent.json')==pin['independent_receipt_sha256'],'R114 independent receipt bytes')
    shutil.copytree(right/'r114-r3-independent-interruption',out/'r114-r3-independent-interruption')
    d,mp,ind=load(left/'direct.json'),load(left/'mcp.json'),load(right/'independent.json')
    need(d==load(right/'direct.json') and mp==load(right/'mcp.json') and digest(d)==pin['direct_digest'] and digest(mp)==pin['mcp_digest'],'R114 exact direct and MCP')
    need(mp['status']=='R114_REAL_MCP_GREEN' and mp['direct_digest']==pin['direct_digest'] and ind['status']=='R114_INDEPENDENT_UNIT_SCHEDULE_GREEN' and ind['direct_digest']==pin['direct_digest'] and ind['mcp_digest']==pin['mcp_digest'],'R114 independent binding')
    need(all(ind[k] is True for k in ('parent_bytes_preserved','raw_new_proofs_equal','actual_computation_bytes_equal','raw_type_and_proof_equal','compiled_file_bytes_equal','imported_replay_equal')) and (ind['mcp_audits'],ind['mcp_new_audits'],ind['mcp_reused_audits'],ind['imported_complete_proofs'])==(913,21,892,814),'R114 independent counts')
    need(d['parent_source_recompiled'] is False and ind['parent_source_recompiled'] is False and d['delta_compilation_count']==ind['independent_delta_compilation_count']==1,'R114 delta-only compilation')
    rows=d['fresh_application']['observations'];need(len(rows)==len({x['name'] for x in rows})==PARENT_COUNT and [{'name':x['name'],'axioms':x['axioms']} for x in rows]==mp['audits'],'R114 audit inventory')
    m1,r1=r114.check_capsule(left,d);m2,r2=r114.check_capsule(right,d)
    need(m1==m2 and digest(m1)==pin['manifest_digest'] and r1==r2 and digest(r1)==pin['replay_digest'] and m1['files']==parent_module_files(),'R114 module pair')
    cov=r114.verify_diagnostics(left,d,mp)
    need(digest(cov)==pin['diagnostics_digest']==ind['diagnostic_coverage_digest'] and mp['reused_audit_count']==892 and mp['new_audit_count']==21 and len(mp['audit_origins'])==PARENT_COUNT and mp['audit_capsule_digest']==pin['manifest_digest'] and mp['imported_replay_digest']==pin['replay_digest'] and mp['fresh_full_source_diagnostics'] is True,'R114 diagnostics and receipts')
    for name in files: compare_file(left/name,right/name);copy_file(left/name,out/name)
    rec=load(out/r114.RECORD)
    need(rec['key']==pin['key']==r63.r62.gate.base.portable.seal(rec)['key'] and len(rec['original_routes'])==2 and len(rec['empty_inventory_holds'])==5,'R114 sealed record')
    need(rec['historical_scope_digest']==r81.SCOPE==digest(scope) and rec['script_bridge_digest']==r81.BRIDGE==digest(bridge) and rec['r69_additive_observation_digest']==r81.EXTENSION==digest(extension),'R114 exact historical scope')
    need({n:digest(x) for n,x in rec['raw_theorems'].items()}==d['raw_theorem_digests'] and all(d.get(k) is False and rec.get(k) is False for k in r114.boundary),'R114 raw proof and boundary')
    need(all(set(names)<=set(rec['raw_theorems']) for names in PARENT_SCOPED.values()) and ind['scoped_inventory_independent_verified'] is True and ind['scoped_theorem_inventory']==rec['scoped_theorem_inventory']==d['scoped_theorem_inventory'],'R114 scoped theorem inventory')
    for folder in cfg['retained_failure_directories']:
        if folder!='r114-r3-independent-interruption':copy_tree(left/folder,right/folder,out/folder)
    failure_digests(out,d,rec,ind)
    receipt=out/PARENT;receipt.mkdir()
    copy_file(right/'r114-r3-independent-restart.json',receipt/'r114-r3-independent-restart.json')
    for name,src in (('direct.json',left),('mcp.json',left),('independent.json',right)):copy_file(src/name,receipt/name)
    for name in ('formal-source.lean',r114.COMPUTE+'.lean',r114.COMPUTE+'.json','candidate-manifest.json','historical-scope.json','script-bridge.json','script-observation-bridge-r69.json',r114.SOURCE,r114.VIEW,r114.MANIFEST,r114.REPLAY,'CapsuleObservation.lean','mcp-diagnostic-coverage.json','mcp-diagnostics.json','mcp-diagnostics-warning.json',*r114.history):
        compare_file(left/name,right/name);copy_file(left/name,receipt/name)
    for name,field in (('formal-source.lean','formal_source_sha256'),(r114.COMPUTE+'.lean','computation_source_sha256'),('candidate-manifest.json','candidate_manifest_sha256')):need(file_hash(receipt/name)==rec[field],'R114 source lineage '+name)
    need(load(receipt/(r114.COMPUTE+'.json'))==rec['actual_computations'],'R114 computation lineage')
    for label,src in (('sandbox',left),('independent',right)):
        ob=load(src/'main-observations.json');r81.r69.observation_pair_valid(scope,ob['before'],ob['after']);copy_file(src/'main-observations.json',receipt/(label+'-main-observations.json'))
    for j,row in enumerate(rows):
        name=f'mcp-verify-{j}.json';compare_file(left/name,right/name)
        raw=load(left/name);val=v.structured(raw);origin=mp['audit_origins'][j]
        need(raw['result']['isError'] is False and val['warnings']==[] and normalize(val['axioms'])==row['axioms']==mp['audits'][j]['axioms'] and set(row['axioms'])<=set(cfg['fixed_scope']['standard_axioms']) and row['name']==mp['audits'][j]['name']==origin['name'] and origin['receipt_sha256']==file_hash(left/name),'R114 exact MCP '+row['name'])
        copy_file(left/name,receipt/name)
    for folder in r114.parents:copy_tree(left/folder,right/folder,out/folder)
    copy_tree(left/r114.CAP,right/r114.CAP,out/PARENT_CAP)
    for i in range(54,114):
        folder=f'parent-r{i}-receipts';copy_tree(left/folder,right/folder,out/folder)
    previous=d
    for i in range(113,80,-1):
        ancestor=load(out/f'parent-r{i}-receipts'/'direct.json');need(digest(ancestor)==previous['parent_direct_digest'],'historical direct link R'+str(i));previous=ancestor
    for name in r114.history:compare_file(left/name,right/name);copy_file(left/name,out/name)
    v.save(out/'parent-r114-raw-replay.json',rec['raw_theorems'])
    need(len(historical_raw(out))==PARENT_RAW,'R114 retained proof history');install_parents(out)
    return d,mp,rec

def scoped_inventory(parent,newraw):
    need(all(n in newraw for n in NEW_SCOPED.values()),'R115 scoped theorem inventory')
    need(all(set(ns)<=set(parent['raw_theorems']) for ns in PARENT_SCOPED.values()),'R114 scoped theorem inventory')
    return {'historical_flags_not_overwritten':True,'parent_receipt_digest':pin['direct_digest'],'parent_scoped_theorem_names':PARENT_SCOPED,'parent_scoped_theorem_inventory':parent['scoped_theorem_inventory'],'new_scoped_theorem_names':NEW_SCOPED,'fixed_context_only':True,'first_obligation_sufficient':False,'monotone_progress_proved':False,'global_termination_proved':False,'action_authority':False}

def direct(a,out):
    scope=r81.r66.observe_historical_scope();bridge=r81.r68.script_bridge(scope);extension=r81.r69.additive_bridge(scope,bridge);before=r81.r69.observe_live_r3(scope)
    for name,value in (('historical-scope.json',scope),('script-bridge.json',bridge),('script-observation-bridge-r69.json',extension)):v.save(out/name,value)
    pd,pm,parent=admit(a,out,scope,bridge,extension)
    release_parent_extractions(a)
    formal=FORMAL.read_text(encoding='utf-8');tests=TESTS.read_text(encoding='utf-8')
    for n,p in (('formal-source.lean',FORMAL),(COMPUTE+'.lean',TESTS),('candidate-manifest.json',CONFIG)):copy_file(p,out/n)
    names=sorted(cfg['new_theorem_candidates']);expected=cfg['required_direct_references'];selected=[{'name':n,'expected_direct_refs':expected.get(n,[])} for n in names]
    source=formal+'\n'+tests[len(VIEW_TEXT):]+'\n'+r76.observer(out,names)+v.suffix(names)
    cap=out/CAP;cap.mkdir();p=out/SOURCE
    log=r81.run_lean_with_diagnostics(['--root='+str(root),'-o',str(cap/(MODULE+'.olean'))],p,source)
    audit=r81.read_direct_with_dependency_diagnostics(log,selected);newraw=r76.raw_audit(log,{x['name']:x for x in audit},names)
    marker='KUUOS_R115_COMPUTE ';values=[json.loads(l[len(marker):]) for l in log.splitlines() if l.startswith(marker)]
    need(len(values)==1 and set(values[0])==checks and all(x is True for x in values[0].values()),'R115 all 16 comparisons');v.save(out/(COMPUTE+'.json'),values)
    fs=module_files(cap);dest=root/'.lake/build/lib/lean'/IMPORT_DIR;dest.mkdir(parents=True,exist_ok=False)
    for item in fs:copy_file(cap/item['name'],dest/item['name'])
    installed_matches(fs)
    rows=sorted(pd['fresh_application']['observations']+audit,key=lambda x:x['name']);need(len(rows)==len({x['name'] for x in rows})==TOTAL,'R115 declaration inventory')
    raw=historical_raw(out);need(set(raw).isdisjoint(newraw),'R115 raw overwrite forbidden');raw.update(newraw);need(len(raw)==TOTAL_RAW,'R115 complete proof inventory')
    imported=VIEW_TEXT+'\n'+r76.observer(out,sorted(raw))+v.suffix([x['name'] for x in rows]);ilog=r81.run_lean_with_diagnostics([],out/'CapsuleObservation.lean',imported)
    obs=r81.read_direct_with_dependency_diagnostics(ilog,[{'name':x['name'],'expected_direct_refs':x['expected_direct_refs']} for x in rows]);need(len(obs)==TOTAL and [x['name'] for x in obs]==[x['name'] for x in rows],'R115 replay inventory')
    for x,y in zip(obs,rows,strict=True):need(all(x[k]==y[k] for k in fields),'R115 kernel replay mismatch '+y['name'])
    iraw=r76.raw_audit(ilog,{x['name']:x for x in obs},raw)
    need({n:r81.canonical_raw(x) for n,x in iraw.items()}=={n:r81.canonical_raw(x) for n,x in raw.items()},'R115 raw replay')
    replay={'observations':[{'name':x['name'],**{k:x[k] for k in fields}} for x in obs],'raw_proof_digests':{n:digest(r81.canonical_raw(x)) for n,x in iraw.items()}}
    v.save(out/REPLAY,replay);(out/VIEW).write_text(VIEW_TEXT,encoding='utf-8')
    mf={'schema':'kuuos.codeai.r115.incremental-compiled-proof.v1','module':IMPORT_MODULE,'module_path':str(IMPORT_DIR/(MODULE+'.olean')),'files':fs,'parent_module':pin['module'],'parent_olean_sha256':pin['olean_sha256'],'parent_independent_run':pin['restart_run_id'],'parent_imported_replay_digest':pin['replay_digest'],'source_sha256':file_hash(p),'view_sha256':file_hash(out/VIEW),'imported_replay_digest':digest(replay),'imported_audits':TOTAL,'imported_complete_proofs':TOTAL_RAW,'parent_source_recompiled':False,'delta_compilation_count':1,'proof_authority':False,'action_authority':False};v.save(out/MANIFEST,mf)
    after=r81.r69.observe_live_r3(scope);r81.r69.observation_pair_valid(scope,before,after);v.save(out/'main-observations.json',{'before':before,'after':after})
    inherited={k:True for k in r114.r113.r112.r111.r110.r109.r108.r107.r106.r105.r104.r103.r102.r101.r100.r99.r98.r97.r96.r95.r94.r93.INHERITED};need(all(parent.get(k) is True and pd.get(k) is True for k in inherited),'R114 inherited claims')
    limits={k:False for k in boundary};failures=failure_digests(out,pd,parent);qualified=scoped_inventory(parent,newraw)
    rec=r63.r62.gate.base.portable.seal({'schema':'kuuos.codeai.registry-bounded-unit-run.v1','parent_key':pin['key'],'parent_direct_digest':pin['direct_digest'],'parent_mcp_digest':pin['mcp_digest'],'parent_manifest_digest':pin['manifest_digest'],'historical_scope_digest':digest(scope),'script_bridge_digest':digest(bridge),'r69_additive_observation_digest':digest(extension),'source_head':cfg['fixed_scope']['canonical_head'],'source_tree':cfg['fixed_scope']['canonical_tree'],'original_routes':parent['original_routes'],'empty_inventory_holds':parent['empty_inventory_holds'],'raw_theorems':newraw,'formal_observations':{x['name']:x for x in audit},'actual_computations':values,'candidate_manifest_sha256':file_hash(CONFIG),'formal_source_sha256':file_hash(FORMAL),'computation_source_sha256':file_hash(TESTS),'scoped_theorem_inventory':qualified,**failures,**inherited,**limits});v.save(out/RECORD,rec)
    d={'status':'R115_DIRECT_BOUNDED_UNIT_RUN','parent_direct_digest':pin['direct_digest'],'parent_mcp_digest':pin['mcp_digest'],'bounded_unit_run_key':rec['key'],'audit_capsule_digest':digest(mf),'imported_replay_digest':digest(replay),'delta_source_sha256':file_hash(p),'new_theorem_names':names,'general_theorems':17,'actual_theorems':1,'actual_computations':values,'raw_theorem_digests':{n:digest(x) for n,x in newraw.items()},'parent_source_recompiled':False,'delta_compilation_count':1,'imported_complete_proofs':TOTAL_RAW,'empty_inventory_hold_count':5,'unobserved_module_count':695,'fresh_application':{'observations':rows,'mcp_source':source},'scoped_theorem_inventory':qualified,**failures,**inherited,**limits}
    v.save(out/'direct.json',d);print('KUUOS_R115_DIRECT',json.dumps({'direct_digest':digest(d),'audits':TOTAL,'complete_proofs':TOTAL_RAW,'comparisons':values,'manifest':mf},sort_keys=True),flush=True);return d

def check_capsule(out,d):
    mf,r,rec=load(out/MANIFEST),load(out/REPLAY),load(out/RECORD);failure_digests(out,d,rec)
    need(all(d[k]==rec[k]==h for k,h in failure_digests(out,d,rec).items()),'R115 retained failure bindings')
    need(d['r115_r1_failure_evidence_digest']==rec['r115_r1_failure_evidence_digest']==cfg['r115_r1_failure']['sha256'],'R115 R1 bound evidence')
    need(load(out/PARENT/'r114-r3-independent-restart.json')==pin['restart'],'R114 retained restart receipt')
    need(d['status']=='R115_DIRECT_BOUNDED_UNIT_RUN' and mf['schema']=='kuuos.codeai.r115.incremental-compiled-proof.v1' and mf['module']==IMPORT_MODULE and mf['module_path']==str(IMPORT_DIR/(MODULE+'.olean')) and mf['files']==module_files(out/CAP),'R115 compiled manifest')
    need(mf['parent_module']==pin['module'] and mf['parent_olean_sha256']==pin['olean_sha256'] and mf['parent_independent_run']==pin['restart_run_id'] and mf['parent_imported_replay_digest']==pin['replay_digest'],'R115 parent binding')
    need(mf['source_sha256']==file_hash(out/SOURCE)==d['delta_source_sha256'] and (out/SOURCE).read_bytes()==d['fresh_application']['mcp_source'].encode() and (out/VIEW).read_bytes()==VIEW_TEXT.encode() and mf['view_sha256']==file_hash(out/VIEW),'R115 exact source and view')
    need(digest(mf)==d['audit_capsule_digest'] and digest(r)==mf['imported_replay_digest']==d['imported_replay_digest'] and mf['imported_audits']==TOTAL and mf['imported_complete_proofs']==TOTAL_RAW and mf['parent_source_recompiled'] is False and mf['delta_compilation_count']==1 and mf['proof_authority'] is False and mf['action_authority'] is False,'R115 replay scope')
    need(r['observations']==[{'name':x['name'],**{k:x[k] for k in fields}} for x in d['fresh_application']['observations']],'R115 replay rows')
    raw=historical_raw(out);need(set(raw).isdisjoint(rec['raw_theorems']),'R115 no raw overwrite');raw.update(rec['raw_theorems'])
    need(len(raw)==TOTAL_RAW and r['raw_proof_digests']=={n:digest(r81.canonical_raw(x)) for n,x in raw.items()},'R115 raw replay')
    need(rec['key']==d['bounded_unit_run_key']==r63.r62.gate.base.portable.seal(rec)['key'] and {n:digest(x) for n,x in rec['raw_theorems'].items()}==d['raw_theorem_digests'] and all(rec[k] is False and d[k] is False for k in boundary),'R115 sealed record')
    need(rec['scoped_theorem_inventory']==d['scoped_theorem_inventory']==scoped_inventory(load(out/r114.RECORD),rec['raw_theorems']),'R115 scoped inventory')
    return mf,r

def diagnostics(client,out,d):
    p=out/SOURCE;need(p.read_bytes()==d['fresh_application']['mcp_source'].encode(),'R115 diagnostic source');receipts=[]
    for severity,name in DIAG_FILES:
        args={'file_path':DIAG_SOURCE,'timeout_s':r81.DIAG_TIMEOUT,'severity':severity};raw=v.call_tool(client,'lean_diagnostic_messages',args);v.save(out/name,raw)
        print('KUUOS_R115_DIAGNOSTIC',json.dumps({'severity':severity,'result':v.structured(raw)},sort_keys=True),flush=True)
        need(r81.complete_diagnostic(raw),'R115 incomplete or non-clean '+severity);receipts.append({'severity':severity,'file':name,'request':args,'raw_sha256':file_hash(out/name)})
    m={'schema':'kuuos.codeai.r115.complete-severity-diagnostics.v1','source_sha256':file_hash(p),'mcp_version':v.EXPECTED_SERVER_VERSION,'full_source':True,'no_line_or_declaration_filter':True,'all_error_and_warning_severities':True,'info_and_hint_not_transferred':True,'timeout_s_per_call':r81.DIAG_TIMEOUT,'client_timeout_s':r81.DIAG_CLIENT_TIMEOUT,'pinned_diagnostics_api_blob':r81.DIAG_API_BLOB,'pinned_diagnostics_processor_blob':r81.DIAG_PROCESS_BLOB,'receipts':receipts};v.save(out/'mcp-diagnostic-coverage.json',m);return m

def verify_diagnostics(first,d,mp):
    m=load(first/'mcp-diagnostic-coverage.json')
    need(m['schema']=='kuuos.codeai.r115.complete-severity-diagnostics.v1' and m['source_sha256']==file_hash(first/SOURCE)==d['delta_source_sha256'] and digest(m)==mp['diagnostic_coverage_digest'] and m['mcp_version']==v.EXPECTED_SERVER_VERSION and m['pinned_diagnostics_api_blob']==r81.DIAG_API_BLOB and m['pinned_diagnostics_processor_blob']==r81.DIAG_PROCESS_BLOB and m['timeout_s_per_call']==r81.DIAG_TIMEOUT and m['client_timeout_s']==r81.DIAG_CLIENT_TIMEOUT and all(m[k] is True for k in ('full_source','no_line_or_declaration_filter','all_error_and_warning_severities','info_and_hint_not_transferred')) and len(m['receipts'])==2,'R115 diagnostic coverage')
    for item,(severity,name) in zip(m['receipts'],DIAG_FILES,strict=True):need(item=={'severity':severity,'file':name,'request':{'file_path':DIAG_SOURCE,'timeout_s':r81.DIAG_TIMEOUT,'severity':severity},'raw_sha256':file_hash(first/name)} and r81.complete_diagnostic(load(first/name)),'R115 diagnostic receipt')
    return m

def mcp(out):
    d=load(out/'direct.json');mf,replay=check_capsule(out,d);installed_matches(mf['files'])
    parent=out/PARENT;pd,pm=load(parent/'direct.json'),load(parent/'mcp.json')
    need(digest(pd)==pin['direct_digest'] and digest(pm)==pin['mcp_digest'] and pm['direct_digest']==pin['direct_digest'] and pm['mcp_version']==v.EXPECTED_SERVER_VERSION,'R115 MCP parent')
    prev={x['name']:(j,x) for j,x in enumerate(pd['fresh_application']['observations'])};need(len(prev)==PARENT_COUNT and set(prev).isdisjoint(d['new_theorem_names']),'R115 MCP disjoint inventory')
    version=v.server_version(['uvx','--from','lean-lsp-mcp=='+v.EXPECTED_SERVER_VERSION,'lean-lsp-mcp'],root)
    client=r81.transport.new_client('KuuOS R115 delta source diagnostics')
    try:coverage=diagnostics(client,out,d)
    finally:client.close()
    client=r81.transport.new_client('KuuOS R115 new compiled theorem audits');rows=[];origins=[]
    try:
        for j,row in enumerate(d['fresh_application']['observations']):
            name=row['name'];dest=out/f'mcp-verify-{j}.json'
            if name in prev:
                k,prior=prev[name];need(prior==row,'R115 exact prior row');copy_file(parent/f'mcp-verify-{k}.json',dest);raw=load(dest)
                origin={'name':name,'mode':'exact_reused','origin_run':pin['run_id'],'origin_job':pin['sandbox_job_id'],'parent_audit_index':k,'prior_origin':pm['audit_origins'][k],'receipt_sha256':file_hash(dest)}
            else:
                need(name in d['new_theorem_names'],'R115 new audit identity');installed_matches(mf['files']);args={'file_path':VIEW_PATH,'theorem_name':name,'scan_source':False}
                print('KUUOS_R115_VERIFY_START',json.dumps(args,sort_keys=True),flush=True);raw=client.request('tools/call',{'name':'lean_verify','arguments':args});v.save(dest,raw)
                origin={'name':name,'mode':'fresh_actual_mcp','receipt_sha256':file_hash(dest),'request':args,'audit_capsule_digest':digest(mf),'audit_view_sha256':mf['view_sha256']}
            val=v.structured(raw);ax=normalize(val['axioms']);need(raw['result']['isError'] is False and val['warnings']==[] and ax==row['axioms'] and set(ax)<=set(cfg['fixed_scope']['standard_axioms']),'R115 MCP axiom audit '+name)
            rows.append({'name':name,'axioms':ax});origins.append(origin)
    finally:client.close()
    reused=sum(x['mode']=='exact_reused' for x in origins);fresh=len(origins)-reused;need((reused,fresh,len(rows))==(PARENT_COUNT,NEW_COUNT,TOTAL),'R115 MCP counts');installed_matches(mf['files'])
    result={'status':'R115_REAL_MCP_GREEN','direct_digest':digest(d),'audits':rows,'audit_origins':origins,'parent_mcp_digest':pin['mcp_digest'],'reused_audit_count':reused,'new_audit_count':fresh,'fresh_full_source_diagnostics':True,'diagnostic_scope':'full_source_error_and_warning','diagnostic_source_scope':'new_delta_module_with_certified_parent_import','diagnostic_coverage_digest':digest(coverage),'mcp_version':v.EXPECTED_SERVER_VERSION,'version_output':version,'audit_transport':'incremental_compiled_import_exact_replay','audit_capsule_digest':digest(mf),'audit_view_sha256':mf['view_sha256'],'imported_replay_digest':digest(replay)};v.save(out/'mcp.json',result)
    print('KUUOS_R115_MCP',json.dumps({'mcp_digest':digest(result),'audited':TOTAL,'new_actual_mcp_audits':NEW_COUNT,'reused_actual_mcp_audits':PARENT_COUNT},sort_keys=True),flush=True)

def independent(d,first,out):
    a,mp=load(first/'direct.json'),load(first/'mcp.json');mf,replay=check_capsule(out,d);prior,preplay=check_capsule(first,a)
    need(a==d and prior==mf and preplay==replay and mp['status']=='R115_REAL_MCP_GREEN' and mp['direct_digest']==digest(d) and mp['parent_mcp_digest']==pin['mcp_digest'] and mp['reused_audit_count']==PARENT_COUNT and mp['new_audit_count']==NEW_COUNT and mp['fresh_full_source_diagnostics'] is True and mp['diagnostic_scope']=='full_source_error_and_warning' and mp['diagnostic_source_scope']=='new_delta_module_with_certified_parent_import' and mp['audit_transport']=='incremental_compiled_import_exact_replay' and mp['audit_capsule_digest']==digest(prior) and mp['audit_view_sha256']==prior['view_sha256'] and mp['imported_replay_digest']==digest(replay) and mp['mcp_version']==v.EXPECTED_SERVER_VERSION,'R115 independent receipt binding')
    coverage=verify_diagnostics(first,d,mp)
    for name in ('mcp-diagnostic-coverage.json','mcp-diagnostics.json','mcp-diagnostics-warning.json'):copy_file(first/name,out/name)
    parent=out/PARENT;pd,pm=load(parent/'direct.json'),load(parent/'mcp.json');rows=d['fresh_application']['observations'];origins=mp['audit_origins'];need(len(mp['audits'])==len(origins)==len(rows)==TOTAL,'R115 independent MCP inventory')
    reused=fresh=0
    for j,row in enumerate(rows):
        p=first/f'mcp-verify-{j}.json';raw=load(p);val=v.structured(raw);origin=origins[j]
        need(raw['result']['isError'] is False and val['warnings']==[] and normalize(val['axioms'])==row['axioms']==mp['audits'][j]['axioms'] and set(row['axioms'])<=set(cfg['fixed_scope']['standard_axioms']) and row['name']==mp['audits'][j]['name']==origin['name'] and origin['receipt_sha256']==file_hash(p),'R115 independent MCP receipt')
        if origin['mode']=='exact_reused':
            k=origin['parent_audit_index'];need(0<=k<PARENT_COUNT and origin['origin_run']==pin['run_id'] and origin['origin_job']==pin['sandbox_job_id'] and pd['fresh_application']['observations'][k]==row and origin['prior_origin']==pm['audit_origins'][k],'R115 exact prior origin');compare_file(parent/f'mcp-verify-{k}.json',p);reused+=1
        else:
            need(origin['mode']=='fresh_actual_mcp' and row['name'] in d['new_theorem_names'] and origin['request']=={'file_path':VIEW_PATH,'theorem_name':row['name'],'scan_source':False} and origin['audit_capsule_digest']==digest(prior) and origin['audit_view_sha256']==prior['view_sha256'],'R115 fresh origin');fresh+=1
        copy_file(p,out/p.name)
    need((reused,fresh)==(PARENT_COUNT,NEW_COUNT),'R115 exact independent MCP count');copy_file(first/'mcp.json',out/'mcp.json')
    scope=load(out/'historical-scope.json')
    for folder in (out,first):
        ob=load(folder/'main-observations.json');r81.r69.observation_pair_valid(scope,ob['before'],ob['after'])
    for name in (*files,RECORD,'direct.json','historical-scope.json','script-bridge.json','script-observation-bridge-r69.json','formal-source.lean',COMPUTE+'.lean',COMPUTE+'.json','candidate-manifest.json',SOURCE,VIEW,MANIFEST,REPLAY,'CapsuleObservation.lean',*history):compare_file(out/name,first/name)
    for folder in (CAP,*parents,*('parent-r'+str(i)+'-receipts' for i in range(54,115)),*cfg['retained_failure_directories'],'r115-r1-failure'):tree_equal(out/folder,first/folder)
    installed_matches(mf['files'])
    result={k:x for k,x in d.items() if k!='fresh_application'}
    result.update({'status':'R115_INDEPENDENT_BOUNDED_UNIT_RUN_GREEN','direct_digest':digest(d),'mcp_digest':digest(mp),'mcp_audits':TOTAL,'mcp_new_audits':NEW_COUNT,'mcp_reused_audits':PARENT_COUNT,'diagnostic_coverage_digest':digest(coverage),'fresh_full_source_mcp_diagnostics':True,'parent_bytes_preserved':True,'raw_new_proofs_equal':True,'raw_type_and_proof_equal':True,'compiled_file_bytes_equal':True,'imported_replay_equal':True,'actual_computation_bytes_equal':True,'parent_source_recompiled':False,'independent_delta_compilation_count':1,'scoped_inventory_independent_verified':True})
    v.save(out/'independent.json',result);print('KUUOS_R115_INDEPENDENT',json.dumps(result,sort_keys=True),flush=True)

def main():
    parser=argparse.ArgumentParser();parser.add_argument('--phase',choices=('candidate-preflight','preflight','fetch-parent','direct','mcp','compare'),required=True);parser.add_argument('--out',type=Path)
    for x in ('r114-local','r114-independent','first'):parser.add_argument('--'+x,type=Path)
    a=parser.parse_args()
    if a.phase in ('candidate-preflight','preflight'):
        c=config_check(a.phase=='preflight');print(json.dumps({'status':'STATIC_SOURCE_HASH_MATCH_ONLY','theorem_candidates':len(c['new_theorem_candidates']),'comparison_candidates':len(c['expected_comparison_names']),'parent_source_hashes_checked':a.phase=='preflight','lean_executed':False},sort_keys=True));return
    activate()
    if a.phase=='fetch-parent':fetch_parent(a);return
    need(a.out is not None,'required --out');out=a.out.resolve();need(out==root/IMPORT_DIR,'R115 exact isolated runner path')
    if a.phase=='mcp':mcp(out);return
    if a.phase=='compare':
        need(a.first is not None,'required sandbox receipt');independent(load(out/'direct.json'),a.first,out);return
    need(a.r114_local is not None and a.r114_independent is not None,'required R114 parent pair')
    out.mkdir(parents=True,exist_ok=False);direct(a,out)

if __name__=='__main__':main()

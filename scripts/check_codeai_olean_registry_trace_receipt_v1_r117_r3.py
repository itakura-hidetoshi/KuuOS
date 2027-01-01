#!/usr/bin/env python3
"""R117 candidate. Admit exact R116 R2 certified pair; compile only joint trace receipt delta."""

from __future__ import annotations
import argparse, hashlib, json, re, shutil, os
from pathlib import Path
HERE = Path(__file__).resolve().parent
FORMAL = HERE/'lean_probes/codeai_registry_trace_receipt_v1_r3.lean'
TESTS = HERE/'lean_probes/codeai_registry_trace_receipt_v1_tests_r2.lean'
CONFIG = HERE/'lean_probes/R117_R3_candidate_manifest.json'
CONFIG_SHA = '1490c7d5b0a8c92d19df26526b2d08eff1d7e7611f379fcedcb34aa38c1eafa2'
MODULE = 'TraceReceiptR117'
IMPORT_DIR = Path('artifacts/olean-r117')
IMPORT_MODULE = 'artifacts.«olean-r117».TraceReceiptR117'
SOURCE = MODULE+'.lean'
VIEW = 'McpCapsuleApplication.lean'
VIEW_TEXT = 'import '+IMPORT_MODULE+'\n'
CAP = 'audit-capsule'
MANIFEST = 'r117-audit-capsule.json'
REPLAY = 'r117-imported-replay.json'
RECORD = 'registry-trace-receipt-v1.json'
COMPUTE = 'trace-receipt-computation'
PARENT = 'parent-r116-receipts'
PARENT_CAP = 'parent-r116-audit-capsule'
DIAG_FILES = (('error','mcp-diagnostics.json'),('warning','mcp-diagnostics-warning.json'))
DIAG_SOURCE = str(IMPORT_DIR/SOURCE)
VIEW_PATH = str(IMPORT_DIR/VIEW)
PARENT_COUNT, NEW_COUNT, TOTAL, PARENT_RAW, TOTAL_RAW = 950, 17, 967, 851, 868
NEW_SCOPED = {
    "r117_receipt_components": "KuuOSR117.receipt_components",
    "r117_receipt_check_iff_expected": "KuuOSR117.receipt_check_iff_expected",
    "r117_pack_traced_expected": "KuuOSR117.pack_traced_expected",
    "r117_receipt_check_generated": "KuuOSR117.receipt_check_generated",
    "r117_receipt_check_iff_run": "KuuOSR117.receipt_check_iff_run",
    "r117_receipt_bad_index": "KuuOSR117.receipt_bad_index",
    "r117_receipt_bad_checkpoint": "KuuOSR117.receipt_bad_checkpoint",
    "r117_receipt_bad_remaining": "KuuOSR117.receipt_bad_remaining",
    "r117_receipt_bad_trace": "KuuOSR117.receipt_bad_trace",
    "r117_admit_receipt_valid": "KuuOSR117.admit_receipt_valid",
    "r117_admit_receipt_reject": "KuuOSR117.admit_receipt_reject",
    "r117_admitted_receipt_checked": "KuuOSR117.admitted_receipt_checked",
    "r117_certified_receipt_unique": "KuuOSR117.certified_receipt_unique",
    "r117_restored_receipt_exact": "KuuOSR117.restored_receipt_exact",
    "r117_pack_trace_injective": "KuuOSR117.pack_trace_injective",
    "r117_restored_matches_run": "KuuOSR117.restored_matches_run"
}
PARENT_SCOPED = {
    "r116_linear_schedule_length": [
        "KuuOSR116.linear_schedule_length"
    ],
    "r116_linear_unit_partition": [
        "KuuOSR116.linear_unit_partition"
    ],
    "r116_linear_unit_count": [
        "KuuOSR116.linear_unit_count"
    ],
    "r116_traced_zero": [
        "KuuOSR116.traced_zero"
    ],
    "r116_traced_stopped": [
        "KuuOSR116.traced_stopped"
    ],
    "r116_traced_result_exact": [
        "KuuOSR116.traced_result_exact"
    ],
    "r116_traced_partition": [
        "KuuOSR116.traced_partition"
    ],
    "r116_traced_remaining_length": [
        "KuuOSR116.traced_remaining_length"
    ],
    "r116_traced_count": [
        "KuuOSR116.traced_count"
    ],
    "r116_traced_prefix": [
        "KuuOSR116.traced_prefix"
    ],
    "r116_traced_suffix": [
        "KuuOSR116.traced_suffix"
    ],
    "r116_traced_index": [
        "KuuOSR116.traced_index"
    ],
    "r116_traced_compose": [
        "KuuOSR116.traced_compose"
    ],
    "r116_traced_full_exact": [
        "KuuOSR116.traced_full_exact"
    ],
    "r116_traced_full_final": [
        "KuuOSR116.traced_full_final"
    ],
    "r116_trace_check_iff": [
        "KuuOSR116.trace_check_iff"
    ],
    "r116_trace_check_reject": [
        "KuuOSR116.trace_check_reject"
    ],
    "r116_traced_check_valid": [
        "KuuOSR116.traced_check_valid"
    ]
}

def need(ok,msg):
    if not ok: raise RuntimeError(msg)

def file_hash(p): return hashlib.sha256(p.read_bytes()).hexdigest()

def config_check(check_parent_sources=True):
    need(file_hash(CONFIG)==CONFIG_SHA,'R117 pinned manifest')
    c=json.loads(CONFIG.read_text(encoding='utf-8'))
    for item,p in zip(c['files'],(FORMAL,TESTS),strict=True):
        need(item=={'name':p.name,'sha256':file_hash(p),'bytes':p.stat().st_size},'R117 exact source '+p.name)
    names=['KuuOSR117.'+n for n in re.findall(r'^theorem ([A-Za-z0-9_]+)',FORMAL.read_text(encoding='utf-8'),re.M)]
    checks=re.findall(r'^\s*\("([a-z0-9_]+)",',TESTS.read_text(encoding='utf-8'),re.M)
    need(names==c['new_theorem_candidates'] and len(set(names))==NEW_COUNT,'R117 declaration inventory')
    need(checks==c['expected_comparison_names'] and len(set(checks))==c['expected_comparison_count']==16,'R117 comparison inventory')
    need(set(c['required_direct_references'])<=set(names),'R117 reference inventory')
    need(FORMAL.read_text(encoding='utf-8').startswith('import '+c['parent']['module']+'\n') and TESTS.read_text(encoding='utf-8').startswith(VIEW_TEXT),'R117 exact imports')
    need(not re.search(r'\b(sorry|admit|axiom)\b',FORMAL.read_text(encoding='utf-8')),'R117 explicit untrusted tokens')
    need(all(x is False for x in c['authority'].values()),'R117 authority boundary')
    if check_parent_sources:
        for n,h in c['parent_source_pins'].items(): need(file_hash(HERE.parent/n)==h,'R116 immutable source '+n)
    return c

def activate():
    global r116,recovery,r81,r76,r63,v,root,load,digest,normalize,fields,cfg,pin,files,history,parents,boundary,checks,copy_file,copy_tree,compare_file,tree_equal
    cfg=config_check();pin=cfg['parent']
    import check_codeai_olean_registry_traced_unit_run_v1_r116_r2 as r116
    r116.activate()
    recovery=r116.recovery
    r81,r76,r63,v=r116.r81,r116.r76,r116.r63,r116.v
    root,load,digest,normalize,fields=r116.root,r116.load,r116.digest,r116.normalize,r116.fields
    copy_file,copy_tree,compare_file,tree_equal=r116.copy_file,r116.copy_tree,r116.compare_file,r116.tree_equal
    files=(*r116.files,r116.RECORD)
    history=(*r116.history,'parent-r116-raw-replay.json')
    parents=(*r116.parents[:-2],PARENT_CAP,'capsule','joint-capsule')
    boundary=tuple(dict.fromkeys((*r116.boundary,'global_termination_proved','monotone_progress_proved')))
    checks=set(cfg['expected_comparison_names'])
    need(r116.cfg['retained_failure_directories']+r116.cfg['new_failure_directories']==cfg['retained_failure_directories'],'R117 exact failure inventory')
    need(str(r81.r66.PINNED_HEAD)==cfg['fixed_scope']['canonical_head'] and str(r81.r66.PINNED_TREE)==cfg['fixed_scope']['canonical_tree'],'R117 fixed historical root')

def parent_api():
    r116.parent_api()
    api=v.cache.api;run=api('actions/runs/'+str(pin['run_id']))
    need(run['id']==pin['run_id'] and run['head_sha']==pin['head'] and run['head_commit']['tree_id']==pin['tree'] and run['run_attempt']==1 and run['status']=='completed' and run['conclusion']=='success','R116 exact completed workflow')
    required=((pin['sandbox_job_id'],('Verify fixed R116 candidate source hashes','Verify R116 registry traced unit run','Actual Lean MCP R116 new declarations and exact prior receipt reuse')),(pin['independent_job_id'],('Verify fixed R116 candidate source hashes','Independently compile and replay R116 delta before sandbox extraction','Independently verify R116 registry traced unit run')))
    for jid,steps in required:
        j=api('actions/jobs/'+str(jid))
        need(j['id']==jid and j['run_id']==pin['run_id'] and j['head_sha']==pin['head'] and j['status']=='completed' and j['conclusion']=='success' and all(s['status']=='completed' and s['conclusion']=='success' for s in j['steps']),'R116 exact completed job')
        need(set(steps)<={s['name'] for s in j['steps']},'R116 exact proof steps')
    for tag in ('local','independent'):
        x=api('actions/artifacts/'+str(pin['artifact_'+tag+'_id']))
        need(x['id']==pin['artifact_'+tag+'_id'] and x['name']==pin['artifact_'+tag+'_name'] and x['digest']=='sha256:'+pin['artifact_'+tag+'_sha256'] and x['size_in_bytes']==pin['artifact_'+tag+'_bytes'] and not x['expired'] and x['workflow_run']['id']==pin['run_id'] and x['workflow_run']['head_sha']==pin['head'],'R116 exact artifact '+tag)

def fetch_parent(a):
    parent_api()
    for tag,path in (('local',a.r116_local),('independent',a.r116_independent)):
        need(path is not None,'required parent artifact path')
        p={k:pin['artifact_'+tag+'_'+k] for k in ('id','name','sha256','bytes')}
        verified=recovery.download_exact(p,path.resolve())
        print('KUUOS_R117_VERIFIED_PARENT_ARCHIVE',json.dumps(verified,sort_keys=True),flush=True)

def retain_r117_r1_failure(out):
    fixed=cfg['r117_r1_failure'];p=HERE.parent/fixed['path']
    need(file_hash(p)==fixed['sha256'],'R117 R1 pinned failure evidence')
    e=load(p);api=v.cache.api;run=api('actions/runs/'+str(e['run_id']))
    need(e['run_id']==fixed['run_id'] and run['id']==e['run_id'] and run['head_sha']==e['head'] and run['head_commit']['tree_id']==e['tree'] and run['run_attempt']==e['attempt'] and run['status']=='completed' and run['conclusion']=='failure','R117 R1 exact failed run')
    job=api('actions/jobs/'+str(e['sandbox_job_id']))
    need(job['id']==e['sandbox_job_id'] and job['run_id']==e['run_id'] and job['head_sha']==e['head'] and job['status']=='completed' and job['conclusion']=='failure','R117 R1 exact failed job')
    need(any(s['number']==e['failed_step'] and s['name']==e['failed_step_name'] and s['status']=='completed' and s['conclusion']=='failure' for s in job['steps']),'R117 R1 exact failed Lean step')
    need(all(any(s['number']==i and s['status']=='completed' and s['conclusion']=='success' for s in job['steps']) for i in (11,12,16)),'R117 R1 parent and artifact steps')
    ind=api('actions/jobs/'+str(e['independent_job_id']))
    need(ind['id']==e['independent_job_id'] and ind['run_id']==e['run_id'] and ind['head_sha']==e['head'] and ind['status']=='completed' and ind['conclusion']=='skipped','R117 R1 independent skipped')
    art=api('actions/artifacts/'+str(e['artifact_id']))
    need(art['id']==fixed['artifact_id']==e['artifact_id'] and art['name']==e['artifact_name'] and art['digest']=='sha256:'+e['artifact_sha256'] and art['size_in_bytes']==e['artifact_bytes'] and not art['expired'] and art['workflow_run']['id']==e['run_id'] and art['workflow_run']['head_sha']==e['head'],'R117 R1 failed artifact metadata')
    folder=out/'r117-r1-failure';folder.mkdir()
    copy_file(p,folder/'evidence.json')

def retain_r117_r2_failure(out):
    fixed=cfg['r117_r2_failure'];p=HERE.parent/fixed['path']
    need(file_hash(p)==fixed['sha256'],'R117 R2 pinned failure evidence')
    e=load(p);api=v.cache.api;run=api('actions/runs/'+str(e['run_id']))
    need(e['run_id']==fixed['run_id'] and run['id']==e['run_id'] and run['head_sha']==e['head'] and run['head_commit']['tree_id']==e['tree'] and run['run_attempt']==e['attempt'] and run['status']=='completed' and run['conclusion']=='failure','R117 R2 exact failed run')
    job=api('actions/jobs/'+str(e['sandbox_job_id']))
    need(job['id']==e['sandbox_job_id'] and job['run_id']==e['run_id'] and job['head_sha']==e['head'] and job['status']=='completed' and job['conclusion']=='failure','R117 R2 exact failed job')
    need(any(s['number']==e['failed_step'] and s['name']==e['failed_step_name'] and s['status']=='completed' and s['conclusion']=='failure' for s in job['steps']),'R117 R2 exact failed Lean step')
    need(all(any(s['number']==i and s['status']=='completed' and s['conclusion']=='success' for s in job['steps']) for i in (11,12,16)),'R117 R2 parent and artifact steps')
    ind=api('actions/jobs/'+str(e['independent_job_id']))
    need(ind['id']==e['independent_job_id'] and ind['run_id']==e['run_id'] and ind['head_sha']==e['head'] and ind['status']=='completed' and ind['conclusion']=='skipped','R117 R2 independent skipped')
    art=api('actions/artifacts/'+str(e['artifact_id']))
    need(art['id']==fixed['artifact_id']==e['artifact_id'] and art['name']==e['artifact_name'] and art['digest']=='sha256:'+e['artifact_sha256'] and art['size_in_bytes']==e['artifact_bytes'] and not art['expired'] and art['workflow_run']['id']==e['run_id'] and art['workflow_run']['head_sha']==e['head'],'R117 R2 failed artifact metadata')
    folder=out/'r117-r2-failure';folder.mkdir()
    copy_file(p,folder/'evidence.json')

def failure_digests(out,*records):
    f=r116.failure_digests(out,*records)
    need(set(f)=={n.replace('-','_')+'_evidence_digest' for n in cfg['retained_failure_directories']},'R117 exact 28 failure and interruption inventory')
    for k,h in f.items():need(h==pin[k] and all(k not in x or x[k]==h for x in records),'R117 fixed failure '+k)
    key='r117_r1_failure_evidence_digest';h=file_hash(out/'r117-r1-failure'/'evidence.json')
    need(h==cfg['r117_r1_failure']['sha256'] and all(key not in x or x[key]==h for x in records),'R117 R1 failure binding')
    f[key]=h
    key='r117_r2_failure_evidence_digest';h=file_hash(out/'r117-r2-failure'/'evidence.json')
    need(h==cfg['r117_r2_failure']['sha256'] and all(key not in x or x[key]==h for x in records),'R117 R2 failure binding')
    f[key]=h
    return f

def release_parent_extractions(a):
    need(os.environ.get('GITHUB_ACTIONS')=='true' and Path(os.environ['GITHUB_WORKSPACE']).resolve()==root.resolve(),'runner-only release')
    before=shutil.disk_usage(root).free
    for name,p in (('r116-local',a.r116_local),('r116-independent',a.r116_independent)):
        need(p.resolve()==root.resolve()/name and p.is_dir() and not p.is_symlink(),'exact disposable extraction '+name)
        shutil.rmtree(p)
        need(not p.exists(),'released '+name)
    after=shutil.disk_usage(root).free
    need(after>=before and after>=6*1024**3,'HOLD insufficient free disk after verified parent admission')
    print('KUUOS_R117_PARENT_RELEASE',json.dumps({'free_bytes_before':before,'free_bytes_after':after},sort_keys=True),flush=True)


def historical_raw(out):
    raw={}
    for name in history:
        x=load(out/name);need(set(raw).isdisjoint(x),'historical raw overlap');raw.update(x)
    need(len(raw)==PARENT_RAW,'R116 complete proof inventory');return raw

def module_files(folder):
    allowed=(MODULE+'.olean',MODULE+'.olean.server',MODULE+'.olean.private')
    entries=list(folder.iterdir());actual={p.name for p in entries}
    need(actual in ({allowed[0]},set(allowed)) and all(p.is_file() and not p.is_symlink() for p in entries),'R117 exact module parts')
    return [{'name':n,'sha256':file_hash(folder/n),'bytes':(folder/n).stat().st_size} for n in allowed if n in actual]

def parent_module_files(): return [{'name':'TracedUnitRunR116.olean','sha256':pin['olean_sha256'],'bytes':pin['olean_bytes']}]

def install_parents(out):
    r116.install_parents(out)
    r116.r115.r114.r113.r112.r111.r110.r109.r108.r107.r106.r105.r104.r103.r102.r101.r100.r99.r98.r97.r96.r95.r94.r93.install_delta(r116,out/PARENT_CAP,parent_module_files())

def installed_matches(fs):
    r116.installed_matches(parent_module_files())
    need(module_files(root/'.lake/build/lib/lean'/IMPORT_DIR)==fs,'R117 installed module identity')

def admit(a,out,scope,bridge,extension):
    parent_api();retain_r117_r1_failure(out);retain_r117_r2_failure(out);left,right=a.r116_local,a.r116_independent
    d,mp,ind=load(left/'direct.json'),load(left/'mcp.json'),load(right/'independent.json')
    need(d==load(right/'direct.json') and mp==load(right/'mcp.json') and digest(d)==pin['direct_digest'] and digest(mp)==pin['mcp_digest'],'R116 exact direct and MCP')
    need(mp['status']=='R116_REAL_MCP_GREEN' and mp['direct_digest']==pin['direct_digest'] and ind['status']=='R116_INDEPENDENT_TRACED_UNIT_RUN_GREEN' and ind['direct_digest']==pin['direct_digest'] and ind['mcp_digest']==pin['mcp_digest'],'R116 independent binding')
    need(all(ind[k] is True for k in ('parent_bytes_preserved','raw_new_proofs_equal','actual_computation_bytes_equal','raw_type_and_proof_equal','compiled_file_bytes_equal','imported_replay_equal')) and (ind['mcp_audits'],ind['mcp_new_audits'],ind['mcp_reused_audits'],ind['imported_complete_proofs'])==(950,19,931,851),'R116 independent counts')
    need(d['parent_source_recompiled'] is False and ind['parent_source_recompiled'] is False and d['delta_compilation_count']==ind['independent_delta_compilation_count']==1,'R116 delta-only compilation')
    rows=d['fresh_application']['observations'];need(len(rows)==len({x['name'] for x in rows})==PARENT_COUNT and [{'name':x['name'],'axioms':x['axioms']} for x in rows]==mp['audits'],'R116 audit inventory')
    m1,r1=r116.check_capsule(left,d);m2,r2=r116.check_capsule(right,d)
    need(m1==m2 and digest(m1)==pin['manifest_digest'] and r1==r2 and digest(r1)==pin['replay_digest'] and m1['files']==parent_module_files(),'R116 module pair')
    cov=r116.verify_diagnostics(left,d,mp)
    need(digest(cov)==pin['diagnostics_digest']==ind['diagnostic_coverage_digest'] and mp['reused_audit_count']==931 and mp['new_audit_count']==19 and len(mp['audit_origins'])==PARENT_COUNT and mp['audit_capsule_digest']==pin['manifest_digest'] and mp['imported_replay_digest']==pin['replay_digest'] and mp['fresh_full_source_diagnostics'] is True,'R116 diagnostics and receipts')
    for name in files: compare_file(left/name,right/name);copy_file(left/name,out/name)
    rec=load(out/r116.RECORD)
    need(rec['key']==pin['key']==r63.r62.gate.base.portable.seal(rec)['key'] and len(rec['original_routes'])==2 and len(rec['empty_inventory_holds'])==5,'R116 sealed record')
    need(rec['historical_scope_digest']==r81.SCOPE==digest(scope) and rec['script_bridge_digest']==r81.BRIDGE==digest(bridge) and rec['r69_additive_observation_digest']==r81.EXTENSION==digest(extension),'R116 exact historical scope')
    need({n:digest(x) for n,x in rec['raw_theorems'].items()}==d['raw_theorem_digests'] and all(d.get(k) is False and rec.get(k) is False for k in r116.boundary),'R116 raw proof and boundary')
    need(all(set(names)<=set(rec['raw_theorems']) for names in PARENT_SCOPED.values()) and ind['scoped_inventory_independent_verified'] is True and ind['scoped_theorem_inventory']==rec['scoped_theorem_inventory']==d['scoped_theorem_inventory'],'R116 scoped theorem inventory')
    for folder in cfg['retained_failure_directories']:copy_tree(left/folder,right/folder,out/folder)
    failure_digests(out,d,rec,ind)
    receipt=out/PARENT;receipt.mkdir()
    for name,src in (('direct.json',left),('mcp.json',left),('independent.json',right)):copy_file(src/name,receipt/name)
    for name in ('formal-source.lean',r116.COMPUTE+'.lean',r116.COMPUTE+'.json','candidate-manifest.json','historical-scope.json','script-bridge.json','script-observation-bridge-r69.json',r116.SOURCE,r116.VIEW,r116.MANIFEST,r116.REPLAY,'CapsuleObservation.lean','mcp-diagnostic-coverage.json','mcp-diagnostics.json','mcp-diagnostics-warning.json',*r116.history):
        compare_file(left/name,right/name);copy_file(left/name,receipt/name)
    for name,field in (('formal-source.lean','formal_source_sha256'),(r116.COMPUTE+'.lean','computation_source_sha256'),('candidate-manifest.json','candidate_manifest_sha256')):need(file_hash(receipt/name)==rec[field],'R116 source lineage '+name)
    need(load(receipt/(r116.COMPUTE+'.json'))==rec['actual_computations'],'R116 computation lineage')
    for label,src in (('sandbox',left),('independent',right)):
        ob=load(src/'main-observations.json');r81.r69.observation_pair_valid(scope,ob['before'],ob['after']);copy_file(src/'main-observations.json',receipt/(label+'-main-observations.json'))
    for j,row in enumerate(rows):
        name=f'mcp-verify-{j}.json';compare_file(left/name,right/name)
        raw=load(left/name);val=v.structured(raw);origin=mp['audit_origins'][j]
        need(raw['result']['isError'] is False and val['warnings']==[] and normalize(val['axioms'])==row['axioms']==mp['audits'][j]['axioms'] and set(row['axioms'])<=set(cfg['fixed_scope']['standard_axioms']) and row['name']==mp['audits'][j]['name']==origin['name'] and origin['receipt_sha256']==file_hash(left/name),'R116 exact MCP '+row['name'])
        copy_file(left/name,receipt/name)
    for folder in r116.parents:copy_tree(left/folder,right/folder,out/folder)
    copy_tree(left/r116.CAP,right/r116.CAP,out/PARENT_CAP)
    for i in range(54,116):
        folder=f'parent-r{i}-receipts';copy_tree(left/folder,right/folder,out/folder)
    previous=d
    for i in range(115,80,-1):
        ancestor=load(out/f'parent-r{i}-receipts'/'direct.json');need(digest(ancestor)==previous['parent_direct_digest'],'historical direct link R'+str(i));previous=ancestor
    for name in r116.history:compare_file(left/name,right/name);copy_file(left/name,out/name)
    v.save(out/'parent-r116-raw-replay.json',rec['raw_theorems'])
    need(len(historical_raw(out))==PARENT_RAW,'R116 retained proof history');install_parents(out)
    return d,mp,rec

def scoped_inventory(parent,newraw):
    need(all(n in newraw for n in NEW_SCOPED.values()),'R117 scoped theorem inventory')
    need(all(set(ns)<=set(parent['raw_theorems']) for ns in PARENT_SCOPED.values()),'R116 scoped theorem inventory')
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
    marker='KUUOS_R117_COMPUTE ';values=[json.loads(l[len(marker):]) for l in log.splitlines() if l.startswith(marker)]
    need(len(values)==1 and set(values[0])==checks and all(x is True for x in values[0].values()),'R117 all 16 comparisons');v.save(out/(COMPUTE+'.json'),values)
    fs=module_files(cap);dest=root/'.lake/build/lib/lean'/IMPORT_DIR;dest.mkdir(parents=True,exist_ok=False)
    for item in fs:copy_file(cap/item['name'],dest/item['name'])
    installed_matches(fs)
    rows=sorted(pd['fresh_application']['observations']+audit,key=lambda x:x['name']);need(len(rows)==len({x['name'] for x in rows})==TOTAL,'R117 declaration inventory')
    raw=historical_raw(out);need(set(raw).isdisjoint(newraw),'R117 raw overwrite forbidden');raw.update(newraw);need(len(raw)==TOTAL_RAW,'R117 complete proof inventory')
    imported=VIEW_TEXT+'\n'+r76.observer(out,sorted(raw))+v.suffix([x['name'] for x in rows]);ilog=r81.run_lean_with_diagnostics([],out/'CapsuleObservation.lean',imported)
    obs=r81.read_direct_with_dependency_diagnostics(ilog,[{'name':x['name'],'expected_direct_refs':x['expected_direct_refs']} for x in rows]);need(len(obs)==TOTAL and [x['name'] for x in obs]==[x['name'] for x in rows],'R117 replay inventory')
    for x,y in zip(obs,rows,strict=True):need(all(x[k]==y[k] for k in fields),'R117 kernel replay mismatch '+y['name'])
    iraw=r76.raw_audit(ilog,{x['name']:x for x in obs},raw)
    need({n:r81.canonical_raw(x) for n,x in iraw.items()}=={n:r81.canonical_raw(x) for n,x in raw.items()},'R117 raw replay')
    replay={'observations':[{'name':x['name'],**{k:x[k] for k in fields}} for x in obs],'raw_proof_digests':{n:digest(r81.canonical_raw(x)) for n,x in iraw.items()}}
    v.save(out/REPLAY,replay);(out/VIEW).write_text(VIEW_TEXT,encoding='utf-8')
    mf={'schema':'kuuos.codeai.r117.incremental-compiled-proof.v1','module':IMPORT_MODULE,'module_path':str(IMPORT_DIR/(MODULE+'.olean')),'files':fs,'parent_module':pin['module'],'parent_olean_sha256':pin['olean_sha256'],'parent_independent_run':pin['run_id'],'parent_imported_replay_digest':pin['replay_digest'],'source_sha256':file_hash(p),'view_sha256':file_hash(out/VIEW),'imported_replay_digest':digest(replay),'imported_audits':TOTAL,'imported_complete_proofs':TOTAL_RAW,'parent_source_recompiled':False,'delta_compilation_count':1,'proof_authority':False,'action_authority':False};v.save(out/MANIFEST,mf)
    after=r81.r69.observe_live_r3(scope);r81.r69.observation_pair_valid(scope,before,after);v.save(out/'main-observations.json',{'before':before,'after':after})
    inherited={k:True for k in r116.r115.r114.r113.r112.r111.r110.r109.r108.r107.r106.r105.r104.r103.r102.r101.r100.r99.r98.r97.r96.r95.r94.r93.INHERITED};need(all(parent.get(k) is True and pd.get(k) is True for k in inherited),'R116 inherited claims')
    limits={k:False for k in boundary};failures=failure_digests(out,pd,parent);qualified=scoped_inventory(parent,newraw)
    rec=r63.r62.gate.base.portable.seal({'schema':'kuuos.codeai.registry-trace-receipt.v1','parent_key':pin['key'],'parent_direct_digest':pin['direct_digest'],'parent_mcp_digest':pin['mcp_digest'],'parent_manifest_digest':pin['manifest_digest'],'historical_scope_digest':digest(scope),'script_bridge_digest':digest(bridge),'r69_additive_observation_digest':digest(extension),'source_head':cfg['fixed_scope']['canonical_head'],'source_tree':cfg['fixed_scope']['canonical_tree'],'original_routes':parent['original_routes'],'empty_inventory_holds':parent['empty_inventory_holds'],'raw_theorems':newraw,'formal_observations':{x['name']:x for x in audit},'actual_computations':values,'candidate_manifest_sha256':file_hash(CONFIG),'formal_source_sha256':file_hash(FORMAL),'computation_source_sha256':file_hash(TESTS),'scoped_theorem_inventory':qualified,**failures,**inherited,**limits});v.save(out/RECORD,rec)
    d={'status':'R117_DIRECT_TRACE_RECEIPT','parent_direct_digest':pin['direct_digest'],'parent_mcp_digest':pin['mcp_digest'],'trace_receipt_key':rec['key'],'audit_capsule_digest':digest(mf),'imported_replay_digest':digest(replay),'delta_source_sha256':file_hash(p),'new_theorem_names':names,'general_theorems':16,'actual_theorems':1,'actual_computations':values,'raw_theorem_digests':{n:digest(x) for n,x in newraw.items()},'parent_source_recompiled':False,'delta_compilation_count':1,'imported_complete_proofs':TOTAL_RAW,'empty_inventory_hold_count':5,'unobserved_module_count':695,'fresh_application':{'observations':rows,'mcp_source':source},'scoped_theorem_inventory':qualified,**failures,**inherited,**limits}
    v.save(out/'direct.json',d);print('KUUOS_R117_DIRECT',json.dumps({'direct_digest':digest(d),'audits':TOTAL,'complete_proofs':TOTAL_RAW,'comparisons':values,'manifest':mf},sort_keys=True),flush=True);return d

def check_capsule(out,d):
    mf,r,rec=load(out/MANIFEST),load(out/REPLAY),load(out/RECORD);failure_digests(out,d,rec)
    need(all(d[k]==rec[k]==h for k,h in failure_digests(out,d,rec).items()),'R117 retained failure bindings')
    need(d['r117_r1_failure_evidence_digest']==rec['r117_r1_failure_evidence_digest']==cfg['r117_r1_failure']['sha256'],'R117 R1 bound evidence')
    need(d['r117_r2_failure_evidence_digest']==rec['r117_r2_failure_evidence_digest']==cfg['r117_r2_failure']['sha256'],'R117 R2 bound evidence')
    need(d['status']=='R117_DIRECT_TRACE_RECEIPT' and mf['schema']=='kuuos.codeai.r117.incremental-compiled-proof.v1' and mf['module']==IMPORT_MODULE and mf['module_path']==str(IMPORT_DIR/(MODULE+'.olean')) and mf['files']==module_files(out/CAP),'R117 compiled manifest')
    need(mf['parent_module']==pin['module'] and mf['parent_olean_sha256']==pin['olean_sha256'] and mf['parent_independent_run']==pin['run_id'] and mf['parent_imported_replay_digest']==pin['replay_digest'],'R117 parent binding')
    need(mf['source_sha256']==file_hash(out/SOURCE)==d['delta_source_sha256'] and (out/SOURCE).read_bytes()==d['fresh_application']['mcp_source'].encode() and (out/VIEW).read_bytes()==VIEW_TEXT.encode() and mf['view_sha256']==file_hash(out/VIEW),'R117 exact source and view')
    need(digest(mf)==d['audit_capsule_digest'] and digest(r)==mf['imported_replay_digest']==d['imported_replay_digest'] and mf['imported_audits']==TOTAL and mf['imported_complete_proofs']==TOTAL_RAW and mf['parent_source_recompiled'] is False and mf['delta_compilation_count']==1 and mf['proof_authority'] is False and mf['action_authority'] is False,'R117 replay scope')
    need(r['observations']==[{'name':x['name'],**{k:x[k] for k in fields}} for x in d['fresh_application']['observations']],'R117 replay rows')
    raw=historical_raw(out);need(set(raw).isdisjoint(rec['raw_theorems']),'R117 no raw overwrite');raw.update(rec['raw_theorems'])
    need(len(raw)==TOTAL_RAW and r['raw_proof_digests']=={n:digest(r81.canonical_raw(x)) for n,x in raw.items()},'R117 raw replay')
    need(rec['key']==d['trace_receipt_key']==r63.r62.gate.base.portable.seal(rec)['key'] and {n:digest(x) for n,x in rec['raw_theorems'].items()}==d['raw_theorem_digests'] and all(rec[k] is False and d[k] is False for k in boundary),'R117 sealed record')
    need(rec['scoped_theorem_inventory']==d['scoped_theorem_inventory']==scoped_inventory(load(out/r116.RECORD),rec['raw_theorems']),'R117 scoped inventory')
    return mf,r

def diagnostics(client,out,d):
    p=out/SOURCE;need(p.read_bytes()==d['fresh_application']['mcp_source'].encode(),'R117 diagnostic source');receipts=[]
    for severity,name in DIAG_FILES:
        args={'file_path':DIAG_SOURCE,'timeout_s':r81.DIAG_TIMEOUT,'severity':severity};raw=v.call_tool(client,'lean_diagnostic_messages',args);v.save(out/name,raw)
        print('KUUOS_R117_DIAGNOSTIC',json.dumps({'severity':severity,'result':v.structured(raw)},sort_keys=True),flush=True)
        need(r81.complete_diagnostic(raw),'R117 incomplete or non-clean '+severity);receipts.append({'severity':severity,'file':name,'request':args,'raw_sha256':file_hash(out/name)})
    m={'schema':'kuuos.codeai.r117.complete-severity-diagnostics.v1','source_sha256':file_hash(p),'mcp_version':v.EXPECTED_SERVER_VERSION,'full_source':True,'no_line_or_declaration_filter':True,'all_error_and_warning_severities':True,'info_and_hint_not_transferred':True,'timeout_s_per_call':r81.DIAG_TIMEOUT,'client_timeout_s':r81.DIAG_CLIENT_TIMEOUT,'pinned_diagnostics_api_blob':r81.DIAG_API_BLOB,'pinned_diagnostics_processor_blob':r81.DIAG_PROCESS_BLOB,'receipts':receipts};v.save(out/'mcp-diagnostic-coverage.json',m);return m

def verify_diagnostics(first,d,mp):
    m=load(first/'mcp-diagnostic-coverage.json')
    need(m['schema']=='kuuos.codeai.r117.complete-severity-diagnostics.v1' and m['source_sha256']==file_hash(first/SOURCE)==d['delta_source_sha256'] and digest(m)==mp['diagnostic_coverage_digest'] and m['mcp_version']==v.EXPECTED_SERVER_VERSION and m['pinned_diagnostics_api_blob']==r81.DIAG_API_BLOB and m['pinned_diagnostics_processor_blob']==r81.DIAG_PROCESS_BLOB and m['timeout_s_per_call']==r81.DIAG_TIMEOUT and m['client_timeout_s']==r81.DIAG_CLIENT_TIMEOUT and all(m[k] is True for k in ('full_source','no_line_or_declaration_filter','all_error_and_warning_severities','info_and_hint_not_transferred')) and len(m['receipts'])==2,'R117 diagnostic coverage')
    for item,(severity,name) in zip(m['receipts'],DIAG_FILES,strict=True):need(item=={'severity':severity,'file':name,'request':{'file_path':DIAG_SOURCE,'timeout_s':r81.DIAG_TIMEOUT,'severity':severity},'raw_sha256':file_hash(first/name)} and r81.complete_diagnostic(load(first/name)),'R117 diagnostic receipt')
    return m

def mcp(out):
    d=load(out/'direct.json');mf,replay=check_capsule(out,d);installed_matches(mf['files'])
    parent=out/PARENT;pd,pm=load(parent/'direct.json'),load(parent/'mcp.json')
    need(digest(pd)==pin['direct_digest'] and digest(pm)==pin['mcp_digest'] and pm['direct_digest']==pin['direct_digest'] and pm['mcp_version']==v.EXPECTED_SERVER_VERSION,'R117 MCP parent')
    prev={x['name']:(j,x) for j,x in enumerate(pd['fresh_application']['observations'])};need(len(prev)==PARENT_COUNT and set(prev).isdisjoint(d['new_theorem_names']),'R117 MCP disjoint inventory')
    version=v.server_version(['uvx','--from','lean-lsp-mcp=='+v.EXPECTED_SERVER_VERSION,'lean-lsp-mcp'],root)
    client=r81.transport.new_client('KuuOS R117 delta source diagnostics')
    try:coverage=diagnostics(client,out,d)
    finally:client.close()
    client=r81.transport.new_client('KuuOS R117 new compiled theorem audits');rows=[];origins=[]
    try:
        for j,row in enumerate(d['fresh_application']['observations']):
            name=row['name'];dest=out/f'mcp-verify-{j}.json'
            if name in prev:
                k,prior=prev[name];need(prior==row,'R117 exact prior row');copy_file(parent/f'mcp-verify-{k}.json',dest);raw=load(dest)
                origin={'name':name,'mode':'exact_reused','origin_run':pin['run_id'],'origin_job':pin['sandbox_job_id'],'parent_audit_index':k,'prior_origin':pm['audit_origins'][k],'receipt_sha256':file_hash(dest)}
            else:
                need(name in d['new_theorem_names'],'R117 new audit identity');installed_matches(mf['files']);args={'file_path':VIEW_PATH,'theorem_name':name,'scan_source':False}
                print('KUUOS_R117_VERIFY_START',json.dumps(args,sort_keys=True),flush=True);raw=client.request('tools/call',{'name':'lean_verify','arguments':args});v.save(dest,raw)
                origin={'name':name,'mode':'fresh_actual_mcp','receipt_sha256':file_hash(dest),'request':args,'audit_capsule_digest':digest(mf),'audit_view_sha256':mf['view_sha256']}
            val=v.structured(raw);ax=normalize(val['axioms']);need(raw['result']['isError'] is False and val['warnings']==[] and ax==row['axioms'] and set(ax)<=set(cfg['fixed_scope']['standard_axioms']),'R117 MCP axiom audit '+name)
            rows.append({'name':name,'axioms':ax});origins.append(origin)
    finally:client.close()
    reused=sum(x['mode']=='exact_reused' for x in origins);fresh=len(origins)-reused;need((reused,fresh,len(rows))==(PARENT_COUNT,NEW_COUNT,TOTAL),'R117 MCP counts');installed_matches(mf['files'])
    result={'status':'R117_REAL_MCP_GREEN','direct_digest':digest(d),'audits':rows,'audit_origins':origins,'parent_mcp_digest':pin['mcp_digest'],'reused_audit_count':reused,'new_audit_count':fresh,'fresh_full_source_diagnostics':True,'diagnostic_scope':'full_source_error_and_warning','diagnostic_source_scope':'new_delta_module_with_certified_parent_import','diagnostic_coverage_digest':digest(coverage),'mcp_version':v.EXPECTED_SERVER_VERSION,'version_output':version,'audit_transport':'incremental_compiled_import_exact_replay','audit_capsule_digest':digest(mf),'audit_view_sha256':mf['view_sha256'],'imported_replay_digest':digest(replay)};v.save(out/'mcp.json',result)
    print('KUUOS_R117_MCP',json.dumps({'mcp_digest':digest(result),'audited':TOTAL,'new_actual_mcp_audits':NEW_COUNT,'reused_actual_mcp_audits':PARENT_COUNT},sort_keys=True),flush=True)

def independent(d,first,out):
    a,mp=load(first/'direct.json'),load(first/'mcp.json');mf,replay=check_capsule(out,d);prior,preplay=check_capsule(first,a)
    need(a==d and prior==mf and preplay==replay and mp['status']=='R117_REAL_MCP_GREEN' and mp['direct_digest']==digest(d) and mp['parent_mcp_digest']==pin['mcp_digest'] and mp['reused_audit_count']==PARENT_COUNT and mp['new_audit_count']==NEW_COUNT and mp['fresh_full_source_diagnostics'] is True and mp['diagnostic_scope']=='full_source_error_and_warning' and mp['diagnostic_source_scope']=='new_delta_module_with_certified_parent_import' and mp['audit_transport']=='incremental_compiled_import_exact_replay' and mp['audit_capsule_digest']==digest(prior) and mp['audit_view_sha256']==prior['view_sha256'] and mp['imported_replay_digest']==digest(replay) and mp['mcp_version']==v.EXPECTED_SERVER_VERSION,'R117 independent receipt binding')
    coverage=verify_diagnostics(first,d,mp)
    for name in ('mcp-diagnostic-coverage.json','mcp-diagnostics.json','mcp-diagnostics-warning.json'):copy_file(first/name,out/name)
    parent=out/PARENT;pd,pm=load(parent/'direct.json'),load(parent/'mcp.json');rows=d['fresh_application']['observations'];origins=mp['audit_origins'];need(len(mp['audits'])==len(origins)==len(rows)==TOTAL,'R117 independent MCP inventory')
    reused=fresh=0
    for j,row in enumerate(rows):
        p=first/f'mcp-verify-{j}.json';raw=load(p);val=v.structured(raw);origin=origins[j]
        need(raw['result']['isError'] is False and val['warnings']==[] and normalize(val['axioms'])==row['axioms']==mp['audits'][j]['axioms'] and set(row['axioms'])<=set(cfg['fixed_scope']['standard_axioms']) and row['name']==mp['audits'][j]['name']==origin['name'] and origin['receipt_sha256']==file_hash(p),'R117 independent MCP receipt')
        if origin['mode']=='exact_reused':
            k=origin['parent_audit_index'];need(0<=k<PARENT_COUNT and origin['origin_run']==pin['run_id'] and origin['origin_job']==pin['sandbox_job_id'] and pd['fresh_application']['observations'][k]==row and origin['prior_origin']==pm['audit_origins'][k],'R117 exact prior origin');compare_file(parent/f'mcp-verify-{k}.json',p);reused+=1
        else:
            need(origin['mode']=='fresh_actual_mcp' and row['name'] in d['new_theorem_names'] and origin['request']=={'file_path':VIEW_PATH,'theorem_name':row['name'],'scan_source':False} and origin['audit_capsule_digest']==digest(prior) and origin['audit_view_sha256']==prior['view_sha256'],'R117 fresh origin');fresh+=1
        copy_file(p,out/p.name)
    need((reused,fresh)==(PARENT_COUNT,NEW_COUNT),'R117 exact independent MCP count');copy_file(first/'mcp.json',out/'mcp.json')
    scope=load(out/'historical-scope.json')
    for folder in (out,first):
        ob=load(folder/'main-observations.json');r81.r69.observation_pair_valid(scope,ob['before'],ob['after'])
    for name in (*files,RECORD,'direct.json','historical-scope.json','script-bridge.json','script-observation-bridge-r69.json','formal-source.lean',COMPUTE+'.lean',COMPUTE+'.json','candidate-manifest.json',SOURCE,VIEW,MANIFEST,REPLAY,'CapsuleObservation.lean',*history):compare_file(out/name,first/name)
    for folder in (CAP,*parents,*('parent-r'+str(i)+'-receipts' for i in range(54,117)),*cfg['retained_failure_directories'],'r117-r1-failure','r117-r2-failure'):tree_equal(out/folder,first/folder)
    installed_matches(mf['files'])
    result={k:x for k,x in d.items() if k!='fresh_application'}
    result.update({'status':'R117_INDEPENDENT_TRACE_RECEIPT_GREEN','direct_digest':digest(d),'mcp_digest':digest(mp),'mcp_audits':TOTAL,'mcp_new_audits':NEW_COUNT,'mcp_reused_audits':PARENT_COUNT,'diagnostic_coverage_digest':digest(coverage),'fresh_full_source_mcp_diagnostics':True,'parent_bytes_preserved':True,'raw_new_proofs_equal':True,'raw_type_and_proof_equal':True,'compiled_file_bytes_equal':True,'imported_replay_equal':True,'actual_computation_bytes_equal':True,'parent_source_recompiled':False,'independent_delta_compilation_count':1,'scoped_inventory_independent_verified':True})
    v.save(out/'independent.json',result);print('KUUOS_R117_INDEPENDENT',json.dumps(result,sort_keys=True),flush=True)

def main():
    parser=argparse.ArgumentParser();parser.add_argument('--phase',choices=('candidate-preflight','preflight','fetch-parent','direct','mcp','compare'),required=True);parser.add_argument('--out',type=Path)
    for x in ('r116-local','r116-independent','first'):parser.add_argument('--'+x,type=Path)
    a=parser.parse_args()
    if a.phase in ('candidate-preflight','preflight'):
        c=config_check(a.phase=='preflight');print(json.dumps({'status':'STATIC_SOURCE_HASH_MATCH_ONLY','theorem_candidates':len(c['new_theorem_candidates']),'comparison_candidates':len(c['expected_comparison_names']),'parent_source_hashes_checked':a.phase=='preflight','lean_executed':False},sort_keys=True));return
    activate()
    if a.phase=='fetch-parent':fetch_parent(a);return
    need(a.out is not None,'required --out');out=a.out.resolve();need(out==root/IMPORT_DIR,'R117 exact isolated runner path')
    if a.phase=='mcp':mcp(out);return
    if a.phase=='compare':
        need(a.first is not None,'required sandbox receipt');independent(load(out/'direct.json'),a.first,out);return
    need(a.r116_local is not None and a.r116_independent is not None,'required R116 parent pair')
    out.mkdir(parents=True,exist_ok=False);direct(a,out)

if __name__=='__main__':main()

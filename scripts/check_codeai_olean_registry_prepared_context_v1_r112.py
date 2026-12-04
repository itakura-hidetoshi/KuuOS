#!/usr/bin/env python3
"""R112 candidate. Admit exact R111 certified pair; compile only prepared-context delta."""

from __future__ import annotations
import argparse, hashlib, json, re, shutil
from pathlib import Path
HERE = Path(__file__).resolve().parent
FORMAL = HERE/'lean_probes/codeai_registry_prepared_context_v1.lean'
TESTS = HERE/'lean_probes/codeai_registry_prepared_context_v1_tests.lean'
CONFIG = HERE/'lean_probes/R112_candidate_manifest.json'
CONFIG_SHA = '58245e18aaeba61e83200c2d687b78a70344b4953666f52193d78e7519d5d435'
MODULE = 'PreparedContextR112'
IMPORT_DIR = Path('artifacts/olean-r112')
IMPORT_MODULE = 'artifacts.«olean-r112».PreparedContextR112'
SOURCE = MODULE+'.lean'
VIEW = 'McpCapsuleApplication.lean'
VIEW_TEXT = 'import '+IMPORT_MODULE+'\n'
CAP = 'audit-capsule'
MANIFEST = 'r112-audit-capsule.json'
REPLAY = 'r112-imported-replay.json'
RECORD = 'registry-prepared-context-v1.json'
COMPUTE = 'prepared-context-computation'
PARENT = 'parent-r111-receipts'
PARENT_CAP = 'parent-r111-audit-capsule'
DIAG_FILES = (('error','mcp-diagnostics.json'),('warning','mcp-diagnostics-warning.json'))
DIAG_SOURCE = str(IMPORT_DIR/SOURCE)
VIEW_PATH = str(IMPORT_DIR/VIEW)
PARENT_COUNT, NEW_COUNT, TOTAL, PARENT_RAW, TOTAL_RAW = 854, 18, 872, 755, 773
NEW_SCOPED = {
    "r112_prepared_checked": "KuuOSR112.prepared_checked",
    "r112_prepared_target_exact": "KuuOSR112.prepared_target_exact",
    "r112_prepared_faults_exact": "KuuOSR112.prepared_faults_exact",
    "r112_admit_prepared_valid": "KuuOSR112.admit_prepared_valid",
    "r112_admit_prepared_reject": "KuuOSR112.admit_prepared_reject",
    "r112_admit_prepared_some_value": "KuuOSR112.admit_prepared_some_value",
    "r112_prepared_unique": "KuuOSR112.prepared_unique",
    "r112_cached_core_exact": "KuuOSR112.cached_core_exact",
    "r112_cached_finish_exact": "KuuOSR112.cached_finish_exact",
    "r112_prepared_advance_value": "KuuOSR112.prepared_advance_value",
    "r112_prepared_advance_matches": "KuuOSR112.prepared_advance_matches",
    "r112_prepared_advance_identity": "KuuOSR112.prepared_advance_identity",
    "r112_prepared_advance_compose": "KuuOSR112.prepared_advance_compose",
    "r112_prepared_count_delta": "KuuOSR112.prepared_count_delta",
    "r112_prepared_residual_count": "KuuOSR112.prepared_residual_count",
    "r112_prepared_finish_matches": "KuuOSR112.prepared_finish_matches",
    "r112_prepared_finish_after_advance": "KuuOSR112.prepared_finish_after_advance"
}
PARENT_SCOPED = {
    "r111_admit_valid": [
        "KuuOSR111.admit_valid"
    ],
    "r111_admit_reject": [
        "KuuOSR111.admit_reject"
    ],
    "r111_admit_none_iff": [
        "KuuOSR111.admit_none_iff"
    ],
    "r111_admit_some_value": [
        "KuuOSR111.admit_some_value"
    ],
    "r111_certified_unique": [
        "KuuOSR111.certified_unique"
    ],
    "r111_certified_checked": [
        "KuuOSR111.certified_checked"
    ],
    "r111_certified_advance_value": [
        "KuuOSR111.certified_advance_value"
    ],
    "r111_certified_advance_canonical": [
        "KuuOSR111.certified_advance_canonical"
    ],
    "r111_certified_advance_matches": [
        "KuuOSR111.certified_advance_matches"
    ],
    "r111_certified_advance_identity": [
        "KuuOSR111.certified_advance_identity"
    ],
    "r111_certified_advance_compose": [
        "KuuOSR111.certified_advance_compose"
    ],
    "r111_certified_count_delta": [
        "KuuOSR111.certified_count_delta"
    ],
    "r111_certified_residual_count": [
        "KuuOSR111.certified_residual_count"
    ],
    "r111_finish_certified_matches": [
        "KuuOSR111.finish_certified_matches"
    ],
    "r111_finish_certified_canonical": [
        "KuuOSR111.finish_certified_canonical"
    ],
    "r111_finish_after_certified_advance": [
        "KuuOSR111.finish_after_certified_advance"
    ],
    "r111_certified_count_balance": [
        "KuuOSR111.certified_count_balance"
    ]
}

def need(ok,msg):
    if not ok: raise RuntimeError(msg)

def file_hash(p): return hashlib.sha256(p.read_bytes()).hexdigest()

def config_check(check_parent_sources=True):
    need(file_hash(CONFIG)==CONFIG_SHA,'R112 pinned manifest')
    c=json.loads(CONFIG.read_text(encoding='utf-8'))
    for item,p in zip(c['files'],(FORMAL,TESTS),strict=True):
        need(item=={'name':p.name,'sha256':file_hash(p),'bytes':p.stat().st_size},'R112 exact source '+p.name)
    names=['KuuOSR112.'+n for n in re.findall(r'^theorem ([A-Za-z0-9_]+)',FORMAL.read_text(encoding='utf-8'),re.M)]
    checks=re.findall(r'^\s*\("([a-z0-9_]+)",',TESTS.read_text(encoding='utf-8'),re.M)
    need(names==c['new_theorem_candidates'] and len(set(names))==NEW_COUNT,'R112 declaration inventory')
    need(checks==c['expected_comparison_names'] and len(set(checks))==c['expected_comparison_count']==16,'R112 comparison inventory')
    need(set(c['required_direct_references'])<=set(names),'R112 reference inventory')
    need(FORMAL.read_text(encoding='utf-8').startswith('import '+c['parent']['module']+'\n') and TESTS.read_text(encoding='utf-8').startswith(VIEW_TEXT),'R112 exact imports')
    need(not re.search(r'\b(sorry|admit|axiom)\b',FORMAL.read_text(encoding='utf-8')),'R112 explicit untrusted tokens')
    need(all(x is False for x in c['authority'].values()),'R112 authority boundary')
    if check_parent_sources:
        for n,h in c['parent_source_pins'].items(): need(file_hash(HERE.parent/n)==h,'R111 immutable source '+n)
    return c

def activate():
    global r111,recovery,r81,r76,r63,v,root,load,digest,normalize,fields,cfg,pin,files,history,parents,boundary,checks,copy_file,copy_tree,compare_file,tree_equal
    cfg=config_check();pin=cfg['parent']
    import check_codeai_olean_registry_certified_checkpoint_v1_r111 as r111
    r111.activate()
    recovery=r111.recovery
    r81,r76,r63,v=r111.r81,r111.r76,r111.r63,r111.v
    root,load,digest,normalize,fields=r111.root,r111.load,r111.digest,r111.normalize,r111.fields
    copy_file,copy_tree,compare_file,tree_equal=r111.copy_file,r111.copy_tree,r111.compare_file,r111.tree_equal
    files=(*r111.files,r111.RECORD)
    history=(*r111.history,'parent-r111-raw-replay.json')
    parents=(*r111.parents[:-2],PARENT_CAP,'capsule','joint-capsule')
    boundary=tuple(dict.fromkeys((*r111.boundary,'global_termination_proved','monotone_progress_proved')))
    checks=set(cfg['expected_comparison_names'])
    need(r111.cfg['retained_failure_directories']==cfg['retained_failure_directories'],'R112 exact failure inventory')
    need(str(r81.r66.PINNED_HEAD)==cfg['fixed_scope']['canonical_head'] and str(r81.r66.PINNED_TREE)==cfg['fixed_scope']['canonical_tree'],'R112 fixed historical root')

def parent_api():
    r111.parent_api()
    api=v.cache.api;run=api('actions/runs/'+str(pin['run_id']))
    need(run['id']==pin['run_id'] and run['head_sha']==pin['head'] and run['head_commit']['tree_id']==pin['tree'] and run['run_attempt']==1 and run['status']=='completed' and run['conclusion']=='success','R111 exact completed parent')
    required=((pin['sandbox_job_id'],('Verify fixed R111 candidate source hashes','Verify R111 registry certified checkpoint','Actual Lean MCP R111 new declarations and exact prior receipt reuse')),(pin['independent_job_id'],('Verify fixed R111 candidate source hashes','Independently verify R111 registry certified checkpoint')))
    for jid,steps in required:
        j=api('actions/jobs/'+str(jid))
        need(j['id']==jid and j['run_id']==pin['run_id'] and j['head_sha']==pin['head'] and j['status']=='completed' and j['conclusion']=='success' and all(s['status']=='completed' and s['conclusion']=='success' for s in j['steps']),'R111 exact completed job')
        need(set(steps)<={s['name'] for s in j['steps']},'R111 exact proof steps')
    for tag in ('local','independent'):
        x=api('actions/artifacts/'+str(pin['artifact_'+tag+'_id']))
        need(x['id']==pin['artifact_'+tag+'_id'] and x['name']==pin['artifact_'+tag+'_name'] and x['digest']=='sha256:'+pin['artifact_'+tag+'_sha256'] and x['size_in_bytes']==pin['artifact_'+tag+'_bytes'] and not x['expired'] and x['workflow_run']['id']==pin['run_id'] and x['workflow_run']['head_sha']==pin['head'],'R111 exact artifact '+tag)

def fetch_parent(a):
    parent_api()
    for tag,path in (('local',a.r111_local),('independent',a.r111_independent)):
        need(path is not None,'required parent artifact path')
        p={k:pin['artifact_'+tag+'_'+k] for k in ('id','name','sha256','bytes')}
        verified=recovery.download_exact(p,path.resolve())
        print('KUUOS_R112_VERIFIED_PARENT_ARCHIVE',json.dumps(verified,sort_keys=True),flush=True)

def failure_digests(out,*records):
    f=r111.failure_digests(out,*records)
    need(set(f)=={n.replace('-','_')+'_evidence_digest' for n in cfg['retained_failure_directories']},'R112 exact 23 failure inventory')
    for k,h in f.items():need(h==pin[k] and all(k not in x or x[k]==h for x in records),'R112 fixed failure '+k)
    return f

def historical_raw(out):
    raw={}
    for name in history:
        x=load(out/name);need(set(raw).isdisjoint(x),'historical raw overlap');raw.update(x)
    need(len(raw)==PARENT_RAW,'R111 complete proof inventory');return raw

def module_files(folder):
    allowed=(MODULE+'.olean',MODULE+'.olean.server',MODULE+'.olean.private')
    entries=list(folder.iterdir());actual={p.name for p in entries}
    need(actual in ({allowed[0]},set(allowed)) and all(p.is_file() and not p.is_symlink() for p in entries),'R112 exact module parts')
    return [{'name':n,'sha256':file_hash(folder/n),'bytes':(folder/n).stat().st_size} for n in allowed if n in actual]

def parent_module_files(): return [{'name':'CertifiedCheckpointR111.olean','sha256':pin['olean_sha256'],'bytes':pin['olean_bytes']}]

def install_parents(out):
    r111.install_parents(out)
    r111.r110.r109.r108.r107.r106.r105.r104.r103.r102.r101.r100.r99.r98.r97.r96.r95.r94.r93.install_delta(r111,out/PARENT_CAP,parent_module_files())

def installed_matches(fs):
    r111.installed_matches(parent_module_files())
    need(module_files(root/'.lake/build/lib/lean'/IMPORT_DIR)==fs,'R112 installed module identity')

def admit(a,out,scope,bridge,extension):
    parent_api();left,right=a.r111_local,a.r111_independent
    d,mp,ind=load(left/'direct.json'),load(left/'mcp.json'),load(right/'independent.json')
    need(d==load(right/'direct.json') and mp==load(right/'mcp.json') and digest(d)==pin['direct_digest'] and digest(mp)==pin['mcp_digest'],'R111 exact direct and MCP')
    need(mp['status']=='R111_REAL_MCP_GREEN' and mp['direct_digest']==pin['direct_digest'] and ind['status']=='R111_INDEPENDENT_CERTIFIED_CHECKPOINT_GREEN' and ind['direct_digest']==pin['direct_digest'] and ind['mcp_digest']==pin['mcp_digest'],'R111 independent binding')
    need(all(ind[k] is True for k in ('parent_bytes_preserved','raw_new_proofs_equal','actual_computation_bytes_equal','raw_type_and_proof_equal','compiled_file_bytes_equal','imported_replay_equal')) and (ind['mcp_audits'],ind['mcp_new_audits'],ind['mcp_reused_audits'],ind['imported_complete_proofs'])==(854,18,836,755),'R111 independent counts')
    need(d['parent_source_recompiled'] is False and ind['parent_source_recompiled'] is False and d['delta_compilation_count']==ind['independent_delta_compilation_count']==1,'R111 delta-only compilation')
    rows=d['fresh_application']['observations'];need(len(rows)==len({x['name'] for x in rows})==PARENT_COUNT and [{'name':x['name'],'axioms':x['axioms']} for x in rows]==mp['audits'],'R111 audit inventory')
    m1,r1=r111.check_capsule(left,d);m2,r2=r111.check_capsule(right,d)
    need(m1==m2 and digest(m1)==pin['manifest_digest'] and r1==r2 and digest(r1)==pin['replay_digest'] and m1['files']==parent_module_files(),'R111 module pair')
    cov=r111.verify_diagnostics(left,d,mp)
    need(digest(cov)==pin['diagnostics_digest']==ind['diagnostic_coverage_digest'] and mp['reused_audit_count']==836 and mp['new_audit_count']==18 and len(mp['audit_origins'])==PARENT_COUNT and mp['audit_capsule_digest']==pin['manifest_digest'] and mp['imported_replay_digest']==pin['replay_digest'] and mp['fresh_full_source_diagnostics'] is True,'R111 diagnostics and receipts')
    for name in files: compare_file(left/name,right/name);copy_file(left/name,out/name)
    rec=load(out/r111.RECORD)
    need(rec['key']==pin['key']==r63.r62.gate.base.portable.seal(rec)['key'] and len(rec['original_routes'])==2 and len(rec['empty_inventory_holds'])==5,'R111 sealed record')
    need(rec['historical_scope_digest']==r81.SCOPE==digest(scope) and rec['script_bridge_digest']==r81.BRIDGE==digest(bridge) and rec['r69_additive_observation_digest']==r81.EXTENSION==digest(extension),'R111 exact historical scope')
    need({n:digest(x) for n,x in rec['raw_theorems'].items()}==d['raw_theorem_digests'] and all(d.get(k) is False and rec.get(k) is False for k in r111.boundary),'R111 raw proof and boundary')
    need(all(set(names)<=set(rec['raw_theorems']) for names in PARENT_SCOPED.values()) and ind['scoped_inventory_independent_verified'] is True and ind['scoped_theorem_inventory']==rec['scoped_theorem_inventory']==d['scoped_theorem_inventory'],'R111 scoped theorem inventory')
    for folder in cfg['retained_failure_directories']:copy_tree(left/folder,right/folder,out/folder)
    failure_digests(out,d,rec,ind)
    receipt=out/PARENT;receipt.mkdir()
    for name,src in (('direct.json',left),('mcp.json',left),('independent.json',right)):copy_file(src/name,receipt/name)
    for name in ('formal-source.lean',r111.COMPUTE+'.lean',r111.COMPUTE+'.json','candidate-manifest.json','historical-scope.json','script-bridge.json','script-observation-bridge-r69.json',r111.SOURCE,r111.VIEW,r111.MANIFEST,r111.REPLAY,'CapsuleObservation.lean','mcp-diagnostic-coverage.json','mcp-diagnostics.json','mcp-diagnostics-warning.json',*r111.history):
        compare_file(left/name,right/name);copy_file(left/name,receipt/name)
    for name,field in (('formal-source.lean','formal_source_sha256'),(r111.COMPUTE+'.lean','computation_source_sha256'),('candidate-manifest.json','candidate_manifest_sha256')):need(file_hash(receipt/name)==rec[field],'R111 source lineage '+name)
    need(load(receipt/(r111.COMPUTE+'.json'))==rec['actual_computations'],'R111 computation lineage')
    for label,src in (('sandbox',left),('independent',right)):
        ob=load(src/'main-observations.json');r81.r69.observation_pair_valid(scope,ob['before'],ob['after']);copy_file(src/'main-observations.json',receipt/(label+'-main-observations.json'))
    for j,row in enumerate(rows):
        name=f'mcp-verify-{j}.json';compare_file(left/name,right/name)
        raw=load(left/name);val=v.structured(raw);origin=mp['audit_origins'][j]
        need(raw['result']['isError'] is False and val['warnings']==[] and normalize(val['axioms'])==row['axioms']==mp['audits'][j]['axioms'] and set(row['axioms'])<=set(cfg['fixed_scope']['standard_axioms']) and row['name']==mp['audits'][j]['name']==origin['name'] and origin['receipt_sha256']==file_hash(left/name),'R111 exact MCP '+row['name'])
        copy_file(left/name,receipt/name)
    for folder in r111.parents:copy_tree(left/folder,right/folder,out/folder)
    copy_tree(left/r111.CAP,right/r111.CAP,out/PARENT_CAP)
    for i in range(54,111):
        folder=f'parent-r{i}-receipts';copy_tree(left/folder,right/folder,out/folder)
    previous=d
    for i in range(110,80,-1):
        ancestor=load(out/f'parent-r{i}-receipts'/'direct.json');need(digest(ancestor)==previous['parent_direct_digest'],'historical direct link R'+str(i));previous=ancestor
    for name in r111.history:compare_file(left/name,right/name);copy_file(left/name,out/name)
    v.save(out/'parent-r111-raw-replay.json',rec['raw_theorems'])
    need(len(historical_raw(out))==PARENT_RAW,'R111 retained proof history');install_parents(out)
    return d,mp,rec

def scoped_inventory(parent,newraw):
    need(all(n in newraw for n in NEW_SCOPED.values()),'R112 scoped theorem inventory')
    need(all(set(ns)<=set(parent['raw_theorems']) for ns in PARENT_SCOPED.values()),'R111 scoped theorem inventory')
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
    marker='KUUOS_R112_COMPUTE ';values=[json.loads(l[len(marker):]) for l in log.splitlines() if l.startswith(marker)]
    need(len(values)==1 and set(values[0])==checks and all(x is True for x in values[0].values()),'R112 all 16 comparisons');v.save(out/(COMPUTE+'.json'),values)
    fs=module_files(cap);dest=root/'.lake/build/lib/lean'/IMPORT_DIR;dest.mkdir(parents=True,exist_ok=False)
    for item in fs:copy_file(cap/item['name'],dest/item['name'])
    installed_matches(fs)
    rows=sorted(pd['fresh_application']['observations']+audit,key=lambda x:x['name']);need(len(rows)==len({x['name'] for x in rows})==TOTAL,'R112 declaration inventory')
    raw=historical_raw(out);need(set(raw).isdisjoint(newraw),'R112 raw overwrite forbidden');raw.update(newraw);need(len(raw)==TOTAL_RAW,'R112 complete proof inventory')
    imported=VIEW_TEXT+'\n'+r76.observer(out,sorted(raw))+v.suffix([x['name'] for x in rows]);ilog=r81.run_lean_with_diagnostics([],out/'CapsuleObservation.lean',imported)
    obs=r81.read_direct_with_dependency_diagnostics(ilog,[{'name':x['name'],'expected_direct_refs':x['expected_direct_refs']} for x in rows]);need(len(obs)==TOTAL and [x['name'] for x in obs]==[x['name'] for x in rows],'R112 replay inventory')
    for x,y in zip(obs,rows,strict=True):need(all(x[k]==y[k] for k in fields),'R112 kernel replay mismatch '+y['name'])
    iraw=r76.raw_audit(ilog,{x['name']:x for x in obs},raw)
    need({n:r81.canonical_raw(x) for n,x in iraw.items()}=={n:r81.canonical_raw(x) for n,x in raw.items()},'R112 raw replay')
    replay={'observations':[{'name':x['name'],**{k:x[k] for k in fields}} for x in obs],'raw_proof_digests':{n:digest(r81.canonical_raw(x)) for n,x in iraw.items()}}
    v.save(out/REPLAY,replay);(out/VIEW).write_text(VIEW_TEXT,encoding='utf-8')
    mf={'schema':'kuuos.codeai.r112.incremental-compiled-proof.v1','module':IMPORT_MODULE,'module_path':str(IMPORT_DIR/(MODULE+'.olean')),'files':fs,'parent_module':pin['module'],'parent_olean_sha256':pin['olean_sha256'],'parent_independent_run':pin['run_id'],'parent_imported_replay_digest':pin['replay_digest'],'source_sha256':file_hash(p),'view_sha256':file_hash(out/VIEW),'imported_replay_digest':digest(replay),'imported_audits':TOTAL,'imported_complete_proofs':TOTAL_RAW,'parent_source_recompiled':False,'delta_compilation_count':1,'proof_authority':False,'action_authority':False};v.save(out/MANIFEST,mf)
    after=r81.r69.observe_live_r3(scope);r81.r69.observation_pair_valid(scope,before,after);v.save(out/'main-observations.json',{'before':before,'after':after})
    inherited={k:True for k in r111.r110.r109.r108.r107.r106.r105.r104.r103.r102.r101.r100.r99.r98.r97.r96.r95.r94.r93.INHERITED};need(all(parent.get(k) is True and pd.get(k) is True for k in inherited),'R111 inherited claims')
    limits={k:False for k in boundary};failures=failure_digests(out,pd,parent);qualified=scoped_inventory(parent,newraw)
    rec=r63.r62.gate.base.portable.seal({'schema':'kuuos.codeai.registry-prepared-context.v1','parent_key':pin['key'],'parent_direct_digest':pin['direct_digest'],'parent_mcp_digest':pin['mcp_digest'],'parent_manifest_digest':pin['manifest_digest'],'historical_scope_digest':digest(scope),'script_bridge_digest':digest(bridge),'r69_additive_observation_digest':digest(extension),'source_head':cfg['fixed_scope']['canonical_head'],'source_tree':cfg['fixed_scope']['canonical_tree'],'original_routes':parent['original_routes'],'empty_inventory_holds':parent['empty_inventory_holds'],'raw_theorems':newraw,'formal_observations':{x['name']:x for x in audit},'actual_computations':values,'candidate_manifest_sha256':file_hash(CONFIG),'formal_source_sha256':file_hash(FORMAL),'computation_source_sha256':file_hash(TESTS),'scoped_theorem_inventory':qualified,**failures,**inherited,**limits});v.save(out/RECORD,rec)
    d={'status':'R112_DIRECT_PREPARED_CONTEXT','parent_direct_digest':pin['direct_digest'],'parent_mcp_digest':pin['mcp_digest'],'prepared_context_key':rec['key'],'audit_capsule_digest':digest(mf),'imported_replay_digest':digest(replay),'delta_source_sha256':file_hash(p),'new_theorem_names':names,'general_theorems':17,'actual_theorems':1,'actual_computations':values,'raw_theorem_digests':{n:digest(x) for n,x in newraw.items()},'parent_source_recompiled':False,'delta_compilation_count':1,'imported_complete_proofs':TOTAL_RAW,'empty_inventory_hold_count':5,'unobserved_module_count':695,'fresh_application':{'observations':rows,'mcp_source':source},'scoped_theorem_inventory':qualified,**failures,**inherited,**limits}
    v.save(out/'direct.json',d);print('KUUOS_R112_DIRECT',json.dumps({'direct_digest':digest(d),'audits':TOTAL,'complete_proofs':TOTAL_RAW,'comparisons':values,'manifest':mf},sort_keys=True),flush=True);return d

def check_capsule(out,d):
    mf,r,rec=load(out/MANIFEST),load(out/REPLAY),load(out/RECORD);failure_digests(out,d,rec)
    need(all(d[k]==rec[k]==pin[k] for k in failure_digests(out,d,rec)),'R112 retained failure bindings')
    need(d['status']=='R112_DIRECT_PREPARED_CONTEXT' and mf['schema']=='kuuos.codeai.r112.incremental-compiled-proof.v1' and mf['module']==IMPORT_MODULE and mf['module_path']==str(IMPORT_DIR/(MODULE+'.olean')) and mf['files']==module_files(out/CAP),'R112 compiled manifest')
    need(mf['parent_module']==pin['module'] and mf['parent_olean_sha256']==pin['olean_sha256'] and mf['parent_independent_run']==pin['run_id'] and mf['parent_imported_replay_digest']==pin['replay_digest'],'R112 parent binding')
    need(mf['source_sha256']==file_hash(out/SOURCE)==d['delta_source_sha256'] and (out/SOURCE).read_bytes()==d['fresh_application']['mcp_source'].encode() and (out/VIEW).read_bytes()==VIEW_TEXT.encode() and mf['view_sha256']==file_hash(out/VIEW),'R112 exact source and view')
    need(digest(mf)==d['audit_capsule_digest'] and digest(r)==mf['imported_replay_digest']==d['imported_replay_digest'] and mf['imported_audits']==TOTAL and mf['imported_complete_proofs']==TOTAL_RAW and mf['parent_source_recompiled'] is False and mf['delta_compilation_count']==1 and mf['proof_authority'] is False and mf['action_authority'] is False,'R112 replay scope')
    need(r['observations']==[{'name':x['name'],**{k:x[k] for k in fields}} for x in d['fresh_application']['observations']],'R112 replay rows')
    raw=historical_raw(out);need(set(raw).isdisjoint(rec['raw_theorems']),'R112 no raw overwrite');raw.update(rec['raw_theorems'])
    need(len(raw)==TOTAL_RAW and r['raw_proof_digests']=={n:digest(r81.canonical_raw(x)) for n,x in raw.items()},'R112 raw replay')
    need(rec['key']==d['prepared_context_key']==r63.r62.gate.base.portable.seal(rec)['key'] and {n:digest(x) for n,x in rec['raw_theorems'].items()}==d['raw_theorem_digests'] and all(rec[k] is False and d[k] is False for k in boundary),'R112 sealed record')
    need(rec['scoped_theorem_inventory']==d['scoped_theorem_inventory']==scoped_inventory(load(out/r111.RECORD),rec['raw_theorems']),'R112 scoped inventory')
    return mf,r

def diagnostics(client,out,d):
    p=out/SOURCE;need(p.read_bytes()==d['fresh_application']['mcp_source'].encode(),'R112 diagnostic source');receipts=[]
    for severity,name in DIAG_FILES:
        args={'file_path':DIAG_SOURCE,'timeout_s':r81.DIAG_TIMEOUT,'severity':severity};raw=v.call_tool(client,'lean_diagnostic_messages',args);v.save(out/name,raw)
        print('KUUOS_R112_DIAGNOSTIC',json.dumps({'severity':severity,'result':v.structured(raw)},sort_keys=True),flush=True)
        need(r81.complete_diagnostic(raw),'R112 incomplete or non-clean '+severity);receipts.append({'severity':severity,'file':name,'request':args,'raw_sha256':file_hash(out/name)})
    m={'schema':'kuuos.codeai.r112.complete-severity-diagnostics.v1','source_sha256':file_hash(p),'mcp_version':v.EXPECTED_SERVER_VERSION,'full_source':True,'no_line_or_declaration_filter':True,'all_error_and_warning_severities':True,'info_and_hint_not_transferred':True,'timeout_s_per_call':r81.DIAG_TIMEOUT,'client_timeout_s':r81.DIAG_CLIENT_TIMEOUT,'pinned_diagnostics_api_blob':r81.DIAG_API_BLOB,'pinned_diagnostics_processor_blob':r81.DIAG_PROCESS_BLOB,'receipts':receipts};v.save(out/'mcp-diagnostic-coverage.json',m);return m

def verify_diagnostics(first,d,mp):
    m=load(first/'mcp-diagnostic-coverage.json')
    need(m['schema']=='kuuos.codeai.r112.complete-severity-diagnostics.v1' and m['source_sha256']==file_hash(first/SOURCE)==d['delta_source_sha256'] and digest(m)==mp['diagnostic_coverage_digest'] and m['mcp_version']==v.EXPECTED_SERVER_VERSION and m['pinned_diagnostics_api_blob']==r81.DIAG_API_BLOB and m['pinned_diagnostics_processor_blob']==r81.DIAG_PROCESS_BLOB and m['timeout_s_per_call']==r81.DIAG_TIMEOUT and m['client_timeout_s']==r81.DIAG_CLIENT_TIMEOUT and all(m[k] is True for k in ('full_source','no_line_or_declaration_filter','all_error_and_warning_severities','info_and_hint_not_transferred')) and len(m['receipts'])==2,'R112 diagnostic coverage')
    for item,(severity,name) in zip(m['receipts'],DIAG_FILES,strict=True):need(item=={'severity':severity,'file':name,'request':{'file_path':DIAG_SOURCE,'timeout_s':r81.DIAG_TIMEOUT,'severity':severity},'raw_sha256':file_hash(first/name)} and r81.complete_diagnostic(load(first/name)),'R112 diagnostic receipt')
    return m

def mcp(out):
    d=load(out/'direct.json');mf,replay=check_capsule(out,d);installed_matches(mf['files'])
    parent=out/PARENT;pd,pm=load(parent/'direct.json'),load(parent/'mcp.json')
    need(digest(pd)==pin['direct_digest'] and digest(pm)==pin['mcp_digest'] and pm['direct_digest']==pin['direct_digest'] and pm['mcp_version']==v.EXPECTED_SERVER_VERSION,'R112 MCP parent')
    prev={x['name']:(j,x) for j,x in enumerate(pd['fresh_application']['observations'])};need(len(prev)==PARENT_COUNT and set(prev).isdisjoint(d['new_theorem_names']),'R112 MCP disjoint inventory')
    version=v.server_version(['uvx','--from','lean-lsp-mcp=='+v.EXPECTED_SERVER_VERSION,'lean-lsp-mcp'],root)
    client=r81.transport.new_client('KuuOS R112 delta source diagnostics')
    try:coverage=diagnostics(client,out,d)
    finally:client.close()
    client=r81.transport.new_client('KuuOS R112 new compiled theorem audits');rows=[];origins=[]
    try:
        for j,row in enumerate(d['fresh_application']['observations']):
            name=row['name'];dest=out/f'mcp-verify-{j}.json'
            if name in prev:
                k,prior=prev[name];need(prior==row,'R112 exact prior row');copy_file(parent/f'mcp-verify-{k}.json',dest);raw=load(dest)
                origin={'name':name,'mode':'exact_reused','origin_run':pin['run_id'],'origin_job':pin['sandbox_job_id'],'parent_audit_index':k,'prior_origin':pm['audit_origins'][k],'receipt_sha256':file_hash(dest)}
            else:
                need(name in d['new_theorem_names'],'R112 new audit identity');installed_matches(mf['files']);args={'file_path':VIEW_PATH,'theorem_name':name,'scan_source':False}
                print('KUUOS_R112_VERIFY_START',json.dumps(args,sort_keys=True),flush=True);raw=client.request('tools/call',{'name':'lean_verify','arguments':args});v.save(dest,raw)
                origin={'name':name,'mode':'fresh_actual_mcp','receipt_sha256':file_hash(dest),'request':args,'audit_capsule_digest':digest(mf),'audit_view_sha256':mf['view_sha256']}
            val=v.structured(raw);ax=normalize(val['axioms']);need(raw['result']['isError'] is False and val['warnings']==[] and ax==row['axioms'] and set(ax)<=set(cfg['fixed_scope']['standard_axioms']),'R112 MCP axiom audit '+name)
            rows.append({'name':name,'axioms':ax});origins.append(origin)
    finally:client.close()
    reused=sum(x['mode']=='exact_reused' for x in origins);fresh=len(origins)-reused;need((reused,fresh,len(rows))==(PARENT_COUNT,NEW_COUNT,TOTAL),'R112 MCP counts');installed_matches(mf['files'])
    result={'status':'R112_REAL_MCP_GREEN','direct_digest':digest(d),'audits':rows,'audit_origins':origins,'parent_mcp_digest':pin['mcp_digest'],'reused_audit_count':reused,'new_audit_count':fresh,'fresh_full_source_diagnostics':True,'diagnostic_scope':'full_source_error_and_warning','diagnostic_source_scope':'new_delta_module_with_certified_parent_import','diagnostic_coverage_digest':digest(coverage),'mcp_version':v.EXPECTED_SERVER_VERSION,'version_output':version,'audit_transport':'incremental_compiled_import_exact_replay','audit_capsule_digest':digest(mf),'audit_view_sha256':mf['view_sha256'],'imported_replay_digest':digest(replay)};v.save(out/'mcp.json',result)
    print('KUUOS_R112_MCP',json.dumps({'mcp_digest':digest(result),'audited':TOTAL,'new_actual_mcp_audits':NEW_COUNT,'reused_actual_mcp_audits':PARENT_COUNT},sort_keys=True),flush=True)

def independent(d,first,out):
    a,mp=load(first/'direct.json'),load(first/'mcp.json');mf,replay=check_capsule(out,d);prior,preplay=check_capsule(first,a)
    need(a==d and prior==mf and preplay==replay and mp['status']=='R112_REAL_MCP_GREEN' and mp['direct_digest']==digest(d) and mp['parent_mcp_digest']==pin['mcp_digest'] and mp['reused_audit_count']==PARENT_COUNT and mp['new_audit_count']==NEW_COUNT and mp['fresh_full_source_diagnostics'] is True and mp['diagnostic_scope']=='full_source_error_and_warning' and mp['diagnostic_source_scope']=='new_delta_module_with_certified_parent_import' and mp['audit_transport']=='incremental_compiled_import_exact_replay' and mp['audit_capsule_digest']==digest(prior) and mp['audit_view_sha256']==prior['view_sha256'] and mp['imported_replay_digest']==digest(replay) and mp['mcp_version']==v.EXPECTED_SERVER_VERSION,'R112 independent receipt binding')
    coverage=verify_diagnostics(first,d,mp)
    for name in ('mcp-diagnostic-coverage.json','mcp-diagnostics.json','mcp-diagnostics-warning.json'):copy_file(first/name,out/name)
    parent=out/PARENT;pd,pm=load(parent/'direct.json'),load(parent/'mcp.json');rows=d['fresh_application']['observations'];origins=mp['audit_origins'];need(len(mp['audits'])==len(origins)==len(rows)==TOTAL,'R112 independent MCP inventory')
    reused=fresh=0
    for j,row in enumerate(rows):
        p=first/f'mcp-verify-{j}.json';raw=load(p);val=v.structured(raw);origin=origins[j]
        need(raw['result']['isError'] is False and val['warnings']==[] and normalize(val['axioms'])==row['axioms']==mp['audits'][j]['axioms'] and set(row['axioms'])<=set(cfg['fixed_scope']['standard_axioms']) and row['name']==mp['audits'][j]['name']==origin['name'] and origin['receipt_sha256']==file_hash(p),'R112 independent MCP receipt')
        if origin['mode']=='exact_reused':
            k=origin['parent_audit_index'];need(0<=k<PARENT_COUNT and origin['origin_run']==pin['run_id'] and origin['origin_job']==pin['sandbox_job_id'] and pd['fresh_application']['observations'][k]==row and origin['prior_origin']==pm['audit_origins'][k],'R112 exact prior origin');compare_file(parent/f'mcp-verify-{k}.json',p);reused+=1
        else:
            need(origin['mode']=='fresh_actual_mcp' and row['name'] in d['new_theorem_names'] and origin['request']=={'file_path':VIEW_PATH,'theorem_name':row['name'],'scan_source':False} and origin['audit_capsule_digest']==digest(prior) and origin['audit_view_sha256']==prior['view_sha256'],'R112 fresh origin');fresh+=1
        copy_file(p,out/p.name)
    need((reused,fresh)==(PARENT_COUNT,NEW_COUNT),'R112 exact independent MCP count');copy_file(first/'mcp.json',out/'mcp.json')
    scope=load(out/'historical-scope.json')
    for folder in (out,first):
        ob=load(folder/'main-observations.json');r81.r69.observation_pair_valid(scope,ob['before'],ob['after'])
    for name in (*files,RECORD,'direct.json','historical-scope.json','script-bridge.json','script-observation-bridge-r69.json','formal-source.lean',COMPUTE+'.lean',COMPUTE+'.json','candidate-manifest.json',SOURCE,VIEW,MANIFEST,REPLAY,'CapsuleObservation.lean',*history):compare_file(out/name,first/name)
    for folder in (CAP,*parents,*('parent-r'+str(i)+'-receipts' for i in range(54,112)),*cfg['retained_failure_directories']):tree_equal(out/folder,first/folder)
    installed_matches(mf['files'])
    result={k:x for k,x in d.items() if k!='fresh_application'}
    result.update({'status':'R112_INDEPENDENT_PREPARED_CONTEXT_GREEN','direct_digest':digest(d),'mcp_digest':digest(mp),'mcp_audits':TOTAL,'mcp_new_audits':NEW_COUNT,'mcp_reused_audits':PARENT_COUNT,'diagnostic_coverage_digest':digest(coverage),'fresh_full_source_mcp_diagnostics':True,'parent_bytes_preserved':True,'raw_new_proofs_equal':True,'raw_type_and_proof_equal':True,'compiled_file_bytes_equal':True,'imported_replay_equal':True,'actual_computation_bytes_equal':True,'parent_source_recompiled':False,'independent_delta_compilation_count':1,'scoped_inventory_independent_verified':True})
    v.save(out/'independent.json',result);print('KUUOS_R112_INDEPENDENT',json.dumps(result,sort_keys=True),flush=True)

def main():
    parser=argparse.ArgumentParser();parser.add_argument('--phase',choices=('candidate-preflight','preflight','fetch-parent','direct','mcp','independent'),required=True);parser.add_argument('--out',type=Path)
    for x in ('r111-local','r111-independent','first'):parser.add_argument('--'+x,type=Path)
    a=parser.parse_args()
    if a.phase in ('candidate-preflight','preflight'):
        c=config_check(a.phase=='preflight');print(json.dumps({'status':'STATIC_SOURCE_HASH_MATCH_ONLY','theorem_candidates':len(c['new_theorem_candidates']),'comparison_candidates':len(c['expected_comparison_names']),'parent_source_hashes_checked':a.phase=='preflight','lean_executed':False},sort_keys=True));return
    activate()
    if a.phase=='fetch-parent':fetch_parent(a);return
    need(a.out is not None,'required --out');out=a.out.resolve();need(out==root/IMPORT_DIR,'R112 exact isolated runner path')
    if a.phase=='mcp':mcp(out);return
    need(a.r111_local is not None and a.r111_independent is not None,'required R111 parent pair')
    if a.phase=='independent':need(a.first is not None,'required sandbox receipt')
    out.mkdir(parents=True,exist_ok=False);d=direct(a,out)
    if a.phase=='independent':independent(d,a.first,out)

if __name__=='__main__':main()

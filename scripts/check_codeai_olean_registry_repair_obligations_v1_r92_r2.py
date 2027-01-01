#!/usr/bin/env python3
"""R92 source candidate verifier (UNEXECUTED in pinned Lean).
Admit only the fixed independently certified R91 pair. Keep all nine failures.
Compile only R92; reobserve imported raw proof terms without recompiling parents.
"""
from __future__ import annotations
import argparse, hashlib, json, re, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
FORMAL = HERE / 'lean_probes/codeai_registry_repair_obligations_v1_r2.lean'
TESTS = HERE / 'lean_probes/codeai_registry_repair_obligations_v1_tests.lean'
CONFIG = HERE / 'lean_probes/R92_R2_candidate_manifest.json'
CONFIG_SHA = 'c967fa6356e5414f1d570152169ff5261c39c102e4e3844f0f848064212b9cc8'
MODULE = 'RepairObligationsR92'
IMPORT_DIR = Path('artifacts/olean-r92')
IMPORT_MODULE = 'artifacts.«olean-r92».RepairObligationsR92'
SOURCE = MODULE + '.lean'
VIEW = 'McpCapsuleApplication.lean'
VIEW_TEXT = 'import ' + IMPORT_MODULE + '\n'
CAP = 'audit-capsule'
MANIFEST = 'r92-audit-capsule.json'
REPLAY = 'r92-imported-replay.json'
RECORD = 'registry-repair-obligations-v1.json'
COMPUTE = 'repair-obligations-computation'
PARENT = 'parent-r91-receipts'
PARENT_CAP = 'parent-r91-audit-capsule'
DIAG_FILES = (('error','mcp-diagnostics.json'),('warning','mcp-diagnostics-warning.json'))
DIAG_SOURCE = str(IMPORT_DIR / SOURCE)
VIEW_PATH = str(IMPORT_DIR / VIEW)
FAILURES = {
    'r82-r1-failure': ('r82_r1_failure_evidence_digest','r1_failure_evidence_digest'),
    'r87-r1-failure': ('r87_r1_failure_evidence_digest','r87_r1_failure_evidence_digest'),
    'r88-r1-failure': ('r88_r1_failure_evidence_digest','r88_r1_failure_evidence_digest'),
    'r89-r1-failure': ('r89_r1_failure_evidence_digest','r89_r1_failure_evidence_digest'),
    'r89-r2-failure': ('r89_r2_failure_evidence_digest','r89_r2_failure_evidence_digest'),
    'r90-r1-failure': ('r90_r1_failure_evidence_digest','r90_r1_failure_evidence_digest'),
    'r91-r1-failure': ('r91_r1_failure_evidence_digest','r91_r1_failure_evidence_digest'),
    'r91-r2-failure': ('r91_r2_failure_evidence_digest','r91_r2_failure_evidence_digest'),
}
INHERITED = ('minimal_batch_constructor_proved','candidate_inclusion_minimality_proved','conflict_no_extension_proved','finite_frontier_coverage_proved','equal_binding_set_distinct_route_retained','append_only_residual_exactness_proved','impossible_route_persistence_proved','old_frontier_pruning_counterexample_proved','cached_plan_set_refresh_proved','cached_inventory_order_and_ids_retained','cached_frontier_set_refresh_proved','closed_set_cache_refresh_proved','two_stage_set_cache_composition_proved','two_stage_frontier_composition_proved','finite_chain_endpoint_extension_proved','finite_chain_cache_exactness_proved','finite_chain_chunk_composition_proved','finite_chain_frontier_exactness_proved','all_routes_retained','raw_positive_hold','raw_negative_retained','historical_hold_retained','external_approval_required','historical_research_only','future_additions_observation_only','deletion_basis_only_no_inverse_retained','net_history_collision_retained','original_patch_history_retained')
EXTRA_BOUNDARY = ('external_byte_codec_proved','external_reference_authentication','initial_context_authentication','runtime_complexity_proved','terminal_reason_individual_iff_proved','all_faults_enumerated','repair_authority','automatic_recovery_authority','first_obligation_sufficient','globally_minimal_edit_set_proved','terminal_obligation_extraction_proved')

def need(ok, msg):
    if not ok:
        raise RuntimeError(msg)

def file_hash(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()

def config_check(check_parent_sources=True):
    need(file_hash(CONFIG) == CONFIG_SHA, 'R92 pinned manifest')
    c = json.loads(CONFIG.read_text(encoding='utf-8'))
    for item, p in zip(c['files'], (FORMAL, TESTS), strict=True):
        need(item['name'] == p.name and item['sha256'] == file_hash(p) and item['bytes'] == p.stat().st_size, 'R92 exact candidate ' + p.name)
    names = ['KuuOSR92.' + n for n in re.findall(r'^theorem ([A-Za-z0-9_]+)', FORMAL.read_text(encoding='utf-8'), re.M)]
    checks = re.findall(r'^\s*\("([a-z0-9_]+)",', TESTS.read_text(encoding='utf-8'), re.M)
    need(names == c['new_theorem_candidates'] and len(set(names)) == 14, 'R92 declaration inventory')
    need(checks == c['expected_comparison_names'] and len(set(checks)) == c['expected_comparison_count'] == 16, 'R92 comparison inventory')
    need(set(c['required_direct_references']) <= set(names), 'R92 reference inventory')
    need(c['retained_failure_directories'] == [*FAILURES, 'r92-r1-failure'], 'R92 failure inventory')
    need(FORMAL.read_text(encoding='utf-8').startswith('import ' + c['parent']['module'] + '\n') and TESTS.read_text(encoding='utf-8').startswith(VIEW_TEXT), 'R92 exact imports')
    need(not re.search(r'\b(sorry|admit|axiom)\b', FORMAL.read_text(encoding='utf-8')), 'R92 explicit untrusted tokens')
    need(all(x is False for x in c['authority'].values()), 'R92 authority boundary')
    if check_parent_sources:
        for n,h in c['parent_source_pins'].items():
            need(file_hash(HERE.parent/n) == h, 'R91 immutable source '+n)
    return c

def activate():
    global r91, r81, r76, r63, v, root, load, digest, normalize, fields, cfg, pin, files, history, parents, boundary, checks
    global copy_file, copy_tree, compare_file, tree_equal
    cfg = config_check(); pin = cfg['parent']
    import check_codeai_olean_registry_packet_diagnostics_v1_r91_r3 as r91
    r91.activate()
    r81,r76,r63,v = r91.r81,r91.r76,r91.r63,r91.v
    root,load,digest,normalize,fields = r91.root,r91.load,r91.digest,r91.normalize,r91.fields
    copy_file,copy_tree,compare_file,tree_equal = r91.copy_file,r91.copy_tree,r91.compare_file,r91.tree_equal
    files = (*r91.files,r91.RECORD)
    history = (*r91.history,'parent-r91-raw-replay.json')
    parents = (*r91.parents[:-2], PARENT_CAP,'capsule','joint-capsule')
    boundary = tuple(dict.fromkeys((*r91.boundary,*EXTRA_BOUNDARY)))
    checks = set(cfg['expected_comparison_names'])
    need(str(r81.r66.PINNED_HEAD)==cfg['fixed_scope']['canonical_head'] and str(r81.r66.PINNED_TREE)==cfg['fixed_scope']['canonical_tree'], 'R92 fixed historical root')

def parent_api():
    api = v.cache.api
    run = api('actions/runs/'+str(pin['run_id']))
    need(run['id']==pin['run_id'] and run['head_sha']==pin['head'] and run['head_commit']['tree_id']==pin['tree'] and run['run_attempt']==1 and run['status']=='completed' and run['conclusion']=='success', 'R91 exact completed parent run')
    for jid, required in ((pin['sandbox_job_id'],('Verify fixed R91 candidate source hashes','Verify R91 registry packet diagnostics','Actual Lean MCP R91 new declarations and exact prior receipt reuse')),(pin['independent_job_id'],('Verify fixed R91 candidate source hashes','Independently verify R91 registry packet diagnostics'))):
        j=api('actions/jobs/'+str(jid))
        need(j['id']==jid and j['run_id']==pin['run_id'] and j['head_sha']==pin['head'] and j['status']=='completed' and j['conclusion']=='success', 'R91 exact job')
        need(all(s['status']=='completed' and s['conclusion']=='success' for s in j['steps']) and set(required)<={s['name'] for s in j['steps']}, 'R91 completed parent steps')
    for tag in ('local','independent'):
        x=api('actions/artifacts/'+str(pin['artifact_'+tag+'_id']))
        need(x['id']==pin['artifact_'+tag+'_id'] and x['name']==pin['artifact_'+tag+'_name'] and x['digest']=='sha256:'+pin['artifact_'+tag+'_sha256'] and not x['expired'] and x['workflow_run']['id']==pin['run_id'] and x['workflow_run']['head_sha']==pin['head'], 'R91 exact parent artifact '+tag)

def failure_digests(out, *records):
    results={}
    for folder,(field,pin_field) in FAILURES.items():
        ev=load(out/folder/'repair-evidence.json')
        h=digest(ev); need(h==pin[pin_field] and all(x[field]==h for x in records), 'immutable failure '+folder)
        stage='r2' if folder.endswith('-r2-failure') else 'r1'
        need(ev[stage+'_admitted'] is False and ev[stage+'_source_recompiled'] is False and all(file_hash(out/folder/n)==s for n,s in ev['retained_file_sha256'].items()), 'retained failure bytes '+folder)
        results[field]=h
    r91.verify_r91_r1_failure(out,*records)
    r91.verify_r91_r2_failure(out,*records)
    return results

def historical_raw(out):
    raw={}
    for name in history:
        x=load(out/name); need(set(raw).isdisjoint(x),'historical raw overlap'); raw.update(x)
    need(len(raw)==456,'R91 historical complete proof inventory')
    return raw

def module_files(folder):
    allowed=(MODULE+'.olean',MODULE+'.olean.server',MODULE+'.olean.private')
    entries=list(folder.iterdir()); actual={p.name for p in entries}
    need(actual in ({allowed[0]},set(allowed)) and all(p.is_file() and not p.is_symlink() for p in entries), 'R92 exact module parts')
    return [{'name':n,'sha256':file_hash(folder/n),'bytes':(folder/n).stat().st_size} for n in allowed if n in actual]

def install_delta(tool, folder, fs):
    need(tool.module_files(folder)==fs,'compiled parent identity '+str(folder))
    dest=root/'.lake/build/lib/lean'/tool.IMPORT_DIR
    dest.mkdir(parents=True,exist_ok=False)
    for item in fs: copy_file(folder/item['name'],dest/item['name'])
    tool.installed_matches(fs)

def install_parents(out):
    # Install the fixed R91 ancestry without recompiling any earlier source.
    r91.install_parents(out)
    install_delta(r91,out/PARENT_CAP,[{'name':'PacketDiagnosticsR91.olean','sha256':pin['olean_sha256'],'bytes':pin['olean_bytes']}])

def admit(a,out,scope,bridge,extension):
    parent_api(); left,right=a.r91_local,a.r91_independent
    d,mp,ind=load(left/'direct.json'),load(left/'mcp.json'),load(right/'independent.json')
    need(d==load(right/'direct.json') and mp==load(right/'mcp.json') and digest(d)==pin['direct_digest'] and digest(mp)==pin['mcp_digest'], 'R91 exact direct and MCP')
    need(mp['status']=='R91_REAL_MCP_GREEN' and mp['direct_digest']==pin['direct_digest'] and ind['status']=='R91_INDEPENDENT_PACKET_DIAGNOSTICS_GREEN' and ind['direct_digest']==pin['direct_digest'] and ind['mcp_digest']==pin['mcp_digest'], 'R91 independent receipt binding')
    need(all(ind[k] is True for k in ('parent_bytes_preserved','raw_new_proofs_equal','actual_computation_bytes_equal','raw_type_and_proof_equal','compiled_file_bytes_equal','imported_replay_equal')) and (ind['mcp_audits'],ind['mcp_new_audits'],ind['mcp_reused_audits'],ind['imported_complete_proofs'])==(555,14,541,456), 'R91 independent audit counts')
    need(d['parent_source_recompiled'] is False and ind['parent_source_recompiled'] is False and d['delta_compilation_count']==ind['independent_delta_compilation_count']==1, 'R91 delta-only compilation')
    rows=d['fresh_application']['observations'];need(len(rows)==len({x['name'] for x in rows})==555 and [{'name':x['name'],'axioms':x['axioms']} for x in rows]==mp['audits'], 'R91 audit inventory')
    m1,replay1=r91.check_capsule(left,d); m2,replay2=r91.check_capsule(right,d)
    need(m1==m2 and digest(m1)==pin['manifest_digest'] and replay1==replay2 and digest(replay1)==pin['replay_digest'] and m1['files']==[{'name':'PacketDiagnosticsR91.olean','sha256':pin['olean_sha256'],'bytes':pin['olean_bytes']}], 'R91 certified module pair')
    coverage=r91.verify_diagnostics(left,d,mp)
    need(digest(coverage)==pin['diagnostics_digest']==ind['diagnostic_coverage_digest'] and mp['reused_audit_count']==541 and mp['new_audit_count']==14 and len(mp['audit_origins'])==555 and mp['audit_capsule_digest']==pin['manifest_digest'] and mp['imported_replay_digest']==pin['replay_digest'] and mp['fresh_full_source_diagnostics'] is True, 'R91 diagnostic and MCP binding')
    for name in files:
        compare_file(left/name,right/name);copy_file(left/name,out/name)
    rec=load(out/r91.RECORD)
    need(rec['key']==pin['key']==r63.r62.gate.base.portable.seal(rec)['key'] and len(rec['original_routes'])==2 and len(rec['empty_inventory_holds'])==5, 'R91 sealed record')
    need(rec['historical_scope_digest']==r81.SCOPE==digest(scope) and rec['script_bridge_digest']==r81.BRIDGE==digest(bridge) and rec['r69_additive_observation_digest']==r81.EXTENSION==digest(extension), 'R91 exact historical scope')
    need({n:digest(x) for n,x in rec['raw_theorems'].items()}==d['raw_theorem_digests'] and all(d.get(k) is False and rec.get(k) is False for k in r91.boundary), 'R91 raw proof and authority scope')
    for folder in FAILURES: copy_tree(left/folder,right/folder,out/folder)
    failure_digests(out,d,rec,ind)
    receipt=out/PARENT;receipt.mkdir()
    for name,src in (('direct.json',left),('mcp.json',left),('independent.json',right)):
        copy_file(src/name,receipt/name)
    for name in ('formal-source.lean','packet-diagnostics-computation.lean','packet-diagnostics-computation.json','candidate-manifest.json','historical-scope.json','script-bridge.json','script-observation-bridge-r69.json',r91.SOURCE,r91.VIEW,r91.MANIFEST,r91.REPLAY,'CapsuleObservation.lean','mcp-diagnostic-coverage.json','mcp-diagnostics.json','mcp-diagnostics-warning.json',*r91.history):
        compare_file(left/name,right/name);copy_file(left/name,receipt/name)
    for name,field in (('formal-source.lean','formal_source_sha256'),('packet-diagnostics-computation.lean','computation_source_sha256'),('candidate-manifest.json','candidate_manifest_sha256')):
        need(file_hash(receipt/name)==rec[field], 'R91 source lineage '+name)
    need(load(receipt/'packet-diagnostics-computation.json')==rec['actual_computations'], 'R91 computation lineage')
    for label,src in (('sandbox',left),('independent',right)):
        ob=load(src/'main-observations.json');r81.r69.observation_pair_valid(scope,ob['before'],ob['after']);copy_file(src/'main-observations.json',receipt/(label+'-main-observations.json'))
    for j,row in enumerate(rows):
        # R91 R3 independently compared and retained the raw MCP receipts.
        name=f'mcp-verify-{j}.json'
        compare_file(left/name,right/name)
        raw=load(left/name); val=v.structured(raw); origin=mp['audit_origins'][j]
        need(raw['result']['isError'] is False and val['warnings']==[] and normalize(val['axioms'])==row['axioms']==mp['audits'][j]['axioms'] and set(row['axioms'])<=set(cfg['fixed_scope']['standard_axioms']) and row['name']==mp['audits'][j]['name']==origin['name'] and origin['receipt_sha256']==file_hash(left/name), 'R91 exact MCP '+row['name'])
        copy_file(left/name,receipt/name)
    for folder in r91.parents: copy_tree(left/folder,right/folder,out/folder)
    copy_tree(left/r91.CAP,right/r91.CAP,out/PARENT_CAP)
    for i in range(54,91):
        folder='parent-r'+str(i)+'-receipts';copy_tree(left/folder,right/folder,out/folder)
    # Validate the previous direct-receipt chain, starting at R91.
    previous=d
    for i in range(90,80,-1):
        ancestor=load(out/f'parent-r{i}-receipts'/'direct.json')
        need(digest(ancestor)==previous['parent_direct_digest'], 'historical direct receipt link R'+str(i))
        previous=ancestor
    for name in r91.history:
        compare_file(left/name,right/name);copy_file(left/name,out/name)
    v.save(out/'parent-r91-raw-replay.json',rec['raw_theorems'])
    need(len(historical_raw(out))==456,'R91 retained proof history')
    install_parents(out)
    return d,mp,rec

def installed_matches(fs):
    r91.installed_matches([{'name':'PacketDiagnosticsR91.olean','sha256':pin['olean_sha256'],'bytes':pin['olean_bytes']}])
    need(module_files(root/'.lake/build/lib/lean'/IMPORT_DIR)==fs,'R92 installed module identity')


def bind_r92_r1_failure(a,out):
    f=cfg['repair'];src=a.r92_r1_failure
    need(src is not None and src.is_dir(),'R92 R1 failed artifact required')
    api=v.cache.api
    run=api('actions/runs/'+str(f['r1_run']))
    need(run['id']==f['r1_run'] and run['head_sha']==f['r1_head'] and run['head_commit']['tree_id']==f['r1_tree'] and run['run_attempt']==1 and run['status']=='completed' and run['conclusion']=='failure','R92 R1 exact failed run')
    for field,conclusion in (('r1_sandbox_job','failure'),('r1_independent_job','skipped')):
        j=api('actions/jobs/'+str(f[field]))
        need(j['id']==f[field] and j['run_id']==f['r1_run'] and j['head_sha']==f['r1_head'] and j['status']=='completed' and j['conclusion']==conclusion,'R92 R1 exact job '+field)
        if field=='r1_sandbox_job':
            steps={s['name']:s['conclusion'] for s in j['steps']}
            need(steps['Verify fixed R92 candidate source hashes']=='success' and steps['Verify R92 registry repair obligations']=='failure' and steps['Actual Lean MCP R92 new declarations and exact prior receipt reuse']=='skipped' and steps['Run actions/upload-artifact@v4']=='success','R92 R1 exact failed stage')
    art=api('actions/artifacts/'+str(f['r1_artifact_id']))
    need(art['id']==f['r1_artifact_id'] and art['name']==f['r1_artifact_name'] and art['digest']=='sha256:'+f['r1_artifact_sha256'] and not art['expired'] and art['workflow_run']['id']==f['r1_run'] and art['workflow_run']['head_sha']==f['r1_head'],'R92 R1 exact artifact')
    for name,field in (('formal-source.lean','r1_formal_sha256'),(COMPUTE+'.lean','r1_computation_sha256'),('candidate-manifest.json','r1_manifest_sha256')):
        need(file_hash(src/name)==f[field],'R92 R1 retained input '+name)
    need(not any((src/n).exists() for n in ('direct.json','mcp.json','independent.json')),'R92 R1 was not admitted')
    old=(src/'formal-source.lean').read_text(encoding='utf-8')
    need(old.count(f['old_fragment'])==1 and old.replace(f['old_fragment'],f['new_fragment'],1)==FORMAL.read_text(encoding='utf-8'),'R92 proof-only repair')
    test=(src/(COMPUTE+'.lean')).read_text(encoding='utf-8')
    need(test.startswith(VIEW_TEXT),'R92 R1 test boundary')
    expected_prefix=old+'\n'+test[len(VIEW_TEXT):]+'\n'
    need((src/SOURCE).read_text(encoding='utf-8').startswith(expected_prefix),'R92 R1 exact failed delta source prefix')
    log=(src/(MODULE+'.log')).read_text(encoding='utf-8')
    diagnostic=re.compile(r'(?m)^.*RepairObligationsR92\.lean:(\d+):(\d+): error: ([^\n]+)')
    actual=[(int(x[0]),int(x[1]),x[2]) for x in diagnostic.findall(log)]
    need(actual==[(x['line'],x['column'],x['message']) for x in f['diagnostics']] and 'match Except.error fault with' in log and 'needFor (traceView keys (checkBatches reg xs).1) (checkBatches reg xs).2 fault' in log,'R92 R1 retained exact failed goal')
    dest=out/'r92-r1-failure';dest.mkdir()
    names=('formal-source.lean',COMPUTE+'.lean','candidate-manifest.json',SOURCE,MODULE+'.log')
    for name in names:copy_file(src/name,dest/name)
    ev={**f,'retained_file_sha256':{n:file_hash(dest/n) for n in names}}
    v.save(dest/'repair-evidence.json',ev)
    print('KUUOS_R92_R2_FAILURE_BOUND',json.dumps({'r1_run':f['r1_run'],'r1_artifact_id':f['r1_artifact_id'],'r1_admitted':False,'r1_source_recompiled':False,'failure_evidence_digest':digest(ev),'diagnostics':f['diagnostics']},sort_keys=True),flush=True)
    return digest(ev)

def verify_r92_r1_failure(out,*records):
    dest=out/'r92-r1-failure';ev=load(dest/'repair-evidence.json')
    need(all(ev.get(k)==value for k,value in cfg['repair'].items()) and set(ev['retained_file_sha256'])=={'formal-source.lean',COMPUTE+'.lean','candidate-manifest.json',SOURCE,MODULE+'.log'},'R92 R1 immutable repair record')
    need(all(file_hash(dest/n)==h for n,h in ev['retained_file_sha256'].items()),'R92 R1 immutable failure bytes')
    need(all(x['r92_r1_failure_evidence_digest']==digest(ev) for x in records),'R92 R1 exact failure binding')
    return digest(ev)

def direct(a,out):
    scope=r81.r66.observe_historical_scope();bridge=r81.r68.script_bridge(scope);extension=r81.r69.additive_bridge(scope,bridge);before=r81.r69.observe_live_r3(scope)
    for name,value in (('historical-scope.json',scope),('script-bridge.json',bridge),('script-observation-bridge-r69.json',extension)):v.save(out/name,value)
    pd,pm,parent=admit(a,out,scope,bridge,extension)
    r1_failure_digest=bind_r92_r1_failure(a,out)
    formal=FORMAL.read_text(encoding='utf-8');tests=TESTS.read_text(encoding='utf-8')
    for n,p in (('formal-source.lean',FORMAL),(COMPUTE+'.lean',TESTS),('candidate-manifest.json',CONFIG)):copy_file(p,out/n)
    names=sorted(cfg['new_theorem_candidates']); expected=cfg['required_direct_references']
    selected=[{'name':n,'expected_direct_refs':expected.get(n,[])} for n in names]
    source=formal+'\n'+tests[len(VIEW_TEXT):]+'\n'+r76.observer(out,names)+v.suffix(names)
    cap=out/CAP;cap.mkdir();p=out/SOURCE
    log=r81.run_lean_with_diagnostics(['--root='+str(root),'-o',str(cap/(MODULE+'.olean'))],p,source)
    audit=r81.read_direct_with_dependency_diagnostics(log,selected)
    newraw=r76.raw_audit(log,{x['name']:x for x in audit},names)
    marker='KUUOS_R92_COMPUTE ';values=[json.loads(l[len(marker):]) for l in log.splitlines() if l.startswith(marker)]
    need(len(values)==1 and set(values[0])==checks and all(x is True for x in values[0].values()),'R92 all 16 comparisons')
    v.save(out/(COMPUTE+'.json'),values)
    fs=module_files(cap);dest=root/'.lake/build/lib/lean'/IMPORT_DIR;dest.mkdir(parents=True,exist_ok=False)
    for item in fs:copy_file(cap/item['name'],dest/item['name'])
    installed_matches(fs)
    rows=sorted(pd['fresh_application']['observations']+audit,key=lambda x:x['name']);need(len(rows)==len({x['name'] for x in rows})==569,'R92 declaration inventory')
    raw=historical_raw(out);need(set(raw).isdisjoint(newraw),'R92 raw overwrite forbidden');raw.update(newraw);need(len(raw)==470,'R92 complete proof inventory')
    imported=VIEW_TEXT+'\n'+r76.observer(out,sorted(raw))+v.suffix([x['name'] for x in rows])
    ilog=r81.run_lean_with_diagnostics([],out/'CapsuleObservation.lean',imported)
    obs=r81.read_direct_with_dependency_diagnostics(ilog,[{'name':x['name'],'expected_direct_refs':x['expected_direct_refs']} for x in rows]);need(len(obs)==569 and [x['name'] for x in obs]==[x['name'] for x in rows],'R92 replay inventory')
    for x,y in zip(obs,rows,strict=True):need(all(x[k]==y[k] for k in fields),'R92 kernel replay mismatch '+y['name'])
    iraw=r76.raw_audit(ilog,{x['name']:x for x in obs},raw)
    need({n:r81.canonical_raw(x) for n,x in iraw.items()}=={n:r81.canonical_raw(x) for n,x in raw.items()},'R92 raw proof replay')
    replay={'observations':[{'name':x['name'],**{k:x[k] for k in fields}} for x in obs],'raw_proof_digests':{n:digest(r81.canonical_raw(x)) for n,x in iraw.items()}}
    v.save(out/REPLAY,replay);(out/VIEW).write_text(VIEW_TEXT,encoding='utf-8')
    mf={'schema':'kuuos.codeai.r92.incremental-compiled-proof.v1','module':IMPORT_MODULE,'module_path':str(IMPORT_DIR/(MODULE+'.olean')),'files':fs,'parent_module':pin['module'],'parent_olean_sha256':pin['olean_sha256'],'parent_independent_run':pin['run_id'],'parent_imported_replay_digest':pin['replay_digest'],'source_sha256':file_hash(p),'view_sha256':file_hash(out/VIEW),'imported_replay_digest':digest(replay),'imported_audits':569,'imported_complete_proofs':470,'parent_source_recompiled':False,'delta_compilation_count':1,'proof_authority':False,'action_authority':False}
    v.save(out/MANIFEST,mf)
    after=r81.r69.observe_live_r3(scope);r81.r69.observation_pair_valid(scope,before,after);v.save(out/'main-observations.json',{'before':before,'after':after})
    inherited={k:True for k in INHERITED};need(all(parent.get(k) is True and pd.get(k) is True for k in inherited),'R91 inherited claims')
    limits={k:False for k in boundary}; failures=failure_digests(out,pd,parent); failures['r92_r1_failure_evidence_digest']=r1_failure_digest
    rec=r63.r62.gate.base.portable.seal({'schema':'kuuos.codeai.registry-repair-obligations.v1','parent_key':pin['key'],'parent_direct_digest':pin['direct_digest'],'parent_mcp_digest':pin['mcp_digest'],'parent_manifest_digest':pin['manifest_digest'],'historical_scope_digest':digest(scope),'script_bridge_digest':digest(bridge),'r69_additive_observation_digest':digest(extension),'source_head':cfg['fixed_scope']['canonical_head'],'source_tree':cfg['fixed_scope']['canonical_tree'],'original_routes':parent['original_routes'],'empty_inventory_holds':parent['empty_inventory_holds'],'raw_theorems':newraw,'formal_observations':{x['name']:x for x in audit},'actual_computations':values,'candidate_manifest_sha256':file_hash(CONFIG),'formal_source_sha256':file_hash(FORMAL),'computation_source_sha256':file_hash(TESTS),**failures,**inherited,**limits})
    v.save(out/RECORD,rec)
    d={'status':'R92_DIRECT_REPAIR_OBLIGATIONS','parent_direct_digest':pin['direct_digest'],'parent_mcp_digest':pin['mcp_digest'],'repair_obligations_key':rec['key'],'audit_capsule_digest':digest(mf),'imported_replay_digest':digest(replay),'delta_source_sha256':file_hash(p),'new_theorem_names':names,'general_theorems':13,'actual_theorems':1,'actual_computations':values,'raw_theorem_digests':{n:digest(x) for n,x in newraw.items()},'parent_source_recompiled':False,'delta_compilation_count':1,'imported_complete_proofs':470,'empty_inventory_hold_count':5,'unobserved_module_count':695,'fresh_application':{'observations':rows,'mcp_source':source},**failures,**inherited,**limits}
    v.save(out/'direct.json',d);print('KUUOS_R92_DIRECT',json.dumps({'direct_digest':digest(d),'audits':569,'complete_proofs':470,'comparisons':values,'manifest':mf},sort_keys=True),flush=True);return d

def check_capsule(out,d):
    mf,r,rec=load(out/MANIFEST),load(out/REPLAY),load(out/RECORD);failure_digests(out,d,rec);verify_r92_r1_failure(out,d,rec)
    need(d['status']=='R92_DIRECT_REPAIR_OBLIGATIONS' and mf['schema']=='kuuos.codeai.r92.incremental-compiled-proof.v1' and mf['module']==IMPORT_MODULE and mf['module_path']==str(IMPORT_DIR/(MODULE+'.olean')) and mf['files']==module_files(out/CAP),'R92 compiled manifest')
    need(mf['parent_module']==pin['module'] and mf['parent_olean_sha256']==pin['olean_sha256'] and mf['parent_independent_run']==pin['run_id'] and mf['parent_imported_replay_digest']==pin['replay_digest'],'R92 parent binding')
    need(mf['source_sha256']==file_hash(out/SOURCE)==d['delta_source_sha256'] and (out/SOURCE).read_bytes()==d['fresh_application']['mcp_source'].encode() and (out/VIEW).read_bytes()==VIEW_TEXT.encode() and mf['view_sha256']==file_hash(out/VIEW),'R92 exact source and view')
    need(digest(mf)==d['audit_capsule_digest'] and digest(r)==mf['imported_replay_digest']==d['imported_replay_digest'] and mf['imported_audits']==569 and mf['imported_complete_proofs']==470 and mf['parent_source_recompiled'] is False and mf['delta_compilation_count']==1 and mf['proof_authority'] is False and mf['action_authority'] is False,'R92 replay scope')
    need(r['observations']==[{'name':x['name'],**{k:x[k] for k in fields}} for x in d['fresh_application']['observations']],'R92 replay rows')
    raw=historical_raw(out);need(set(raw).isdisjoint(rec['raw_theorems']),'R92 no raw overwrite');raw.update(rec['raw_theorems'])
    need(len(raw)==470 and r['raw_proof_digests']=={n:digest(r81.canonical_raw(x)) for n,x in raw.items()},'R92 raw replay')
    need(rec['key']==d['repair_obligations_key']==r63.r62.gate.base.portable.seal(rec)['key'] and {n:digest(x) for n,x in rec['raw_theorems'].items()}==d['raw_theorem_digests'] and all(rec[k] is False and d[k] is False for k in boundary),'R92 sealed record')
    return mf,r

def diagnostics(client,out,d):
    p=out/SOURCE;need(p.read_bytes()==d['fresh_application']['mcp_source'].encode(),'R92 diagnostic source')
    receipts=[]
    for severity,name in DIAG_FILES:
        args={'file_path':DIAG_SOURCE,'timeout_s':r81.DIAG_TIMEOUT,'severity':severity}
        raw=v.call_tool(client,'lean_diagnostic_messages',args);v.save(out/name,raw)
        print('KUUOS_R92_DIAGNOSTIC',json.dumps({'severity':severity,'result':v.structured(raw)},sort_keys=True),flush=True)
        need(r81.complete_diagnostic(raw),'R92 incomplete or non-clean '+severity)
        receipts.append({'severity':severity,'file':name,'request':args,'raw_sha256':file_hash(out/name)})
    m={'schema':'kuuos.codeai.r92.complete-severity-diagnostics.v1','source_sha256':file_hash(p),'mcp_version':v.EXPECTED_SERVER_VERSION,'full_source':True,'no_line_or_declaration_filter':True,'all_error_and_warning_severities':True,'info_and_hint_not_transferred':True,'timeout_s_per_call':r81.DIAG_TIMEOUT,'client_timeout_s':r81.DIAG_CLIENT_TIMEOUT,'pinned_diagnostics_api_blob':r81.DIAG_API_BLOB,'pinned_diagnostics_processor_blob':r81.DIAG_PROCESS_BLOB,'receipts':receipts}
    v.save(out/'mcp-diagnostic-coverage.json',m);return m

def verify_diagnostics(first,d,mp):
    m=load(first/'mcp-diagnostic-coverage.json')
    need(m['schema']=='kuuos.codeai.r92.complete-severity-diagnostics.v1' and m['source_sha256']==file_hash(first/SOURCE)==d['delta_source_sha256'] and digest(m)==mp['diagnostic_coverage_digest'] and m['mcp_version']==v.EXPECTED_SERVER_VERSION and m['pinned_diagnostics_api_blob']==r81.DIAG_API_BLOB and m['pinned_diagnostics_processor_blob']==r81.DIAG_PROCESS_BLOB and m['timeout_s_per_call']==r81.DIAG_TIMEOUT and m['client_timeout_s']==r81.DIAG_CLIENT_TIMEOUT and all(m[k] is True for k in ('full_source','no_line_or_declaration_filter','all_error_and_warning_severities','info_and_hint_not_transferred')) and len(m['receipts'])==2,'R92 diagnostic coverage')
    for item,(severity,name) in zip(m['receipts'],DIAG_FILES,strict=True):
        need(item=={'severity':severity,'file':name,'request':{'file_path':DIAG_SOURCE,'timeout_s':r81.DIAG_TIMEOUT,'severity':severity},'raw_sha256':file_hash(first/name)} and r81.complete_diagnostic(load(first/name)),'R92 diagnostic receipt')
    return m

def mcp(out):
    d=load(out/'direct.json');mf,replay=check_capsule(out,d);installed_matches(mf['files'])
    parent=out/PARENT;pd,pm=load(parent/'direct.json'),load(parent/'mcp.json')
    need(digest(pd)==pin['direct_digest'] and digest(pm)==pin['mcp_digest'] and pm['direct_digest']==pin['direct_digest'] and pm['mcp_version']==v.EXPECTED_SERVER_VERSION,'R92 MCP parent')
    prev={x['name']:(j,x) for j,x in enumerate(pd['fresh_application']['observations'])};need(len(prev)==555 and set(prev).isdisjoint(d['new_theorem_names']),'R92 MCP disjoint inventory')
    version=v.server_version(['uvx','--from','lean-lsp-mcp=='+v.EXPECTED_SERVER_VERSION,'lean-lsp-mcp'],root)
    client=r81.transport.new_client('KuuOS R92 delta source diagnostics')
    try:coverage=diagnostics(client,out,d)
    finally:client.close()
    client=r81.transport.new_client('KuuOS R92 new compiled theorem audits');rows=[];origins=[]
    try:
        for j,row in enumerate(d['fresh_application']['observations']):
            name=row['name'];dest=out/f'mcp-verify-{j}.json'
            if name in prev:
                k,prior=prev[name];need(prior==row,'R92 exact prior row');copy_file(parent/f'mcp-verify-{k}.json',dest);raw=load(dest)
                origin={'name':name,'mode':'exact_reused','origin_run':pin['run_id'],'origin_job':pin['sandbox_job_id'],'parent_audit_index':k,'prior_origin':pm['audit_origins'][k],'receipt_sha256':file_hash(dest)}
            else:
                need(name in d['new_theorem_names'],'R92 new audit identity');installed_matches(mf['files'])
                args={'file_path':VIEW_PATH,'theorem_name':name,'scan_source':False}
                print('KUUOS_R92_VERIFY_START',json.dumps(args,sort_keys=True),flush=True)
                raw=client.request('tools/call',{'name':'lean_verify','arguments':args});v.save(dest,raw)
                origin={'name':name,'mode':'fresh_actual_mcp','receipt_sha256':file_hash(dest),'request':args,'audit_capsule_digest':digest(mf),'audit_view_sha256':mf['view_sha256']}
            val=v.structured(raw);ax=normalize(val['axioms']);need(raw['result']['isError'] is False and val['warnings']==[] and ax==row['axioms'] and set(ax)<=set(cfg['fixed_scope']['standard_axioms']),'R92 MCP axiom audit '+name)
            rows.append({'name':name,'axioms':ax});origins.append(origin)
    finally:client.close()
    reused=sum(x['mode']=='exact_reused' for x in origins);fresh=len(origins)-reused;need((reused,fresh,len(rows))==(555,14,569),'R92 MCP counts');installed_matches(mf['files'])
    result={'status':'R92_REAL_MCP_GREEN','direct_digest':digest(d),'audits':rows,'audit_origins':origins,'parent_mcp_digest':pin['mcp_digest'],'reused_audit_count':reused,'new_audit_count':fresh,'fresh_full_source_diagnostics':True,'diagnostic_scope':'full_source_error_and_warning','diagnostic_source_scope':'new_delta_module_with_certified_parent_import','diagnostic_coverage_digest':digest(coverage),'mcp_version':v.EXPECTED_SERVER_VERSION,'version_output':version,'audit_transport':'incremental_compiled_import_exact_replay','audit_capsule_digest':digest(mf),'audit_view_sha256':mf['view_sha256'],'imported_replay_digest':digest(replay)}
    v.save(out/'mcp.json',result);print('KUUOS_R92_MCP',json.dumps({'mcp_digest':digest(result),'audited':569,'new_actual_mcp_audits':14,'reused_actual_mcp_audits':555},sort_keys=True),flush=True)

def independent(d,first,out):
    a,mp=load(first/'direct.json'),load(first/'mcp.json');mf,replay=check_capsule(out,d);prior,preplay=check_capsule(first,a)
    need(a==d and prior==mf and preplay==replay and mp['status']=='R92_REAL_MCP_GREEN' and mp['direct_digest']==digest(d) and mp['parent_mcp_digest']==pin['mcp_digest'] and mp['reused_audit_count']==555 and mp['new_audit_count']==14 and mp['fresh_full_source_diagnostics'] is True and mp['diagnostic_scope']=='full_source_error_and_warning' and mp['diagnostic_source_scope']=='new_delta_module_with_certified_parent_import' and mp['audit_transport']=='incremental_compiled_import_exact_replay' and mp['audit_capsule_digest']==digest(prior) and mp['audit_view_sha256']==prior['view_sha256'] and mp['imported_replay_digest']==digest(replay) and mp['mcp_version']==v.EXPECTED_SERVER_VERSION,'R92 independent receipt binding')
    coverage=verify_diagnostics(first,d,mp)
    for name in ('mcp-diagnostic-coverage.json','mcp-diagnostics.json','mcp-diagnostics-warning.json'):copy_file(first/name,out/name)
    parent=out/PARENT;pd,pm=load(parent/'direct.json'),load(parent/'mcp.json');rows=d['fresh_application']['observations'];origins=mp['audit_origins']
    need(len(mp['audits'])==len(origins)==len(rows)==569,'R92 independent MCP inventory')
    reused=fresh=0
    for j,row in enumerate(rows):
        p=first/f'mcp-verify-{j}.json';raw=load(p);val=v.structured(raw);origin=origins[j]
        need(raw['result']['isError'] is False and val['warnings']==[] and normalize(val['axioms'])==row['axioms']==mp['audits'][j]['axioms'] and set(row['axioms'])<=set(cfg['fixed_scope']['standard_axioms']) and row['name']==mp['audits'][j]['name']==origin['name'] and origin['receipt_sha256']==file_hash(p),'R92 independent MCP receipt')
        if origin['mode']=='exact_reused':
            k=origin['parent_audit_index'];need(0<=k<555 and origin['origin_run']==pin['run_id'] and origin['origin_job']==pin['sandbox_job_id'] and pd['fresh_application']['observations'][k]==row and origin['prior_origin']==pm['audit_origins'][k],'R92 exact prior origin');compare_file(parent/f'mcp-verify-{k}.json',p);reused+=1
        else:
            need(origin['mode']=='fresh_actual_mcp' and row['name'] in d['new_theorem_names'] and origin['request']=={'file_path':VIEW_PATH,'theorem_name':row['name'],'scan_source':False} and origin['audit_capsule_digest']==digest(prior) and origin['audit_view_sha256']==prior['view_sha256'],'R92 fresh origin');fresh+=1
        copy_file(p,out/p.name)
    need((reused,fresh)==(555,14),'R92 exact independent MCP count')
    copy_file(first/'mcp.json',out/'mcp.json')
    scope=load(out/'historical-scope.json')
    for folder in (out,first):
        ob=load(folder/'main-observations.json');r81.r69.observation_pair_valid(scope,ob['before'],ob['after'])
    for name in (*files,RECORD,'direct.json','historical-scope.json','script-bridge.json','script-observation-bridge-r69.json','formal-source.lean',COMPUTE+'.lean',COMPUTE+'.json','candidate-manifest.json',SOURCE,VIEW,MANIFEST,REPLAY,'CapsuleObservation.lean',*history):compare_file(out/name,first/name)
    for folder in (CAP,*parents,*('parent-r'+str(i)+'-receipts' for i in range(54,92)),*FAILURES,'r92-r1-failure'):tree_equal(out/folder,first/folder)
    installed_matches(mf['files'])
    result={k:x for k,x in d.items() if k!='fresh_application'}
    result.update({'status':'R92_INDEPENDENT_REPAIR_OBLIGATIONS_GREEN','direct_digest':digest(d),'mcp_digest':digest(mp),'mcp_audits':569,'mcp_new_audits':14,'mcp_reused_audits':555,'diagnostic_coverage_digest':digest(coverage),'fresh_full_source_mcp_diagnostics':True,'parent_bytes_preserved':True,'raw_new_proofs_equal':True,'raw_type_and_proof_equal':True,'compiled_file_bytes_equal':True,'imported_replay_equal':True,'actual_computation_bytes_equal':True,'parent_source_recompiled':False,'independent_delta_compilation_count':1})
    v.save(out/'independent.json',result);print('KUUOS_R92_INDEPENDENT',json.dumps(result,sort_keys=True),flush=True)

def main():
    parser=argparse.ArgumentParser();parser.add_argument('--phase',choices=('preflight','direct','mcp','independent'),required=True);parser.add_argument('--out',type=Path)
    for x in ('r91-local','r91-independent','r92-r1-failure','first'):parser.add_argument('--'+x,type=Path)
    a=parser.parse_args()
    if a.phase=='preflight':
        c=config_check();print(json.dumps({'status':'STATIC_SOURCE_HASH_MATCH_ONLY','theorem_candidates':len(c['new_theorem_candidates']),'comparison_candidates':len(c['expected_comparison_names']),'lean_executed':False},sort_keys=True));return
    activate();need(a.out is not None,'required --out');out=a.out.resolve();need(out==root/IMPORT_DIR,'R92 exact isolated runner path')
    if a.phase=='mcp':mcp(out);return
    need(a.r91_local is not None and a.r91_independent is not None and a.r92_r1_failure is not None,'required R91 parent pair and R92 R1 failure')
    if a.phase=='independent':need(a.first is not None,'required sandbox receipt')
    out.mkdir(parents=True,exist_ok=False);d=direct(a,out)
    if a.phase=='independent':independent(d,a.first,out)

if __name__=='__main__':main()

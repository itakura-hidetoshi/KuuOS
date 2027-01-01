#!/usr/bin/env python3
"""R90 R2 candidate verifier; repair only unnecessary sequence focus and retain all earlier failure evidence. No claim of successful execution.
Run only in the pinned research runner with R89 verified artifacts.
Preserve parent bytes; compile exactly one new module per direct runner.
"""
from __future__ import annotations
import argparse, json, shutil, hashlib, sys
from pathlib import Path

HERE=Path(__file__).resolve().parent
FORMAL=HERE/'lean_probes'/'codeai_registry_packet_replay_v1_r2.lean'
TESTS=HERE/'lean_probes'/'codeai_registry_packet_replay_v1_tests.lean'
CONFIG=HERE/'lean_probes'/'R90_R2_candidate_manifest.json'
MODULE='PacketReplayR90'
IMPORT_DIR=Path('artifacts/olean-r90')
IMPORT_MODULE='artifacts.«olean-r90».PacketReplayR90'
SOURCE=MODULE+'.lean'
VIEW='McpCapsuleApplication.lean'
VIEW_TEXT='import '+IMPORT_MODULE+'\n'
CAP='audit-capsule'
MANIFEST='r90-audit-capsule.json'
REPLAY='r90-imported-replay.json'
RECORD='registry-packet-replay-v1.json'
PARENT='parent-r89-receipts'
PARENT_CAP='parent-r89-audit-capsule'
CHECKS={'expected_packet_exact','reference_free_accept','typed_restore_reencode','outside_baseline_preserved','short_endpoint_reject','long_endpoint_reject','changed_endpoint_reject','short_history_reject','short_history_row_reject','pending_change_reject','cache_change_reject','blocked_exact_accept','blocked_suffix_and_extra_row_reject','empty_packet_accept','actual_reference_free_restore','actual_missing_row_reject'}
BOUNDARY=('proof_authority','action_authority','release_authorized','active_policy_changed','semantic_search_complete','complete_transitive_closure','all_repository_dependencies_observed','python_general_correctness_proved','policy_is_refutation','live_main_admission','current_main_certification_transferred','identity_authentication_proved','registry_authentication_proved','unknown_registration_is_refutation','registry_updated','automatic_registration_authority','batch_applied_to_live_registry','registration_correctness_implied_by_readiness','execution_history_order_independent','automatic_recovery_authority','cross_route_replacement_proved','search_of_unlisted_routes_complete','ordered_binding_list_refresh_proved','arbitrary_cache_refresh_proved','general_r77_projection_equality_proved')

def need(ok,msg):
    if not ok: raise RuntimeError(msg)

def file_hash(p): return hashlib.sha256(p.read_bytes()).hexdigest()

def config_check():
    cfg=json.loads(CONFIG.read_text(encoding='utf-8'))
    need(file_hash(CONFIG)=='09baf92367841ef795cacdfaa27cb2d91b30b0425ae8bb41cf577aa906d3d4c6','fixed R90 candidate manifest')
    for item,p in zip(cfg['files'],(FORMAL,TESTS),strict=True):
        need(item['name']==p.name and item['sha256']==file_hash(p) and item['bytes']==p.stat().st_size,'R90 exact source '+p.name)
    import re
    names=cfg['new_theorem_candidates']; refs=cfg['required_direct_references']
    declared=['KuuOSR90.'+n for n in re.findall(r'^theorem ([A-Za-z0-9_]+)',FORMAL.read_text(encoding='utf-8'),re.M)]
    declared_checks=re.findall(r'^\s*\("([a-z0-9_]+)",',TESTS.read_text(encoding='utf-8'),re.M)
    need(declared==names,'R90 source declaration list matches manifest')
    need(len(declared_checks)==len(set(declared_checks))==16 and set(declared_checks)==CHECKS,'R90 source comparison list matches verifier')
    need(len(names)==len(set(names))==15 and set(refs)<=set(names),'R90 declaration inventory')
    need(cfg['expected_comparison_count']==len(CHECKS)==16 and set(cfg['expected_comparison_names'])==CHECKS,'R90 comparison inventory')
    return cfg

def activate():
    global r89,r88,r87,r86,r85,r84,r83,r82,r81,r80,r76,r75,r63,v,root,load,sha,digest,normalize,pin,cfg,fields,files,history,parents
    import check_codeai_olean_registry_finite_packet_v1_r89_r3 as r89
    r89.activate()
    r88,r87,r86,r85,r84,r83,r82,r81,r80,r76,r75,r63,v=r89.r88,r89.r87,r89.r86,r89.r85,r89.r84,r89.r83,r89.r82,r89.r81,r89.r80,r89.r76,r89.r75,r89.r63,r89.v
    root,load,sha,digest,normalize,fields=r89.root,r89.load,r89.sha,r89.digest,r89.normalize,r89.fields
    cfg=config_check(); pin=cfg['parent']
    files=r89.files+(r89.RECORD,)
    history=r89.history+('parent-r89-raw-replay.json',)
    parents=(*r89.parents[:-2],PARENT_CAP,'capsule','joint-capsule')
    need(str(r81.r66.PINNED_HEAD)==cfg['fixed_scope']['canonical_head'] and str(r81.r66.PINNED_TREE)==cfg['fixed_scope']['canonical_tree'],'R90 historical root')

def copy_file(src,dest):
    need(src.is_file() and not src.is_symlink() and not dest.exists(),'immutable file copy '+str(dest))
    dest.parent.mkdir(parents=True,exist_ok=True); shutil.copyfile(src,dest)
    need(file_hash(src)==file_hash(dest),'copied bytes '+str(dest))

def tree_inventory(path):
    need(path.is_dir() and not path.is_symlink(),'required directory '+str(path))
    inv={}
    for p in path.rglob('*'):
        need(not p.is_symlink(),'symlink in artifact '+str(p))
        if p.is_file(): inv[str(p.relative_to(path))]=(p.stat().st_size,file_hash(p))
        else: need(p.is_dir(),'unexpected artifact node '+str(p))
    return inv

def tree_equal(a,b):
    left,right=tree_inventory(a),tree_inventory(b)
    need(left==right,'exact tree mismatch '+str(a))
    for name in left: compare_file(a/name,b/name)

def copy_tree(a,b,dest):
    tree_equal(a,b);need(not dest.exists(),'existing artifact directory '+str(dest));shutil.copytree(a,dest);tree_equal(a,dest)

def compare_file(a,b):
    need(a.is_file() and b.is_file() and not a.is_symlink() and not b.is_symlink() and a.read_bytes()==b.read_bytes(),'exact file mismatch '+str(a))

def parent_api():
    api=v.cache.api; run=api('actions/runs/'+str(pin['run_id']))
    need(run['id']==pin['run_id'] and run['head_sha']==pin['head'] and run['head_commit']['tree_id']==pin['tree'] and run['run_attempt']==1 and run['status']=='completed' and run['conclusion']=='success','R89 exact parent run')
    for jid,steps in ((pin['sandbox_job_id'],('Verify fixed R89 candidate source hashes','Verify R89 registry finite packet','Actual Lean MCP R89 new declarations and exact prior receipt reuse')),(pin['independent_job_id'],('Verify fixed R89 candidate source hashes','Independently verify R89 registry finite packet'))):
        j=api('actions/jobs/'+str(jid));need(j['id']==jid and j['run_id']==pin['run_id'] and j['head_sha']==pin['head'] and j['status']=='completed' and j['conclusion']=='success' and all(any(s['name']==name and s['status']=='completed' and s['conclusion']=='success' for s in j['steps']) for name in steps),'R89 exact parent job')
    for tag in ('local','independent'):
        aid=pin['artifact_'+tag+'_id']; x=api('actions/artifacts/'+str(aid))
        need(x['id']==aid and x['name']==pin['artifact_'+tag+'_name'] and x['digest']=='sha256:'+pin['artifact_'+tag+'_sha256'] and not x['expired'] and x['workflow_run']['id']==pin['run_id'] and x['workflow_run']['head_sha']==pin['head'],'R89 exact parent artifact')

def admit(a,out,scope,bridge,extension):
    parent_api(); left,right=a.r89_local,a.r89_independent
    d,mp,ind=load(left/'direct.json'),load(left/'mcp.json'),load(right/'independent.json')
    need(d==load(right/'direct.json') and digest(d)==pin['direct_digest'] and digest(mp)==pin['mcp_digest'],'R89 fixed direct and MCP digests')
    need(mp['status']=='R89_REAL_MCP_GREEN' and mp['direct_digest']==pin['direct_digest'] and ind['status']=='R89_INDEPENDENT_FINITE_PACKET_GREEN' and ind['direct_digest']==pin['direct_digest'] and ind['mcp_digest']==pin['mcp_digest'],'R89 independent binding')
    need(ind['mcp_audits']==526 and ind['mcp_new_audits']==15 and ind['mcp_reused_audits']==511 and ind['imported_complete_proofs']==427 and all(ind[k] is True for k in ('parent_bytes_preserved','raw_new_proofs_equal','actual_computation_bytes_equal','raw_type_and_proof_equal','compiled_file_bytes_equal','imported_replay_equal')),'R89 certified counters and byte checks')
    need(d['parent_source_recompiled'] is False and ind['parent_source_recompiled'] is False and d['delta_compilation_count']==ind['independent_delta_compilation_count']==1,'R89 compilation history')
    rows=d['fresh_application']['observations'];need(len(rows)==len({x['name'] for x in rows})==526 and [{'name':x['name'],'axioms':x['axioms']} for x in rows]==mp['audits'],'R89 audit inventory')
    for name in files:
        compare_file(left/name,right/name);copy_file(left/name,out/name)
    rec=load(out/r89.RECORD)
    need(rec['key']==pin['key']==r63.r62.gate.base.portable.seal(rec)['key'] and len(rec['original_routes'])==2 and len(rec['empty_inventory_holds'])==5,'R89 sealed research record')
    need(rec['historical_scope_digest']==r81.SCOPE==digest(scope) and rec['script_bridge_digest']==r81.BRIDGE==digest(bridge) and rec['r69_additive_observation_digest']==r81.EXTENSION==digest(extension),'R89 historical scope')
    need({n:digest(x) for n,x in rec['raw_theorems'].items()}==d['raw_theorem_digests'] and all(d.get(k) is False and rec.get(k) is False for k in BOUNDARY),'R89 raw proofs and authority limits')
    m1,replay1=r89.check_capsule(left,d);m2,replay2=r89.check_capsule(right,d)
    pfiles=[{'name':'FinitePacketR89.olean','sha256':pin['olean_sha256'],'bytes':pin['olean_bytes']}]
    need(m1==m2 and digest(m1)==pin['manifest_digest'] and replay1==replay2 and digest(replay1)==pin['replay_digest'] and m1['files']==pfiles,'R89 compiled certificate')
    need(d['r82_r1_failure_evidence_digest']==rec['r82_r1_failure_evidence_digest']==ind['r82_r1_failure_evidence_digest']==pin['r1_failure_evidence_digest'],'R89 immutable R82 R1 failure identity')
    need(d['r87_r1_failure_evidence_digest']==rec['r87_r1_failure_evidence_digest']==ind['r87_r1_failure_evidence_digest']==pin['r87_r1_failure_evidence_digest'],'R89 immutable R89 R1 failure identity')
    need(d['r88_r1_failure_evidence_digest']==rec['r88_r1_failure_evidence_digest']==ind['r88_r1_failure_evidence_digest']==pin['r88_r1_failure_evidence_digest'],'R89 immutable R89 R1 failure identity')
    for field in ('r89_r1_failure_evidence_digest','r89_r2_failure_evidence_digest'):
        need(d[field]==rec[field]==ind[field]==pin[field],'R89 immutable failure identity '+field)
    coverage=r89.verify_diagnostics(left,d,mp)
    need(digest(coverage)==pin['diagnostics_digest']==ind['diagnostic_coverage_digest'] and mp['reused_audit_count']==511 and mp['new_audit_count']==15 and len(mp['audit_origins'])==526 and mp['audit_capsule_digest']==pin['manifest_digest'] and mp['imported_replay_digest']==pin['replay_digest'] and mp['fresh_full_source_diagnostics'] is True,'R89 diagnostic receipt')
    receipts=out/PARENT;receipts.mkdir()
    for name,src in (('direct.json',left),('mcp.json',left),('independent.json',right)):
        copy_file(src/name,receipts/name)
    for name in ('formal-source.lean','finite-packet-computation.lean','finite-packet-computation.json','candidate-manifest.json','historical-scope.json','script-bridge.json','script-observation-bridge-r69.json',r89.SOURCE,r89.VIEW,r89.MANIFEST,r89.REPLAY,'CapsuleObservation.lean','mcp-diagnostic-coverage.json','mcp-diagnostics.json','mcp-diagnostics-warning.json',*r89.history):
        compare_file(left/name,right/name);copy_file(left/name,receipts/name)
    for name,field in (('formal-source.lean','formal_source_sha256'),('finite-packet-computation.lean','computation_source_sha256'),('candidate-manifest.json','candidate_manifest_sha256')):
        need(file_hash(receipts/name)==rec[field],'R89 source lineage')
    need(load(receipts/'finite-packet-computation.json')==rec['actual_computations'],'R89 comparison lineage')
    for label,src in (('sandbox',left),('independent',right)):
        obs=load(src/'main-observations.json');r81.r69.observation_pair_valid(scope,obs['before'],obs['after']);copy_file(src/'main-observations.json',receipts/(label+'-main-observations.json'))
    for j,row in enumerate(rows):
        name=f'mcp-verify-{j}.json';raw=load(left/name);val=v.structured(raw);origin=mp['audit_origins'][j]
        need(raw['result']['isError'] is False and val['warnings']==[] and normalize(val['axioms'])==row['axioms']==mp['audits'][j]['axioms'] and row['name']==mp['audits'][j]['name']==origin['name'] and origin['receipt_sha256']==file_hash(left/name),'R89 exact prior MCP '+row['name'])
        copy_file(left/name,receipts/name)
    copy_tree(left/'r82-r1-failure',right/'r82-r1-failure',out/'r82-r1-failure')
    need(digest(load(out/'r82-r1-failure'/'repair-evidence.json'))==pin['r1_failure_evidence_digest'],'R89 failure evidence copy')
    copy_tree(left/'r87-r1-failure',right/'r87-r1-failure',out/'r87-r1-failure')
    need(digest(load(out/'r87-r1-failure'/'repair-evidence.json'))==pin['r87_r1_failure_evidence_digest'],'R89 failure evidence copy')
    copy_tree(left/'r88-r1-failure',right/'r88-r1-failure',out/'r88-r1-failure')
    need(digest(load(out/'r88-r1-failure'/'repair-evidence.json'))==pin['r88_r1_failure_evidence_digest'],'R89 failure evidence copy')
    for folder,field in (('r89-r1-failure','r89_r1_failure_evidence_digest'),('r89-r2-failure','r89_r2_failure_evidence_digest')):
        copy_tree(left/folder,right/folder,out/folder)
        need(digest(load(out/folder/'repair-evidence.json'))==pin[field],'R89 exact failure evidence copy '+folder)
    pd88=load(left/r89.PARENT/'direct.json');pd87=load(left/r88.PARENT/'direct.json');pd86=load(left/r87.PARENT/'direct.json');pd85=load(left/r86.PARENT/'direct.json');pd84=load(left/r85.PARENT/'direct.json');pd83=load(left/r84.PARENT/'direct.json');pd82=load(left/r83.PARENT/'direct.json');pd81=load(left/r82.PARENT/'direct.json')
    need(digest(pd88)==r89.pin['direct_digest']==d['parent_direct_digest'] and digest(pd87)==r88.pin['direct_digest']==pd88['parent_direct_digest'] and digest(pd86)==r87.pin['direct_digest']==pd87['parent_direct_digest'] and digest(pd85)==r86.pin['direct_digest']==pd86['parent_direct_digest'] and digest(pd84)==r85.pin['direct_digest']==pd85['parent_direct_digest'] and digest(pd83)==r84.pin['direct_digest']==pd84['parent_direct_digest'] and digest(pd82)==r83.pin['direct_digest']==pd83['parent_direct_digest'] and digest(pd81)==r82.pin['direct_digest']==pd82['parent_direct_digest'],'R89 exact parent direct receipts')
    for folder in ('capsule','joint-capsule'):
        mf=pd81['capsule_manifest' if folder=='capsule' else 'joint_capsule_manifest'];tool=r63.r62.r39 if folder=='capsule' else r63.r62.r45
        need(tool.capsule_files(left/folder)==tool.capsule_files(right/folder)==mf['files'],'R89 base capsule')
        copy_tree(left/folder,right/folder,out/folder);need(file_hash(out/folder/(mf['module']+'.lean'))==mf['source_sha256'],'R89 base source');tool.install(out/folder,mf)
    for folder in r89.parents[:-2]: copy_tree(left/folder,right/folder,out/folder)
    base=[{'name':'RecoveryDualityR62.olean','sha256':r75.PARENT_OLEAN,'bytes':5972832}]
    need(r81.transport.capsule_files(out/r81.BASE_CAP)==base,'R89 recovery base');r81.transport.install(out/r81.BASE_CAP,base)
    for tool,folder,fs in ((r75,r81.R75_CAP,[{'name':'RegistryRecoveryR75.olean','sha256':r76.PARENT_OLEAN,'bytes':236464}]),(r76,r81.R76_CAP,r81.r77.PARENT_FILES),(r81.r77,r81.R77_CAP,r81.r78.PARENT_FILES),(r81.r78,r81.R78_CAP,r81.r79.PARENT_FILES),(r81.r79,r81.R79_CAP,r80.PARENT_FILES),(r80,r81.PARENT_CAP,r81.PARENT_FILES),(r81,r82.PARENT_CAP,[{'name':'FiniteChainR81.olean','sha256':r82.pin['olean_sha256'],'bytes':r82.pin['olean_bytes']}])):
        need(tool.module_files(out/folder)==fs,'R89 dependency module identity '+folder);tool.install_module(out/folder,fs)
    copy_tree(left/r89.CAP,right/r89.CAP,out/PARENT_CAP)
    for tool,folder,fs in ((r82,r83.PARENT_CAP,[{'name':'CheckedChainR82.olean','sha256':r83.pin['olean_sha256'],'bytes':r83.pin['olean_bytes']}]),(r83,r84.PARENT_CAP,[{'name':'CheckedChunksR83.olean','sha256':r84.pin['olean_sha256'],'bytes':r84.pin['olean_bytes']}]),(r84,r85.PARENT_CAP,[{'name':'StreamCacheR84.olean','sha256':r85.pin['olean_sha256'],'bytes':r85.pin['olean_bytes']}]),(r85,r86.PARENT_CAP,[{'name':'EndpointCheckpointR85.olean','sha256':r86.pin['olean_sha256'],'bytes':r86.pin['olean_bytes']}]),(r86,r87.PARENT_CAP,[{'name':'ValidCheckpointR86.olean','sha256':r87.pin['olean_sha256'],'bytes':r87.pin['olean_bytes']}]),(r87,r88.PARENT_CAP,[{'name':'CheckpointComparisonR87.olean','sha256':r88.pin['olean_sha256'],'bytes':r88.pin['olean_bytes']}]),(r88,r89.PARENT_CAP,[{'name':'RelativeSupportR88.olean','sha256':r89.pin['olean_sha256'],'bytes':r89.pin['olean_bytes']}]),(r89,PARENT_CAP,pfiles)):
        need(tool.module_files(out/folder)==fs,'R89 exact compiled parent bytes '+folder)
        dest=root/'.lake/build/lib/lean'/tool.IMPORT_DIR;dest.mkdir(parents=True,exist_ok=False)
        for item in fs:copy_file(out/folder/item['name'],dest/item['name'])
        tool.installed_matches(fs)
    for i in range(54,89):
        folder='parent-r'+str(i)+'-receipts';copy_tree(left/folder,right/folder,out/folder)
    for name in r89.history:
        compare_file(left/name,right/name);copy_file(left/name,out/name)
    v.save(out/'parent-r89-raw-replay.json',rec['raw_theorems'])
    return d,mp,rec

def historical_raw(out):
    raw={}
    for name in history:
        x=load(out/name);need(set(raw).isdisjoint(x),'duplicate historical proof');raw.update(x)
    need(len(raw)==427,'R89 full proof count');return raw

def module_files(folder):
    expected={MODULE+'.olean',MODULE+'.olean.server',MODULE+'.olean.private'}
    actual={p.name for p in folder.iterdir()}
    need(actual in ({MODULE+'.olean'},expected),'R90 exact isolated module parts')
    need(all(p.is_file() and not p.is_symlink() for p in folder.iterdir()),'R90 module regular files')
    return [{'name':n,'sha256':file_hash(folder/n),'bytes':(folder/n).stat().st_size} for n in (MODULE+'.olean',MODULE+'.olean.server',MODULE+'.olean.private') if n in actual]

def installed_matches(fs):
    r89.installed_matches([{'name':'FinitePacketR89.olean','sha256':pin['olean_sha256'],'bytes':pin['olean_bytes']}])
    dest=root/'.lake/build/lib/lean'/IMPORT_DIR
    need(module_files(dest)==fs,'R90 installed module identity')







def bind_r90_r1_failure(a,out):
    repair=cfg['repair']; api=v.cache.api
    run=api('actions/runs/'+str(repair['r1_run']))
    need(run['id']==repair['r1_run'] and run['head_sha']==repair['r1_head'] and run['head_commit']['tree_id']==repair['r1_tree'] and run['run_attempt']==1 and run['status']=='completed' and run['conclusion']=='failure','R90 R1 exact failed run')
    job=api('actions/jobs/'+str(repair['r1_sandbox_job']))
    need(job['id']==repair['r1_sandbox_job'] and job['run_id']==repair['r1_run'] and job['head_sha']==repair['r1_head'] and job['status']=='completed' and job['conclusion']=='failure','R90 R1 failed job')
    need(all(any(s['name']==name and s['status']=='completed' and s['conclusion']==conclusion for s in job['steps']) for name,conclusion in [('Verify fixed R90 candidate source hashes','success'),('Verify R90 registry packet replay','success'),('Actual Lean MCP R90 new declarations and exact prior receipt reuse','failure'),('Run actions/upload-artifact@v4','success')]),'R90 R1 exact failure steps')
    independent=api('actions/jobs/'+str(repair['r1_independent_job']))
    need(independent['run_id']==repair['r1_run'] and independent['head_sha']==repair['r1_head'] and independent['status']=='completed' and independent['conclusion']=='skipped','R90 R1 independent not admitted')
    art=api('actions/artifacts/'+str(repair['r1_artifact_id']))
    need(art['id']==repair['r1_artifact_id'] and art['name']==repair['r1_artifact_name'] and art['digest']=='sha256:'+repair['r1_artifact_sha256'] and not art['expired'] and art['workflow_run']['id']==repair['r1_run'] and art['workflow_run']['head_sha']==repair['r1_head'],'R90 R1 exact failed artifact')
    original=HERE/'lean_probes'/'codeai_registry_packet_replay_v1.lean'
    original_manifest=HERE/'lean_probes'/'R90_candidate_manifest.json'
    original_verifier=HERE/'check_codeai_olean_registry_packet_replay_v1_r90.py'
    original_workflow=HERE.parent/'.github/workflows/codeai-olean-registry-packet-replay-v1-r90.yml'
    need(file_hash(original)==repair['r1_formal_sha256'] and file_hash(original_manifest)==repair['r1_manifest_sha256'] and file_hash(original_verifier)==repair['r1_verifier_sha256'] and file_hash(original_workflow)==repair['r1_workflow_sha256'],'R90 R1 immutable source lineage')
    previous=original.read_text(encoding='utf-8');old,new=repair['old_proof'],repair['new_proof']
    need(previous.splitlines()[repair['diagnostic_line']-1]==old and previous.count(old)==1 and FORMAL.read_text(encoding='utf-8')==previous.replace(old,new,1),'R90 R2 exact sequence-focus repair')
    oldcfg=load(original_manifest)
    for field in ('parent','fixed_scope','new_theorem_candidates','required_direct_references','expected_comparison_count','expected_comparison_names','expected_after_all_gates_pass','authority'):
        need(oldcfg[field]==cfg[field],'R90 no weakened condition '+field)
    need(oldcfg['files'][1]==cfg['files'][1],'R90 identical comparison source')
    failure=a.r90_r1_failure
    need(failure is not None and failure.is_dir(),'R90 required R1 failure evidence')
    compare_file(failure/'formal-source.lean',original)
    compare_file(failure/'candidate-manifest.json',original_manifest)
    compare_file(failure/'packet-replay-computation.lean',TESTS)
    failed_source=(failure/SOURCE).read_text(encoding='utf-8')
    need(failed_source.startswith(previous+'\n'+TESTS.read_text(encoding='utf-8')[len(VIEW_TEXT):]+'\n') and file_hash(failure/SOURCE)==repair['r1_source_sha256'],'R90 failed assembled source lineage')
    fd=load(failure/'direct.json');fm=load(failure/MANIFEST);fr=load(failure/REPLAY)
    import check_codeai_olean_registry_packet_replay_v1_r90 as r1
    r1.activate()
    oldfm,oldfr=r1.check_capsule(failure,fd)
    need(oldfm==fm and oldfr==fr,'R90 R1 complete partial-capsule binding')
    need(fd['status']=='R90_DIRECT_PACKET_REPLAY' and digest(fd)==repair['r1_direct_digest'] and fd['delta_source_sha256']==repair['r1_source_sha256'] and fd['fresh_application']['mcp_source']==failed_source and fd['imported_complete_proofs']==442 and len(fd['fresh_application']['observations'])==541 and fd['new_theorem_names']==sorted(cfg['new_theorem_candidates']) and fd['parent_source_recompiled'] is False and fd['delta_compilation_count']==1 and all(fd[k] is False for k in BOUNDARY),'R90 R1 partial direct evidence, not independent certification')
    need(fd['actual_computations']==load(failure/'packet-replay-computation.json') and len(fd['actual_computations'])==1 and set(fd['actual_computations'][0])==CHECKS and all(x is True for x in fd['actual_computations'][0].values()),'R90 R1 exact comparison observations')
    need(digest(fm)==fd['audit_capsule_digest'] and digest(fr)==fd['imported_replay_digest']==repair['r1_replay_digest'] and fm['files']==[{'name':MODULE+'.olean','sha256':repair['r1_olean_sha256'],'bytes':repair['r1_olean_bytes']}] and module_files(failure/CAP)==fm['files'],'R90 R1 partial compiled evidence')
    error_raw=load(failure/'mcp-diagnostics.json');warning_raw=load(failure/'mcp-diagnostics-warning.json')
    need(r81.complete_diagnostic(error_raw),'R90 R1 clean error diagnostic')
    warning=v.structured(warning_raw)
    need(warning_raw['result']['isError'] is False and warning['success'] is True and warning['partial'] is False and warning['timed_out'] is False and warning['failed_dependencies']==[] and len(warning['items'])==1,'R90 R1 complete warning diagnostic')
    item=warning['items'][0]
    need(item['line']==repair['diagnostic_line'] and item['column']==repair['diagnostic_column'] and item['severity']=='warning' and item['message'].splitlines()[0]==repair['diagnostic_message'],'R90 R1 exact unnecessary sequence-focus diagnostic')
    need(not any((failure/name).exists() for name in ('mcp.json','independent.json','mcp-diagnostic-coverage.json')),'R90 R1 cannot be admitted')
    retained=out/'r90-r1-failure';retained.mkdir()
    for name in ('formal-source.lean','candidate-manifest.json','packet-replay-computation.lean','packet-replay-computation.json',SOURCE,MODULE+'.log','direct.json',MANIFEST,REPLAY,RECORD,'mcp-diagnostics.json','mcp-diagnostics-warning.json'):
        copy_file(failure/name,retained/name)
    copy_file(failure/CAP/(MODULE+'.olean'),retained/(MODULE+'.olean'))
    evidence={**repair,'retained_file_sha256':{p.name:file_hash(p) for p in sorted(retained.iterdir())},'r1_source_recompiled':False,'r1_admitted':False,'r1_direct_succeeded':True,'r1_mcp_succeeded':False}
    v.save(retained/'repair-evidence.json',evidence)
    print('KUUOS_R90_R2_FAILURE_BOUND',json.dumps(evidence,sort_keys=True),flush=True)
    return evidence

def direct(a,out):
    repair_evidence=bind_r90_r1_failure(a,out)
    scope=r81.r66.observe_historical_scope();bridge=r81.r68.script_bridge(scope);extension=r81.r69.additive_bridge(scope,bridge);before=r81.r69.observe_live_r3(scope)
    for n,x in (('historical-scope.json',scope),('script-bridge.json',bridge),('script-observation-bridge-r69.json',extension)):v.save(out/n,x)
    pd,pm,parent=admit(a,out,scope,bridge,extension)
    formal=FORMAL.read_text(encoding='utf-8'); tests=TESTS.read_text(encoding='utf-8');need(tests.startswith(VIEW_TEXT),'R90 test import boundary')
    for n,p in (('formal-source.lean',FORMAL),('packet-replay-computation.lean',TESTS),('candidate-manifest.json',CONFIG)):copy_file(p,out/n)
    names=sorted(cfg['new_theorem_candidates']);expected=cfg['required_direct_references']
    selected=[{'name':n,'expected_direct_refs':expected.get(n,[])} for n in names]
    # Strip only the test file's self-import, since both files are compiled into a single new module.
    source=formal+'\n'+tests[len(VIEW_TEXT):]+'\n'+r76.observer(out,names)+v.suffix(names)
    cap=out/CAP;cap.mkdir();p=out/SOURCE
    log=r81.run_lean_with_diagnostics(['--root='+str(root),'-o',str(cap/(MODULE+'.olean'))],p,source)
    audit=r81.read_direct_with_dependency_diagnostics(log,selected)
    newraw=r76.raw_audit(log,{x['name']:x for x in audit},names)
    marker='KUUOS_R90_COMPUTE '; values=[json.loads(l[len(marker):]) for l in log.splitlines() if l.startswith(marker)]
    need(len(values)==1 and set(values[0])==CHECKS and all(x is True for x in values[0].values()),'R90 exact 16 comparisons')
    v.save(out/'packet-replay-computation.json',values)
    fs=module_files(cap);dest=root/'.lake/build/lib/lean'/IMPORT_DIR;dest.mkdir(parents=True,exist_ok=False)
    for item in fs:copy_file(cap/item['name'],dest/item['name'])
    installed_matches(fs)
    prior=pd['fresh_application']['observations'];rows=sorted(prior+audit,key=lambda x:x['name']);need(len(rows)==len({x['name'] for x in rows})==541,'R90 accumulated declaration inventory')
    raw=historical_raw(out);need(set(raw).isdisjoint(newraw),'R90 overwrite forbidden');raw.update(newraw);need(len(raw)==442,'R90 complete proof inventory')
    imported=VIEW_TEXT+'\n'+r76.observer(out,sorted(raw))+v.suffix([x['name'] for x in rows])
    ilog=r81.run_lean_with_diagnostics([],out/'CapsuleObservation.lean',imported)
    obs=r81.read_direct_with_dependency_diagnostics(ilog,[{'name':x['name'],'expected_direct_refs':x['expected_direct_refs']} for x in rows]);need(len(obs)==541 and [x['name'] for x in obs]==[x['name'] for x in rows],'R90 imported inventory')
    for x,y in zip(obs,rows,strict=True):need(all(x[k]==y[k] for k in fields),'R90 imported kernel mismatch '+y['name'])
    iraw=r76.raw_audit(ilog,{x['name']:x for x in obs},raw)
    need({n:r81.canonical_raw(x) for n,x in iraw.items()}=={n:r81.canonical_raw(x) for n,x in raw.items()},'R90 imported complete proof mismatch')
    replay={'observations':[{'name':x['name'],**{k:x[k] for k in fields}} for x in obs],'raw_proof_digests':{n:digest(r81.canonical_raw(x)) for n,x in iraw.items()}}
    v.save(out/REPLAY,replay);(out/VIEW).write_text(VIEW_TEXT,encoding='utf-8')
    manifest={'schema':'kuuos.codeai.r90.incremental-compiled-proof.v1','module':IMPORT_MODULE,'module_path':str(IMPORT_DIR/(MODULE+'.olean')),'files':fs,'parent_module':pin['module'],'parent_olean_sha256':pin['olean_sha256'],'parent_independent_run':pin['run_id'],'parent_imported_replay_digest':pin['replay_digest'],'source_sha256':file_hash(p),'view_sha256':file_hash(out/VIEW),'imported_replay_digest':digest(replay),'imported_audits':541,'imported_complete_proofs':442,'parent_source_recompiled':False,'delta_compilation_count':1,'proof_authority':False,'action_authority':False}
    v.save(out/MANIFEST,manifest)
    after=r81.r69.observe_live_r3(scope);r81.r69.observation_pair_valid(scope,before,after);v.save(out/'main-observations.json',{'before':before,'after':after})
    boundary={k:False for k in BOUNDARY}
    inherited={k:True for k in ('minimal_batch_constructor_proved','candidate_inclusion_minimality_proved','conflict_no_extension_proved','finite_frontier_coverage_proved','equal_binding_set_distinct_route_retained','append_only_residual_exactness_proved','impossible_route_persistence_proved','old_frontier_pruning_counterexample_proved','cached_plan_set_refresh_proved','cached_inventory_order_and_ids_retained','cached_frontier_set_refresh_proved','closed_set_cache_refresh_proved','two_stage_set_cache_composition_proved','two_stage_frontier_composition_proved','finite_chain_endpoint_extension_proved','finite_chain_cache_exactness_proved','finite_chain_chunk_composition_proved','finite_chain_frontier_exactness_proved','all_routes_retained','raw_positive_hold','raw_negative_retained','historical_hold_retained','external_approval_required','historical_research_only','future_additions_observation_only','deletion_basis_only_no_inverse_retained','net_history_collision_retained','original_patch_history_retained')}
    need(all(parent.get(k) is True and pd.get(k) is True for k in inherited),'R89 inherited positive claims')
    record=r63.r62.gate.base.portable.seal({'schema':'kuuos.codeai.registry-packet-replay.v1','parent_key':pin['key'],'parent_direct_digest':pin['direct_digest'],'parent_mcp_digest':pin['mcp_digest'],'parent_manifest_digest':pin['manifest_digest'],'historical_scope_digest':digest(scope),'script_bridge_digest':digest(bridge),'r69_additive_observation_digest':digest(extension),'source_head':cfg['fixed_scope']['canonical_head'],'source_tree':cfg['fixed_scope']['canonical_tree'],'original_routes':parent['original_routes'],'empty_inventory_holds':parent['empty_inventory_holds'],'raw_theorems':newraw,'formal_observations':{x['name']:x for x in audit},'actual_computations':values,'candidate_manifest_sha256':file_hash(CONFIG),'r90_r1_failure_evidence_digest':digest(repair_evidence),'r89_r1_failure_evidence_digest':pin['r89_r1_failure_evidence_digest'],'r89_r2_failure_evidence_digest':pin['r89_r2_failure_evidence_digest'],'r88_r1_failure_evidence_digest':pin['r88_r1_failure_evidence_digest'],'r87_r1_failure_evidence_digest':pin['r87_r1_failure_evidence_digest'],'r82_r1_failure_evidence_digest':pin['r1_failure_evidence_digest'],'formal_source_sha256':file_hash(FORMAL),'computation_source_sha256':file_hash(TESTS),**inherited,**boundary})
    v.save(out/RECORD,record)
    d={'status':'R90_DIRECT_PACKET_REPLAY','r90_r1_failure_evidence_digest':digest(repair_evidence),'r89_r1_failure_evidence_digest':pin['r89_r1_failure_evidence_digest'],'r89_r2_failure_evidence_digest':pin['r89_r2_failure_evidence_digest'],'r88_r1_failure_evidence_digest':pin['r88_r1_failure_evidence_digest'],'r87_r1_failure_evidence_digest':pin['r87_r1_failure_evidence_digest'],'r82_r1_failure_evidence_digest':pin['r1_failure_evidence_digest'],'parent_direct_digest':pin['direct_digest'],'parent_mcp_digest':pin['mcp_digest'],'packet_replay_key':record['key'],'audit_capsule_digest':digest(manifest),'imported_replay_digest':digest(replay),'delta_source_sha256':file_hash(p),'new_theorem_names':names,'general_theorems':13,'actual_theorems':2,'actual_computations':values,'raw_theorem_digests':{n:digest(x) for n,x in newraw.items()},'parent_source_recompiled':False,'delta_compilation_count':1,'imported_complete_proofs':442,'historical_hold_retained':True,'empty_inventory_hold_count':5,'unobserved_module_count':695,'fresh_application':{'observations':rows,'mcp_source':source},**inherited,**boundary}
    v.save(out/'direct.json',d);print('KUUOS_R90_DIRECT',json.dumps({'direct_digest':digest(d),'audits':541,'complete_proofs':442,'comparisons':values,'manifest':manifest},sort_keys=True),flush=True);return d

def check_capsule(out,d):
    m,r,rec=load(out/MANIFEST),load(out/REPLAY),load(out/RECORD)
    retained_r90=out/'r90-r1-failure'; evidence_r90=load(retained_r90/'repair-evidence.json')
    need(digest(evidence_r90)==d['r90_r1_failure_evidence_digest']==rec['r90_r1_failure_evidence_digest'] and evidence_r90['r1_admitted'] is False and evidence_r90['r1_source_recompiled'] is False and evidence_r90['r1_direct_succeeded'] is True and evidence_r90['r1_mcp_succeeded'] is False and all(file_hash(retained_r90/name)==h for name,h in evidence_r90['retained_file_sha256'].items()),'R90 R2 retained partial direct and failed MCP evidence')
    for folder,field,stage in (('r89-r1-failure','r89_r1_failure_evidence_digest','r1'),('r89-r2-failure','r89_r2_failure_evidence_digest','r2')):
        evidence90=load(out/folder/'repair-evidence.json')
        need(digest(evidence90)==d[field]==rec[field]==pin[field] and evidence90[stage+'_admitted'] is False and evidence90[stage+'_source_recompiled'] is False and all(file_hash(out/folder/name)==h for name,h in evidence90['retained_file_sha256'].items()),'R90 retained exact R89 failure '+folder)
        if stage=='r2':
            need(evidence90['r89_r1_failure_evidence_digest']==pin['r89_r1_failure_evidence_digest'] and evidence90['r2_direct_succeeded'] is True and evidence90['r2_mcp_succeeded'] is False,'R90 R89 R2 partial direct evidence')
    retained88=out/'r88-r1-failure'; evidence88=load(retained88/'repair-evidence.json')
    need(digest(evidence88)==d['r88_r1_failure_evidence_digest']==rec['r88_r1_failure_evidence_digest']==pin['r88_r1_failure_evidence_digest'] and evidence88['r1_admitted'] is False and evidence88['r1_source_recompiled'] is False and evidence88['r1_direct_succeeded'] is True and evidence88['r1_mcp_succeeded'] is False and all(file_hash(retained88/name)==h for name,h in evidence88['retained_file_sha256'].items()),'R90 R2 retained partial direct and failed MCP evidence')
    retained=out/'r87-r1-failure'; evidence87=load(retained/'repair-evidence.json')
    need(digest(evidence87)==d['r87_r1_failure_evidence_digest']==rec['r87_r1_failure_evidence_digest']==pin['r87_r1_failure_evidence_digest'] and evidence87['r1_admitted'] is False and evidence87['r1_source_recompiled'] is False and all(file_hash(retained/name)==h for name,h in evidence87['retained_file_sha256'].items()),'R90 R2 retained failure evidence')
    evidence=load(out/'r82-r1-failure'/'repair-evidence.json')
    need(digest(evidence)==d['r82_r1_failure_evidence_digest']==rec['r82_r1_failure_evidence_digest']==pin['r1_failure_evidence_digest'] and evidence['r1_admitted'] is False and evidence['r1_source_recompiled'] is False and all(file_hash(out/'r82-r1-failure'/name)==h for name,h in evidence['retained_file_sha256'].items()),'R90 retained R82 failure evidence')
    need(d['status']=='R90_DIRECT_PACKET_REPLAY' and m['schema']=='kuuos.codeai.r90.incremental-compiled-proof.v1' and m['module']==IMPORT_MODULE and m['module_path']==str(IMPORT_DIR/(MODULE+'.olean')) and m['files']==module_files(out/CAP),'R90 compiled manifest')
    need(m['parent_olean_sha256']==pin['olean_sha256'] and m['parent_module']==pin['module'] and m['parent_imported_replay_digest']==pin['replay_digest'] and m['parent_independent_run']==pin['run_id'],'R90 manifest parent')
    need(m['source_sha256']==file_hash(out/SOURCE)==d['delta_source_sha256'] and (out/SOURCE).read_bytes()==d['fresh_application']['mcp_source'].encode() and (out/VIEW).read_bytes()==VIEW_TEXT.encode() and m['view_sha256']==file_hash(out/VIEW),'R90 exact source and view')
    need(digest(m)==d['audit_capsule_digest'] and digest(r)==m['imported_replay_digest']==d['imported_replay_digest'] and m['imported_audits']==541 and m['imported_complete_proofs']==442 and m['parent_source_recompiled'] is False and m['delta_compilation_count']==1 and m['proof_authority'] is False and m['action_authority'] is False,'R90 replay scope')
    need(r['observations']==[{'name':x['name'],**{k:x[k] for k in fields}} for x in d['fresh_application']['observations']],'R90 replay rows')
    raw=historical_raw(out);need(set(raw).isdisjoint(rec['raw_theorems']),'R90 raw replacement');raw.update(rec['raw_theorems'])
    need(len(raw)==442 and r['raw_proof_digests']=={n:digest(r81.canonical_raw(x)) for n,x in raw.items()},'R90 raw replay')
    need(rec['key']==d['packet_replay_key']==r63.r62.gate.base.portable.seal(rec)['key'] and {n:digest(x) for n,x in rec['raw_theorems'].items()}==d['raw_theorem_digests'] and all(rec[k] is False and d[k] is False for k in BOUNDARY),'R90 research record binding')
    return m,r

DIAG_FILES=(('error','mcp-diagnostics.json'),('warning','mcp-diagnostics-warning.json'))
DIAG_SOURCE=str(IMPORT_DIR/SOURCE)
VIEW_PATH=str(IMPORT_DIR/VIEW)

def diagnostics(client,out,d):
    p=out/SOURCE;need(p.read_bytes()==d['fresh_application']['mcp_source'].encode(),'R90 diagnostic source')
    receipts=[]
    for severity,name in DIAG_FILES:
        args={'file_path':DIAG_SOURCE,'timeout_s':r81.DIAG_TIMEOUT,'severity':severity}
        raw=v.call_tool(client,'lean_diagnostic_messages',args);v.save(out/name,raw)
        diag=v.structured(raw);print('KUUOS_R90_DIAGNOSTIC',json.dumps({'severity':severity,'result':diag},sort_keys=True),flush=True)
        need(r81.complete_diagnostic(raw),'R90 full-source '+severity+' incomplete or non-clean')
        receipts.append({'severity':severity,'file':name,'request':args,'raw_sha256':file_hash(out/name)})
    manifest={'schema':'kuuos.codeai.r90.complete-severity-diagnostics.v1','source_sha256':file_hash(p),'mcp_version':v.EXPECTED_SERVER_VERSION,'full_source':True,'no_line_or_declaration_filter':True,'all_error_and_warning_severities':True,'info_and_hint_not_transferred':True,'timeout_s_per_call':r81.DIAG_TIMEOUT,'client_timeout_s':r81.DIAG_CLIENT_TIMEOUT,'pinned_diagnostics_api_blob':r81.DIAG_API_BLOB,'pinned_diagnostics_processor_blob':r81.DIAG_PROCESS_BLOB,'receipts':receipts}
    v.save(out/'mcp-diagnostic-coverage.json',manifest);return manifest

def verify_diagnostics(first,d,mp):
    m=load(first/'mcp-diagnostic-coverage.json');need(m['schema']=='kuuos.codeai.r90.complete-severity-diagnostics.v1' and m['source_sha256']==file_hash(first/SOURCE)==d['delta_source_sha256'] and digest(m)==mp['diagnostic_coverage_digest'] and m['mcp_version']==v.EXPECTED_SERVER_VERSION and m['pinned_diagnostics_api_blob']==r81.DIAG_API_BLOB and m['pinned_diagnostics_processor_blob']==r81.DIAG_PROCESS_BLOB and m['timeout_s_per_call']==r81.DIAG_TIMEOUT and m['client_timeout_s']==r81.DIAG_CLIENT_TIMEOUT and all(m[k] is True for k in ('full_source','no_line_or_declaration_filter','all_error_and_warning_severities','info_and_hint_not_transferred')) and len(m['receipts'])==2,'R90 diagnostic manifest')
    for item,(severity,name) in zip(m['receipts'],DIAG_FILES,strict=True):
        need(item=={'severity':severity,'file':name,'request':{'file_path':DIAG_SOURCE,'timeout_s':r81.DIAG_TIMEOUT,'severity':severity},'raw_sha256':file_hash(first/name)} and r81.complete_diagnostic(load(first/name)),'R90 complete diagnostic receipt')
    return m

def mcp(out):
    d=load(out/'direct.json');mf,replay=check_capsule(out,d);installed_matches(mf['files'])
    parent=out/PARENT;pd,pm=load(parent/'direct.json'),load(parent/'mcp.json')
    need(digest(pd)==pin['direct_digest'] and digest(pm)==pin['mcp_digest'] and pm['direct_digest']==pin['direct_digest'] and pm['mcp_version']==v.EXPECTED_SERVER_VERSION,'R90 MCP parent')
    prev={x['name']:(j,x) for j,x in enumerate(pd['fresh_application']['observations'])};need(len(prev)==526 and set(prev).isdisjoint(d['new_theorem_names']),'R90 disjoint MCP inventory')
    version=v.server_version(['uvx','--from','lean-lsp-mcp=='+v.EXPECTED_SERVER_VERSION,'lean-lsp-mcp'],root)
    client=r81.transport.new_client('KuuOS R90 delta source diagnostics')
    try: coverage=diagnostics(client,out,d)
    finally: client.close()
    client=r81.transport.new_client('KuuOS R90 new compiled theorem audits');rows=[];origins=[]
    try:
        for j,row in enumerate(d['fresh_application']['observations']):
            name=row['name'];dest=out/f'mcp-verify-{j}.json'
            if name in prev:
                k,prior=prev[name];need(prior==row,'R90 exact prior row')
                copy_file(parent/f'mcp-verify-{k}.json',dest);raw=load(dest)
                origin={'name':name,'mode':'exact_reused','origin_run':pin['run_id'],'origin_job':pin['sandbox_job_id'],'parent_audit_index':k,'prior_origin':pm['audit_origins'][k],'receipt_sha256':file_hash(dest)}
            else:
                need(name in d['new_theorem_names'],'R90 new audit identity');installed_matches(mf['files'])
                args={'file_path':VIEW_PATH,'theorem_name':name,'scan_source':False}
                print('KUUOS_R90_VERIFY_START',json.dumps(args,sort_keys=True),flush=True)
                raw=client.request('tools/call',{'name':'lean_verify','arguments':args});v.save(dest,raw)
                origin={'name':name,'mode':'fresh_actual_mcp','receipt_sha256':file_hash(dest),'request':args,'audit_capsule_digest':digest(mf),'audit_view_sha256':mf['view_sha256']}
            val=v.structured(raw);ax=normalize(val['axioms']);need(raw['result']['isError'] is False and val['warnings']==[] and ax==row['axioms'] and set(ax)<=set(cfg['fixed_scope']['standard_axioms']),'R90 MCP axiom audit '+name)
            rows.append({'name':name,'axioms':ax});origins.append(origin)
    finally: client.close()
    reused=sum(x['mode']=='exact_reused' for x in origins);fresh=len(origins)-reused;need((reused,fresh,len(rows))==(526,15,541),'R90 exact MCP count');installed_matches(mf['files'])
    result={'status':'R90_REAL_MCP_GREEN','direct_digest':digest(d),'audits':rows,'audit_origins':origins,'parent_mcp_digest':pin['mcp_digest'],'reused_audit_count':reused,'new_audit_count':fresh,'fresh_full_source_diagnostics':True,'diagnostic_scope':'full_source_error_and_warning','diagnostic_source_scope':'new_delta_module_with_certified_parent_import','diagnostic_coverage_digest':digest(coverage),'mcp_version':v.EXPECTED_SERVER_VERSION,'version_output':version,'audit_transport':'incremental_compiled_import_exact_replay','audit_capsule_digest':digest(mf),'audit_view_sha256':mf['view_sha256'],'imported_replay_digest':digest(replay)}
    v.save(out/'mcp.json',result);print('KUUOS_R90_MCP',json.dumps({'mcp_digest':digest(result),'audited':541,'new_actual_mcp_audits':15,'reused_actual_mcp_audits':526},sort_keys=True),flush=True)

def independent(d,first,out):
    a,mp=load(first/'direct.json'),load(first/'mcp.json');mf,replay=check_capsule(out,d);prior,preplay=check_capsule(first,a)
    need(a==d and prior==mf and preplay==replay and mp['status']=='R90_REAL_MCP_GREEN' and mp['direct_digest']==digest(d) and mp['parent_mcp_digest']==pin['mcp_digest'] and mp['reused_audit_count']==526 and mp['new_audit_count']==15 and mp['fresh_full_source_diagnostics'] is True and mp['diagnostic_scope']=='full_source_error_and_warning' and mp['diagnostic_source_scope']=='new_delta_module_with_certified_parent_import' and mp['audit_transport']=='incremental_compiled_import_exact_replay' and mp['audit_capsule_digest']==digest(prior) and mp['audit_view_sha256']==prior['view_sha256'] and mp['imported_replay_digest']==digest(replay) and mp['mcp_version']==v.EXPECTED_SERVER_VERSION,'R90 independent receipt binding')
    coverage=verify_diagnostics(first,d,mp)
    for name in ('mcp-diagnostic-coverage.json','mcp-diagnostics.json','mcp-diagnostics-warning.json'):copy_file(first/name,out/name)
    parent=out/PARENT;pd,pm=load(parent/'direct.json'),load(parent/'mcp.json');rows=d['fresh_application']['observations'];origins=mp['audit_origins']
    need(len(mp['audits'])==len(origins)==len(rows)==541,'R90 independent MCP inventory')
    reused=fresh=0
    for j,row in enumerate(rows):
        p=first/f'mcp-verify-{j}.json';raw=load(p);val=v.structured(raw);origin=origins[j]
        need(raw['result']['isError'] is False and val['warnings']==[] and normalize(val['axioms'])==row['axioms']==mp['audits'][j]['axioms'] and row['name']==mp['audits'][j]['name']==origin['name'] and origin['receipt_sha256']==file_hash(p),'R90 independent MCP receipt')
        if origin['mode']=='exact_reused':
            k=origin['parent_audit_index'];need(0<=k<526 and origin['origin_run']==pin['run_id'] and origin['origin_job']==pin['sandbox_job_id'] and pd['fresh_application']['observations'][k]==row and origin['prior_origin']==pm['audit_origins'][k],'R90 prior origin');compare_file(parent/f'mcp-verify-{k}.json',p);reused+=1
        else:
            need(origin['mode']=='fresh_actual_mcp' and row['name'] in d['new_theorem_names'] and origin['request']=={'file_path':VIEW_PATH,'theorem_name':row['name'],'scan_source':False} and origin['audit_capsule_digest']==digest(prior) and origin['audit_view_sha256']==prior['view_sha256'],'R90 fresh origin');fresh+=1
    need((reused,fresh)==(526,15),'R90 exact independent MCP count')
    scope=load(out/'historical-scope.json')
    for folder in (out,first):
        ob=load(folder/'main-observations.json');r81.r69.observation_pair_valid(scope,ob['before'],ob['after'])
    for n in files+(RECORD,'direct.json','historical-scope.json','script-bridge.json','script-observation-bridge-r69.json','formal-source.lean','packet-replay-computation.lean','packet-replay-computation.json','candidate-manifest.json',SOURCE,VIEW,MANIFEST,REPLAY,'CapsuleObservation.lean',*history):compare_file(out/n,first/n)
    for folder in (CAP,*parents,*('parent-r'+str(i)+'-receipts' for i in range(54,90))):tree_equal(out/folder,first/folder)
    tree_equal(out/'r82-r1-failure',first/'r82-r1-failure')
    tree_equal(out/'r87-r1-failure',first/'r87-r1-failure')
    tree_equal(out/'r88-r1-failure',first/'r88-r1-failure')
    tree_equal(out/'r89-r1-failure',first/'r89-r1-failure')
    tree_equal(out/'r89-r2-failure',first/'r89-r2-failure')
    tree_equal(out/'r90-r1-failure',first/'r90-r1-failure')
    installed_matches(mf['files'])
    result={k:x for k,x in d.items() if k!='fresh_application'}
    result.update({'status':'R90_INDEPENDENT_PACKET_REPLAY_GREEN','direct_digest':digest(d),'mcp_digest':digest(mp),'mcp_audits':541,'mcp_new_audits':15,'mcp_reused_audits':526,'diagnostic_coverage_digest':digest(coverage),'fresh_full_source_mcp_diagnostics':True,'parent_bytes_preserved':True,'raw_new_proofs_equal':True,'raw_type_and_proof_equal':True,'compiled_file_bytes_equal':True,'imported_replay_equal':True,'actual_computation_bytes_equal':True,'parent_source_recompiled':False,'independent_delta_compilation_count':1})
    v.save(out/'independent.json',result);print('KUUOS_R90_INDEPENDENT',json.dumps(result,sort_keys=True),flush=True)

def main():
    parser=argparse.ArgumentParser();parser.add_argument('--phase',choices=('preflight','direct','mcp','independent'),required=True);parser.add_argument('--out',type=Path)
    for x in ('r89-local','r89-independent','r90-r1-failure','first'):parser.add_argument('--'+x,type=Path)
    a=parser.parse_args()
    if a.phase=='preflight':
        c=config_check();print(json.dumps({'status':'STATIC_SOURCE_HASH_MATCH_ONLY','theorem_candidates':len(c['new_theorem_candidates']),'comparison_candidates':len(CHECKS),'lean_executed':False},sort_keys=True));return
    activate();need(a.out is not None,'required --out');out=a.out.resolve();need(out==root/IMPORT_DIR,'R90 exact isolated runner path')
    if a.phase=='mcp':mcp(out);return
    need(a.r89_local is not None and a.r89_independent is not None,'required certified parent pair')
    if a.phase=='independent':need(a.first is not None,'required sandbox output')
    out.mkdir(parents=True,exist_ok=False);d=direct(a,out)
    if a.phase=='independent':independent(d,a.first,out)
if __name__=='__main__':main()

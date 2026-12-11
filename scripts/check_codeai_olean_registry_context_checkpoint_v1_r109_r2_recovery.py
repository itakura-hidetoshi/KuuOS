#!/usr/bin/env python3
"""R109 R2 independent continuation. No new delta compilation or MCP calls."""
from __future__ import annotations
import argparse, hashlib, json, os, re, shutil, stat, tempfile
from pathlib import Path, PurePosixPath
from urllib.error import HTTPError
from urllib.parse import urlparse
from urllib.request import Request, HTTPRedirectHandler, build_opener, urlopen
from zipfile import ZipFile
import check_codeai_olean_registry_context_checkpoint_v1_r109_r2 as r2

HERE=Path(__file__).resolve().parent
EVIDENCE=HERE/'lean_probes/R109_R2_independent_recovery_evidence.json'
EVIDENCE_SHA='a7847f7db1b17e792ed074cd37da03ff3344e2dac335740bc1572100e9365afa'
GiB=1024**3

def need(ok,msg):
    if not ok: raise RuntimeError(msg)

def stream_hash(p):
    h=hashlib.sha256()
    with p.open('rb') as f:
        for b in iter(lambda:f.read(1024*1024),b''):h.update(b)
    return h.hexdigest()

def pins():
    need(stream_hash(EVIDENCE)==EVIDENCE_SHA,'recovery origin pin')
    e=json.loads(EVIDENCE.read_text(encoding='utf-8'))
    for name,h in e['source_pins'].items():need(stream_hash(HERE.parent/name)==h,'R2 immutable source '+name)
    return e

def origin_api(e):
    o=e['origin'];api=r2.v.cache.api
    run=api('actions/runs/'+str(o['run_id']))
    need(run['id']==o['run_id'] and run['head_sha']==o['head'] and run['head_commit']['tree_id']==o['tree'] and run['run_attempt']==o['attempt'] and run['status']=='completed' and run['conclusion']=='failure','exact failed origin run')
    for label,jid,concl in (('sandbox',o['sandbox_job_id'],'success'),('independent',o['independent_job_id'],'failure')):
        j=api('actions/jobs/'+str(jid))
        need(j['id']==jid and j['head_sha']==o['head'] and j['run_id']==o['run_id'] and j['status']=='completed' and j['conclusion']==concl,'exact origin '+label)
        steps=j['steps']
        need(all(s['status']=='completed' for s in steps),'origin unfinished step')
        if label=='sandbox':
            need(all(s['conclusion']=='success' for s in steps) and {'Verify R109 registry context checkpoint','Actual Lean MCP R109 new declarations and exact prior receipt reuse'}<={s['name'] for s in steps},'origin sandbox gates')
        else:
            failed=[s for s in steps if s['conclusion']=='failure']
            need(len(failed)==1 and failed[0]['number']==o['failed_step'] and failed[0]['name']==o['failed_step_name'],'origin independent failure boundary')
        need(any(s['name']=='Run actions/upload-artifact@v4' and s['conclusion']=='success' for s in steps),'origin artifact preservation')
    for label,p in e['artifacts'].items():
        a=api('actions/artifacts/'+str(p['id']))
        need(a['id']==p['id'] and a['name']==p['name'] and a['digest']=='sha256:'+p['sha256'] and a['size_in_bytes']==p['bytes'] and not a['expired'] and a['workflow_run']['id']==o['run_id'] and a['workflow_run']['head_sha']==o['head'],'exact artifact '+label)
    r2.parent_api()

class NoRedirect(HTTPRedirectHandler):
    def redirect_request(self,req,fp,code,msg,headers,newurl):return None

def download_exact(p,dest):
    # The REST token is confined to api.github.com; the signed storage URL is
    # fetched without that token. ZIP transport is verified before extraction.
    url='https://api.github.com/repos/itakura-hidetoshi/KuuOS/actions/artifacts/'+str(p['id'])+'/zip'
    req=Request(url,headers={'Authorization':'Bearer '+os.environ['GH_TOKEN'],'Accept':'application/vnd.github+json','X-GitHub-Api-Version':'2022-11-28'})
    try:
        with build_opener(NoRedirect()).open(req,timeout=120):
            raise RuntimeError('expected artifact redirect')
    except HTTPError as exc:
        need(exc.code in (302,303,307,308),'artifact download redirect status')
        signed=exc.headers.get('Location','')
        exc.close()
    need(urlparse(signed).scheme=='https','artifact transport not HTTPS')
    dest.parent.mkdir(parents=True,exist_ok=True)
    need(not dest.exists(),'artifact destination already exists')
    with tempfile.TemporaryDirectory(prefix='r109-recovery-',dir=dest.parent) as tmp:
        z=Path(tmp)/'artifact.zip';h=hashlib.sha256();size=0
        with urlopen(signed,timeout=120) as response,z.open('xb') as f:
            for chunk in iter(lambda:response.read(1024*1024),b''):
                size+=len(chunk);need(size<=p['bytes'],'artifact transport too long')
                h.update(chunk);f.write(chunk)
        need(size==p['bytes'] and h.hexdigest()==p['sha256'],'artifact archive byte identity')
        with ZipFile(z) as archive:
            seen=set();total=0
            for info in archive.infolist():
                path=PurePosixPath(info.filename)
                need(bool(path.parts) and not path.is_absolute() and '..' not in path.parts and '\\' not in info.filename and path.as_posix() not in seen,'unsafe or duplicate artifact entry')
                mode=stat.S_IFMT(info.external_attr>>16)
                need(mode in (0,stat.S_IFREG,stat.S_IFDIR) and not stat.S_ISLNK(info.external_attr>>16),'nonregular artifact entry')
                seen.add(path.as_posix());total+=info.file_size
            need(shutil.disk_usage(dest.parent).free>=total+3*GiB,'HOLD insufficient disk for verified artifact extraction')
            dest.mkdir()
            archive.extractall(dest)
        return {'id':p['id'],'name':p['name'],'sha256':h.hexdigest(),'bytes':size,'extracted_entries':len(seen),'extracted_bytes':total}

def clean_log(log):
    need(not re.search(r'(?im)(?:\berror:|\bwarning:|PANIC at |Lean panicked)',log),'saved direct Lean diagnostic')
    diagnostic=re.compile(r'(?:\b(?:error|warning)(?:\([^)]+\))?:|PANIC at |Lean panicked)',re.I)
    need(not any(diagnostic.search(l) for l in log.splitlines() if not l.startswith(('KUUOS_','@'))),'saved direct qualified diagnostic')

def admit_saved_prefix(out,first,origin):
    # Original independent admit ran before its failed import-log write.
    # Recheck its saved parent closure against the complete sandbox closure.
    a=load(first/'direct.json');mp=load(first/'mcp.json')
    need(digest(a)==origin['sandbox_direct']['direct_digest'] and digest(mp)==origin['sandbox_mcp']['mcp_digest'],'pinned successful sandbox receipts')
    need(mp['status']=='R109_REAL_MCP_GREEN' and mp['direct_digest']==digest(a),'sandbox MCP binding')
    r2.check_capsule(first,a);r2.verify_diagnostics(first,a,mp)
    for name in (*files,*history):
        compare_file(out/name,first/name)
    for folder in (*parents,*('parent-r'+str(i)+'-receipts' for i in range(54,109)),*cfg['retained_failure_directories'],'r109-r1-failure'):
        tree_equal(out/folder,first/folder)
    receipt=out/PARENT;pd=load(receipt/'direct.json');pm=load(receipt/'mcp.json');ind=load(receipt/'independent.json');parent=load(out/r108.RECORD)
    need(digest(pd)==pin['direct_digest'] and digest(pm)==pin['mcp_digest'] and ind['status']=='R108_INDEPENDENT_CONTEXT_PREFIX_GREEN' and ind['direct_digest']==pin['direct_digest'] and ind['mcp_digest']==pin['mcp_digest'],'exact R108 parent receipts')
    need(parent['key']==pin['key'] and len(pd['fresh_application']['observations'])==799,'exact R108 parent key and inventory')
    failure_digests(out,pd,parent,ind)
    return pd,pm,parent

def resume(out,first,origin,recovery):
    scope=r81.r66.observe_historical_scope();bridge=r81.r68.script_bridge(scope);extension=r81.r69.additive_bridge(scope,bridge);before=r81.r69.observe_live_r3(scope)
    for name,value in (('historical-scope.json',scope),('script-bridge.json',bridge),('script-observation-bridge-r69.json',extension)):
        need(load(out/name)==value,'recovery fixed scope '+name);compare_file(out/name,first/name)
    pd,pm,parent=admit_saved_prefix(out,first,origin)
    # Recheck historical scope now; this pair does not claim to observe the old compilation time.
    formal=FORMAL.read_text(encoding='utf-8');tests=TESTS.read_text(encoding='utf-8')
    for n,p in (('formal-source.lean',FORMAL),(COMPUTE+'.lean',TESTS),('candidate-manifest.json',CONFIG)):
        compare_file(p,out/n);compare_file(out/n,first/n)
    names=sorted(cfg['new_theorem_candidates']);expected=cfg['required_direct_references'];selected=[{'name':n,'expected_direct_refs':expected.get(n,[])} for n in names]
    source=formal+'\n'+tests[len(VIEW_TEXT):]+'\n'+r76.observer(out,names)+v.suffix(names)
    cap=out/CAP;p=out/SOURCE
    need(p.is_file() and p.read_bytes()==source.encode(),'independent compiled source identity')
    compare_file(p,first/SOURCE)
    need(file_hash(p)==origin['sandbox_direct']['manifest']['source_sha256'],'independent source pin')
    lp=p.with_suffix('.log');need(lp.is_file() and not lp.is_symlink(),'independent direct log absent')
    log=lp.read_text(encoding='utf-8');clean_log(log)
    recovery['origin_independent_direct_log_sha256']=stream_hash(lp)
    audit=r81.read_direct_with_dependency_diagnostics(log,selected);newraw=r76.raw_audit(log,{x['name']:x for x in audit},names)
    marker='KUUOS_R109_COMPUTE ';values=[json.loads(l[len(marker):]) for l in log.splitlines() if l.startswith(marker)]
    need(len(values)==1 and set(values[0])==checks and all(x is True for x in values[0].values()),'R109 all 16 comparisons');need(load(out/(COMPUTE+'.json'))==values==origin['sandbox_direct']['comparisons'],'saved independent comparison results');compare_file(out/(COMPUTE+'.json'),first/(COMPUTE+'.json'))
    fs=module_files(cap);need(fs==origin['sandbox_direct']['manifest']['files']==module_files(first/CAP),'independent compiled bytes mismatch');tree_equal(cap,first/CAP)
    need(newraw==load(first/RECORD)['raw_theorems'],'independent direct proof terms mismatch')
    need(audit==[x for x in load(first/'direct.json')['fresh_application']['observations'] if x['name'] in names],'independent direct audit rows mismatch')
    r2.install_parents(out)
    dest=root/'.lake/build/lib/lean'/IMPORT_DIR;dest.mkdir(parents=True,exist_ok=False)
    for item in fs:copy_file(cap/item['name'],dest/item['name'])
    installed_matches(fs)
    rows=sorted(pd['fresh_application']['observations']+audit,key=lambda x:x['name']);need(len(rows)==len({x['name'] for x in rows})==TOTAL,'R109 declaration inventory')
    raw=historical_raw(out);need(set(raw).isdisjoint(newraw),'R109 raw overwrite forbidden');raw.update(newraw);need(len(raw)==TOTAL_RAW,'R109 complete proof inventory')
    imported=VIEW_TEXT+'\n'+r76.observer(out,sorted(raw))+v.suffix([x['name'] for x in rows])
    ip=out/'CapsuleObservation.lean';need(ip.is_file() and ip.read_bytes()==imported.encode(),'saved import source mismatch');compare_file(ip,first/ip.name)
    oldlog=ip.with_suffix('.log')
    if oldlog.exists():
        need(oldlog.is_file() and not oldlog.is_symlink(),'invalid incomplete log')
        recovery['incomplete_import_log']={'sha256':stream_hash(oldlog),'bytes':oldlog.stat().st_size}
        oldlog.rename(out/'r109-r2-infrastructure-failure'/'incomplete-CapsuleObservation.log')
    else:recovery['incomplete_import_log']=None
    # The sole new Lean call imports existing oleans. No -o and no theorem source compilation.
    reserve=max(3*GiB,3*(first/'CapsuleObservation.log').stat().st_size)
    need(shutil.disk_usage(out).free>=reserve,'HOLD insufficient disk before import-only replay')
    print('KUUOS_R109_RECOVERY_PREFIX_VERIFIED',json.dumps({'source':file_hash(p),'compiled_files':fs,'new_delta_compilations':0,'new_mcp_calls':0,'comparison_results_reused':16,'free_bytes':shutil.disk_usage(out).free},sort_keys=True),flush=True)
    ilog=r81.run_lean_with_diagnostics([],ip,None)
    obs=r81.read_direct_with_dependency_diagnostics(ilog,[{'name':x['name'],'expected_direct_refs':x['expected_direct_refs']} for x in rows]);need(len(obs)==TOTAL and [x['name'] for x in obs]==[x['name'] for x in rows],'R109 replay inventory')
    for x,y in zip(obs,rows,strict=True):need(all(x[k]==y[k] for k in fields),'R109 kernel replay mismatch '+y['name'])
    iraw=r76.raw_audit(ilog,{x['name']:x for x in obs},raw)
    need({n:r81.canonical_raw(x) for n,x in iraw.items()}=={n:r81.canonical_raw(x) for n,x in raw.items()},'R109 raw replay')
    replay={'observations':[{'name':x['name'],**{k:x[k] for k in fields}} for x in obs],'raw_proof_digests':{n:digest(r81.canonical_raw(x)) for n,x in iraw.items()}}
    v.save(out/REPLAY,replay);(out/VIEW).write_text(VIEW_TEXT,encoding='utf-8')
    mf={'schema':'kuuos.codeai.r109.incremental-compiled-proof.v1','module':IMPORT_MODULE,'module_path':str(IMPORT_DIR/(MODULE+'.olean')),'files':fs,'parent_module':pin['module'],'parent_olean_sha256':pin['olean_sha256'],'parent_independent_run':pin['run_id'],'parent_imported_replay_digest':pin['replay_digest'],'source_sha256':file_hash(p),'view_sha256':file_hash(out/VIEW),'imported_replay_digest':digest(replay),'imported_audits':TOTAL,'imported_complete_proofs':TOTAL_RAW,'parent_source_recompiled':False,'delta_compilation_count':1,'proof_authority':False,'action_authority':False};v.save(out/MANIFEST,mf)
    after=r81.r69.observe_live_r3(scope);r81.r69.observation_pair_valid(scope,before,after);v.save(out/'main-observations.json',{'before':before,'after':after})
    inherited={k:True for k in r108.r107.r106.r105.r104.r103.r102.r101.r100.r99.r98.r97.r96.r95.r94.r93.INHERITED};need(all(parent.get(k) is True and pd.get(k) is True for k in inherited),'R108 inherited claims')
    limits={k:False for k in boundary};failures=failure_digests(out,pd,parent);qualified=scoped_inventory(parent,newraw)
    rec=r63.r62.gate.base.portable.seal({'schema':'kuuos.codeai.registry-context-checkpoint.v1','parent_key':pin['key'],'parent_direct_digest':pin['direct_digest'],'parent_mcp_digest':pin['mcp_digest'],'parent_manifest_digest':pin['manifest_digest'],'historical_scope_digest':digest(scope),'script_bridge_digest':digest(bridge),'r69_additive_observation_digest':digest(extension),'source_head':cfg['fixed_scope']['canonical_head'],'source_tree':cfg['fixed_scope']['canonical_tree'],'original_routes':parent['original_routes'],'empty_inventory_holds':parent['empty_inventory_holds'],'raw_theorems':newraw,'formal_observations':{x['name']:x for x in audit},'actual_computations':values,'candidate_manifest_sha256':file_hash(CONFIG),'formal_source_sha256':file_hash(FORMAL),'computation_source_sha256':file_hash(TESTS),'scoped_theorem_inventory':qualified,**failures,**inherited,**limits});v.save(out/RECORD,rec)
    d={'status':'R109_DIRECT_CONTEXT_CHECKPOINT','parent_direct_digest':pin['direct_digest'],'parent_mcp_digest':pin['mcp_digest'],'context_checkpoint_key':rec['key'],'audit_capsule_digest':digest(mf),'imported_replay_digest':digest(replay),'delta_source_sha256':file_hash(p),'new_theorem_names':names,'general_theorems':18,'actual_theorems':1,'actual_computations':values,'raw_theorem_digests':{n:digest(x) for n,x in newraw.items()},'parent_source_recompiled':False,'delta_compilation_count':1,'imported_complete_proofs':TOTAL_RAW,'empty_inventory_hold_count':5,'unobserved_module_count':695,'fresh_application':{'observations':rows,'mcp_source':source},'scoped_theorem_inventory':qualified,**failures,**inherited,**limits}
    need(digest(d)==origin['sandbox_direct']['direct_digest'] and d==load(first/'direct.json'),'reconstructed direct receipt mismatch')
    need(mf==origin['sandbox_direct']['manifest'],'reconstructed module manifest mismatch')
    v.save(out/'direct.json',d);print('KUUOS_R109_RECOVERED_DIRECT',json.dumps({'direct_digest':digest(d),'audits':TOTAL,'complete_proofs':TOTAL_RAW,'comparisons':values,'manifest':mf},sort_keys=True),flush=True);return d


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--phase',choices=('preflight','recover'),required=True)
    args=parser.parse_args()
    origin=pins()
    r2.config_check()
    if args.phase=='preflight':
        print('R109_R2_RECOVERY_STATIC_PINS_MATCH_ONLY',flush=True);return
    r2.activate()
    globals().update({name:getattr(r2,name) for name in (
        'r108','r81','r76','r63','v','root','load','digest','normalize','fields','cfg','pin','files','history','parents','boundary','checks','copy_file','copy_tree','compare_file','tree_equal','file_hash','FORMAL','TESTS','CONFIG','COMPUTE','VIEW_TEXT','SOURCE','CAP','MODULE','IMPORT_DIR','IMPORT_MODULE','TOTAL','TOTAL_RAW','PARENT','REPLAY','VIEW','MANIFEST','RECORD','scoped_inventory','historical_raw','installed_matches','module_files','failure_digests')})
    origin_api(origin)
    out=(root/IMPORT_DIR).resolve();first=(root/'first-recall').resolve()
    # Both origin artifacts are transported directly and verified. The R108
    # closure already embedded in both is compared; no third/fourth extraction.
    recovery={'schema':'kuuos.codeai.r109.r2.independent-recovery.v1','origin_evidence_sha256':EVIDENCE_SHA,'origin':origin['origin'],'archive_bytes_verified':{'sandbox':download_exact(origin['artifacts']['sandbox'],first),'partial_independent':download_exact(origin['artifacts']['partial_independent'],out)},'recovery_run_id':int(os.environ['GITHUB_RUN_ID']),'recovery_run_attempt':int(os.environ['GITHUB_RUN_ATTEMPT']),'recovery_head':os.environ['GITHUB_SHA'],'original_independent_before_observation_retained':False,'new_main_observations_scope':'recovery segment only','new_delta_compilations':0,'new_parent_compilations':0,'new_actual_mcp_calls':0,'new_comparison_executions':0,'new_import_only_replay_calls':1,'origin_independent_delta_compilations':1,'proof_authority':False,'action_authority':False}
    for name in (REPLAY,VIEW,MANIFEST,RECORD,'direct.json','mcp.json','independent.json','main-observations.json','r109-r2-recovery.json'):
        need(not (out/name).exists(),'unexpected existing post-failure output '+name)
    ef=out/'r109-r2-infrastructure-failure';ef.mkdir();copy_file(EVIDENCE,ef/'evidence.json')
    d=resume(out,first,origin,recovery)
    # Unmodified R2 independent verifier: full proof/type/receipt/byte equality.
    r2.independent(d,first,out)
    result=load(out/'independent.json')
    need(result['status']=='R109_INDEPENDENT_CONTEXT_CHECKPOINT_GREEN' and result['direct_digest']==origin['sandbox_direct']['direct_digest'] and result['mcp_digest']==origin['sandbox_mcp']['mcp_digest'],'independent recovered binding')
    recovery.update({'status':'R109_R2_INDEPENDENT_RESUMED_GREEN','independent_receipt_sha256':stream_hash(out/'independent.json'),'direct_digest':result['direct_digest'],'mcp_digest':result['mcp_digest'],'imported_replay_digest':d['imported_replay_digest'],'independent_olean':module_files(out/CAP),'audits':818,'complete_proofs':719,'new_mcp_receipts_reused':19,'historical_mcp_receipts_reused':799,'comparisons_reused':16,'origin_workflow_still_failed':True,'combined_origin_and_recovery_required':True})
    v.save(out/'r109-r2-recovery.json',recovery)
    print('KUUOS_R109_R2_RECOVERY_GREEN',json.dumps(recovery,sort_keys=True),flush=True)

if __name__=='__main__':main()

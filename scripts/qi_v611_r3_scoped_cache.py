#!/usr/bin/env python3
"""Sandbox-only authenticated dependency-closure cache transport.

Never certify the current project or bypass the non-additive full-scope gate.
Use Lean's pinned import parser to identify the exact transitive project inputs.
Only modules with identical complete source dependency closure AND an actually present
transitive artifact inventory may inherit
their artifact families from an authenticated historical canonical archive.
Lake and direct/MCP audits still run on the current canonical checkout.
"""
import argparse
import json
import hashlib
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

BASE='ab59f97213be5802aa36e1788f1c4ec243b1620b'
TREE='a14bb2a2a93d8e14e067a5b7e1022e467cffef96'
ANCHOR='64c719cc1d46dd58d87593885c521c062b9ad1dc'
ANCHOR_RUN=46809059690
ANCHOR_ART=15580556474
ANCHOR_DIGEST='0df735d0cd7c15ad1219f4f8d2d6aec6a2c34eef1d689d4037375cf8a9a4fe54'
ANCHOR_SIZE=940850804
ROOTS=['KUOS.Architecture.QiC60SharedEdgeHigherTransportV6_10','Kuu.F112.PolygonNativeF40FunctorComparison']
EXPECTED_DELTA={
 'formal/KUOS/Architecture/QiC60FacewiseHigherAssemblyV6_9.lean':'A',
 'formal/KUOS/Architecture/QiC60GenuineIncidenceCoreV6_8.lean':'A',
 'formal/KUOS/Architecture/QiC60SharedEdgeHigherTransportV6_10.lean':'A',
 'formal/KUOS/PlanOS/SubsequentCycleCandidateSelectionAuthorizationGrantV0_71.lean':'M',
 'tests/test_public_root_restoration.py':'M'}
PARSER=r'''import Lean
open Lean
set_option warningAsError true

partial def qiV611Visit (root : System.FilePath) (todo seen : List String) : IO Unit := do
  match todo with
  | [] => pure ()
  | m :: rest =>
    if seen.contains m then qiV611Visit root rest seen
    else
      let f := root / (m.replace "." "/" ++ ".lean")
      if ← f.pathExists then
        let (deps, _, msgs) ← Lean.Elab.parseImports (← IO.FS.readFile f) (some f.toString)
        if msgs.hasErrors then throw (IO.userError ("import parser failed: " ++ m))
        let ns := deps.toList.map (fun d => d.module.toString)
        IO.println (String.intercalate "\t" ("P" :: m :: ns))
        qiV611Visit root (ns ++ rest) (m :: seen)
      else
        IO.println ("X\t" ++ m)
        qiV611Visit root rest (m :: seen)

def main (args : List String) : IO Unit := do
  match args with
  | root :: roots => qiV611Visit (System.FilePath.mk root) roots []
  | _ => throw (IO.userError "missing root")
'''
def need(ok,why):
    if not ok: raise RuntimeError(why)

def save(path,obj):
    with path.open('x') as f: json.dump(obj,f,sort_keys=True,indent=2)

def file_sha(p):
    with p.open('rb') as f: return hashlib.file_digest(f,'sha256').hexdigest()

def blob(p):
    b=p.read_bytes()
    return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--root',required=True,type=Path)
    ap.add_argument('--out',required=True,type=Path)
    a=ap.parse_args()
    root,out=a.root.resolve(),a.out.resolve()
    need(not out.is_relative_to(root),'EVIDENCE_OUTSIDE_ROOT')
    sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as cache
    from scripts import ci_verified_pr_lineage_overlay_v1 as lineage
    def git(*args,cwd=root):
        return subprocess.check_output(['git',*args],cwd=cwd)
    need(git('rev-parse','HEAD').decode().strip()==BASE and git('rev-parse','HEAD^{tree}').decode().strip()==TREE,'CANONICAL_DRIFT')
    need(git('rev-parse',ANCHOR+'^{commit}').decode().strip()==ANCHOR,'ANCHOR_MISSING')
    subprocess.run(['git','merge-base','--is-ancestor',ANCHOR,BASE],cwd=root,check=True)
    before=lineage.scope_at(root,ANCHOR)
    current=cache.local_scope(root,BASE)
    need({k:v for k,v in before['entries'].items() if k!='formal'}=={k:v for k,v in current['entries'].items() if k!='formal'},'CONFIG_OR_VERIFIER_DRIFT')
    rows=git('diff','--name-status','--no-renames',ANCHOR,BASE,'--').decode().splitlines()
    delta={x.split('\t')[1]:x.split('\t')[0] for x in rows if len(x.split('\t'))==2}
    need(len(rows)==len(delta) and delta==EXPECTED_DELTA,'EXACT_HISTORICAL_DELTA')
    # Bind the complete package pin inventory and actual worktree identity.
    manifest=json.loads((root/'lake-manifest.json').read_text())
    packages={}
    for p in manifest['packages']:
        d=root/'.lake/packages'/p['name']
        need(p['type']=='git' and d.is_dir() and git('rev-parse','HEAD',cwd=d).decode().strip()==p['rev'],'PACKAGE_PIN:'+p['name'])
        subprocess.run(['git','diff','--exit-code','HEAD','--'],cwd=d,check=True)
        packages[p['name']]=p['rev']
    need(packages['mathlib']=='5450b53e5ddc75d46418fabb605edbf36bd0beb6','MATHLIB_PIN')
    def tree_inventory(commit):
        data={}
        for row in git('ls-tree','-r','-z',commit,'--','formal').split(b'\0'):
            if not row: continue
            meta,path=row.split(b'\t',1)
            mode,kind,oid=meta.decode().split()
            path=path.decode()
            if not path.endswith('.lean'):continue
            need(mode=='100644' and kind=='blob' and path not in data,'SOURCE_TREE_ENTRY:'+path)
            data[path]=oid
        return data
    anchor_sources=tree_inventory(ANCHOR)
    current_sources=tree_inventory(BASE)
    helper=out/'ParseImports.lean'
    helper.write_text(PARSER)
    proc=subprocess.run(['lake','env','lean','--run',str(helper),str(root/'formal'),*ROOTS,'Mathlib.CategoryTheory.PathCategory.Basic'],cwd=root,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    (out/'dependency-parser.log').write_text(proc.stdout)
    need(proc.returncode==0,'LEAN_IMPORT_PARSER')
    graph={}
    external=set()
    name_re=re.compile(r'[A-Za-z_][A-Za-z0-9_]*(?:\.[A-Za-z_][A-Za-z0-9_]*)*')
    for l in proc.stdout.splitlines():
        f=l.split('\t')
        need(len(f)>=2 and f[0] in ('P','X') and all(name_re.fullmatch(n) for n in f[1:]),'PARSER_RECORD:'+l)
        m=f[1]
        need(m not in graph and m not in external,'DUPLICATE_MODULE:'+m)
        if f[0]=='P':graph[m]=f[2:]
        else:
            need(len(f)==2,'EXTERNAL_RECORD')
            external.add(m)
    need(set(ROOTS)<=set(graph) and all(d in graph or d in external for ds in graph.values() for d in ds),'CLOSURE_INCOMPLETE')
    def source(m):return 'formal/'+m.replace('.','/')+'.lean'
    for m in graph:
        p=source(m)
        need(p in current_sources and blob(root/p)==current_sources[p],'SOURCE_IDENTITY:'+m)
    # External imports must resolve in the pinned toolchain or pinned packages,
    # not in an old project build or a different local root.
    lean_path=subprocess.check_output(['lake','env','printenv','LEAN_PATH'],cwd=root,text=True).strip()
    sysroot=Path(subprocess.check_output(['lean','--print-prefix'],cwd=root,text=True).strip()).resolve()
    search=[Path(x).resolve() for x in lean_path.split(os.pathsep) if x]+[sysroot/'lib/lean']
    permitted=[sysroot/'lib/lean']+[(root/'.lake/packages'/p).resolve() for p in packages]
    external_paths={}
    for m in sorted(external):
        rel=m.replace('.','/')+'.olean'
        need(source(m) not in current_sources and not (root/'lean'/(m.replace('.','/')+'.lean')).exists(),'UNCLASSIFIED_PROJECT_IMPORT:'+m)
        path=next((d/rel for d in search if (d/rel).is_file()),None)
        need(path is not None and any(path.resolve().is_relative_to(d) for d in permitted),'EXTERNAL_RESOLUTION:'+m)
        external_paths[m]=str(path.resolve())
    good={}
    visiting=set()
    def reusable(m):
        if m in external:return True
        if m in good:return good[m]
        need(m not in visiting,'IMPORT_CYCLE:'+m)
        visiting.add(m)
        p=source(m)
        dep_ok=[reusable(d) for d in graph[m]]
        good[m]=anchor_sources.get(p)==current_sources[p] and all(dep_ok)
        visiting.remove(m)
        return good[m]
    for m in graph:reusable(m)
    reuse=sorted(m for m,ok in good.items() if ok)
    rebuild=sorted(m for m,ok in good.items() if not ok)
    need(reuse and ROOTS[0] in rebuild,'EXPECTED_NEW_PARENT')
    # No global cache eligibility is granted by the following transfer.
    scope=cache.remote_scope(cache.api,ANCHOR)
    need(scope==before,'ANCHOR_SCOPE')
    workflow=cache.api('actions/workflows/lean-certified-project-cache-v1.yml')
    artifact=cache.api('actions/artifacts/'+str(ANCHOR_ART))
    ev=cache.admit_artifact(cache.api,artifact,scope,ANCHOR,workflow['id'])
    need(ev['artifact_id']==ANCHOR_ART and ev['artifact_digest']==ANCHOR_DIGEST and ev['artifact_size']==ANCHOR_SIZE and ev['source_head']==ANCHOR and ev['run_id']==ANCHOR_RUN,'ANCHOR_ARTIFACT')
    receipt={'status':'QI_V611_R3_SCOPED_CACHE_INPUTS','anchor':ANCHOR,'canonical_head':BASE,'canonical_tree':TREE,'historical_delta':delta,'project_graph':graph,'external_paths':external_paths,'package_pins':packages,'reusable':reuse,'rebuild':rebuild,'source_blobs':{m:current_sources[source(m)] for m in sorted(graph)},'anchor_evidence':ev,'proof_authority':False,'ci_authority':False,'full_scope_cache':False}
    save(out/'closure-plan.json',receipt)
    print('QI_V611_SCOPED_CLOSURE',len(graph),len(reuse),len(rebuild),flush=True)
    with tempfile.TemporaryDirectory(prefix='qi-v611-scoped-cache-',dir=root/'.lake') as td:
        tmp=Path(td)
        cache.download_zip(ev,tmp/'archive.zip')
        cache.unpack_zip(tmp/'archive.zip',tmp/'payload')
        cache.verify_payload(tmp/'payload',tmp/'verified',scope,ev)
        # Source identity is necessary but does not establish artifact availability.
        # Observe every candidate artifact first, then close the missing set upward.
        source_eligible=set(reuse)
        missing={}
        for m in sorted(source_eligible):
            rel=Path(*m.split('.'))
            ole=tmp/'verified/lib/lean'/rel.with_suffix('.olean')
            if not ole.is_file():
                missing[m]='MISSING_OLEAN'
        available={}
        def available_closure(m):
            if m in external:return True
            if m in available:return available[m]
            dep_ok=[available_closure(d) for d in graph[m]]
            available[m]=m in source_eligible and m not in missing and all(dep_ok)
            return available[m]
        for m in graph:available_closure(m)
        reuse=sorted(m for m,ok in available.items() if ok)
        rebuild=sorted(m for m,ok in available.items() if not ok)
        blocked=sorted(source_eligible-set(reuse)-set(missing))
        need(reuse and ROOTS[0] in rebuild,'EXPECTED_NEW_PARENT')
        need(len(reuse)+len(rebuild)==len(graph) and not (set(reuse)&set(rebuild)),'ACTUAL_PARTITION')
        availability={'status':'QI_V611_R3_ARTIFACT_AVAILABILITY','source_eligible_count':len(source_eligible),'source_ineligible_count':len(graph)-len(source_eligible),'missing_artifact_modules':missing,'blocked_by_missing_dependency':blocked,'reusable':reuse,'rebuild':rebuild,'proof_authority':False,'ci_authority':False}
        save(out/'artifact-availability.json',availability)
        print('QI_V611_R3_ACTUAL_CACHE_PARTITION',len(graph),len(reuse),len(rebuild),'missing',len(missing),'blocked',len(blocked),flush=True)
        stage=tmp/'partial'
        stage.mkdir()
        copied={}
        for m in reuse:
            rel=Path(*m.split('.'))
            ole=tmp/'verified/lib/lean'/rel.with_suffix('.olean')
            need(ole.is_file(),'MISSING_CERTIFIED_MODULE:'+m)
            for pre in ('lib/lean','ir'):
                stem=tmp/'verified'/pre/rel
                for f in sorted(stem.parent.glob(stem.name+'.*')):
                    need(f.is_file() and not f.is_symlink(),'INVALID_ARTIFACT:'+str(f))
                    rp=f.relative_to(tmp/'verified')
                    dst=stage/rp
                    dst.parent.mkdir(parents=True,exist_ok=True)
                    need(not dst.exists(),'DUPLICATE_ARTIFACT:'+str(rp))
                    digest=file_sha(f)
                    f.rename(dst)
                    need(file_sha(dst)==digest,'CACHE_COPY_DRIFT:'+str(rp))
                    copied[str(rp)]=digest
        need(all((stage/'lib/lean'/Path(*m.split('.')).with_suffix('.olean')).is_file() for m in reuse),'MISSING_SCOPED_OLEAN')
        need(not (stage/cache.SENTINEL).exists() or 'KuuOSFormal' in reuse,'UNEXPECTED_PUBLIC_ROOT')
        target=root/'.lake/build'
        need(not target.is_symlink(),'UNSAFE_BUILD_DESTINATION')
        old=tmp/'old-unverified-build'
        if target.exists(): target.rename(old)
        try: stage.rename(target)
        except BaseException:
            if old.exists():old.rename(target)
            raise
    need(cache.local_scope(root,BASE)==current,'FINAL_SCOPE_DRIFT')
    for m in graph:
        need(blob(root/source(m))==current_sources[source(m)],'FINAL_SOURCE_DRIFT:'+m)
    result={'status':'QI_V611_R3_SCOPED_CACHE_RESTORED','closure_plan_sha256':file_sha(out/'closure-plan.json'),'artifact_availability_sha256':file_sha(out/'artifact-availability.json'),'source_eligible_modules':len(source_eligible),'missing_artifact_modules':missing,'blocked_by_missing_dependency':blocked,'anchor':ANCHOR,'canonical_head':BASE,'canonical_tree':TREE,'project_modules':len(graph),'reused_modules':len(reuse),'rebuild_modules':rebuild,'artifact_inventory':copied,'proof_authority':False,'ci_authority':False,'full_scope_cache':False,'fresh_lake_parent_audit_required':True}
    save(out/'scoped-cache.json',result)
    print('QI_V611_R3_SCOPED_CACHE_RESTORED',len(reuse),len(rebuild),flush=True)

if __name__=='__main__':main()

#!/usr/bin/env python3
"""Exact R1 failure and single localized map_comp repair audit.
No declaration statement, assumption, or quotient relation change.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,json,subprocess,sys,zipfile,re
from pathlib import Path
PARENT="de00260718cdda4485600a4c67eb443bae4585cd"
OLD_PATH="research/qi/v687-r1/genuine-higher-hom-pasting-candidate.lean.txt"
NEW_PATH="research/qi/v687-r2/genuine-higher-hom-pasting-candidate.lean.txt"
OLD="  map_comp u v := by\n    apply selectedV685Hom_ext\n    intro e\n    exact (selectedV676Bifunctor\n      (F.obj (selectedV664Project.obj e) q).term\n      (G.obj (selectedV664Project.obj e) q).term\n      (H.obj (selectedV664Project.obj e) q).term).map_comp\n        ⟨u.1.app e, u.2.app e⟩ ⟨v.1.app e, v.2.app e⟩"
REPAIR="  map_comp {X Y Z} u v := by\n    apply selectedV685Hom_ext\n    intro e\n    exact (selectedV676Bifunctor\n      (F.obj (selectedV664Project.obj e) q).term\n      (G.obj (selectedV664Project.obj e) q).term\n      (H.obj (selectedV664Project.obj e) q).term).map_comp\n        (⟨u.1.app e, u.2.app e⟩ :\n          (selectedV685Object X.1 e, selectedV685Object X.2 e) ⟶\n            (selectedV685Object Y.1 e, selectedV685Object Y.2 e))\n        (⟨v.1.app e, v.2.app e⟩ :\n          (selectedV685Object Y.1 e, selectedV685Object Y.2 e) ⟶\n            (selectedV685Object Z.1 e, selectedV685Object Z.2 e))"
ZIP_SHA="f0be2e1dde0f27f5e013fed8aabb4f2044767c1b9519240b8b59e7b2e32dae07"
MAP="7faa41ed9ae8d73b73794ab4450a3fbaf6f00a5f6933a4be3f61e19ff987a079"
def need(c,s):
    if not c: raise RuntimeError("HOLD: "+s)
def sha(b): return hashlib.sha256(b).hexdigest()
def dig(o): return sha(json.dumps(o,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode())
def read(p): return json.loads(p.read_bytes())
def save(p,o):
    with p.open("x",encoding="utf-8") as f: json.dump(o,f,sort_keys=True,ensure_ascii=False,indent=2);f.write("\n")
def git(p,*args): return subprocess.check_output(["git","-C",str(p),*args],text=True).strip()
def main(h,a,out):
    need(git(h,"rev-parse","HEAD^")==PARENT,"R1 commit parent")
    run=read(a/"r1-run.json");jobs=read(a/"r1-jobs.json")["jobs"];art=read(a/"r1-artifact.json")
    need(run["id"]==49392515042 and run["head_sha"]==PARENT and run["run_attempt"]==1 and run["status"]=="completed" and run["conclusion"]=="failure","actual R1 run failure")
    need(len(jobs)==1,"original job inventory");j=jobs[0]
    need(j["id"]==152020249345 and j["runner_id"]==1000449766 and j["run_id"]==run["id"] and j["head_sha"]==PARENT and j["run_attempt"]==1 and j["conclusion"]=="failure","actual R1 job")
    steps={s["name"]:s["conclusion"] for s in j["steps"]}
    need(steps["Exact source recall and actual 90-theorem Lean MCP reobservation"]=="success" and steps["Evaluate actual new higher Hom paste and unit obstruction in Lean and MCP"]=="failure" and steps["Preserve actual source retrieval, raw type and MCP observations or HOLD"]=="success","actual R1 failure boundary")
    path=a/"r1.zip"
    with path.open("rb") as f: hsh=hashlib.file_digest(f,"sha256").hexdigest()
    need(art["id"]==16813195872 and art["workflow_run"]["id"]==run["id"] and art["workflow_run"]["head_sha"]==PARENT and not art["expired"] and art["size_in_bytes"]==path.stat().st_size==63362929 and art["digest"]=="sha256:"+ZIP_SHA and hsh==ZIP_SHA,"R1 ZIP")
    with zipfile.ZipFile(path) as z:
        ns=z.namelist();mm={}
        for n in ns:
            with z.open(n) as f:mm[n]=hashlib.file_digest(f,"sha256").hexdigest()
        need(len(ns)==len(mm)==517 and dig(mm)==MAP,"all R1 member CRC and SHA")
        source=z.read("qi-v687-output/candidate-source.lean")
        log=z.read("qi-v687-output/direct-lean.log")
        fail=z.read("qi-v687-output/failure.json")
        need(sha(source)=="32f0c9de59c86e9c6536140e51ab17778a9fcf3360bde426a390c5ca2b764f62" and source==(h/OLD_PATH).read_bytes(),"actual original source")
        need(git(h,"rev-parse",PARENT+":"+OLD_PATH)==git(h,"hash-object",OLD_PATH)=="be8f06a59093cdf4c5adfdd10bbfb4a0ef5624f7","preserved original source")
        need(sha(log)=="0f58848c1bfca4d8d594f9ce0348791493df93c5ab68fd2a9627848342c741e4" and sha(fail)=="40704028b2d82d3b6bd0f03b471122c46cd89f9f372581e2a38f55ac90401a21","exact failed raw evidence")
        text=log.decode()
        need(len(re.findall(r"(?m)^.*: error:",text))==1 and "Application type mismatch" in text and "v.2.app e" in text and re.search(r"selectedV687Compose' depends on axioms: \[[^\]]*sorryAx",text),"localized failed map_comp")
        need(json.loads(fail)["obstruction"]=="RuntimeError('HOLD: actual direct Lean candidate')" and json.loads(fail)["status"]=="HOLD","original failure retained")
        pr=json.loads(z.read("qi-v686-reobserve/reobservation-receipt.json"))
        need(pr["receipt_digest"]==dig({k:v for k,v in pr.items() if k!="receipt_digest"})=="8d91754de607eb3bc7dfd6497ff5fac497cc06de0e917c18bbe7ca6d3728e5ae" and pr["direct_count"]==pr["real_mcp_count"]==90,"fixed successful parent 90 reobservation")
        need(z.read("qi-v686-reobserve/selected-inputs-after.json")==z.read("qi-v687-output/selected-inputs-before.json"),"original selected input binding")
        (out/"r1-original-direct-lean.log").write_bytes(log)
        (out/"r1-original-failure.json").write_bytes(fail)
    corrected=(h/NEW_PATH).read_bytes()
    need(source.decode().count(OLD)==1 and source.decode().replace(OLD,REPAIR).encode()==corrected,"exact one proof clause replacement")
    need(corrected.decode().replace(REPAIR,OLD).encode()==source,"reversible source proof repair")
    result={"status":"R1_FAILURE_REOBSERVED_EXACT_ONE_PROOF_REPAIR","r1_run":49392515042,"r1_job":152020249345,"r1_runner":1000449766,"r1_artifact":16813195872,"r1_zip_sha256":ZIP_SHA,"member_count":517,"member_map_digest":MAP,"r1_source_sha256":sha(source),"r2_source_sha256":sha(corrected),"r1_error_count":1,"r1_ci_success":False,"r1_error_tainted_declaration":"selectedV687Compose","localized_proof_repairs":1,"statement_changes":0,"original_raw_evidence_preserved":True,"proof_authority":False,"independent_ci":False}
    result["receipt_digest"]=dig(result);save(out/"r1-failure-reassessment.json",result)
if __name__=="__main__":
    h,a,out=map(lambda p:Path(p).resolve(),sys.argv[1:4])
    try:main(h,a,out)
    except Exception as exc:save(out/"r1-audit-failure.json",{"status":"HOLD","obstruction":repr(exc),"proof_authority":False});raise

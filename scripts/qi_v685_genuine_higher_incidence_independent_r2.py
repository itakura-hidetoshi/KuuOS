#!/usr/bin/env python3
"""Independent replay of the exact accepted v6.85 R2 source and its prior failure.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import datetime,hashlib,importlib.util,json,os,subprocess,sys,zipfile
from pathlib import Path
T=Path(os.environ["RUNNER_TEMP"]);I=T/"qi-v685-independent-inputs";OUT=T/"qi-v685-sandbox";SYN=T/"qi-v685-actual-synthesis"
BASE="699921d822f298cb7c7b6a7925963d4df2da4d04";TREE="0f5fb44102f6ed4df85e562731b8658907be680a";PARENT="6a6592921df704090f0abe1ab6e7b5aee4c0d450"
RECORDS="23a70345fbdf1aed9edffb13f63eb5caeb0b4249"
CANDIDATE="9cd947bc553a0caa68c189b55ccf8bd8249e7db0ee989888947655efc295d1ad"
SOURCE="1fbd3bb86263a65aab4f295689cc1bebff99867e848851aadd2c2f99321af7cf"
AX=["Classical.choice","Quot.sound","propext"]
PINS={"sandbox":(16744207590,1171595,"d80ebc4e785167e6874a692740f77fda5d56d84c3fc54206e1831ed89240803e",68,"b5a0e04eeb0ad63a39de48af6ac4c142e613ee10800e47944591454eda991508"),"synthesis":(16742183815,426952,"76d4fc1a8537cf7f3550199aff2818ed01f38ec67e00b71f0f75c53f544e199a",27,"aaf505e9e39fbed3838e90819a7be2b9e96ed0a755e82ccaaec0c239e5ff81f3")}
def need(ok,why):
    if not ok:raise ValueError("HOLD: "+why)
def h(b):return hashlib.sha256(b).hexdigest()
def d(o):return h(json.dumps(o,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode())
def read(p):return json.loads(Path(p).read_bytes())
def save(p,o):
    with Path(p).open("x",encoding="utf-8") as f:json.dump(o,f,sort_keys=True,ensure_ascii=False,indent=2);f.write("\n")
def git(root,*a):return subprocess.check_output(["git","-C",str(root),*a],text=True).strip()
def archive(label):
    aid,size,sha,count,mmhash=PINS[label];p=I/(label+".zip");a=read(I/(label+"-artifact.json"))
    need(a["id"]==aid and a["workflow_run"]["id"]==49271301883 and a["workflow_run"]["head_sha"]==PARENT and a["digest"]=="sha256:"+sha and a["size_in_bytes"]==size and not a["expired"],"artifact "+label)
    need(p.stat().st_size==size and h(p.read_bytes())==sha,"ZIP "+label)
    z=zipfile.ZipFile(p);ns=z.namelist();need(len(ns)==len(set(ns))==count and z.testzip() is None,"CRC "+label)
    mm={n:h(z.read(n)) for n in ns};need(d(mm)==mmhash,"member map "+label)
    return z,mm
def exact_root(root,harness,records):
    need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE and git(records,"rev-parse","HEAD")==RECORDS,"fixed root and reviewed material")
    need(git(harness,"rev-parse","HEAD")==os.environ["GITHUB_SHA"] and git(harness,"rev-parse","HEAD^")==PARENT,"fixed R2 parent")
    for f,b in [("submission_r2.py","49351e81e73d992bb201a9f7f0484f524d01c388"),("sandbox_r1.py","e25a989c18f3abbaf3b7edde9a5e2a2fb3a88936"),("recover_and_evaluate_r2.py","984cf67d93e6ab850f9221b1e330f0954d6bb536")]:
        need(git(harness,"hash-object","scripts/qi_v685_genuine_higher_incidence_"+f)==b,"exact evaluator "+f)
def prepare(root,harness,records):
    exact_root(root,harness,records)
    r=read(I/"r2-run.json");old=read(I/"r2-jobs.json")["jobs"];new=read(I/"independent-jobs.json")["jobs"]
    need(r["id"]==49271301883 and r["head_sha"]==PARENT and r["status"]=="completed" and r["conclusion"]=="success" and r["run_attempt"]==1,"original R2 run")
    by={j["id"]:j for j in old};need(set(by)=={151589966722,151591076870} and all(j["conclusion"]=="success" and j["head_sha"]==PARENT for j in old),"actual original jobs")
    need(len(new)==1 and new[0]["name"]=="independent" and new[0]["head_sha"]==os.environ["GITHUB_SHA"] and new[0]["run_id"]==int(os.environ["GITHUB_RUN_ID"]),"actual replay job")
    a=by[151591076870];b=new[0]
    need(a["runner_id"] and b["runner_id"] and a["runner_id"]!=b["runner_id"] and a["runner_name"]!=b["runner_name"] and b["started_at"]>a["completed_at"],"actual distinct runners and temporal order")
    save(OUT/"independent-runner-binding.json",{"original_run":r["id"],"original_job":a["id"],"original_runner":a["runner_id"],"original_runner_name":a["runner_name"],"original_completed_at":a["completed_at"],"independent_run":b["run_id"],"independent_job":b["id"],"independent_runner":b["runner_id"],"independent_runner_name":b["runner_name"],"independent_started_at":b["started_at"],"distinct_actual_runner":True})
    with archive("sandbox")[0] as z,archive("synthesis")[0] as p:
        J=lambda n:json.loads(z.read(n))
        need(all(z.read(("synthesis-" if n not in ("candidate-source.lean","candidate.patch") else "")+n)==p.read(n) for n in p.namelist()),"27 exact synthesis outputs")
        ac=J("acceptance-receipt.json");sr=J("sandbox-receipt.json");mc=J("mcp-result.json");dr=J("direct-result.json");fr=J("sandbox-final-local-receipt.json")
        need(ac["candidate_digest"]==sr["candidate_digest"]==fr["candidate_digest"]==CANDIDATE and ac["source_sha256"]==sr["source_sha256"]==SOURCE==h(z.read("candidate-source.lean")) and ac["patch_sha256"]==h(z.read("candidate.patch")) and sr["status"]=="SANDBOX_SUCCESS" and sr["direct_pass"] and sr["mcp_pass"] and sr["exact_axiom_agreement"] and fr["status"]=="V685_R2_LOCAL_SANDBOX_GREEN","actual accepted R2")
        need(len(sr["axioms"])==45 and all(v==AX for v in sr["axioms"].values()) and sr["axioms"]==mc["axioms"]==dr["axioms"] and len(mc["theorems"])==14 and all(v==AX for v in mc["theorems"].values()),"R2 actual axiom evidence")
        need(z.read("certified-inputs-after-recovery.json")==z.read("certified-inputs-after-observation.json") and z.read("certified-additional-inputs-before.json")==z.read("certified-additional-inputs-after.json"),"R2 dependency stability")
        save(OUT/"original-archive-audit.json",{"sandbox_member_sha256":{n:h(z.read(n)) for n in z.namelist()},"synthesis_member_sha256":{n:h(p.read(n)) for n in p.namelist()},"exact_synthesis_count":27,"all_crc_members":95,"candidate_digest":CANDIDATE,"source_sha256":SOURCE})
        # Re-execute the exact R2 R1-failure verifier on the separately acquired original archives.
        spec=importlib.util.spec_from_file_location("v685_r2_submission",harness/"scripts/qi_v685_genuine_higher_incidence_submission_r2.py")
        mod=importlib.util.module_from_spec(spec);spec.loader.exec_module(mod)
        audit=OUT/"r1-replay";audit.mkdir();mod.IN=I;mod.SYN=audit
        mod.reobserve_r1(records)
        for f in audit.iterdir():
            need(f.is_file() and f.read_bytes()==p.read(f.name),"R1 replay bytes "+f.name)
        save(OUT/"r1-independent-reassessment.json",{"exact_outputs":sorted(f.name for f in audit.iterdir()),"prior_failure_reobserved":True})
        SYN.mkdir()
        for n in p.namelist():
            need(Path(n).name==n,"flat pinned member")
            (SYN/n).write_bytes(p.read(n))
        # Unchanged accepted-candidate verification; never regenerate.
        mod.SYN=SYN;mod.OUT=OUT
        mod.accept(root,records)
        need((OUT/"acceptance-receipt.json").read_bytes()==z.read("acceptance-receipt.json"),"exact acceptance receipt")
def compare(root,harness,records):
    exact_root(root,harness,records)
    with archive("sandbox")[0] as z:
        J=lambda n:json.loads(z.read(n));N=lambda n:read(OUT/n)
        sr=N("sandbox-receipt.json");fr=N("sandbox-final-local-receipt.json")
        need(sr["status"]=="SANDBOX_SUCCESS" and sr["mcp_pass"] and sr["direct_pass"] and sr["exact_axiom_agreement"] and fr["status"]=="V685_R2_LOCAL_SANDBOX_GREEN" and sr["candidate_digest"]==CANDIDATE and sr["source_sha256"]==SOURCE,"fresh actual replay")
        exact=["candidate-source.lean","candidate.patch","acceptance-receipt.json","declaration-inventory.json","certified-inputs-after-recovery.json","certified-inputs-after-observation.json","certified-additional-inputs-before.json","certified-additional-inputs-after.json","locked-dependencies.json","patch-apply-receipt.json","patch-post-receipt.json","sandbox-receipt.json","sandbox-final-local-receipt.json"]
        mm={}
        for n in exact:
            b=(OUT/n).read_bytes();need(b==z.read(n),"exact stable member "+n);mm[n]=h(b)
        mc=N("mcp-result.json");dr=N("direct-result.json")
        need(mc["axioms"]==dr["axioms"]==sr["axioms"]==J("sandbox-receipt.json")["axioms"] and len(sr["axioms"])==45 and all(v==AX for v in sr["axioms"].values()),"45 exact axiom sets")
        need(mc["theorems"]==J("mcp-result.json")["theorems"] and len(mc["theorems"])==14 and all(v==AX for v in mc["theorems"].values()),"14 individual theorem axioms")
        need(mc["coverage"]==J("mcp-result.json")["coverage"] and mc["passed"] and dr["passed"] and not mc["errors"] and not any(dr["issues"].values()),"direct/MCP completeness")
        # Raw diagnostics are saved from both runs. Compare their normalized content,
        # not runtime seconds or the platform-specific compiled leaf bytes.
        def structured(v):
            r=v["result"];need(r["isError"] is False,"actual MCP result");s=r["structuredContent"]
            if set(s)=={"result"}:s=s["result"]
            return s
        f=structured(N("mcp-full.json"));o=structured(J("mcp-full.json"))
        def norm(items):return sorted((x["line"],x["column"],x["severity"],x["message"]) for x in items)
        need(len(f["items"])==len(o["items"])==45 and norm(f["items"])==norm(o["items"]),"45 raw diagnostic records")
        for n in mc["theorems"]:
            name="mcp-"+n+".json";need(structured(N(name))==structured(J(name)),"actual individual result "+n)
        need(N("dependency-recovery-r2.json")["overwrites"]==0 and N("dependency-recovery-r2.json")["rebuilds_invoked"]==0,"absent-only recovery")
        rb=N("independent-runner-binding.json");leaf=(OUT/"candidate.olean").read_bytes();need(bool(leaf),"fresh independent leaf")
        out={"status":"QI_V685_R2_INDEPENDENT_GREEN","source_head":BASE,"source_tree":TREE,"candidate_digest":CANDIDATE,"source_sha256":SOURCE,"original_sandbox_artifact":16744207590,"original_synthesis_artifact":16742183815,"runner_binding":rb,"original_zip_members":95,"original_synthesis_exact":27,"stable_replay_members":mm,"all_axiom_declarations":45,"individual_theorems":14,"axiom_digest":d(sr["axioms"]),"raw_diagnostics_equal":True,"candidate_changed":False,"provider_regenerated":False,"r1_failure_reobserved":True,"original_leaf_sha256":h(z.read("candidate.olean")),"independent_leaf_sha256":h(leaf),"leaf_bytes":len(leaf),"leaf_byte_equal":leaf==z.read("candidate.olean"),"independent_ci":True,"proof_authority":False,"merge_authority":False,"global_strict_three_category_constructed":False,"hyperdescent_proved":False}
        out["receipt_digest"]=d(out);save(OUT/"independent-comparison-receipt.json",out);print(json.dumps(out,sort_keys=True),flush=True)
if __name__=="__main__":
    mode=sys.argv[1]
    try:
        args=[Path(x).resolve() for x in sys.argv[2:5]]
        if mode=="prepare":prepare(*args)
        elif mode=="compare":compare(*args)
        else:raise ValueError("invalid mode")
    except Exception as e:
        save(OUT/("independent-"+mode+"-failure.json"),{"status":"HOLD","obstruction":repr(e),"proof_authority":False});raise

#!/usr/bin/env python3
"""Independent re-execution on a distinct actual GitHub runner, exact accepted R3 bytes.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,json,os,re,subprocess,sys,zipfile
from pathlib import Path
BASE="d6ce707c07ccf580c707a6ee61e4d4de82386a1d"
TREE="45d894f3884a0d18a457765c053859018ec0a15f"
PARENT="63150a67be64274e010af467400edcca834552ab"
RUN=49208938995
SYNTH_JOB=151383816543
SYNTH_RUNNER=1000449599
SANDBOX_JOB=151386894843
SANDBOX_RUNNER=1000449601
C="1ac9958064bf1b3df90955501ad235fa2dafa8969472e54084b7bf9be9563926"
H="8b0b13b3cb670b7e1f15b6945c379838484390e90047c2afddf8fb4ce5f4de74"
B="41dbcf612229c1667b9a90cd031afc6400363eac"
P="272e509208aaed9eed8e7c57db40d63995932331fb54bf3bd625fe9ef32c0ca1"
SR="d29627150e65e88bf87e2c105766864ff98cd226a790f482c5f5afccd926ee15"
CR="deb20dcad87fbb56c8df417d8379a6105a37716752f796f9bd4c3079db48dec7"
REQ="a45236b0e1caf993b0ed7dab9d2c64ab2927bac9ceac60532ac758d1db6ce410"
F="formal/Kuu/F112/PolygonNativeC60DepthContextChargeV6_83.lean"
PINS={
 "synthesis":(16716341459,452468,"56560624ed8a9c0143abf33f9214d271b1accc5ae01e778473603ab297216a91",21,"8dec0968bad657b9e1092f2ec61fd3304785e8b6cd45a58d860bef22e254cd04"),
 "sandbox":(16716810957,583668,"1a622220517d13ee027a84471a2918269d347af12b346b02bfd9aca9170a2084",52,"799f4a6a8c9f8e50f100582de5105b916d9303db0d0d1fd2d779f96bd9b65899")}
SCRIPT_PINS={"scripts/qi_v683_depth_charge_r3_failure_audit.py":"5192dfe61286b941ccf45ea693ed9e9a5eb89e57","scripts/qi_v683_depth_charge_r3_accept.py":"9be3beeebd241cf49ff9a7548b7ed7a1d8151ee1","scripts/qi_v683_depth_charge_r3_apply.py":"6ea6e5003d42f8e76168b541e29b75f0c6e6be7d","scripts/qi_v683_depth_charge_sandbox_r3.py":"f70c07a603dc3f85d485b83b2b6188cba94c0c84"}
AX={"Classical.choice","Quot.sound","propext"}
T=Path(os.environ["RUNNER_TEMP"])
def need(ok,why):
    if not ok:raise ValueError("HOLD: "+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def dg(x):return sha(json.dumps(x,ensure_ascii=False,sort_keys=True,separators=(",",":")).encode())
def read(p):return json.loads(Path(p).read_bytes())
def save(p,x):
    with Path(p).open("x",encoding="utf-8") as f:json.dump(x,f,ensure_ascii=False,sort_keys=True,indent=2);f.write("\n")
def git(root,*args):return subprocess.check_output(["git","-C",str(root),*args],text=True).strip()
def archive(inp,label):
    aid,size,h,count,mm=PINS[label];a=read(inp/(label+"-artifact.json"));p=inp/(label+".zip")
    need(a["id"]==aid and a["workflow_run"]["id"]==RUN and a["workflow_run"]["head_sha"]==PARENT and a["size_in_bytes"]==size and a["digest"]=="sha256:"+h and not a["expired"] and p.stat().st_size==size and sha(p.read_bytes())==h,"exact ZIP "+label)
    z=zipfile.ZipFile(p);ns=z.namelist()
    need(len(ns)==len(set(ns))==count and z.testzip() is None and all(Path(n).name==n for n in ns),"CRC and flat paths "+label)
    actual={n:sha(z.read(n)) for n in ns};need(dg(actual)==mm,"all member map "+label)
    return z,actual
def identity(root,harness,inp):
    need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE,"canonical identity")
    need(git(harness,"rev-parse","HEAD")==os.environ["GITHUB_SHA"] and git(harness,"rev-parse","HEAD^")==PARENT,"independent parent")
    for p,h in SCRIPT_PINS.items():need(git(harness,"hash-object",p)==h,"unchanged evaluator "+p)
    need(read(inp/"main.json")["object"]["sha"]==BASE,"live main")
    r=read(inp/"run.json");jobs=read(inp/"jobs.json")["jobs"];by={j["id"]:j for j in jobs}
    need(r["id"]==RUN and r["head_sha"]==PARENT and r["status"]=="completed" and r["conclusion"]=="success" and r["run_attempt"]==1,"successful R3")
    need(set(by)=={SYNTH_JOB,SANDBOX_JOB},"R3 jobs")
    for job,runner in ((SYNTH_JOB,SYNTH_RUNNER),(SANDBOX_JOB,SANDBOX_RUNNER)):
        j=by[job];need(j["runner_id"]==runner and j["head_sha"]==PARENT and j["run_id"]==RUN and j["run_attempt"]==1 and j["status"]=="completed" and j["conclusion"]=="success" and all(s["conclusion"]=="success" for s in j["steps"]),"actual parent job "+str(job))
    now=read(inp/"independent-jobs.json")["jobs"];need(len(now)==1,"independent job inventory");j=now[0]
    need(j["run_id"]==int(os.environ["GITHUB_RUN_ID"])!=RUN and j["head_sha"]==os.environ["GITHUB_SHA"] and j["run_attempt"]==int(os.environ["GITHUB_RUN_ATTEMPT"])==1 and j["id"] not in by and isinstance(j["runner_id"],int) and j["runner_id"]>0 and j["runner_id"] not in (SYNTH_RUNNER,SANDBOX_RUNNER,1000449597),"separate actual runner")
    return j
def structured(raw):
    r=raw["result"];need(r["isError"] is False,"MCP error")
    x=r["structuredContent"];x=x["result"] if set(x)=={"result"} else x
    t=[q["text"] for q in r["content"] if q["type"]=="text"]
    need(len(t)==1 and json.loads(t[0])==x,"MCP structured/raw agreement");return x
def verify_proof(j,raw):
    s=j("sandbox-receipt.json");m=j("mcp-result.json");d=j("direct-result.json")
    need(s["status"]=="SANDBOX_SUCCESS" and s["candidate_digest"]==C and s["source_sha256"]==H and s["mcp_pass"] and s["direct_pass"] and s["exact_axiom_agreement"] and not s["proof_authority"],"proof receipt")
    need(d["returncode"]==0 and m["passed"] and d["passed"] and not m["errors"] and not m["blocked_individual"] and all(not v for v in d["issues"].values()) and all(not v for v in m["issues"].values()),"complete raw proof")
    axes=s["axioms"];need(len(axes)==12 and axes==m["axioms"]==d["axioms"] and all(set(a)<=AX for a in axes.values()),"standard axioms")
    inventory=j("declaration-inventory.json");names={x["name"] for x in inventory};thms={x["name"] for x in inventory if x["kind"]=="theorem"}
    need(len(inventory)==len(names)==12 and names==set(axes) and len(thms)==8 and set(m["theorems"])==thms,"declaration inventory")
    log=raw("direct-lean.log").decode();need(not re.search(r"(?:error|warning):",log),"direct diagnostics")
    pairs=re.findall(r"'Kuu\.F112\.Physical\.(\w+)' (?:does not depend on any axioms|depends on axioms: \[([^\]]*)\])",log)
    need(len(pairs)==12 and {n:sorted(x.strip() for x in a.split(",") if x.strip()) for n,a in pairs}==axes,"actual direct axiom text")
    full=structured(j("mcp-full.json"));need(full["success"] and not full["partial"] and not full["timed_out"] and full["failed_dependencies"]==[] and not any(x["severity"] in ("error","warning") for x in full["items"]),"actual full MCP")
    messages="\n".join(x["message"] for x in full["items"])
    pairs=re.findall(r"'Kuu\.F112\.Physical\.(\w+)' (?:does not depend on any axioms|depends on axioms: \[([^\]]*)\])",messages)
    need(len(pairs)==12 and {n:sorted(x.strip() for x in a.split(",") if x.strip()) for n,a in pairs}==axes,"actual MCP axiom text")
    for n in thms:
        v=structured(j("mcp-"+n+".json"));a=sorted(x if isinstance(x,str) else x["name"] for x in v["axioms"])
        need(v["warnings"]==[] and a==axes[n]==m["theorems"][n],"individual theorem "+n)
    need(j("mcp-init.json")["result"]["serverInfo"]["version"]=="0.30.0","MCP version")
    return axes,sorted(thms)
def main(mode,root,harness,inp,out):
    runner=identity(root,harness,inp)
    with archive(inp,"synthesis")[0] as s,archive(inp,"sandbox")[0] as z:
        sm={n:sha(s.read(n)) for n in s.namelist()};zm={n:sha(z.read(n)) for n in z.namelist()}
        need(all(s.read(n)==z.read("candidate.patch" if n=="candidate.patch" else "synthesis-"+n) for n in sm),"21 synthesis-to-Sandbox exact copies")
        rr=json.loads(z.read("r3-synthesis-reobservation.json"));need(rr["candidate_digest"]==C and rr["candidate_receipt_digest"]==CR and rr["synthesis_receipt_digest"]==SR and rr["request_digest"]==REQ and rr["source_sha256"]==H and rr["source_blob"]==B and rr["patch_sha256"]==P,"fixed accepted receipt")
        axes,thms=verify_proof(lambda n:json.loads(z.read(n)),z.read)
        if mode=="pre":
            need(not git(root,"status","--porcelain","--untracked-files=no"),"clean canonical")
            a=T/"qi-v683-actual-synthesis";a.mkdir()
            for n in s.namelist():(a/n).write_bytes(s.read(n))
            historical=T/"qi-v683-r3-r2-recheck";historical.mkdir()
            subprocess.run([sys.executable,str(harness/"scripts/qi_v683_depth_charge_r3_failure_audit.py"),str(inp),str(harness),str(historical)],check=True)
            need(all((historical/n).read_bytes()==s.read(n) for n in s.namelist() if n.startswith("r2-")),"nine reproduced historical repair members")
            subprocess.run([sys.executable,str(harness/"scripts/qi_v683_depth_charge_r3_accept.py"),str(a),str(out),str(harness)],check=True)
            need((out/"r3-synthesis-reobservation.json").read_bytes()==z.read("r3-synthesis-reobservation.json") and (out/"candidate-source.lean").read_bytes()==z.read("candidate-source.lean") and (out/"candidate.patch").read_bytes()==z.read("candidate.patch"),"exact retained candidate")
            files=json.loads(s.read("actual-provider-context.json"))["repository_files"];need(len(files)==118,"118 sources")
            for path,content in files.items():
                p=root/path;need(p.is_file() and not p.is_symlink() and p.resolve().is_relative_to(root.resolve()) and p.read_bytes()==content.encode("utf-8"),"exact provider source "+path)
            save(out/"independent-pre-audit.json",{"status":"PARENT_AND_CANDIDATE_VERIFIED","source_head":BASE,"source_tree":TREE,"candidate_digest":C,"parent_run":RUN,"parent_sandbox_runner":SANDBOX_RUNNER,"independent_runner":runner["runner_id"],"independent_job":runner["id"],"synthesis_members":sm,"sandbox_members":zm,"synthesis_copy_count":21,"historical_r2_reproduced":9,"provider_source_count":118,"proof_authority":False})
        else:
            pre=read(out/"independent-pre-audit.json");need(pre["independent_runner"]==runner["runner_id"] and pre["independent_job"]==runner["id"],"same independent execution")
            newaxes,newthms=verify_proof(lambda n:read(out/n),lambda n:(out/n).read_bytes())
            need(axes==newaxes and thms==newthms,"fresh twelve axiom sets and eight theorems match")
            exact_names=["candidate-source.lean","candidate.patch","r3-synthesis-reobservation.json","declaration-inventory.json","direct-lean.log","sandbox-receipt.json","locked-dependencies.json","ImportProbe.lean","no-recompute-import.log","patch-apply-receipt.json","patch-post-receipt.json"]
            exact_names += ["synthesis-"+n for n in sm if n!="candidate.patch"]
            exact={}
            for n in exact_names:
                b=(out/n).read_bytes();need(b==z.read(n),"exact output "+n);exact[n]=sha(b)
            mcp={}
            for n in ["mcp-full.json"]+["mcp-"+x+".json" for x in thms]:
                a=json.loads(z.read(n));b=read(out/n)
                # Axiom sets and raw full diagnostic coverage must match. RPC transport bytes
                # are retained separately; no equality of runner-specific timing is presumed.
                if n=="mcp-full.json":
                    need(structured(a)==structured(b),"exact structured full MCP")
                else:
                    x,y=structured(a),structured(b)
                    need(x["warnings"]==y["warnings"]==[] and sorted(x["axioms"])==sorted(y["axioms"]),"individual MCP agreement "+n)
                mcp[n]={"sandbox_raw_sha256":sha(z.read(n)),"independent_raw_sha256":sha((out/n).read_bytes()),"raw_bytes_equal":z.read(n)==(out/n).read_bytes()}
            leaf=(out/"candidate.olean").read_bytes();parent_leaf=z.read("candidate.olean");need(bool(leaf),"fresh compiled leaf")
            result={"status":"QI_V683_R3_INDEPENDENT_GREEN","source_head":BASE,"source_tree":TREE,"candidate_digest":C,"candidate_receipt_digest":CR,"synthesis_receipt_digest":SR,"request_digest":REQ,"source_sha256":H,"source_blob":B,"patch_sha256":P,"sandbox_run":RUN,"sandbox_job":SANDBOX_JOB,"sandbox_runner":SANDBOX_RUNNER,"independent_run":runner["run_id"],"independent_job":runner["id"],"independent_runner":runner["runner_id"],"independent_head":runner["head_sha"],"distinct_actual_runner":True,"declaration_count":12,"individual_theorem_count":8,"axioms":axes,"exact_member_count":len(exact),"exact_member_sha256":exact,"mcp_comparison":mcp,"leaf":{"size":len(leaf),"sha256":sha(leaf),"sandbox_sha256":sha(parent_leaf),"byte_equal":leaf==parent_leaf},"error_count":0,"warning_count":0,"sorryAx_count":0,"historical_r2_reassessed":True,"independent_ci":True,"canonical_modified":False,"merge_authority":False,"formal_merge":False,"proof_authority":False}
            result["receipt_digest"]=dg(result);save(out/"independent-receipt.json",result);print(json.dumps(result,sort_keys=True),flush=True)
if __name__=="__main__":
    mode=sys.argv[1];root,harness,inp,out=map(lambda p:Path(p).resolve(),sys.argv[2:6])
    try:main(mode,root,harness,inp,out)
    except Exception as e:
        save(out/("independent-"+mode+"-failure.json"),{"status":"HOLD","obstruction":repr(e),"independent_ci":False,"proof_authority":False});raise

#!/usr/bin/env python3
"""Qi v6.47 R3: unchanged R2 Lean candidate; restore exact archived parser.
Replay all R1 declarations on the unchanged original harness before repair.
Preserve exact archived failure, raw MCP, parent lineage and input bytes.
No independent R3 or merge authority.
"""
import hashlib, json, os, re, subprocess, sys, time, zipfile, io
from pathlib import Path

BASE="dce57c3ac431a4d6b27ebcad2e156bc770198515"
TREE="66ad849656591a8b396ddf22c6d30a584d8ba5da"
R1="db7d669c54be50458faaa26f24a37e97f97a69bb"
R1_TREE="264cbe426b3ebaa52e0b9ecbac47b8b6afe8ae35"
SOURCE="formal/KUOS/Architecture/QiC60SharedEdgeNonStrictHomCategoryEquivalenceV6_47.lean"
R1_BLOB="77663509744e4b9979e0bac24064ab3534ad5e3c"
R2_BLOB="bcc5c205e426b1a44132edca22e57a04e5e26f29"
R1_SHA="73aa7f766f8919a953dd3c801e7ca37b1121361fde2785e1e4f84c6fe7753851"
R2="a507443f66dc30bde6603f221a039a80f1d22d2a"
R2_RUN=47771594781
R2_JOB=146469096145
R2_ART={"artifact_id":16042925592,"artifact_size":5487462,"artifact_digest":"06091d6ce23d1575d586dfec9c1f294af32f9ac8089c054102ebce5bbe08f542"}
R2_SHA="499a33e89059dd6e60f597a5f8b8587fef24fe691f3c9118a3d8126142a49e47"
PARSER_SHA="e7a741a821e7afabe1ed890f3d2e76e1f101cd7d9fb96d4873eccd7f4bcd9222"
R1_RUN=47766296177
R1_JOB=146452124724
R1_ART={"artifact_id":16038350541,"artifact_size":5477782,"artifact_digest":"01a97bfc03350446776208eee022533c72720ad32b9aefb530060e4819f89ac3"}
NESTED={
"v645-independent-parent-compact.zip":(940725,"6399ce7560d8623088a4729719e0b355043a223b9765dff7359e7b3150d1cfbd",36),
"v646-independent-compact.zip":(1939058,"6991a08aaf08ec8be68eb1893494d5ceed3235f6f84080469306b5c5ea29725b",12),
"v646-independent-fresh.zip":(1934874,"d3caa7d81c11b40072f6e830a97deb9b35456957fee3b2e5a3f631ae3ec9883e",46)}
NS="KUOS.Architecture.QiC60SharedEdgeV647."
OLD="(G := (G.comp (selectedV627StrictProject s)).toPseudofunctor)"
NEW="(G := (G.comp (selectedV627StrictProject s).toPseudofunctor))"
FILES={SOURCE,"scripts/qi_v647_r3_sandbox.py",".github/workflows/qi-v647-r3-sandbox.yml"}
BLOCKED={"selectedV647SiteHomCategory","selectedV647Evaluation"}
AX={"Classical.choice","Quot.sound","propext"}

def need(ok,msg):
    if not ok: raise RuntimeError(msg)

def git(root,*args):
    return subprocess.check_output(["git",*args],cwd=root,text=True).strip()

def sha(raw): return hashlib.sha256(raw).hexdigest()
def blob(raw): return hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()
def read(p): return json.loads(p.read_bytes())
def save(p,x): p.write_text(json.dumps(x,sort_keys=True,ensure_ascii=False)+"\n")

def structured(raw):
    v=json.loads(raw)["result"]
    need(v["isError"] is False,"MCP_ERROR")
    s=v["structuredContent"]
    if set(s)=={"result"}: s=s["result"]
    t=[x["text"] for x in v["content"] if x["type"]=="text"]
    need(len(t)==1 and s==json.loads(t[0]),"MCP_REPRESENTATION")
    return s

def validate_failed(get,raw):
    j=lambda n:json.loads(get(n))
    sb=j("sandbox.json");dr=sb["direct"];mc=sb["mcp"]
    need(sb["status"]=="HOLD" and sb["canonical_head"]==BASE and sb["canonical_tree"]==TREE and sb["validation_head"]==R1 and sb["validation_tree"]==R1_TREE and sb["source_blob"]==R1_BLOB and sb["source_sha256"]==R1_SHA and sb["source_line_count"]==247 and sb["declaration_count"]==17 and sb["theorem_count"]==5,"R1_RECEIPT")
    need(get("candidate-source.lean")==raw and sha(raw)==R1_SHA and blob(raw)==R1_BLOB,"R1_SOURCE")
    need(dr==j("module/direct.json") and mc==j("module/mcp.json") and dr["exit_code"]==1 and dr["passed"] is False and dr["olean_sha256"] is None and set(dr["missing"])==BLOCKED and set(dr["issues"])=={n+":AXIOM_OUTSIDE_STANDARD" for n in BLOCKED},"R1_DIRECT")
    ds=j("inventory.json");obs=j("module/declaration-observations.json")
    names={x["name"] for x in ds};thms=[x["name"] for x in ds if x["kind"]=="theorem"]
    need(len(ds)==len(names)==len(obs)==17 and len(thms)==5 and set(dr["axioms"])==names-BLOCKED and all(set(a)<=AX for a in dr["axioms"].values()),"R1_INVENTORY")
    need(mc["passed"] is False and mc["coverage"]["full"]=={"failed_dependencies":[],"partial":False,"success":False,"timed_out":False} and mc["errors"]==[["full_diagnostics","MCP_FULL_SOURCE_FAILURE"]] and mc["full_diagnostic_axioms"]==dr["axioms"] and set(mc["axioms"])==set(thms),"R1_MCP")
    diag=structured(get("module/mcp-diagnostics-full.json"))
    need(diag["success"] is False and not diag["partial"] and not diag["timed_out"] and not diag["failed_dependencies"],"R1_FULL_MCP")
    err=[x for x in diag["items"] if x["severity"] in ("error","warning")]
    need(sorted((x["line"],x["severity"]) for x in err)==[(134,"error"),(134,"error"),(140,"error")],"R1_EXACT_DIAGNOSTICS")
    need(any("Invalid field" in x["message"] and "toPseudofunctor" in x["message"] for x in err) and any("Application type mismatch" in x["message"] for x in err) and any("selectedV647SiteHomCategory" in x["message"] for x in err if x["line"]==140),"R1_CAUSE")
    for i,n in enumerate(thms):
        d=structured(get(f"module/mcp-verify-{i:02d}.json"))
        need(d["warnings"]==[] and sorted(d["axioms"])==mc["axioms"][n]==dr["axioms"][n],"R1_INDIVIDUAL:"+n)
    need({x["name"] for x in obs}==names and all(x["print_observed"] for x in obs) and {x["name"] for x in obs if x["direct"]!="standard_axioms_observed"}==BLOCKED and {x["name"] for x in obs if x["mcp"]!="standard_axioms_observed"}==BLOCKED,"R1_ALL_DECLARATIONS")
    inputs=j("inputs-before.json")
    need(inputs==j("inputs-after-direct.json")==j("inputs-after-mcp.json") and len(inputs["local_dependencies"])==993 and len(inputs["external_oleans"])==121 and sb["input_stable"],"R1_INPUT_STABILITY")
    need(sb["parent_audit_count"]==15 and sb["parent_dependency_matches"]==993 and sb["parent_nested_failures_replayed"] and sb["parent_v646_independent_r1_failure_replayed"] and sb["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS" and sb["merge_authority"] is False,"R1_PARENT")
    for n,(size,digest,count) in NESTED.items():
        b=get(n);need(len(b)==size and sha(b)==digest,"R1_NESTED_BYTES:"+n)
        with zipfile.ZipFile(io.BytesIO(b)) as z:
            need(len(z.namelist())==len(set(z.namelist()))==count and z.testzip() is None,"R1_NESTED_CRC:"+n)
    return sb

def preflight(root,old,cur,out):
    head=os.environ["GITHUB_SHA"]
    need(git(old,"rev-parse","HEAD")==R1 and git(old,"rev-parse","HEAD^{tree}")==R1_TREE and git(old,"rev-parse","HEAD^")==BASE,"R1_HEAD")
    need(git(cur,"rev-parse","HEAD")==head and git(cur,"rev-parse","HEAD^")==BASE and git(cur,"rev-parse",BASE+"^{tree}")==TREE,"R3_HEAD")
    need(set(git(cur,"diff","--name-status",BASE,head).splitlines())=={"A\t"+x for x in FILES},"R3_APPEND_ONLY")
    need(git(old,"hash-object","scripts/qi_v647_r1_sandbox.py")=="43d12cf2c49f9d4a923bde0ff41cec870b9a605a" and git(old,"hash-object",".github/workflows/qi-v647-r1-sandbox.yml")=="b17d280a492293219c87ec9a99f1aa25ce03ac7f","R1_HARNESS")
    raw=(old/SOURCE).read_bytes();new=(cur/SOURCE).read_bytes()
    need(raw.count(OLD.encode())==1 and new==raw.replace(OLD.encode(),NEW.encode(),1) and blob(new)==R2_BLOB and len(new.decode().splitlines())==247,"EXACT_ONE_LINE_REPAIR")
    sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as cache
    run=cache.api("actions/runs/"+str(R1_RUN));meta=cache.api("actions/artifacts/"+str(R1_ART["artifact_id"]));w=meta["workflow_run"]
    need(run["head_sha"]==R1 and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v647-r1-sandbox.yml","R1_RUN")
    jobs=cache.api("actions/runs/"+str(R1_RUN)+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"R1_JOB_COUNT")
    job=jobs["jobs"][0];steps={x["name"]:x["conclusion"] for x in job["steps"]}
    need(job["id"]==R1_JOB and job["head_sha"]==R1 and job["conclusion"]=="failure" and steps["Verify archived v6.46 independent evidence and evaluate every v6.47 declaration"]=="failure" and steps["Retain v6.47 candidate evidence including failures"]=="success" and steps["Compare exact v6.46 archived evidence and fresh independent Lean and MCP"]=="success","R1_JOB")
    need(meta["size_in_bytes"]==R1_ART["artifact_size"] and meta["digest"]=="sha256:"+R1_ART["artifact_digest"] and meta["expired"] is False and w["id"]==R1_RUN and w["head_sha"]==R1 and w["repository_id"]==w["head_repository_id"]==cache.REPO_ID,"R1_ART")
    archive=out/"r1-failed.zip";cache.download_zip(R1_ART,archive)
    need(archive.stat().st_size==R1_ART["artifact_size"] and sha(archive.read_bytes())==R1_ART["artifact_digest"],"R1_BYTES")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist()))==40 and z.testzip() is None and z.read("research-head.txt").decode().strip()==R1,"R1_CRC_SCOPE")
        validate_failed(lambda n:z.read("validation/"+n),raw)
    save(out/"r1-run.json",run);save(out/"r1-job.json",jobs);save(out/"r1-artifact.json",meta)
    run2=cache.api("actions/runs/"+str(R2_RUN));meta2=cache.api("actions/artifacts/"+str(R2_ART["artifact_id"]));w2=meta2["workflow_run"]
    need(run2["head_sha"]==R2 and run2["status"]=="completed" and run2["conclusion"]=="failure" and run2["run_attempt"]==1 and run2["path"].split("@",1)[0]==".github/workflows/qi-v647-r2-sandbox.yml","R2_RUN")
    jobs2=cache.api("actions/runs/"+str(R2_RUN)+"/attempts/1/jobs?per_page=100")
    need(jobs2["total_count"]==len(jobs2["jobs"])==1,"R2_JOB_COUNT")
    job2=jobs2["jobs"][0];steps2={x["name"]:x["conclusion"] for x in job2["steps"]}
    need(job2["id"]==R2_JOB and job2["head_sha"]==R2 and job2["conclusion"]=="failure" and steps2["Compare complete R1 failure replay and evaluate every R2 declaration"]=="failure" and steps2["Retain v6.47 R2 candidate evidence including failures"]=="success" and steps2["Verify archived v6.46 independent evidence and evaluate every v6.47 declaration"]=="success","R2_JOB")
    need(meta2["size_in_bytes"]==R2_ART["artifact_size"] and meta2["digest"]=="sha256:"+R2_ART["artifact_digest"] and meta2["expired"] is False and w2["id"]==R2_RUN and w2["head_sha"]==R2 and w2["repository_id"]==w2["head_repository_id"]==cache.REPO_ID,"R2_ART")
    archive2=out/"r2-failed.zip";cache.download_zip(R2_ART,archive2)
    need(archive2.stat().st_size==R2_ART["artifact_size"] and sha(archive2.read_bytes())==R2_ART["artifact_digest"],"R2_BYTES")
    with zipfile.ZipFile(archive2) as z:
        need(len(z.namelist())==len(set(z.namelist()))==12 and z.testzip() is None and z.read("research-head.txt").decode().strip()==R2,"R2_CRC_SCOPE")
        need(z.read("r1-failed.zip")==archive.read_bytes(),"R2_NESTED_R1_BYTES")
        need(z.read("validation/candidate-source.lean")==new and sha(new)==R2_SHA and z.read("validation/r1-source-before-repair.lean")==raw,"R2_UNCHANGED_SOURCE")
        pr2=json.loads(z.read("preflight.json"))
        need(pr2["head"]==R2 and pr2["run_id"]==R2_RUN and pr2["attempt"]==1 and pr2["new_blob"]==R2_BLOB and pr2["new_sha256"]==R2_SHA and pr2["exact_one_line_repair"] and pr2["full_r1_declarations"]==17,"R2_PREFLIGHT")
        rr2=json.loads(z.read("r1-replay.json"))
        need(rr2["all_declarations"]==17 and rr2["standard_axioms_observed"]==15 and rr2["full_mcp_replayed"] and rr2["individual_mcp_replayed"]==5 and rr2["nested_parent_bytes_equal"],"R2_R1_REPLAY")
        log2=z.read("validation/external-mathlib-parser.log")
        need(b"no such file or directory" in log2 and b"qi-v647-r2-evidence/validation/ParseImports.lean" in log2 and "validation/ParseImports.lean" not in z.namelist() and not any(n.startswith("validation/module/") for n in z.namelist()),"R2_PRE_LEAN_PARSER_FAILURE")
        need(b"QI_V647_R1_FULL_FAILURE_REPLAY_GREEN" in z.read("v647-r2-execution.log") and b"EXTERNAL_PARSER" in z.read("v647-r2-execution.log"),"R2_FAILURE_LOG")
    save(out/"r2-run.json",run2);save(out/"r2-job.json",jobs2);save(out/"r2-artifact.json",meta2)
    save(out/"r2-failure.json",{"head":R2,"artifact":R2_ART,"source_blob":R2_BLOB,"source_sha256":R2_SHA,"failure":"EXTERNAL_PARSER","unobserved_declarations":17,"archive_bytes_crc":True,"nested_r1_bytes_equal":True})
    print("QI_V647_R2_PRE_LEAN_FAILURE_VERIFIED",flush=True)
    save(out/"preflight.json",{"head":head,"run_id":int(os.environ["GITHUB_RUN_ID"]),"attempt":int(os.environ["GITHUB_RUN_ATTEMPT"]),"old_blob":R1_BLOB,"new_blob":R2_BLOB,"old_sha256":sha(raw),"new_sha256":sha(new),"exact_one_line_repair":True,"r1_archive_bytes_crc":True,"full_r1_declarations":17,"r1_blocked":sorted(BLOCKED)})
    print("QI_V647_R3_PREFLIGHT_GREEN",flush=True)

def evaluate(root,old,cur,out):
    head=os.environ["GITHUB_SHA"];fresh=Path(os.environ["RUNNER_TEMP"])/"qi-v647-r1-evidence"/"validation"
    pre=read(out/"preflight.json")
    need(pre["head"]==head and pre["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and pre["attempt"]==int(os.environ["GITHUB_RUN_ATTEMPT"]),"PREFLIGHT_BINDING")
    raw=(old/SOURCE).read_bytes();new=(cur/SOURCE).read_bytes()
    need(blob(new)==R2_BLOB and new==raw.replace(OLD.encode(),NEW.encode(),1) and sha(new)==pre["new_sha256"],"REPAIR_BYTES")
    archive=out/"r1-failed.zip"
    need(sha(archive.read_bytes())==R1_ART["artifact_digest"],"R1_ARCHIVE_STABILITY")
    replay=validate_failed(lambda n:(fresh/n).read_bytes(),raw)
    with zipfile.ZipFile(archive) as z:
        def prior(n): return z.read("validation/"+n)
        original=validate_failed(prior,raw)
        for n in ("inventory.json","inputs-before.json","inputs-after-direct.json","inputs-after-mcp.json","input-stability-differences.json","canonical-switch.json","external-mathlib-closure.json","module/declaration-observations.json","parent-independent-original.json"):
            need(json.loads(prior(n))==read(fresh/n),"R1_REPLAY_JSON:"+n)
        for n in ("candidate-source.lean","v646-source-before-switch.lean",*NESTED):
            need(prior(n)==(fresh/n).read_bytes(),"R1_REPLAY_BYTES:"+n)
        for n in ("module/mcp-diagnostics-full.json",*(f"module/mcp-verify-{i:02d}.json" for i in range(5))):
            need(structured(prior(n))==structured((fresh/n).read_bytes()),"R1_REPLAY_MCP:"+n)
        need(original["direct"]["axioms"]==replay["direct"]["axioms"] and original["mcp"]==replay["mcp"],"R1_REPLAY_AX")
    save(out/"r1-replay.json",{"original_head":R1,"r1_run":R1_RUN,"all_declarations":17,"standard_axioms_observed":15,"direct_obstruction":"selectedV647SiteHomCategory","dependency_obstruction":"selectedV647Evaluation","archive_bytes_crc":True,"full_mcp_replayed":True,"individual_mcp_replayed":5,"nested_parent_bytes_equal":True,"old_axioms":replay["direct"]["axioms"]})
    print("QI_V647_R1_FULL_FAILURE_REPLAY_GREEN",flush=True)
    for d in ("history/scripts","candidate/scripts","submission/scripts","v646/scripts","current646/scripts","v647/scripts","canonical"):
        sys.path.insert(0,str(Path(d).resolve()))
    import qi_v647_r1_sandbox as oldh
    import qi_v643_r1b_sandbox as s
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
    p,r=s.p,s.r
    need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE,"CANONICAL")
    target=root/SOURCE;ole=root/".lake/build/lib/lean"/(p.module(SOURCE).replace(".","/")+".olean")
    need(target.read_bytes()==raw and not ole.exists(),"FAILED_SOURCE_PRESENT")
    dest=out/"validation";dest.mkdir(exist_ok=False)
    r1copy=dest/"r1-source-before-repair.lean";need(not r1copy.exists(),"NO_OVERWRITE")
    target.rename(r1copy)
    with target.open("xb") as f:f.write(new)
    (dest/"candidate-source.lean").write_bytes(new)
    txt=new.decode()
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN_TOKEN")
    ds=p.inventory(txt,647);names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    need(ds==read(fresh/"inventory.json") and len(names)==17 and len(thms)==5 and names==re.findall(r"(?m)^#print axioms ([sS]electedV647\w+)\s*$",txt),"INVENTORY")
    save(dest/"inventory.json",ds)
    prior=read(fresh/"inputs-before.json")
    plan=read(fresh/"dependency-closure-plan.json")
    extpaths={k:Path(v) for k,v in plan["external_paths"].items()}
    archive2=out/"r2-failed.zip"
    need(sha(archive2.read_bytes())==R2_ART["artifact_digest"],"R2_ARCHIVE_STABILITY")
    with zipfile.ZipFile(archive2) as z:
        need(json.loads(z.read("r1-replay.json"))==read(out/"r1-replay.json"),"R2_R1_FRESH_REPLAY")
        need(json.loads(z.read("validation/inventory.json"))==ds,"R2_INVENTORY")
    with zipfile.ZipFile(archive) as z:
        parser_raw=z.read("validation/ParseImports.lean")
    need(len(parser_raw)==964 and sha(parser_raw)==PARSER_SHA,"PARSER_SHA256")
    need(parser_raw==(fresh/"ParseImports.lean").read_bytes(),"PARSER_REPLAY_BYTES")
    with (dest/"ParseImports.lean").open("xb") as f:
        f.write(parser_raw)
    need((dest/"ParseImports.lean").read_bytes()==parser_raw,"PARSER_RESTORED_BYTES")
    save(out/"parser-restoration.json",{"source":"R1 archived and fresh replay","sha256":PARSER_SHA,"size":964,"exclusive_create":True,"unchanged_r2_candidate":True})
    print("QI_V647_R3_PARSER_RESTORED",flush=True)
    extclosure=s.external_closure(root,dest,prior["external_mathlib_closure"])
    def snapshot():
        return {"sources":{SOURCE:sha(target.read_bytes())},"pins":{k:sha((root/k).read_bytes()) for k in ("lean-toolchain","lake-manifest.json","lakefile.toml")},"local_dependencies":{k:{"source":sha((root/"formal"/(k.replace(".","/")+".lean")).read_bytes()),"olean":sha((root/".lake/build/lib/lean"/(k.replace(".","/")+".olean")).read_bytes())} for k in sorted(prior["local_dependencies"])},"external_oleans":{k:sha(v.read_bytes()) for k,v in extpaths.items()},"external_imports":sorted(extpaths),"external_mathlib_closure":extclosure()}
    before=snapshot();save(dest/"inputs-before.json",before)
    need(before==dict(prior,sources={SOURCE:sha(new)}),"R3_EXACT_DEPENDENCY_BYTES")
    p.NS=NS;module=dest/"module"
    dr=p.direct_eval(root,target,ds,module,module/"candidate.olean")
    imp=p.build_import(root,SOURCE,module,ds,dr["axioms"]) if dr["passed"] else {"passed":False,"reason":"DIRECT_FAILED"}
    def opt(path):return sha(path.read_bytes()) if path.is_file() else None
    dh=opt(module/"candidate.olean");ih=opt(ole)
    middle=snapshot();save(dest/"inputs-after-direct.json",middle)
    launch=["uvx","--from","lean-lsp-mcp=="+r.MCP,"lean-lsp-mcp","--transport","stdio"]
    env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,"LEAN_MCP_SCRATCH_SLOTS":"1"}
    client=None;mr=None;errors=[];start=time.monotonic()
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env=env,timeout_seconds=1150)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v647-R3","version":"1"}})
        save(dest/"mcp-initialize.json",init);need(init["result"]["serverInfo"]["version"]==r.MCP,"MCP_VERSION")
        client.notify("notifications/initialized")
        need({"lean_diagnostic_messages","lean_verify"}<=set(tool_map(client.request("tools/list"))),"MCP_TOOLS")
        mr=oldh.evaluate_mcp(root,SOURCE,ds,module,dr,client,s)
    except Exception as exc:errors.append(str(exc))
    finally:
        if client is not None:
            try:client.close()
            except Exception as exc:errors.append(str(exc))
    last=snapshot();save(dest/"inputs-after-mcp.json",last)
    delta={"before_to_direct":p.differences(before,middle),"direct_to_mcp":p.differences(middle,last),"direct_olean_before_mcp":dh,"direct_olean_after_mcp":opt(module/"candidate.olean"),"import_olean_before_mcp":ih,"import_olean_after_mcp":opt(ole)}
    save(dest/"input-stability-differences.json",delta)
    stable=before==middle==last and dh==delta["direct_olean_after_mcp"] and ih==delta["import_olean_after_mcp"]
    preserved=all(dr["axioms"].get(n)==a for n,a in replay["direct"]["axioms"].items())
    ok=dr["passed"] and imp["passed"] and mr is not None and mr["passed"] and not errors and stable and preserved and set(dr["axioms"])==set(names) and all(set(a)<=AX for a in dr["axioms"].values())
    receipt={"status":"QI_V647_R3_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":head,"validation_tree":git(cur,"rev-parse","HEAD^{tree}"),"source":SOURCE,"source_blob":R2_BLOB,"source_sha256":sha(new),"source_line_count":247,"declaration_count":17,"theorem_count":5,"direct":dr,"lake_import":imp,"mcp":mr,"mcp_errors":errors,"mcp_seconds":time.monotonic()-start,"input_stable":stable,"input_drift":delta,"r1_established_axioms_preserved":preserved,"r1_failure_replayed":True,"r1_artifact":R1_ART,"r2_artifact":R2_ART,"r2_pre_lean_failure_verified":True,"parser_sha256":PARSER_SHA,"parent_dependency_matches":993,"parent_audit_count":15,"parent_nested_failures_replayed":True,"scope":replay["scope"],"intrinsic_local_hom_category":"PROVED" if ok else "NOT_CERTIFIED","hom_category_equivalence":"PROVED" if ok else "NOT_CERTIFIED","arbitrary_weak_transition_descent":"NOT_CLAIMED","weak_bilimit":"NOT_CLAIMED","hyperdescent":"NOT_CLAIMED","historical_f125_concrete_transport":replay["historical_f125_concrete_transport"],"independent_ci":False,"merge_authority":False}
    save(dest/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if ok else 2

if __name__=="__main__":
    need(len(sys.argv)==2 and sys.argv[1] in ("preflight","evaluate"),"PHASE")
    root=Path("canonical").resolve();old=Path("v647").resolve();cur=Path("v647r3").resolve()
    out=Path(os.environ["RUNNER_TEMP"])/"qi-v647-r3-evidence"
    if sys.argv[1]=="preflight":
        out.mkdir(exist_ok=False);(out/"research-head.txt").write_text(os.environ["GITHUB_SHA"]+"\n")
        preflight(root,old,cur,out)
    else:sys.exit(evaluate(root,old,cur,out))

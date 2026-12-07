#!/usr/bin/env python3
"""Independent fresh-runner certification of the exact v6.46 R1 candidate.
Read the fixed Sandbox ZIP and independently check raw evidence before
repeating the unchanged historical replay and full direct Lean/Lake/MCP.
The independent receipt does not grant merge authority.
"""
import hashlib, io, json, os, re, subprocess, sys, zipfile
from pathlib import Path

HEAD="2d665091068ab81cf396df0529d78a6bbd82dcd3"
TREE="5cdb8baa466b705a7a06dd816bc2f751fee31c4f"
BASE="a7447977fd2c19797d43197bffc04ffdffe40566"
BASE_TREE="15bba2481cb7a47d03bd205787bd6d15f11de637"
SOURCE="formal/KUOS/Architecture/QiC60SharedEdgeNonStrictModificationDescentV6_46.lean"
BLOB="9f87a5b36453f0349bdd91c5f742cd6361f7fba2"
SOURCE_SHA="df45dc0d6461c3812663ad57c9e427dbdcdd11cb5d13b6930ac7ad6e474fa4f6"
DIRECT="6b04dd10c70c0497b88142cc68af15696687c719427ba8bfa0624d2d857217ff"
IMPORT="7ae5fc28b2de39e853cac702093303199d22d20b214c0dc87576b78dcbbbf78a"
RUN=47744721880
JOB=146383784808
ART={"artifact_id":16029070995,"artifact_size":1933518,"artifact_digest":"33b6cd21e81d24a5f92266a25b579560d36837ea55a945ce3a78dac1b4607fae"}
PARENT_COMPACT="5778a6ee810b932501e320a76220acd4ffee03d4fd213a427cea67fb50ca6a71"
R1_FILES={SOURCE,"scripts/qi_v646_r1_sandbox.py",".github/workflows/qi-v646-r1-sandbox.yml"}
NEW={"scripts/qi_v646_r2_independent.py",".github/workflows/qi-v646-r2-independent.yml"}
NS="KUOS.Architecture.QiC60SharedEdgeV646."
AX=["Classical.choice","Quot.sound","propext"]
SEVERITY=r"\b(?:error|warning)(?:\([^()\r\n]+\))?:|\bsorryAx\b"
STEPS=("Verify v6.46 fixed candidate and harness syntax","Verify exact archived R3 and retained R2 bytes before fresh Lean","Replay fixed v6.44 and v6.45 R1 and R2 failure archives and evaluate all declarations","Verify separate retained R2 evidence exists on success","Compare archived raw evidence and fresh independent Lean and MCP","Verify archived v6.45 independent evidence and evaluate all v6.46 declarations","Retain v6.46 evidence including failures","Retain compact independent proof including failures","Retain evidence including all failures","Retain exact R2 archive as separate bounded evidence")

def need(ok,msg):
    if not ok:
        raise RuntimeError(msg)

def sha(raw):
    return hashlib.sha256(raw).hexdigest()

def git(root,*args):
    return subprocess.check_output(["git",*args],cwd=root,text=True).strip()

def save(path,obj):
    path.write_text(json.dumps(obj,sort_keys=True,ensure_ascii=False)+"\n")

def structured(raw):
    v=json.loads(raw)["result"]
    need(v["isError"] is False,"MCP_ERROR")
    t=[x["text"] for x in v["content"] if x["type"]=="text"]
    need(len(t)==1,"MCP_TEXT")
    s=v["structuredContent"]
    if set(s)=={"result"}:
        s=s["result"]
    need(s==json.loads(t[0]),"MCP_REPRESENTATION")
    return s

def audit(log,ns):
    rows={}
    for full,kind,raw in re.findall(r"'([^']+)' (does not depend on any axioms|depends on axioms: \[([^\]]*)\])",log,re.S):
        if full.startswith(ns):
            n=full.removeprefix(ns)
            need(n not in rows,"DUPLICATE_AXIOM_ROW:"+n)
            a=sorted(x.strip() for x in raw.split(",") if x.strip()) if kind.startswith("depends") else []
            need(a==AX,"NONSTANDARD_OR_CHANGED_AXIOMS:"+n)
            rows[n]=a
    return rows

def inventory(raw):
    txt=raw.decode()
    ds=[{"kind":m.group(1),"name":m.group(2),"line":txt.count("\n",0,m.start())+1} for m in re.finditer(r"(?m)^(def|theorem|abbrev|structure) ([sS]electedV646\w+)",txt)]
    pl={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV646\w+)\s*$",txt)}
    names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==15 and len(thms)==8 and names==list(pl),"DECLARATION_INVENTORY")
    return ds,names,thms,pl

def validate(read,raw,expected_run):
    def j(n):return json.loads(read(n))
    sb=j("sandbox.json");ds,names,thms,pl=inventory(raw)
    need(sb["status"]=="QI_V646_R1_SANDBOX_GREEN" and sb["validation_head"]==HEAD and sb["validation_tree"]==TREE and sb["canonical_head"]==BASE and sb["canonical_tree"]==BASE_TREE and sb["source"]==SOURCE and sb["source_blob"]==BLOB and sb["source_sha256"]==SOURCE_SHA and sb["source_line_count"]==156 and sb["declaration_count"]==15 and sb["theorem_count"]==8,"RECEIPT_BINDING")
    need(sb["scope"]=="GENUINE_C60_EXACT_INCIDENCE_NON_STRICT_FIXED_ENDPOINT_MODIFICATION_DESCENT" and sb["modification_exists_unique"]==sb["identity_and_vertical_composition"]=="PROVED" and all(sb[k]=="NOT_CLAIMED" for k in ("hom_category_equivalence","arbitrary_weak_transition_descent","weak_bilimit","hyperdescent")) and sb["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS" and sb["independent_ci"] is False and sb["merge_authority"] is False,"SCOPE")
    need(sb["parent_audit_count"]==16 and sb["parent_dependency_matches"]==992 and sb["parent_independent_run"]==47723001245 and sb["parent_compact_actual_bytes_and_crc"] and sb["parent_sandbox_and_r1_r2_archives_replayed"] and sb["parent_nested_failures_replayed"] and sb["parent_original_full_and_r2_metadata_verified"] and sb["parent_original_full_archive_freshly_downloaded"] is False,"PARENT_REPLAY")
    dr=sb["direct"];im=sb["lake_import"];mc=sb["mcp"];rows=dr["axioms"]
    need(dr==j("module/direct.json") and im==j("module/lake-import.json") and mc==j("module/mcp.json"),"RAW_RECEIPTS")
    need(dr["passed"] and im["passed"] and mc["passed"] and dr["exit_code"]==im["exit_code"]==0 and dr["issues"]==dr["missing"]==im["issues"]==mc["errors"]==mc["full_diagnostic_axiom_issues"]==sb["mcp_errors"]==[],"GREEN")
    need(set(rows)==set(names) and all(a==AX for a in rows.values()) and rows==im["axioms"]==mc["full_diagnostic_axioms"] and mc["axioms"]=={n:rows[n] for n in thms},"AXIOM_SETS")
    need(j("inventory.json")==ds and read("candidate-source.lean")==raw and sha(raw)==SOURCE_SHA and hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()==BLOB,"SOURCE")
    need(len(raw.splitlines())==156 and sha(read("module/candidate.olean"))==dr["olean_sha256"]==DIRECT and im["olean_sha256"]==IMPORT,"OLEAN")
    for n in ("module/direct.log","module/import-audit.log"):
        log=read(n).decode()
        need(audit(log,NS)==rows and not re.search(SEVERITY,log),"RAW_LEAN:"+n)
    need(not re.search(SEVERITY,read("module/lake-import.log").decode()),"RAW_LAKE")
    need(j("mcp-initialize.json")["result"]["serverInfo"]["version"]=="0.30.0","MCP_VERSION")
    d=structured(read("module/mcp-diagnostics-full.json"))
    need(d["success"] is True and d["partial"] is False and d["timed_out"] is False and d["failed_dependencies"]==[] and all(x["severity"] not in ("error","warning") for x in d["items"]),"RAW_MCP_FULL")
    need(audit("\n".join(x["message"] for x in d["items"]),NS)==rows and all(any(n in x["message"] and x["line"]==pl[n] for x in d["items"]) for n in names),"RAW_MCP_COVERAGE")
    for i,n in enumerate(thms):
        x=structured(read(f"module/mcp-verify-{i:02d}.json"))
        need(sorted(x["axioms"])==rows[n] and x["warnings"]==[],"RAW_MCP_THEOREM:"+n)
    obs=j("module/declaration-observations.json")
    need(len(obs)==15 and [x["name"] for x in obs]==names and all(x["print_observed"] and x["print_line"]==pl[x["name"]] and x["direct"]==x["mcp"]=="standard_axioms_observed" and not x["local_diagnostics"] for x in obs),"OBSERVATIONS")
    inp=j("inputs-before.json");delta=j("input-stability-differences.json")
    need(inp==j("inputs-after-direct.json")==j("inputs-after-mcp.json") and len(inp["local_dependencies"])==992 and len(inp["external_oleans"])==121 and sb["input_stable"] and sb["input_drift"]==delta and delta["before_to_direct"]==delta["direct_to_mcp"]==[] and delta["direct_olean_before_mcp"]==delta["direct_olean_after_mcp"]==DIRECT and delta["import_olean_before_mcp"]==delta["import_olean_after_mcp"]==IMPORT,"INPUT_STABILITY")
    rec=j("dependency-recovery.json")
    need(rec["reused_count"]==992 and rec["exit_code"]==0 and rec["source_stable"] and all(rec[k]==[] for k in ("affected","changed_reusable_oleans","unexpected_project_rebuilds","remaining_missing","observed_missing","observed_built_modules")),"DEPENDENCY_RECOVERY")
    parent=j("parent-independent-original.json");replay=j("parent-independent-replay.json")
    keys=set(parent)-{"independent_run_id","independent_run_attempt"}
    need(set(parent)==set(replay) and all(parent[k]==replay[k] for k in keys) and parent["status"]=="QI_V645_R3_INDEPENDENT_LEAN_GREEN" and parent["independent_run_id"]==47723001245 and replay["independent_run_id"]==expected_run and parent["r1_failure_replayed"] and parent["r2_failure_replayed"] and parent["parent_nested_failures_replayed"],"PARENT_REPLAY_RECEIPT")
    pa=j("parent-audit.json")["axioms"]
    need(len(pa)==16 and pa==parent["axioms"]==audit(read("parent-audit.log").decode(),"KUOS.Architecture.QiC60SharedEdgeV645."),"RAW_PARENT_AXIOMS")
    compact=read("v645-independent-compact.zip")
    need(len(compact)==940726 and sha(compact)==PARENT_COMPACT,"PARENT_COMPACT_BYTES")
    with zipfile.ZipFile(io.BytesIO(compact)) as z:
        need(len(z.namelist())==len(set(z.namelist()))==36 and z.testzip() is None and json.loads(z.read("independent.json"))==parent,"PARENT_COMPACT_CONTENT")
    return sb

def verify_prior_independent_failure(c,proof):
    # Preserve the failed first independent attempt; this is not a Lean counterexample.
    old_head="4f87dfc81c6c1409504e4ac64e175ac2ea9e9d6d"
    old_run=47753027778
    old_job=146410034394
    run=c.api("actions/runs/"+str(old_run)+"/attempts/1")
    need(run["id"]==old_run and run["head_sha"]==old_head and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v646-r1-independent.yml","PRIOR_INDEPENDENT_RUN")
    jobs=c.api("actions/runs/"+str(old_run)+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"PRIOR_INDEPENDENT_JOBS")
    job=jobs["jobs"][0]
    steps={s["name"]:s["conclusion"] for s in job["steps"]}
    need(job["id"]==old_job and job["head_sha"]==old_head and job["conclusion"]=="failure" and steps.get("Verify exact v6.46 R1 archived bytes and all raw Lean and MCP evidence")=="failure" and steps.get("Install exact pinned Lean")=="skipped","PRIOR_INDEPENDENT_PREFLIGHT_FAILURE")
    records=[
      ({"artifact_id":16031066619,"artifact_size":189,"artifact_digest":"0a4570f537dfc2ffa6179476f4a6318d45d83ebec32d8fd1c1cd4605be95a938"},"failed-independent-fresh.zip","qi-v646-r1-independent-fresh-47753027778-1",HEAD,{"research-head.txt"}),
      ({"artifact_id":16030807109,"artifact_size":605,"artifact_digest":"d3b45025cf5f268f406bc72e6b18846e7d3b3273adfe2b2057c2c55e84277e97"},"failed-independent-parent.zip","qi-v646-r1-independent-parent-replay-full-47753027778-1",old_head,{"preflight.json","research-head.txt","ruff-undefined-names.log"})
    ]
    checked=[]
    for e,filename,name,head,entries in records:
        meta=c.api("actions/artifacts/"+str(e["artifact_id"]))
        w=meta["workflow_run"]
        need(meta["id"]==e["artifact_id"] and meta["name"]==name and meta["expired"] is False and meta["size_in_bytes"]==e["artifact_size"] and meta["digest"]=="sha256:"+e["artifact_digest"] and w["id"]==old_run and w["head_sha"]==old_head and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"PRIOR_INDEPENDENT_ARTIFACT")
        path=proof/filename
        c.download_zip(e,path)
        need(path.stat().st_size==e["artifact_size"] and sha(path.read_bytes())==e["artifact_digest"],"PRIOR_INDEPENDENT_BYTES")
        with zipfile.ZipFile(path) as z:
            need(len(z.namelist())==len(entries) and set(z.namelist())==entries and z.testzip() is None and z.read("research-head.txt").decode().strip()==head,"PRIOR_INDEPENDENT_CRC_SCOPE")
        save(proof/(filename+".metadata.json"),meta)
        checked.append(dict(e,filename=filename))
    save(proof/"failed-independent-run.json",run)
    save(proof/"failed-independent-job.json",jobs)
    return {"head":old_head,"run":old_run,"job":old_job,"lean_not_executed":True,"artifacts":checked}

def main():
    phase=sys.argv[1]
    fixed_hex=re.findall(r'"([0-9a-f]{35,65})"',Path(__file__).read_text())
    need(all(len(x) in (40,64) for x in fixed_hex),"FIXED_HEX_LENGTH")
    need(len(sys.argv)==2 and phase in ("preflight","compare"),"PHASE")
    current=Path("current646").resolve();candidate=Path("v646").resolve();root=Path("canonical").resolve()
    proof=Path(os.environ["RUNNER_TEMP"])/"qi-v646-r1-independent-proof"
    fresh=Path(os.environ["RUNNER_TEMP"])/"qi-v646-r1-evidence"
    now=os.environ["GITHUB_SHA"];run_id=int(os.environ["GITHUB_RUN_ID"]);attempt=int(os.environ["GITHUB_RUN_ATTEMPT"])
    need(run_id!=RUN and git(current,"rev-parse","HEAD")==now and git(current,"rev-parse","HEAD^")==HEAD and git(current,"rev-parse",HEAD+"^{tree}")==TREE,"INDEPENDENT_HEAD")
    need(set(git(current,"diff","--name-status",HEAD,now).splitlines())=={"A\t"+n for n in NEW},"INDEPENDENT_APPEND_ONLY")
    need(git(candidate,"rev-parse","HEAD")==HEAD and git(candidate,"rev-parse","HEAD^{tree}")==TREE and git(candidate,"rev-parse","HEAD^")==BASE and git(candidate,"rev-parse",BASE+"^{tree}")==BASE_TREE and set(git(candidate,"diff","--name-status",BASE,HEAD).splitlines())=={"A\t"+n for n in R1_FILES},"FIXED_R1")
    need(git(candidate,"hash-object","scripts/qi_v646_r1_sandbox.py")=="fa8047115cdd59540a2eaffbd47b646866573a20" and git(candidate,"hash-object",".github/workflows/qi-v646-r1-sandbox.yml")=="391b7fd3610f27fec82f44f512f25bfe9e01f091","FIXED_HARNESS")
    raw=(candidate/SOURCE).read_bytes();archive=proof/"r1-sandbox.zip"
    if phase=="preflight":
        proof.mkdir(parents=True,exist_ok=False)
        sys.path.insert(0,str(root))
        from scripts import ci_verified_lean_project_cache_v1 as c
        previous_failure=verify_prior_independent_failure(c,proof)
        save(proof/"prior-independent-failure.json",previous_failure)
        run=c.api("actions/runs/"+str(RUN))
        need(run["head_sha"]==HEAD and run["status"]=="completed" and run["conclusion"]=="success" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v646-r1-sandbox.yml","R1_RUN")
        jobs=c.api("actions/runs/"+str(RUN)+"/attempts/1/jobs?per_page=100")
        need(jobs["total_count"]==len(jobs["jobs"])==1,"R1_JOBS")
        job=jobs["jobs"][0];steps={x["name"]:x["conclusion"] for x in job["steps"]}
        need(job["id"]==JOB and job["head_sha"]==HEAD and job["conclusion"]=="success" and all(steps.get(x)=="success" for x in STEPS),"R1_JOB")
        meta=c.api("actions/artifacts/"+str(ART["artifact_id"]));w=meta["workflow_run"]
        need(meta["id"]==ART["artifact_id"] and meta["size_in_bytes"]==ART["artifact_size"] and meta["digest"]=="sha256:"+ART["artifact_digest"] and meta["expired"] is False and w["id"]==RUN and w["head_sha"]==HEAD and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"R1_ARTIFACT")
        save(proof/"sandbox-job.json",jobs);save(proof/"sandbox-artifact-metadata.json",meta)
        c.download_zip(ART,archive)
    need(archive.stat().st_size==ART["artifact_size"] and sha(archive.read_bytes())==ART["artifact_digest"],"R1_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist()))==46 and z.testzip() is None and z.read("research-head.txt").decode().strip()==HEAD,"R1_ARCHIVE_CRC_SCOPE")
        def old(n):return z.read("validation/"+n)
        before=validate(old,raw,RUN)
        if phase=="preflight":
            pre={"status":"QI_V646_R1_INDEPENDENT_ARCHIVE_PREFLIGHT_GREEN","head":now,"run_id":run_id,"run_attempt":attempt,"candidate_head":HEAD,"candidate_tree":TREE,"artifact":ART,"archive_entries":46,"archive_bytes_verified":True,"zip_crc_verified":True,"axioms":before["direct"]["axioms"],"mcp_theorems":before["mcp"]["axioms"]}
            save(proof/"preflight.json",pre);print(json.dumps(pre,sort_keys=True),flush=True);return
        previous_failure=json.loads((proof/"prior-independent-failure.json").read_bytes())
        need(previous_failure["head"]=="4f87dfc81c6c1409504e4ac64e175ac2ea9e9d6d" and previous_failure["run"]==47753027778 and previous_failure["job"]==146410034394 and previous_failure["lean_not_executed"] is True and len(previous_failure["artifacts"])==2,"PRIOR_INDEPENDENT_RECEIPT")
        for e in previous_failure["artifacts"]:
            path=proof/e["filename"]
            need(path.stat().st_size==e["artifact_size"] and sha(path.read_bytes())==e["artifact_digest"],"PRIOR_INDEPENDENT_STABILITY")
        pre=json.loads((proof/"preflight.json").read_bytes())
        need(pre["status"]=="QI_V646_R1_INDEPENDENT_ARCHIVE_PREFLIGHT_GREEN" and pre["head"]==now and pre["run_id"]==run_id and pre["run_attempt"]==attempt and pre["candidate_head"]==HEAD and pre["artifact"]==ART,"PREFLIGHT_BINDING")
        need((fresh/"research-head.txt").read_text().strip()==HEAD,"FRESH_CANDIDATE_SCOPE")
        def new(n):return (fresh/"validation"/n).read_bytes()
        after=validate(new,raw,run_id)
        need(before["direct"]["axioms"]==after["direct"]["axioms"]==pre["axioms"] and before["mcp"]["axioms"]==after["mcp"]["axioms"]==pre["mcp_theorems"],"INDEPENDENT_AXIOMS")
        for n in ("inventory.json","inputs-before.json","inputs-after-direct.json","inputs-after-mcp.json","input-stability-differences.json","canonical-switch.json","external-mathlib-closure.json","module/declaration-observations.json","parent-independent-original.json"):
            need(json.loads(old(n))==json.loads(new(n)),"INDEPENDENT_JSON:"+n)
        for n in ("candidate-source.lean","module/candidate.olean","v645-source-before-switch.lean","v645-independent-compact.zip"):
            need(old(n)==new(n),"INDEPENDENT_BYTES:"+n)
        for n in ("module/mcp-diagnostics-full.json",*(f"module/mcp-verify-{i:02d}.json" for i in range(8))):
            need(structured(old(n))==structured(new(n)),"INDEPENDENT_RAW_MCP:"+n)
        ole=root/".lake/build/lib/lean"/(SOURCE.removeprefix("formal/").removesuffix(".lean")+".olean")
        need(git(root,"rev-parse","HEAD")==BASE and (root/SOURCE).read_bytes()==raw and sha(ole.read_bytes())==IMPORT,"FRESH_IMPORT")
        receipt={"status":"QI_V646_R1_INDEPENDENT_LEAN_GREEN","validation_head":now,"validation_tree":git(current,"rev-parse","HEAD^{tree}"),"candidate_head":HEAD,"candidate_tree":TREE,"canonical_head":BASE,"canonical_tree":BASE_TREE,"source":SOURCE,"source_blob":BLOB,"source_sha256":SOURCE_SHA,"independent_run_id":run_id,"independent_run_attempt":attempt,"sandbox_run_id":RUN,"sandbox_job_id":JOB,"sandbox_artifact":ART,"sandbox_archive_bytes_verified":True,"sandbox_zip_crc_verified":True,"sandbox_archive_entries":46,"fresh_independent_direct":True,"fresh_independent_lake_imports":True,"fresh_mcp_calls":9,"direct_audit_count":15,"replayed_full_mcp_declaration_count":15,"replayed_actual_mcp_audit_count":8,"axioms":after["direct"]["axioms"],"mcp_axioms":after["mcp"]["axioms"],"direct_olean_bytes_equal":True,"lake_import_olean_sha256_equal":True,"direct_olean_sha256":DIRECT,"lake_import_olean_sha256":IMPORT,"input_stable":True,"parent_dependency_matches":992,"parent_audit_count":16,"parent_nested_failures_replayed":True,"parent_v645_r1_r2_replayed":True,"parent_original_full_archive_freshly_downloaded":False,"error_warning_sorryAx":[0,0,0],"scope":after["scope"],"modification_exists_unique":"PROVED","identity_and_vertical_composition":"PROVED","hom_category_equivalence":"NOT_CLAIMED","arbitrary_weak_transition_descent":"NOT_CLAIMED","weak_bilimit":"NOT_CLAIMED","hyperdescent":"NOT_CLAIMED","historical_f125_concrete_transport":after["historical_f125_concrete_transport"],"merge_authority":False}
        receipt["prior_independent_r1_failure"]=previous_failure
        save(proof/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True),flush=True)

if __name__=="__main__":
    main()

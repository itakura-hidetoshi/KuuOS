#!/usr/bin/env python3
"""Exact archived v6.51 certification, dependency restoration, then
fresh complete actual Lean MCP evaluation of v6.52 R1 before direct Lean."""
import argparse
import hashlib
import io
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time
import zipfile

BASE="a6f69c2e4bc0fe80a9c6dcce43cc413ad96bb066"
TREE="bb03976d96599db625d553b54968a91e2d682bff"
BASE1="71066616290d7a926e33456c62f42e02c3350be4"
INTEGRATION="91c106577bd322ecbab16132d38a1bfe19d54a5a"
SOURCE=Path("formal/KUOS/Architecture/QiC60SharedEdgeNonStrictIsomorphismV6_52.lean")
BLOB="714c5aa43db9416e2443cb1a791d86eef101be31"
MOD="KUOS.Architecture.QiC60SharedEdgeNonStrictIsomorphismV6_52"
NS="KUOS.Architecture.QiC60SharedEdgeV652."
PMOD="KUOS.Architecture.QiC60SharedEdgeNonStrictLocalizationV6_51"
PNS="KUOS.Architecture.QiC60SharedEdgeV651."
PARENT=Path("formal/KUOS/Architecture/QiC60SharedEdgeNonStrictLocalizationV6_51.lean")
PARENT_BLOB="430370a8a8d90ff9d8fa78c04ca30b903bdf7f73"
PARENT_SHA="17809ba946cecc3d7bec71cbd15d5b927f425486294c059995262c857c5b440d"
PARENT_OLEAN="9bbaaa38cd5b5daaddf5309cfbd276d20519717ae11cd77512432acfae5971c0"
PARENT_DIRECT="341c65acd1a5fd43056d9c3e1a2b31a42f8ac7fc463cb9e0a2fde6b4c2cdfb0a"
HELPER_MOD="KUOS.Architecture.QiC60SharedEdgeStrictInverseV6_37"
HELPER_BLOB="32fce8001be33645bbc028870904f9fe6bf7c548"
PARENT_RUN=48077199133
PARENT_JOB=147515217516
PARENT_HEAD="1fff7524899169ad1651e66d62f44e74f13cd334"
PARENT_TREE="0b03b3efb8996db6703d3669beed0642561dad35"
PARENT_ART=16177006855
PARENT_BYTES=17549989
PARENT_DIGEST="398ba68347ca969e5078eb92bb6f43a5426c687936e38e0b27b2872b24f3b583"
PARENT_RECEIPT="268e55991ff3bee88f4c43ef0a2edc50f09bb18b2fa53d03745e0bfe21f64075"
PARENT_INPUTS="35c33418e709f2cabea8d86963718c4c765a6067db058ece87be55a9c201d825"
SB_RUN=48071098444
SB_HEAD="30c556193567d02a9a4ed4cb03bddecbb255d26a"
SB_ART=16172543923
SB_BYTES=16354867
SB_DIGEST="cb9da60d751b16c8be11c7d76cb5779a6f495db5aa7eb1223367ccedae732717"
CAPSULE_SHA="cb41c4cf63381a578528285975e536d63affd2742f3355f8e769caa30c3133e8"
CACHE_RUN=48154963741
CACHE_ART=16212616823
CACHE_DIGEST="ef7db41744b129c9d7f7149b515bfbede0b4179703dea36ad28e2c3b3e5c190d"
ALLOWED={str(SOURCE),"scripts/qi_v652_r1_sandbox.py",".github/workflows/qi-v652-r1-sandbox.yml"}
AX={"Classical.choice","Quot.sound","propext"}
VALID=re.compile(r"[A-Za-z_][A-Za-z0-9_]*(?:\.[A-Za-z_][A-Za-z0-9_]*)*")
PNAMES=["selectedV651Transport","selectedV651LeftTransport","selectedV651RightTransport","selectedV651Prelax","selectedV651Localization","selectedV651HomFunctor","selectedV651ObjectSurjective"]
PAX={n: ([] if n=="selectedV651Transport" else sorted(AX)) for n in PNAMES}

def need(ok,why):
    if not ok: raise RuntimeError(why)

def read(p): return json.loads(p.read_bytes())

def save(p,x):
    with p.open("x",encoding="utf-8") as f:
        json.dump(x,f,sort_keys=True,ensure_ascii=False)
        f.write("\n")

def sha(p):
    with p.open("rb") as f: return hashlib.file_digest(f,"sha256").hexdigest()

def blob(p):
    b=p.read_bytes()
    return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()

def cmd(root,*args):
    return subprocess.check_output(args,cwd=root,text=True).strip()

def run(root,args,log):
    start=time.monotonic()
    with log.open("x",encoding="utf-8") as f:
        p=subprocess.run(args,cwd=root,stdout=f,stderr=subprocess.STDOUT,timeout=1200)
    return p.returncode,log.read_text(encoding="utf-8",errors="replace"),time.monotonic()-start

def audit(text,ns,names):
    pairs=re.findall(r"'"+re.escape(ns)+r"(\w+)' (?:does not depend on any axioms|depends on axioms: \[([^\]]*)\])",text)
    observed={}
    duplicates=[]
    for n,a in pairs:
        if n in observed: duplicates.append(n)
        observed[n]=sorted(x.strip() for x in a.split(",") if x.strip())
    issues={"missing":sorted(set(names)-set(observed)),"extra":sorted(set(observed)-set(names)),
            "duplicate":duplicates,"forbidden":{n:a for n,a in observed.items() if not set(a)<=AX}}
    return observed,issues

def good(issues): return all(not x for x in issues.values())

def structured(raw):
    r=raw["result"]
    need(r["isError"] is False,"MCP_ERROR")
    x=r["structuredContent"]
    if set(x)=={"result"}:x=x["result"]
    t=[q["text"] for q in r["content"] if q["type"]=="text"]
    need(len(t)==1 and json.loads(t[0])==x,"MCP_RESPONSE_SHAPES")
    return x

def normalized(xs):
    need(isinstance(xs,list),"MCP_AXIOM_TYPE")
    names=[]
    for x in xs:
        if isinstance(x,str): names.append(x)
        elif isinstance(x,dict) and isinstance(x.get("name"),str): names.append(x["name"])
        else: raise RuntimeError("MCP_AXIOM_ITEM")
    return sorted(names)


def digest(b):
    return hashlib.sha256(b).hexdigest()

def module_path(m,extension=".olean"):
    need(VALID.fullmatch(m) is not None,"INVALID_MODULE")
    return Path(m.replace(".","/")+extension)

def binding(root,cur,out):
    head=os.environ["GITHUB_SHA"]
    need(cmd(cur,"git","rev-parse","HEAD")==head and cmd(cur,"git","rev-parse","HEAD^")==BASE,"CANDIDATE_HEAD")
    need(cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL")
    need(cmd(root,"git","rev-parse","HEAD^1")==BASE1 and cmd(root,"git","rev-parse","HEAD^2")==INTEGRATION,"CANONICAL_PARENTS")
    need(set(cmd(cur,"git","diff","--no-renames","--name-status",BASE,head).splitlines())=={"A\t"+p for p in ALLOWED},"APPEND_ONLY")
    need(blob(cur/SOURCE)==BLOB and blob(root/PARENT)==PARENT_BLOB and sha(root/PARENT)==PARENT_SHA,"SOURCE_IDENTITY")
    need(blob(root/"formal"/module_path(HELPER_MOD,".lean"))==HELPER_BLOB,"HELPER_IDENTITY")
    need(not (root/SOURCE).exists(),"CANDIDATE_NOT_NEW")
    need(cmd(root,"git","status","--porcelain","--","formal","lean-toolchain","lakefile.toml","lake-manifest.json")=="","CANONICAL_TRACKED_INPUTS")
    save(out/"binding.json",dict(base=BASE,base_tree=TREE,head=head,tree=cmd(cur,"git","rev-parse","HEAD^{tree}"),source_blob=BLOB,parent_head=PARENT_HEAD,parent_run=PARENT_RUN,parent_artifact=PARENT_ART,cache_run=CACHE_RUN,cache_artifact=CACHE_ART,run=int(os.environ["GITHUB_RUN_ID"]),attempt=os.environ["GITHUB_RUN_ATTEMPT"]))

def parent_evidence(root,out):
    temp=Path(os.environ["RUNNER_TEMP"])
    path=temp/"qi-v651-independent-original.zip"
    runmeta=read(temp/"qi-v651-independent-run.json")
    artifactmeta=read(temp/"qi-v651-independent-artifact.json")
    jobsmeta=read(temp/"qi-v651-independent-jobs.json")
    cachemeta=read(temp/"qi-v652-canonical-cache-run.json")
    cacheart=read(temp/"qi-v652-canonical-cache-artifact.json")
    need(runmeta["id"]==PARENT_RUN and runmeta["head_sha"]==PARENT_HEAD and runmeta["conclusion"]=="success" and runmeta["status"]=="completed" and runmeta["run_attempt"]==1,"PARENT_RUN")
    need(artifactmeta["id"]==PARENT_ART and artifactmeta["size_in_bytes"]==PARENT_BYTES and artifactmeta["digest"]=="sha256:"+PARENT_DIGEST and artifactmeta["workflow_run"]["id"]==PARENT_RUN and artifactmeta["workflow_run"]["head_sha"]==PARENT_HEAD and artifactmeta["expired"] is False,"PARENT_ARTIFACT")
    jobs=jobsmeta["jobs"]
    need(len(jobs)==1 and jobs[0]["id"]==PARENT_JOB and jobs[0]["conclusion"]=="success" and jobs[0]["head_sha"]==PARENT_HEAD and all(s["conclusion"]=="success" for s in jobs[0]["steps"]),"PARENT_JOB")
    need(cachemeta["id"]==CACHE_RUN and cachemeta["head_sha"]==BASE and cachemeta["conclusion"]=="success" and cachemeta["status"]=="completed","CANONICAL_CACHE_RUN")
    need(cacheart["id"]==CACHE_ART and cacheart["size_in_bytes"]==940783244 and cacheart["digest"]=="sha256:"+CACHE_DIGEST and cacheart["workflow_run"]["id"]==CACHE_RUN and cacheart["workflow_run"]["head_sha"]==BASE and cacheart["expired"] is False,"CANONICAL_CACHE_ART")
    need(path.stat().st_size==PARENT_BYTES and sha(path)==PARENT_DIGEST,"PARENT_ORIGINAL_BYTES")
    t=time.monotonic()
    prefix="qi-v651-independent/"
    sbprefix="qi-v651/"
    with zipfile.ZipFile(path) as z:
        zn=z.namelist()
        need(len(zn)==len(set(zn))==54 and z.testzip() is None,"PARENT_ZIP")
        hashes={n:digest(z.read(n)) for n in zn}
        def j(n):return json.loads(z.read(prefix+n))
        cert=j("independent.json")
        need(hashes[prefix+"independent.json"]==PARENT_RECEIPT and hashes[prefix+"inputs-before.json"]==PARENT_INPUTS,"PARENT_FIXED_RECEIPTS")
        need(cert["status"]=="QI_V651_R4_INDEPENDENT_LEAN_GREEN" and cert["run"]==PARENT_RUN and cert["head"]==PARENT_HEAD and cert["tree"]==PARENT_TREE and cert["canonical_head"]==BASE1 and cert["independent_ci"] is True and cert["merge_authority"] is False and cert["bundled_localization_pseudofunctor"]=="PROVED" and cert["bicategory_equivalence"]=="NOT_CLAIMED","PARENT_SCOPE")
        need(cert["source_blob"]==PARENT_BLOB and cert["source_sha256"]==PARENT_SHA and cert["source_lines"]==152 and cert["axioms"]==PAX and cert["direct_audit_count"]==cert["lake_import_audit_count"]==cert["full_mcp_declaration_count"]==7 and cert["individual_mcp_theorem_count"]==5 and cert["parent_audit_count"]==8 and cert["structured_mcp_comparisons"]==6 and cert["error_warning_sorryAx"]==[0,0,0] and cert["input_stable"] is True,"PARENT_CERTIFICATION")
        need(cert["dependency_capsule_restored"]==cert["dependency_capsule_verified"]==46 and cert["lake_dependency_rebuilds"]==[] and cert["direct_olean_equal"] is True and cert["import_olean_equal"] is True and cert["r1_r2_r3_failure_reobserved"] is True,"PARENT_CAPSULE_SCOPE")
        need(cert["runner"]==j("runner-binding.json") and cert["runner"]["old_run"]==SB_RUN and cert["runner"]["old_runner"]!=cert["runner"]["runner"] and cert["runner"]["runner"]==jobs[0]["runner_name"],"PARENT_DISTINCT_RUNNER")
        need(hashes[prefix+"candidate-source.lean"]==PARENT_SHA and z.read(prefix+"candidate-source.lean")== (root/PARENT).read_bytes(),"PARENT_SOURCE")
        need(hashes[prefix+"candidate.olean"]==cert["candidate_direct_sha256"]==PARENT_DIRECT and hashes[prefix+"import.olean"]==cert["candidate_import_sha256"]==PARENT_OLEAN,"PARENT_COMPILED_BYTES")
        before=j("inputs-before.json")
        need(before==j("inputs-after-mcp.json")==j("inputs-after-direct.json") and all(j(n)==[] for n in ("preflight-differences.json","after-mcp-differences.json","after-direct-differences.json")),"PARENT_INPUT_STABILITY")
        need(len(before["local"])==997 and len(before["external"])==121 and len(before["mathlib_sources"])==361 and len(before["mathlib_oleans"])==530,"PARENT_DEPENDENCY_COUNTS")
        inv=j("inventory.json")
        need([x["name"] for x in inv]==PNAMES and len([x for x in inv if x["kind"]=="theorem"])==5,"PARENT_INVENTORY")
        mp=j("mcp.json"); dr=j("direct.json"); la=j("lake.json")
        need(mp["passed"] is True and mp["errors"]==[] and mp["full_coverage"]==dict(success=True,partial=False,timed_out=False,failed_dependencies=[]) and dr["passed"] is True and la["passed"] is True and dr["exit_code"]==la["build_exit"]==la["import_exit"]==0 and mp["axioms"]==dr["axioms"]==la["axioms"]==PAX,"PARENT_REPORTS")
        for n in ("direct.log","lake-import.log"):
            log=z.read(prefix+n).decode()
            axes,issues=audit(log,PNS,PNAMES)
            need(axes==PAX and good(issues) and not re.search(r"(?m)^.*(?:error|warning):",log),"PARENT_RAW_LOG:"+n)
        full=structured(j("mcp-full.json"))
        axes,issues=audit("\n".join(i["message"] for i in full["items"]),PNS,PNAMES)
        need(axes==PAX and good(issues) and full["success"] is True and full["partial"] is False and full["timed_out"] is False and full["failed_dependencies"]==[] and all(i["severity"] not in ("error","warning") for i in full["items"]),"PARENT_FULL_MCP")
        thms=[x["name"] for x in inv if x["kind"]=="theorem"]
        for i,n in enumerate(thms):
            row=structured(j(f"mcp-theorem-{i:02d}.json"))
            need(row["warnings"]==[] and normalized(row["axioms"])==mp["theorems"][n]==PAX[n],"PARENT_MCP_THEOREM:"+n)
        sbdata=z.read("qi-v651-r4-original.zip")
        need(len(sbdata)==SB_BYTES and digest(sbdata)==SB_DIGEST==cert["sandbox_sha256"] and cert["sandbox_artifact"]==SB_ART and cert["sandbox_head"]==SB_HEAD,"PARENT_SANDBOX_BYTES")
        with zipfile.ZipFile(io.BytesIO(sbdata)) as s:
            sn=s.namelist()
            need(len(sn)==len(set(sn))==115 and s.testzip() is None,"PARENT_SANDBOX_CRC")
            shashes={n:digest(s.read(n)) for n in sn}
            old_audit=j("r4-archive-audit.json")
            need(old_audit["member_sha256"]==shashes and old_audit["sha256"]==SB_DIGEST and old_audit["members"]==115,"PARENT_ALL_MEMBER_HASHES")
            oldcert=json.loads(s.read(sbprefix+"sandbox.json"))
            need(oldcert["status"]=="QI_V651_R4_LIGHT_SANDBOX_GREEN" and oldcert["mcp"]["axioms"]==oldcert["direct"]["axioms"]==oldcert["lake"]["axioms"]==PAX and oldcert["input_stable"] is True and oldcert["source_blob"]==PARENT_BLOB,"PARENT_SANDBOX_SCOPE")
            for n in ("candidate-source.lean","candidate.olean","import.olean","inputs-before.json","inventory.json"):
                need(s.read(sbprefix+n)==z.read(prefix+n),"PARENT_SB_EQUAL:"+n)
            for n in ("mcp-full.json",*(f"mcp-theorem-{i:02d}.json" for i in range(5))):
                need(structured(json.loads(s.read(sbprefix+n)))==structured(j(n)),"PARENT_STRUCTURED_MCP:"+n)
            failed=[]
            for n,h,size,count in (("qi-v651-r1-original.zip","158ea587ee1b58590d2b19279278a64137b713dd727ea2659537fd8222657604",495326,9),("qi-v651-r2-original.zip","8b65f3cc03d6900054e9fc21225435c9352ea1bf610426e91de495676e0f0b09",1134508,17),("qi-v651-r3-original.zip","22ce0c3db97a1b6194ae3bc697e3ef6b7d1fc3f7ab361f5fdbfa73014dfa47ac",3293949,57)):
                raw=s.read(n)
                need(len(raw)==size and digest(raw)==h,"PARENT_FAILURE_BYTES:"+n)
                with zipfile.ZipFile(io.BytesIO(raw)) as f:
                    need(len(f.namelist())==len(set(f.namelist()))==count and f.testzip() is None,"PARENT_FAILURE_CRC:"+n)
                failed.append(dict(name=n,sha256=h,bytes=size,members=count))
            capfile=sbprefix+"dependency-capsule/manifest.json"
            need(shashes[capfile]==CAPSULE_SHA,"PARENT_CAPSULE_MANIFEST")
            cap=json.loads(s.read(capfile))
            need(cap["count"]==len(cap["modules"])==46 and cap["head"]==SB_HEAD and cap["run"]==SB_RUN,"PARENT_CAPSULE_MANIFEST_SCOPE")
            capsule={}
            for m,v in cap["modules"].items():
                need(v["path"]==module_path(m).as_posix() and before["local"][m]==dict(source=v["source"],olean=v["olean"]),"PARENT_CAPSULE_INPUT:"+m)
                raw=s.read(sbprefix+"dependency-capsule/"+v["path"])
                need(len(raw)==v["bytes"] and digest(raw)==v["olean"],"PARENT_CAPSULE_MEMBER:"+m)
                capsule[m]=raw
            need(sum(map(len,capsule.values()))==29670840,"PARENT_CAPSULE_SIZE")
        need(PMOD not in before["local"] and PMOD not in capsule,"PARENT_MODULE_NEW")
        capsule[PMOD]=z.read(prefix+"import.olean")
        expected=dict(before)
        expected["local"]=dict(before["local"],**{PMOD:dict(source=PARENT_SHA,olean=PARENT_OLEAN)})
        need(len(expected["local"])==998 and len(capsule)==47,"NEW_DEPENDENCY_SCOPE")
        save(out/"parent-evidence.json",dict(status="EXACT_V651_INDEPENDENT_ARCHIVE_REOBSERVED",run=PARENT_RUN,head=PARENT_HEAD,artifact=PARENT_ART,sha256=PARENT_DIGEST,member_hashes=hashes,sandbox_run=SB_RUN,sandbox_artifact=SB_ART,sandbox_sha256=SB_DIGEST,sandbox_member_hashes=shashes,prior_failures=failed,structured_mcp_comparisons=6,axioms=PAX,capsule_available=47,seconds=time.monotonic()-t))
        save(out/"expected-inputs.json",expected)
        return expected,capsule

def snapshot(root,want):
    path=cmd(root,"lake","env","printenv","LEAN_PATH")
    search=[(root/p).resolve() for p in path.split(os.pathsep) if p]
    search.append(Path(cmd(root,"lake","env","lean","--print-prefix"))/"lib/lean")
    def resolve(m):
        rel=module_path(m)
        for d in search:
            p=d/rel
            if p.is_file():return p
        return None
    def h(p):return sha(p) if p is not None and p.is_file() else None
    loc={m:dict(source=h(root/"formal"/module_path(m,".lean")),olean=h(resolve(m))) for m in want["local"]}
    math=root/".lake/packages/mathlib"
    actual=dict(local=loc,external={m:h(resolve(m)) for m in want["external"]},
                mathlib_sources={m:h(math/module_path(m,".lean")) for m in want["mathlib_sources"]},
                mathlib_oleans={m:h(resolve(m)) for m in want["mathlib_oleans"]},
                mathlib_blobs={m:blob(math/module_path(m,".lean")) for m in want["mathlib_blobs"]},
                pins={m:h(root/m) for m in want["pins"]})
    diffs=[dict(group=k,key=m,expected=v,actual=actual[k].get(m)) for k,rows in want.items() for m,v in rows.items() if actual[k].get(m)!=v]
    return actual,diffs

def restore_dependencies(root,out,want,capsule):
    start=time.monotonic()
    first,diffs=snapshot(root,want)
    save(out/"pre-capsule-inputs.json",first)
    save(out/"pre-capsule-differences.json",diffs)
    need(all(d["group"]=="local" and d["key"] in capsule and d["actual"]["source"]==d["expected"]["source"] and d["actual"]["olean"] is None for d in diffs),"UNEXPECTED_DEPENDENCY_DIFF")
    project=(root/".lake/build/lib/lean").resolve()
    search=[(root/p).resolve() for p in cmd(root,"lake","env","printenv","LEAN_PATH").split(os.pathsep) if p]
    need(project in search,"PROJECT_LOAD_PATH")
    restored={}
    for d in diffs:
        m=d["key"]
        dest=project/module_path(m)
        need(not dest.exists(),"NO_OVERWRITE:"+m)
        raw=capsule[m]
        need(digest(raw)==want["local"][m]["olean"],"CAPSULE_DIGEST:"+m)
        dest.parent.mkdir(parents=True,exist_ok=True)
        with dest.open("xb") as f:f.write(raw)
        need(sha(dest)==want["local"][m]["olean"],"CAPSULE_RESTORED:"+m)
        restored[m]=dict(sha256=sha(dest),bytes=len(raw))
    current,diffs=snapshot(root,want)
    save(out/"inputs-before.json",current)
    save(out/"preflight-differences.json",diffs)
    need(not diffs and current==want,"EXACT_LIVE_INPUTS")
    save(out/"capsule-reuse.json",dict(status="EXACT_INHERITED_DEPENDENCIES",available=47,restored=restored,already_present=sorted(set(capsule)-set(restored)),recovery_build_invoked=False,seconds=time.monotonic()-start))
    return current

PARSER=r'''import Lean
open Lean
set_option warningAsError true

partial def qiV626Visit (root : System.FilePath) (todo seen : List String) : IO Unit := do
  match todo with
  | [] => pure ()
  | m :: rest =>
    if seen.contains m then qiV626Visit root rest seen
    else
      let f := root / (m.replace "." "/" ++ ".lean")
      if ← f.pathExists then
        let (deps, _, msgs) ← Lean.Elab.parseImports (← IO.FS.readFile f) (some f.toString)
        if msgs.hasErrors then throw (IO.userError ("import parser failed: " ++ m))
        let ns := deps.toList.map (fun d => d.module.toString)
        IO.println (String.intercalate "\t" ("P" :: m :: ns))
        qiV626Visit root (ns ++ rest) (m :: seen)
      else
        IO.println ("X\t" ++ m)
        qiV626Visit root rest (m :: seen)

def main (args : List String) : IO Unit := do
  match args with
  | root :: roots => qiV626Visit (System.FilePath.mk root) roots []
  | _ => throw (IO.userError "missing root")
'''

def graph_for(root,out,prior,expected):
    helper=out/"ParseImports.lean"
    with helper.open("x") as f:
        f.write(PARSER)
    proc=subprocess.run(["lake","env","lean","--run",str(helper),str(root/"formal"),PMOD,HELPER_MOD],cwd=root,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=180)
    with (out/"dependency-parser.log").open("x") as f:
        f.write(proc.stdout)
    need(proc.returncode==0,"LEAN_IMPORT_PARSER")
    graph={}; external=set()
    for line in proc.stdout.splitlines():
        fields=line.split("\t")
        need(len(fields)>=2 and fields[0] in ("P","X") and all(VALID.fullmatch(n) for n in fields[1:]),"PARSER_RECORD:"+line)
        m=fields[1]
        need(m not in graph and m not in external,"DUPLICATE_MODULE:"+m)
        if fields[0]=="P":
            graph[m]=fields[2:]
        else:
            need(len(fields)==2,"EXTERNAL_RECORD")
            external.add(m)
    need(set(graph)==set(expected) and external==set(prior["external"]) and all(d in graph or d in external for ds in graph.values() for d in ds),"V652_EXACT_CLOSURE")
    return graph


def evaluate_mcp(root,ds,txt,out):
    sys.path.insert(0,str(root))
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
    names=[d["name"] for d in ds]
    thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    prints={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV652\w+)\s*$",txt)}
    items=[]; axioms={}; errors=[]; per={}; coverage={}
    client=None
    launch=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
    start=time.monotonic()
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,
                                           "LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=1150)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v652-R1","version":"1"}})
        save(out/"mcp-init.json",init)
        need(init["result"]["serverInfo"]["version"]=="0.30.0","MCP_VERSION")
        client.notify("notifications/initialized")
        need({"lean_diagnostic_messages","lean_verify"}<=set(tool_map(client.request("tools/list"))),"MCP_TOOLS")
        try:
            raw=client.request("tools/call",{"name":"lean_diagnostic_messages","arguments":{"file_path":str(SOURCE),"start_line":1,"end_line":len(txt.splitlines()),"timeout_s":1050}})
            save(out/"mcp-full.json",raw)
            d=structured(raw)
            coverage={k:d.get(k) for k in ("success","partial","timed_out","failed_dependencies")}
            items=d["items"]
            axioms,issues=audit("\n".join(x["message"] for x in items),NS,names)
            need(d["partial"] is False and d["timed_out"] is False and d["failed_dependencies"]==[],"MCP_INCOMPLETE")
            need(all(any(n in x["message"] and x["line"]==prints[n] for x in items) for n in names),"MCP_UNOBSERVED")
            need(d["success"] is True and good(issues) and all(x["severity"] not in ("error","warning") for x in items),"MCP_DIAGNOSTICS_OR_AXIOMS")
        except Exception as e: errors.append(["full",str(e)])
        for i,n in enumerate(thms):
            try:
                raw=client.request("tools/call",{"name":"lean_verify","arguments":{"file_path":str(SOURCE),"theorem_name":NS+n,"scan_source":False}})
                save(out/f"mcp-theorem-{i:02d}.json",raw)
                d=structured(raw)
                v=normalized(d["axioms"])
                need(d["warnings"]==[] and n in axioms and v==axioms[n] and set(v)<=AX,"MCP_INDIVIDUAL")
                per[n]=v
            except Exception as e: errors.append([n,str(e)])
    except Exception as e: errors.append(["client",str(e)])
    finally:
        if client:
            try: client.close()
            except Exception as e: errors.append(["close",str(e)])
    obs=[]
    for i,d in enumerate(ds):
        n=d["name"]; end=ds[i+1]["line"]-1 if i+1<len(ds) else min(prints.values())-1
        diag=[x for x in items if d["line"]<=x["line"]<=end and x["severity"] in ("error","warning")]
        seen=any(n in x["message"] and x["line"]==prints[n] for x in items)
        obs.append(dict(d,end_line=end,print_line=prints[n],print_observed=seen,local_diagnostics=diag,
                        state="standard_axioms_observed" if seen and n in axioms and set(axioms[n])<=AX and not diag else
                        ("diagnostic_observed" if diag else ("blocked_observed" if seen else "unobserved")),
                        individual=per.get(n)))
    save(out/"declaration-observations.json",obs)
    result=dict(passed=not errors and set(axioms)==set(names) and set(per)==set(thms),axioms=axioms,theorems=per,
                full_coverage=coverage,errors=errors,seconds=time.monotonic()-start,source_lines=len(txt.splitlines()))
    save(out/"mcp.json",result)
    print("QI_V652_MCP_ALL_DECLARATIONS",json.dumps(obs,ensure_ascii=False),flush=True)
    return result


def main():
    p=argparse.ArgumentParser()
    p.add_argument("--root",type=Path,required=True)
    p.add_argument("--out",type=Path,required=True)
    x=p.parse_args()
    cur=Path.cwd().resolve();root=x.root.resolve();out=x.out.resolve()
    out.mkdir(parents=True,exist_ok=False)
    binding(root,cur,out)
    want,capsule=parent_evidence(root,out)
    graph=graph_for(root,out,want,want["local"])
    save(out/"dependency-closure.json",graph)
    before=restore_dependencies(root,out,want,capsule)
    sys.path.insert(0,str(root))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    raw=(cur/SOURCE).read_bytes();txt=raw.decode()
    clean=without_comments_strings(txt)
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",clean),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(def|theorem|structure) ([sS]electedV652\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(txt.splitlines())==360 and len(names)==len(set(names))==30 and sum(d["kind"]=="theorem" for d in ds)==24 and names==re.findall(r"(?m)^#print axioms ([sS]electedV652\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[PMOD,HELPER_MOD],"CANDIDATE_INVENTORY")
    save(out/"inventory.json",ds)
    with (out/"candidate-source.lean").open("xb") as f:f.write(raw)
    target=root/SOURCE
    ole=root/".lake/build/lib/lean"/module_path(MOD)
    need(not target.exists() and not ole.exists(),"FRESH_CANDIDATE")
    with target.open("xb") as f:f.write(raw)
    mcp=evaluate_mcp(root,ds,txt,out)
    mid,md=snapshot(root,want)
    save(out/"inputs-after-mcp.json",mid)
    save(out/"after-mcp-differences.json",md)
    pa=None;direct=None;lake=None
    if mcp["passed"] and not md and mid==before:
        pf=out/"parent-audit.lean"
        pf.write_text("import "+PMOD+"\n"+"".join("#print axioms "+PNS+n+"\n" for n in PNAMES))
        rc,log,sec=run(root,["lake","env","lean",str(pf)],out/"parent-direct.log")
        a,e=audit(log,PNS,PNAMES)
        pa=dict(passed=rc==0 and a==PAX and good(e) and not re.search(r"(?m)^.*(?:error|warning):",log),axioms=a,issues=e,seconds=sec)
        save(out/"parent-audit.json",pa)
        if pa["passed"]:
            dest=out/"candidate.olean"
            rc,log,sec=run(root,["lake","env","lean","-o",str(dest),str(SOURCE)],out/"direct.log")
            a,e=audit(log,NS,names)
            direct=dict(passed=rc==0 and good(e) and a==mcp["axioms"] and dest.is_file() and not re.search(r"(?m)^.*(?:error|warning):",log),axioms=a,issues=e,exit_code=rc,seconds=sec,olean_sha256=sha(dest) if dest.is_file() else None)
            save(out/"direct.json",direct)
            if direct["passed"]:
                rc,log,sec=run(root,["lake","build","+"+MOD],out/"lake-build.log")
                ia=out/"import-audit.lean";ia.write_text("import "+MOD+"\n"+"".join("#print axioms "+NS+n+"\n" for n in names))
                ir,il,dt=run(root,["lake","env","lean",str(ia)],out/"lake-import.log")
                a,e=audit(il,NS,names)
                built=re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)",log)
                inherited=sorted(set(built)&set(want["local"]))
                outside=sorted(set(inherited)-set(capsule))
                lake=dict(passed=rc==0 and ir==0 and ole.is_file() and good(e) and a==mcp["axioms"] and not re.search(r"(?m)^.*(?:error|warning):",log+"\n"+il) and not outside,axioms=a,issues=e,build_exit=rc,import_exit=ir,seconds=sec+dt,olean_sha256=sha(ole) if ole.is_file() else None,built_modules=built,inherited_rebuilds=inherited,outside_capsule_rebuilds=outside)
                save(out/"lake.json",lake)
                if ole.is_file():shutil.copyfile(ole,out/"import.olean")
    final,fd=snapshot(root,want)
    save(out/"inputs-after-direct.json",final)
    save(out/"after-direct-differences.json",fd)
    stable=not md and not fd and before==mid==final and sha(target)==sha(cur/SOURCE)
    ok=bool(mcp["passed"] and pa and pa["passed"] and direct and direct["passed"] and lake and lake["passed"] and stable)
    receipt=dict(status="QI_V652_R1_SANDBOX_GREEN" if ok else "HOLD",head=os.environ["GITHUB_SHA"],base=BASE,base_tree=TREE,source_blob=BLOB,source_sha256=sha(cur/SOURCE),run=int(os.environ["GITHUB_RUN_ID"]),attempt=os.environ["GITHUB_RUN_ATTEMPT"],source_lines=360,declarations=30,theorems=24,mcp=mcp,parent_audit=pa,direct=direct,lake=lake,input_stable=stable,matched_local_dependencies=998 if stable else None,parent_independent_reobserved=True,independent_ci=False,merge_authority=False,non_strict_bicategory_isomorphism="PROVED" if ok else "NOT_CERTIFIED",arbitrary_weak_local_objects="NOT_CLAIMED",weak_bilimit="NOT_CLAIMED",hyperdescent="NOT_CLAIMED")
    save(out/"sandbox.json",receipt)
    print(json.dumps(receipt,sort_keys=True),flush=True)
    return 0 if ok else 2

if __name__=="__main__":
    sys.exit(main())

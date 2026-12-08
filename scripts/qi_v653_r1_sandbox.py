#!/usr/bin/env python3
"""v6.53 candidate sandbox, using exact certified prior canonical cache plus
48 individually hashed dependency oleans. Fresh actual MCP precedes direct Lean.
Historical evidence is retained as original nested archives, not rerun."""
import argparse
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

sys.path.insert(0,str(Path(os.environ["RUNNER_TEMP"])/"qi-v652-fixed-helpers"))
import qi_v652_r1_sandbox as prev
import qi_v652_r1_independent as ind

BASE="b3e883f1024f6d5411b75cada825e1894a39c8bd"
TREE="73a1383c3f3f4ec91af7b026e554f71e449c8661"
BASE1="a6f69c2e4bc0fe80a9c6dcce43cc413ad96bb066"
BASE2="eb4c5eb6cbc5440d132f088f851b0d30137096d7"
SOURCE=Path("formal/KUOS/Architecture/QiC60SharedEdgeArbitraryNonStrictHomDescentV6_53.lean")
BLOB="0d76a8523c207d131ff96c32dfe8ebb72b068ebf"
MOD="KUOS.Architecture.QiC60SharedEdgeArbitraryNonStrictHomDescentV6_53"
NS="KUOS.Architecture.QiC60SharedEdgeV653."
PMOD=prev.MOD
PNS=prev.NS
HELPER_MOD=prev.HELPER_MOD
PHEAD="4f8aa0920723706b85eefa1d5bab4efba8eb868c"
PTREE="4fd258ceff4b0c73470a67a271c19473b5261946"
PRUN=48162208063
PJOB=147817446574
PART=16217129086
PSIZE=19821904
PDIGEST="96e33388afbb5b450ecfe64473860ba28472ea9648f399e9d7a391577e597adb"
PRECEIPT="de3003328b3a0b1c7f178ca6f84b0e0d371780bbf611ed546da542369d004730"
ALLOWED={str(SOURCE),"scripts/qi_v653_r1_sandbox.py",".github/workflows/qi-v653-r1-sandbox.yml"}
need,read,save,sha,cmd,blob=prev.need,prev.read,prev.save,prev.sha,prev.cmd,prev.blob
audit,good,structured,normalized=prev.audit,prev.good,prev.structured,prev.normalized
run,digest,module_path,snapshot=prev.run,prev.digest,prev.module_path,prev.snapshot
AX,VALID=prev.AX,prev.VALID

def binding(root,cur,out):
    h=os.environ["GITHUB_SHA"]
    need(cmd(cur,"git","rev-parse","HEAD")==h and cmd(cur,"git","rev-parse","HEAD^")==BASE,"HEAD")
    need(cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE and cmd(root,"git","rev-parse","HEAD^1")==BASE1 and cmd(root,"git","rev-parse","HEAD^2")==BASE2,"CANONICAL")
    need(set(cmd(cur,"git","diff","--no-renames","--name-status",BASE,h).splitlines())=={"A\t"+p for p in ALLOWED},"APPEND_ONLY")
    need(cmd(root,"git","diff","--no-renames","--name-status",BASE1,BASE)=="A\t"+str(prev.SOURCE),"CERTIFIED_ADDITIVE_PARENT")
    need(blob(cur/SOURCE)==BLOB and blob(root/prev.SOURCE)==prev.BLOB and sha(root/prev.SOURCE)==ind.SOURCE,"SOURCE_BYTES")
    need(cmd(root,"git","status","--porcelain","--untracked-files=all","--","formal","lean","lean-toolchain","lakefile.toml","lake-manifest.json")=="","TRACKED_INPUTS")
    need(not (root/SOURCE).exists(),"CANDIDATE_NOT_NEW")
    helper=Path(os.environ["RUNNER_TEMP"])/"qi-v652-fixed-helpers"
    need(blob(helper/"qi_v652_r1_sandbox.py")=="43f99b9725b584ec7bd90ad139275e73a41e1bcc" and blob(helper/"qi_v652_r1_independent.py")=="844384f30087f85b9cc945bc2d337adb7685fbe2","FIXED_HELPERS")
    save(out/"binding.json",dict(base=BASE,base_tree=TREE,head=h,tree=cmd(cur,"git","rev-parse","HEAD^{tree}"),source_blob=BLOB,source_sha256=sha(cur/SOURCE),parent_head=PHEAD,parent_run=PRUN,parent_artifact=PART,cache_base=BASE1,cache_run=prev.CACHE_RUN,cache_artifact=prev.CACHE_ART,run=int(os.environ["GITHUB_RUN_ID"]),attempt=os.environ["GITHUB_RUN_ATTEMPT"]))

def parent_evidence(root,out):
    t=Path(os.environ["RUNNER_TEMP"]); p=t/"v653-parent-independent.zip"
    r=read(t/"v653-parent-run.json"); a=read(t/"v653-parent-artifact.json"); jobs=read(t/"v653-parent-jobs.json")["jobs"]
    need(r["id"]==PRUN and r["head_sha"]==PHEAD and r["status"]=="completed" and r["conclusion"]=="success" and r["run_attempt"]==1,"PARENT_RUN")
    need(a["id"]==PART and a["size_in_bytes"]==PSIZE and a["digest"]=="sha256:"+PDIGEST and a["workflow_run"]["id"]==PRUN and a["workflow_run"]["head_sha"]==PHEAD and not a["expired"],"PARENT_ART")
    need(len(jobs)==1 and jobs[0]["id"]==PJOB and jobs[0]["head_sha"]==PHEAD and jobs[0]["conclusion"]=="success" and all(s["conclusion"]=="success" for s in jobs[0]["steps"]),"PARENT_JOB")
    need(p.stat().st_size==PSIZE and sha(p)==PDIGEST,"PARENT_ZIP_BYTES")
    started=time.monotonic(); prefix="qi-v652-independent/"
    hist=out/"historical";hist.mkdir()
    with zipfile.ZipFile(p) as z:
        names=z.namelist();need(len(names)==len(set(names))==72 and z.testzip() is None,"PARENT_ZIP_CRC")
        hashes={n:digest(z.read(n)) for n in names}
        def j(n):return json.loads(z.read(prefix+n))
        cert=j("independent.json"); inv=j("inventory.json"); ns=[d["name"] for d in inv]; th=[d["name"] for d in inv if d["kind"]=="theorem"]
        need(hashes[prefix+"independent.json"]==PRECEIPT and cert["status"]=="QI_V652_R1_INDEPENDENT_LEAN_GREEN" and cert["head"]==PHEAD and cert["tree"]==PTREE and cert["run"]==PRUN and cert["canonical_head"]==BASE1 and cert["independent_ci"] is True and cert["merge_authority"] is False and cert["non_strict_bicategory_isomorphism"]=="PROVED","PARENT_SCOPE")
        need(len(ns)==len(set(ns))==30 and len(th)==24 and cert["source_blob"]==prev.BLOB and cert["source_sha256"]==ind.SOURCE and cert["error_warning_sorryAx"]==[0,0,0] and cert["input_stable"] is True and cert["lake_dependency_rebuilds"]==[] and cert["structured_mcp_comparisons"]==25 and cert["direct_olean_equal"] and cert["import_olean_equal"],"PARENT_CERT")
        rb=j("runner-binding.json")
        need(cert["runner"]==rb and rb["old_run"]==ind.RUN and rb["run"]==PRUN and rb["job"]==PJOB and rb["old_runner"]!=rb["runner"] and rb["runner"]==jobs[0]["runner_name"],"PARENT_RUNNER")
        need(z.read(prefix+"candidate-source.lean")== (root/prev.SOURCE).read_bytes() and hashes[prefix+"candidate.olean"]==ind.DIRECT and hashes[prefix+"import.olean"]==ind.IMPORT,"PARENT_ACTUAL_SOURCE_OLEAN")
        # Stage only explicitly named originals and metadata; no general extraction.
        sbdata=z.read("v652-sandbox-original.zip")
        need(len(sbdata)==ind.SIZE and digest(sbdata)==ind.DIGEST,"NESTED_SANDBOX_BYTES")
        with (t/"v652-sandbox-original.zip").open("xb") as f:f.write(sbdata)
        with zipfile.ZipFile(io.BytesIO(sbdata)) as s:
            need(len(s.namelist())==len(set(s.namelist()))==64 and s.testzip() is None,"NESTED_SANDBOX_CRC")
            need(j("r1-archive-audit.json")["member_sha256"]=={n:digest(s.read(n)) for n in s.namelist()},"NESTED_SANDBOX_ALL_HASHES")
            with (t/"qi-v651-independent-original.zip").open("xb") as f:f.write(s.read("qi-v651-independent-original.zip"))
            for n in ("qi-v651-independent-run.json","qi-v651-independent-jobs.json","qi-v651-independent-artifact.json","qi-v652-canonical-cache-run.json","qi-v652-canonical-cache-artifact.json"):
                need(z.read(n)==s.read(n),"HISTORICAL_METADATA:"+n)
                with (t/n).open("xb") as f:f.write(z.read(n))
            for n in ("candidate-source.lean","candidate.olean","import.olean","inventory.json","inputs-before.json"):
                need(z.read(prefix+n)==s.read("qi-v652/"+n),"INDEPENDENT_EQUAL:"+n)
            for n in ("mcp-full.json",*(f"mcp-theorem-{i:02d}.json" for i in range(24))):
                need(structured(j(n))==structured(json.loads(s.read("qi-v652/"+n))),"MCP_COMPARISON:"+n)
        v=ind.verify_archive(root,hist)
        want,capsule=prev.parent_evidence(root,hist)
        inp=j("inputs-before.json");mp=j("mcp.json");dr=j("direct.json");la=j("lake.json")
        need(want==v["inputs"]==inp==j("inputs-after-mcp.json")==j("inputs-after-direct.json") and all(j(n)==[] for n in ("preflight-differences.json","after-mcp-differences.json","after-direct-differences.json")),"PARENT_STABLE_INPUTS")
        need(v["axes"]==mp["axioms"]==dr["axioms"]==la["axioms"]==cert["axioms"] and all(set(x)==AX for x in v["axes"].values()) and all(q["passed"] for q in (mp,dr,la)) and mp["errors"]==[] and mp["full_coverage"]==dict(success=True,partial=False,timed_out=False,failed_dependencies=[]),"PARENT_AXES")
        full=structured(j("mcp-full.json"))
        aa,ee=audit("\n".join(i["message"] for i in full["items"]),PNS,ns)
        need(good(ee) and aa==v["axes"] and all(i["severity"] not in ("error","warning") for i in full["items"]),"PARENT_RAW_MCP")
        for i,n in enumerate(th):
            row=structured(j(f"mcp-theorem-{i:02d}.json"))
            need(row["warnings"]==[] and normalized(row["axioms"])==v["axes"][n],"PARENT_RAW_THEOREM:"+n)
        for n in ("direct.log","lake-import.log"):
            log=z.read(prefix+n).decode();aa,ee=audit(log,PNS,ns)
            need(aa==v["axes"] and good(ee) and not re.search(r"(?m)^.*(?:error|warning):",log),"PARENT_RAW_LOG:"+n)
        need(PMOD not in want["local"] and PMOD not in capsule and len(capsule)==47,"NEW_PARENT_MODULE")
        capsule[PMOD]=z.read(prefix+"import.olean")
        expected=dict(want);expected["local"]=dict(want["local"],**{PMOD:dict(source=ind.SOURCE,olean=ind.IMPORT)})
        need(len(expected["local"])==999 and len(capsule)==48 and sum(map(len,capsule.values()))==30240800,"CAPSULE_48")
        save(out/"parent-evidence.json",dict(status="EXACT_V652_INDEPENDENT_REOBSERVED",run=PRUN,head=PHEAD,artifact=PART,sha256=PDIGEST,member_hashes=hashes,nested_sandbox_members=64,structured_mcp_comparisons=25,axioms=v["axes"],capsule_available=48,capsule_bytes=30240800,seconds=time.monotonic()-started))
        save(out/"expected-inputs.json",expected)
        return expected,capsule,ns,v["axes"]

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
    save(out/"capsule-reuse.json",dict(status="EXACT_INHERITED_DEPENDENCIES",available=len(capsule),restored=restored,already_present=sorted(set(capsule)-set(restored)),recovery_build_invoked=False,seconds=time.monotonic()-start))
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
    need(set(graph)==set(expected) and external==set(prior["external"]) and all(d in graph or d in external for ds in graph.values() for d in ds),"V653_EXACT_CLOSURE")
    return graph


def evaluate_mcp(root,ds,txt,out):
    sys.path.insert(0,str(root))
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
    names=[d["name"] for d in ds]
    thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    prints={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV653\w+)\s*$",txt)}
    items=[]; axioms={}; errors=[]; per={}; coverage={}
    client=None
    launch=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
    start=time.monotonic()
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,
                                           "LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=1950)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v653-R1","version":"1"}})
        save(out/"mcp-init.json",init)
        need(init["result"]["serverInfo"]["version"]=="0.30.0","MCP_VERSION")
        client.notify("notifications/initialized")
        need({"lean_diagnostic_messages","lean_verify"}<=set(tool_map(client.request("tools/list"))),"MCP_TOOLS")
        try:
            raw=client.request("tools/call",{"name":"lean_diagnostic_messages","arguments":{"file_path":str(SOURCE),"start_line":1,"end_line":len(txt.splitlines()),"timeout_s":1800}})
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
    print("QI_V653_MCP_ALL_DECLARATIONS",json.dumps(obs,ensure_ascii=False),flush=True)
    return result


def main():
    p=argparse.ArgumentParser();p.add_argument("--root",type=Path,required=True);p.add_argument("--out",type=Path,required=True);x=p.parse_args()
    cur=Path.cwd().resolve();root=x.root.resolve();out=x.out.resolve();out.mkdir(parents=True,exist_ok=False)
    binding(root,cur,out)
    want,capsule,pnames,pax=parent_evidence(root,out)
    graph=graph_for(root,out,want,want["local"]);save(out/"dependency-closure.json",graph)
    before=restore_dependencies(root,out,want,capsule)
    sys.path.insert(0,str(root))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    raw=(cur/SOURCE).read_bytes();txt=raw.decode()
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|structure|instance) ([sS]electedV653\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(txt.splitlines())==512 and len(names)==len(set(names))==50 and sum(d["kind"]=="theorem" for d in ds)==23 and names==re.findall(r"(?m)^#print axioms ([sS]electedV653\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[PMOD],"CANDIDATE_INVENTORY")
    save(out/"inventory.json",ds)
    target=root/SOURCE;ole=root/".lake/build/lib/lean"/module_path(MOD)
    need(not target.exists() and not ole.exists(),"FRESH_CANDIDATE")
    with target.open("xb") as f:f.write(raw)
    with (out/"candidate-source.lean").open("xb") as f:f.write(raw)
    mp=evaluate_mcp(root,ds,txt,out)
    mid,md=snapshot(root,want);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
    pa=direct=lake=None
    if mp["passed"] and not md and mid==before:
        pf=out/"parent-audit.lean";pf.write_text("import "+PMOD+"\n"+"".join("#print axioms "+PNS+n+"\n" for n in pnames))
        rc,log,sec=run(root,["lake","env","lean",str(pf)],out/"parent-direct.log")
        a,e=audit(log,PNS,pnames)
        pa=dict(passed=rc==0 and a==pax and good(e) and not re.search(r"(?m)^.*(?:error|warning):",log),axioms=a,issues=e,seconds=sec);save(out/"parent-audit.json",pa)
        if pa["passed"]:
            dest=out/"candidate.olean";rc,log,sec=run(root,["lake","env","lean","-o",str(dest),str(SOURCE)],out/"direct.log")
            a,e=audit(log,NS,names)
            direct=dict(passed=rc==0 and good(e) and a==mp["axioms"] and dest.is_file() and not re.search(r"(?m)^.*(?:error|warning):",log),axioms=a,issues=e,exit_code=rc,seconds=sec,olean_sha256=sha(dest) if dest.is_file() else None);save(out/"direct.json",direct)
            if direct["passed"]:
                rc,log,sec=run(root,["lake","build","+"+MOD],out/"lake-build.log")
                ia=out/"import-audit.lean";ia.write_text("import "+MOD+"\n"+"".join("#print axioms "+NS+n+"\n" for n in names))
                ir,il,dt=run(root,["lake","env","lean",str(ia)],out/"lake-import.log")
                a,e=audit(il,NS,names);built=re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)",log);inherited=sorted(set(built)&set(want["local"]))
                lake=dict(passed=rc==0 and ir==0 and ole.is_file() and good(e) and a==mp["axioms"] and not re.search(r"(?m)^.*(?:error|warning):",log+"\n"+il) and not inherited and MOD in built,axioms=a,issues=e,build_exit=rc,import_exit=ir,seconds=sec+dt,olean_sha256=sha(ole) if ole.is_file() else None,built_modules=built,inherited_rebuilds=inherited)
                save(out/"lake.json",lake)
                if ole.is_file():shutil.copyfile(ole,out/"import.olean")
    final,fd=snapshot(root,want);save(out/"inputs-after-direct.json",final);save(out/"after-direct-differences.json",fd)
    stable=not md and not fd and before==mid==final and sha(target)==sha(cur/SOURCE)
    ok=bool(mp["passed"] and pa and pa["passed"] and direct and direct["passed"] and lake and lake["passed"] and stable)
    receipt=dict(status="QI_V653_R1_SANDBOX_GREEN" if ok else "HOLD",head=os.environ["GITHUB_SHA"],base=BASE,base_tree=TREE,source_blob=BLOB,source_sha256=sha(cur/SOURCE),run=int(os.environ["GITHUB_RUN_ID"]),attempt=os.environ["GITHUB_RUN_ATTEMPT"],source_lines=512,declarations=50,theorems=23,mcp=mp,parent_audit=pa,direct=direct,lake=lake,input_stable=stable,matched_local_dependencies=999 if stable else None,parent_independent_reobserved=True,independent_ci=False,merge_authority=False,arbitrary_exact_compatible_local_hom_descent="PROVED" if ok else "NOT_CERTIFIED",arbitrary_weak_transition_objects="NOT_CLAIMED",weak_bilimit="NOT_CLAIMED",hyperdescent="NOT_CLAIMED")
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True),flush=True)
    return 0 if ok else 2

if __name__=="__main__":
    sys.exit(main())

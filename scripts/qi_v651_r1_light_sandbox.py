#!/usr/bin/env python3
"""Bounded v6.51 sandbox: archived parent re-observation, exact live inputs,
actual MCP through every declaration, then direct Lean and Lake import.
No independent certification, no merge authority. Any missing evidence is HOLD.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time

BASE="71066616290d7a926e33456c62f42e02c3350be4"
TREE="9e8bb89277020424a30d86a6b89bac1268ba1d6d"
R5="f8b9c3cb98c768226d8d8cbd8cea9049d533c8a9"
SOURCE=Path("formal/KUOS/Architecture/QiC60SharedEdgeNonStrictLocalizationV6_51.lean")
BLOB="5215fb3a6d04ca2c57acd122decbc7f1c5d26ac5"
PARENT=Path("formal/KUOS/Architecture/QiC60SharedEdgeNonStrictBicategoryV6_50.lean")
PMOD="KUOS.Architecture.QiC60SharedEdgeNonStrictBicategoryV6_50"
PNAMESPACE="KUOS.Architecture.QiC60SharedEdgeV650."
MOD="KUOS.Architecture.QiC60SharedEdgeNonStrictLocalizationV6_51"
NS="KUOS.Architecture.QiC60SharedEdgeV651."
AX={"Classical.choice","Quot.sound","propext"}
ALLOWED={str(SOURCE),"scripts/qi_v651_r1_light_sandbox.py",".github/workflows/qi-v651-r1-light-sandbox.yml","research/qi-ci/r5/v651-r1-scope.md"}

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

def bindings(root,cur,arch,out):
    head=os.environ["GITHUB_SHA"]
    need(cmd(cur,"git","rev-parse","HEAD")==head and cmd(cur,"git","rev-parse","HEAD^")==R5,"CANDIDATE_HEAD")
    need(cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL_BASE")
    need(set(cmd(cur,"git","diff","--no-renames","--name-status",R5,head).splitlines())=={"A\t"+x for x in ALLOWED},"APPEND_ONLY")
    need(cmd(cur,"git","diff","--name-status",BASE,head,"--","formal","lakefile.toml","lake-manifest.json","lean-toolchain")=="A\t"+str(SOURCE),"ONLY_NEW_FORMAL")
    need(blob(cur/SOURCE)==BLOB and blob(root/PARENT)=="3046363ee10397157b80d640cfb2fcb3c54d3c9a","SOURCE_BLOB")
    r=read(arch/"receipt.json")
    need(r["status"]=="QI_R5_CROSS_RUN_PARENT_AUDIT_GREEN" and r["head"]==head and str(r["run"])==os.environ["GITHUB_RUN_ID"]
         and r["original_actions_archives_used"] is False and r["parent_audit"]["paths"]==595 and r["parent_audit"]["unique_crc"]==23
         and r["parent_audit"]["fixed_members"]==15 and r["parent_audit"]["structured_mcp"]==6,"FRESH_PARENT_REOBSERVATION")
    prior=read(arch/"parent-inputs-before.json")
    need(prior==read(arch/"parent-inputs-after-direct.json")==read(arch/"parent-inputs-after-mcp.json"),"ARCHIVED_INPUT_STABILITY")
    need(len(prior["local_dependencies"])==996 and len(prior["external_mathlib_closure"]["graph"])==361 and len(prior["external_oleans"])==121,"ARCHIVED_INPUT_SCOPE")
    need(sha(root/PARENT)==r["parent_audit"]["source_sha256"],"CANONICAL_PARENT_BYTES")
    save(out/"binding.json",dict(head=head,tree=cmd(cur,"git","rev-parse","HEAD^{tree}"),base=BASE,base_tree=TREE,
                                  source_blob=BLOB,archive_run=r["archive_run"],archive_head=r["archive_head"],
                                  run=int(os.environ["GITHUB_RUN_ID"]),attempt=os.environ["GITHUB_RUN_ATTEMPT"]))
    return r,prior

def live_snapshot(root,prior,receipt):
    # The first .olean on the actual Lake/Lean load path is the relevant one.
    lean_path=cmd(root,"lake","env","printenv","LEAN_PATH")
    search=[(root/p).resolve() for p in lean_path.split(os.pathsep) if p]
    prefix=Path(cmd(root,"lake","env","lean","--print-prefix"))
    search.append(prefix/"lib/lean")
    def resolve(m):
        rel=Path(m.replace(".","/")+".olean")
        for base in search:
            p=base/rel
            if p.is_file(): return p
        return None
    def h(p):return sha(p) if p and p.is_file() else None
    loc={}
    expected=dict(prior["local_dependencies"])
    expected[PMOD]={"source":receipt["parent_audit"]["source_sha256"],"olean":receipt["parent_audit"]["import_olean"]}
    for m in sorted(expected):
        loc[m]={"source":h(root/"formal"/(m.replace(".","/")+".lean")),"olean":h(resolve(m))}
    ext={m:h(resolve(m)) for m in prior["external_oleans"]}
    closure=prior["external_mathlib_closure"]
    ext_source={m:h(root/".lake/packages/mathlib"/(m.replace(".","/")+".lean")) for m in closure["sources"]}
    ext_ole={m:h(resolve(m)) for m in closure["oleans"]}
    ext_blobs={m:blob(root/".lake/packages/mathlib"/(m.replace(".","/")+".lean")) for m in closure["fixed_source_blobs"]}
    actual={"local":loc,"external":ext,"mathlib_sources":ext_source,"mathlib_oleans":ext_ole,"mathlib_blobs":ext_blobs,
            "pins":{n:h(root/n) for n in prior["pins"]}}
    want={"local":expected,"external":prior["external_oleans"],"mathlib_sources":closure["sources"],
          "mathlib_oleans":closure["oleans"],"mathlib_blobs":closure["fixed_source_blobs"],"pins":prior["pins"]}
    diffs=[{"group":k,"key":n,"expected":v,"actual":actual[k].get(n)} for k,rows in want.items() for n,v in rows.items() if actual[k].get(n)!=v]
    return actual,diffs

def evaluate_mcp(root,ds,txt,out):
    sys.path.insert(0,str(root))
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
    names=[d["name"] for d in ds]
    thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    prints={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms (selectedV651\w+)\s*$",txt)}
    items=[]; axioms={}; errors=[]; per={}; coverage={}
    client=None
    launch=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
    start=time.monotonic()
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,
                                           "LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=1150)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v651-R1","version":"1"}})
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
    print("QI_V651_MCP_ALL_DECLARATIONS",json.dumps(obs,ensure_ascii=False),flush=True)
    return result

def main():
    a=argparse.ArgumentParser()
    for n in ("root","parent","out"): a.add_argument("--"+n,type=Path,required=True)
    x=a.parse_args()
    cur=Path.cwd().resolve();root=x.root.resolve();arch=x.parent.resolve();out=x.out.resolve()
    out.mkdir(parents=True,exist_ok=False)
    r,prior=bindings(root,cur,arch,out)
    sys.path.insert(0,str(root))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    raw=(cur/SOURCE).read_bytes();txt=raw.decode()
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(def|theorem) (selectedV651\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(txt.splitlines())==152 and len(names)==7 and len(set(names))==7 and names==re.findall(r"(?m)^#print axioms (selectedV651\w+)\s*$",txt)
         and re.findall(r"(?m)^import (\S+)",txt)==[PMOD],"CANDIDATE_INVENTORY")
    save(out/"inventory.json",ds)
    with (out/"candidate-source.lean").open("xb") as f:f.write(raw)
    before,diffs=live_snapshot(root,prior,r)
    save(out/"inputs-before.json",before)
    save(out/"preflight-differences.json",diffs)
    need(not diffs,"LIVE_DEPENDENCY_BYTES:"+str(len(diffs)))
    target=root/SOURCE
    need(not target.exists(),"NO_SOURCE_OVERWRITE")
    with target.open("xb") as f:f.write(raw)
    ole=root/".lake/build/lib/lean"/(MOD.replace(".","/")+".olean")
    need(not ole.exists(),"NO_OLEAN_OVERWRITE")
    mcp=evaluate_mcp(root,ds,txt,out)
    mid,mid_diffs=live_snapshot(root,prior,r)
    save(out/"inputs-after-mcp.json",mid)
    save(out/"after-mcp-differences.json",mid_diffs)
    direct=None; lake=None; parent_audit=None
    if mcp["passed"] and not mid_diffs and before==mid:
        pnames=[d["name"] for d in read(arch/"parent-inventory.json")]
        pa=out/"parent-audit.lean"
        pa.write_text("import "+PMOD+"\n"+"".join("#print axioms "+PNAMESPACE+n+"\n" for n in pnames))
        rc,log,secs=run(root,["lake","env","lean",str(pa)],out/"parent-direct.log")
        obs,issues=audit(log,PNAMESPACE,pnames)
        parent_audit=dict(passed=rc==0 and good(issues) and all(set(v)==AX for v in obs.values()) and len(obs)==8,
                          axioms=obs,issues=issues,seconds=secs)
        save(out/"parent-audit.json",parent_audit)
        rc,log,secs=run(root,["lake","env","lean","-o",str(out/"candidate.olean"),str(SOURCE)],out/"direct.log")
        obs,issues=audit(log,NS,names)
        direct=dict(passed=rc==0 and good(issues) and obs==mcp["axioms"] and not re.search(r"(?m)^.*(?:error|warning):",log)
                    and (out/"candidate.olean").is_file(),axioms=obs,issues=issues,exit_code=rc,seconds=secs)
        save(out/"direct.json",direct)
        if direct["passed"]:
            rc,log,secs=run(root,["lake","build","+"+MOD],out/"lake-build.log")
            ia=out/"import-audit.lean"
            ia.write_text("import "+MOD+"\n"+"".join("#print axioms "+NS+n+"\n" for n in names))
            ir,il,dt=run(root,["lake","env","lean",str(ia)],out/"lake-import.log")
            ao,ai=audit(il,NS,names)
            lake=dict(passed=rc==0 and ir==0 and ole.is_file() and good(ai) and ao==mcp["axioms"]
                      and not re.search(r"(?m)^.*(?:error|warning):",log+"\n"+il),axioms=ao,issues=ai,
                      seconds=secs+dt,build_exit=rc,import_exit=ir,olean_sha256=sha(ole) if ole.is_file() else None)
            save(out/"lake.json",lake)
            if ole.is_file():shutil.copyfile(ole,out/"import.olean")
    last,last_diffs=live_snapshot(root,prior,r)
    save(out/"inputs-after-direct.json",last)
    save(out/"after-direct-differences.json",last_diffs)
    stable=before==mid==last and not mid_diffs and not last_diffs and sha(target)==sha(out/"candidate-source.lean")
    ok=bool(mcp["passed"] and parent_audit and parent_audit["passed"] and direct and direct["passed"] and lake and lake["passed"] and stable)
    result=dict(status="QI_V651_R1_LIGHT_SANDBOX_GREEN" if ok else "HOLD",head=os.environ["GITHUB_SHA"],base=BASE,source_blob=BLOB,
                run=int(os.environ["GITHUB_RUN_ID"]),attempt=os.environ["GITHUB_RUN_ATTEMPT"],source_lines=152,declarations=7,
                mcp=mcp,direct=direct,lake=lake,parent_audit=parent_audit,input_stable=stable,
                matched_local_dependencies=len(before["local"]),matched_external_oleans=len(before["external"]),
                matched_mathlib_sources=len(before["mathlib_sources"]),matched_mathlib_oleans=len(before["mathlib_oleans"]),
                old_archives_replayed=False,archived_parent_reobserved=True,independent_ci=False,merge_authority=False,
                bundled_localization_pseudofunctor="PROVED" if ok else "NOT_CERTIFIED",bicategory_equivalence="NOT_CLAIMED")
    save(out/"sandbox.json",result)
    print(json.dumps(result,ensure_ascii=False,sort_keys=True),flush=True)
    return 0 if ok else 2

if __name__=="__main__":
    sys.exit(main())

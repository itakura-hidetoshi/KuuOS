#!/usr/bin/env python3
"""Qi v6.12 R1 isolated candidate evaluation; never merge authority."""
import argparse, hashlib, json, os, re, subprocess, sys, time
from pathlib import Path

BASE = "d2b1ef0426e42efba1c039e39ad6df15b8d76773"
TREE = "853be9b217dc9658e1805cd871834b5af1b1190f"
SOURCE = "formal/KUOS/Architecture/QiC60SharedEdgeK5V6_12.lean"
BLOB = "fe1669079143c8ca2eb68f45473574bd2d2546a7"
NS = "KUOS.Architecture.QiC60SharedEdgeV612."
PARENT = "KUOS.Architecture.QiC60SharedEdgeWitnessDiagramV6_11"
PARENT_BLOB = "729ba599bbbfe67f5b1cd21dc433cb6fc80fa426"
PARENT_SOURCE_SHA = "fc3a8a18d4f6ea275b43b492231001a891afab14d7fec847ebb8080ec8cca8b8"
PARENT_STANDALONE = "9339fd5c8aade82e4c64c88fe8bde12ee8227a01720dfc658b0e0c81e9eba2e5"
PARENT_ARCHIVE = {"run_id":46862601368,"artifact_id":15595710037,"digest":"e0ecec56fe95b1ba0e9d2cd2c8ae26d557b153b88d2331320bcae12aff8f38bb"}
CACHE = {"artifact_id":15739779390,"artifact_digest":"4a564ed4279594fe0d9ee1d64efbb8788d748fe0589ccc504f1108e8c931ccbc","artifact_size":940852864,"source_head":BASE,"run_id":47101576815,"run_attempt":1,"job_id":144236409091,"scope_digest":"f471420a2ef74cbb3c14a6eec678a33965d8f40499c1cf2213a334a44dfa198a"}
LEAN = "leanprover/lean4:v4.30.0-rc2"
MATHLIB = "5450b53e5ddc75d46418fabb605edbf36bd0beb6"
MCP = "0.30.0"
STANDARD = {"Classical.choice","Quot.sound","propext"}

def need(ok, msg):
    if not ok:
        raise RuntimeError(msg)

def sha(path):
    h=hashlib.sha256()
    with path.open("rb") as f:
        for b in iter(lambda:f.read(1024*1024),b""):
            h.update(b)
    return h.hexdigest()

def blob(raw):
    return hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()

def save(path,obj):
    with path.open("x",encoding="utf-8") as f:
        json.dump(obj,f,indent=2,sort_keys=True,ensure_ascii=False)
        f.write("\n")

def cmd(root,*args):
    return subprocess.check_output(args,cwd=root,text=True).strip()

def normalized(values):
    need(isinstance(values,list) and all(isinstance(x,str) for x in values),"AXIOM_FORMAT")
    aliases={"Classical.choice.{u}":"Classical.choice","Quot.sound.{u}":"Quot.sound"}
    rows=[aliases.get(x,x) for x in values]
    need(set(rows)<=STANDARD and len(set(rows))==len(rows),"AXIOM_OUTSIDE_STANDARD")
    return sorted(rows)

def audit(log,ns,names):
    rows={}
    issues=[]
    for full,_,raw in re.findall(r"'([^']+)' (does not depend on any axioms|depends on axioms: \[([^\]]*)\])",log,re.S):
        if not full.startswith(ns):
            continue
        name=full.removeprefix(ns)
        if name not in names or name in rows:
            issues.append("UNEXPECTED_OR_DUPLICATE:"+name)
            continue
        try:
            rows[name]=normalized([x.strip() for x in raw.split(",") if x.strip()])
        except Exception as e:
            issues.append(name+":"+str(e))
    return rows,issues

def direct(root,source,log_path,out=None):
    args=["lake","env","lean","-DwarningAsError=true","-Dweak.sorryAsError=true"]
    if out is not None:
        args+=["-o",str(out)]
    args.append(str(source))
    start=time.monotonic()
    with log_path.open("x") as f:
        try:
            result=subprocess.run(args,cwd=root,stdout=f,stderr=subprocess.STDOUT,timeout=900)
            rc=result.returncode
        except subprocess.TimeoutExpired:
            rc=124
    log=log_path.read_text(errors="replace")
    print(log,flush=True)
    return rc,log,time.monotonic()-start

def structured(response):
    v=response.get("result")
    need(isinstance(v,dict) and v.get("isError") is False,"MCP_ERROR")
    items=v.get("content")
    need(isinstance(items,list) and all(isinstance(x,dict) for x in items),"MCP_CONTENT")
    txt=[x.get("text") for x in items if x.get("type")=="text"]
    need(len(txt)==1 and isinstance(txt[0],str),"MCP_TEXT")
    obj=v.get("structuredContent")
    need(isinstance(obj,dict),"MCP_STRUCTURED")
    if set(obj)=={"result"}:
        obj=obj["result"]
    need(isinstance(obj,dict) and obj==json.loads(txt[0]),"MCP_REPRESENTATION_MISMATCH")
    return obj

def main():
    p=argparse.ArgumentParser()
    p.add_argument("--root",type=Path,required=True)
    p.add_argument("--candidate",type=Path,required=True)
    p.add_argument("--out",type=Path,required=True)
    p.add_argument("--cache-log",type=Path,required=True)
    a=p.parse_args()
    root=a.root.resolve(); candidate=a.candidate.resolve(); out=a.out.resolve()
    out.mkdir(parents=True,exist_ok=False)
    sys.path.insert(0,str(root))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient, PROTOCOL_VERSION, call_tool, tool_map, DISABLED_DURING_PROBE, server_version
    need(cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"BASE_DRIFT")
    need((root/"lean-toolchain").read_text().strip()==LEAN,"LEAN_PIN")
    need(cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==MATHLIB,"MATHLIB_PIN")
    version=cmd(root,"lake","env","lean","--version")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[CACHE],"EXACT_CANONICAL_CACHE_NOT_RESTORED")
    raw=candidate.read_bytes(); text=raw.decode("utf-8")
    need(blob(raw)==BLOB,"SOURCE_BLOB")
    clean=without_comments_strings(text)
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",clean),"FORBIDDEN_TOKEN")
    decls=[{"kind":m.group(1),"name":m.group(2),"line":text.count("\n",0,m.start())+1} for m in re.finditer(r"(?m)^(def|theorem) (selectedV612\w+)",text)]
    names=[d["name"] for d in decls]; thms=[d["name"] for d in decls if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==22 and len(thms)==14,"INVENTORY")
    need(names==re.findall(r"(?m)^#print axioms (selectedV612\w+)\s*$",text),"AUDIT_INVENTORY")
    save(out/"inventory.json",decls)
    parent_src=root/"formal"/(PARENT.replace(".","/")+".lean")
    parent_olean=root/".lake/build/lib/lean"/(PARENT.replace(".","/")+".olean")
    need(blob(parent_src.read_bytes())==PARENT_BLOB and sha(parent_src)==PARENT_SOURCE_SHA and parent_olean.is_file(),"PARENT_SOURCE_OR_OLEAN")
    parent_names=re.findall(r"(?m)^#print axioms (\w+)\s*$",parent_src.read_text())
    need(len(parent_names)==len(set(parent_names))==40,"PARENT_INVENTORY")
    parent_audit=out/"parent-audit.lean"
    parent_audit.write_text("import "+PARENT+"\n"+"".join("#print axioms KUOS.Architecture.QiC60SharedEdgeV611."+x+"\n" for x in parent_names))
    prc,plog,pt=direct(root,parent_audit,out/"parent-audit.log")
    p_rows,p_issues=audit(plog,"KUOS.Architecture.QiC60SharedEdgeV611.",parent_names)
    parent_ok=prc==0 and not p_issues and set(p_rows)==set(parent_names) and not re.search(r"\b(?:error|warning):|\bsorryAx\b",plog)
    save(out/"parent.json",{"passed":parent_ok,"source_blob":PARENT_BLOB,"source_sha256":PARENT_SOURCE_SHA,"lake_olean_sha256":sha(parent_olean),"standalone_olean_sha256":PARENT_STANDALONE,"historical_independent_artifact":PARENT_ARCHIVE,"axioms":p_rows,"issues":p_issues,"seconds":pt})
    need(parent_ok,"PARENT_AUDIT")
    target=root/SOURCE
    need(not target.exists(),"OVERWRITE_FORBIDDEN")
    with target.open("xb") as f:
        f.write(raw)
    # Capture the exact local import closure (source and cached olean),
    # not merely a matching declaration name. External packages remain pinned.
    imports=lambda t: [m for line in without_comments_strings(t).splitlines() for m in (re.match(r"^\s*(?:public\s+)?import\s+(.+?)\s*$",line).group(1).split() if re.match(r"^\s*(?:public\s+)?import\s+(.+?)\s*$",line) else [])]
    paths={}
    external=set()
    pending=imports(text)
    visited=set()
    while pending:
        module=pending.pop()
        if module in visited: continue
        visited.add(module)
        stem=module.replace(".","/")
        src=next((root/d/(stem+".lean") for d in ("formal","lean") if (root/d/(stem+".lean")).is_file()),None)
        if src is None:
            external.add(module); continue
        ole=root/".lake/build/lib/lean"/(stem+".olean")
        need(ole.is_file(),"LOCAL_DEPENDENCY_OLEAN_MISSING:"+module)
        paths[module]=(src,ole)
        pending.extend(imports(src.read_text()))
    need(PARENT in paths,"PARENT_NOT_IN_IMPORT_CLOSURE")
    def snapshot():
        return {"source_sha256":sha(target),"candidate_sha256":sha(candidate),"pin_sha256":{p:sha(root/p) for p in ("lean-toolchain","lake-manifest.json","lakefile.toml")},"local_dependencies":{k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())},"external_imports":sorted(external)}
    before=snapshot()
    save(out/"inputs-before.json",before)
    result=out/"candidate.olean"
    rc,log,dt=direct(root,target,out/"direct.log",result)
    rows,issues=audit(log,NS,names)
    direct_ok=rc==0 and result.is_file() and set(rows)==set(names) and not issues and not re.search(r"\b(?:error|warning):|\bsorryAx\b",log)
    save(out/"direct.json",{"passed":direct_ok,"exit_code":rc,"seconds":dt,"axioms":rows,"issues":issues,"missing":sorted(set(names)-set(rows)),"olean_sha256":sha(result) if result.is_file() else None})
    after=snapshot()
    save(out/"inputs-after-direct.json",after)
    stable=after==before
    # Evaluate actual Lean MCP even if direct Lean reports failure.
    # Store every returned diagnostic and every theorem response independently.
    mp={}; merrors=[]; diag={}
    start=time.monotonic()
    launch=["uvx","--from","lean-lsp-mcp=="+MCP,"lean-lsp-mcp","--transport","stdio"]
    env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,"LEAN_MCP_SCRATCH_SLOTS":"1"}
    client=None
    try:
        actual_version=server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env=env,timeout_seconds=180)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v612-R1","version":"1"}})
        save(out/"mcp-initialize.json",init)
        need(init["result"]["serverInfo"]["version"]==MCP,"MCP_VERSION")
        client.notify("notifications/initialized")
        tools=tool_map(client.request("tools/list"))
        need({"lean_diagnostic_messages","lean_verify"}<=set(tools),"MCP_TOOL_INVENTORY")
        for severity in ("error","warning"):
            try:
                r=call_tool(client,"lean_diagnostic_messages",{"file_path":SOURCE,"timeout_s":180,"severity":severity})
                save(out/("mcp-diagnostics-"+severity+".json"),r)
                d=structured(r);diag[severity]=d
                need(d.get("success") is True and d.get("partial") is False and d.get("timed_out") is False and d.get("failed_dependencies")==[] and d.get("items")==[],"DIAGNOSTICS_"+severity)
            except Exception as ex:
                merrors.append([severity,str(ex)])
        for i,n in enumerate(thms):
            try:
                r=call_tool(client,"lean_verify",{"file_path":SOURCE,"theorem_name":NS+n,"scan_source":False})
                save(out/f"mcp-verify-{i:02d}.json",r)
                d=structured(r)
                ax=normalized(d.get("axioms"))
                need(d.get("warnings")==[],"MCP_WARNINGS")
                mp[n]=ax
                need(n in rows and rows[n]==ax,"DIRECT_MCP_AXIOM_MISMATCH")
            except Exception as ex:
                merrors.append([n,str(ex)])
    except Exception as ex:
        merrors.append(["MCP_SESSION",str(ex)])
    finally:
        if client is not None:
            try: client.close()
            except Exception as ex: merrors.append(["MCP_CLOSE",str(ex)])
    mt=time.monotonic()-start
    final=snapshot()
    save(out/"inputs-after-mcp.json",final)
    stable=stable and final==before
    states=[dict(d,direct="standard_axioms_observed" if d["name"] in rows else "unobserved",mcp=("standard_axioms_observed" if d["name"] in mp else "unobserved") if d["kind"]=="theorem" else "not_individually_queried") for d in decls]
    save(out/"declaration-observations.json",states)
    ok=direct_ok and stable and not merrors and set(mp)==set(thms) and all(mp[n]==rows[n] for n in thms)
    receipt={"status":"QI_V612_R1_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source_blob":BLOB,"source_sha256":sha(target),"direct_ok":direct_ok,"direct_seconds":dt,"direct_axiom_count":len(rows),"mcp_seconds":mt,"mcp_theorem_count":len(mp),"mcp_axioms":mp,"mcp_errors":merrors,"mcp_version_pin":MCP,"source_line_count":len(text.splitlines()),"local_dependency_count":len(paths),"input_stable":stable,"parent_audit_count":len(p_rows),"parent_independent_evidence":PARENT_ARCHIVE,"canonical_cache":CACHE,"historical_f125_concrete_transport":"BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","scope":"SHARED_EDGE_SUPPORTED_K5_TYPED_PENTAGONATOR_WORD_IMAGE","independent_ci":False,"merge_authority":False}
    save(out/"sandbox.json",receipt)
    print(json.dumps(receipt,sort_keys=True),flush=True)
    return 0 if ok else 2

if __name__=="__main__":
    sys.exit(main())

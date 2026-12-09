#!/usr/bin/env python3
"""Exact canonical cache, retained independently certified parent archives, full MCP before direct Lean and Lake. R3 replays R1/R2 preflight failures, restores missing certified oleans without overwriting; exact same Lean candidate, never merge authority."""
import argparse,hashlib,io,json,os,re,shutil,subprocess,sys,time,zipfile
from pathlib import Path
CUR=Path(__file__).resolve().parents[1]
BASE="edea829d41f3f0c5de42b4c206bf4b7ca2504820"
TREE="261dfea205aefca7882f4c885fe0593825fd9813"
SOURCE=Path("formal/KUOS/Architecture/QiC60NativeRootedPathCoherenceV6_57.lean")
MOD="KUOS.Architecture.QiC60NativeRootedPathCoherenceV6_57"
NS="KUOS.Architecture.QiC60SharedEdgeV657."
PARENT="KUOS.Architecture.QiC60NativeWitnessedHigherTransportV6_56N"
HMOD="KUOS.Architecture.QiC60SharedEdgeRawRecoveryBoundaryV6_55H"
AX={"Classical.choice","Quot.sound","propext"}
VALID=re.compile(r"[A-Za-z_][A-Za-z0-9_]*(?:\.[A-Za-z_][A-Za-z0-9_]*)*")
R1="59b45ccc4ad3abd53eb33eb1ded8152969c95743"
R1_TREE="f72f524516c98016c1c2ee80b65a9f9fadba0fbe"
R1_ALLOWED={str(SOURCE),"scripts/qi_v657_r1_sandbox.py",".github/workflows/qi-v657-r1-sandbox.yml"}
R2_ALLOWED={"scripts/qi_v657_r2_scoped_sandbox.py",".github/workflows/qi-v657-r2-sandbox.yml"}
R2="33e6d590bf4e23fdcaaa7a9a2c646fc0300a197e"
R2_TREE="e6c709ba3649c4eec763a242d1d2c410109c7b86"
R3_ALLOWED={"scripts/qi_v657_r3_capsule_sandbox.py",".github/workflows/qi-v657-r3-sandbox.yml"}
R2_RUN=48308261132
R2_JOB=148318270660
R2_ART=16287747164
R2_SIZE=393465
R2_DIGEST="bdc1bb9b89730ead52227d32419b36c1cc8760531fff57213cce0226168e5e19"
R1_RUN=48304056571
R1_JOB=148303666181
R1_ART=16285560633
R1_SIZE=63849
R1_DIGEST="6c2a510d77ee8dcabe617a290e13860d33b123099bccb1106b26e8b540f22290"
R1_SOURCE="0ddff045e15daf3813857ff20d852592f5ef885d8383dcde95b385be582ce769"
R1_GRAPH="7e291723fb936e13e345bf8051b32d4f253e6a0de14ccb7a305c071de08fbfe8"
# Audit and complete-MCP evaluator reused from exact historical blobs
# 43f99b9725b584ec7bd90ad139275e73a41e1bcc and 6c87480e2c35c7cf6433d4f0921c016876b6ea1b.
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

def good(issues): return all(not x for x in issues.values())

def module_path(m,extension=".olean"):
    need(VALID.fullmatch(m) is not None,"INVALID_MODULE")
    return Path(m.replace(".","/")+extension)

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
def evaluate_mcp(root,ds,txt,out):
    sys.path.insert(0,str(root))
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
    names=[d["name"] for d in ds]
    thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    prints={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV657\w+)\s*$",txt)}
    items=[]; axioms={}; errors=[]; per={}; coverage={}
    client=None
    launch=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
    start=time.monotonic()
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,
                                           "LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=2550)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v657-R3-sandbox","version":"1"}})
        save(out/"mcp-init.json",init)
        need(init["result"]["serverInfo"]["version"]=="0.30.0","MCP_VERSION")
        client.notify("notifications/initialized")
        need({"lean_diagnostic_messages","lean_verify"}<=set(tool_map(client.request("tools/list"))),"MCP_TOOLS")
        try:
            raw=client.request("tools/call",{"name":"lean_diagnostic_messages","arguments":{"file_path":str(SOURCE),"start_line":1,"end_line":len(txt.splitlines()),"timeout_s":2400}})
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
    print("QI_V657N_MCP_ALL_DECLARATIONS",json.dumps(obs,ensure_ascii=False),flush=True)
    return result

def inventory(txt):
    sys.path.insert(0,str(CUR))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|structure|instance) ([sS]electedV657\w+)",txt)]
    ns=[d["name"] for d in ds]
    need(len(ns)==len(set(ns))==18 and sum(d["kind"]=="theorem" for d in ds)==3 and ns==re.findall(r"(?m)^#print axioms ([sS]electedV657\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[PARENT,HMOD],"INVENTORY")
    return ds

def parent(root,out,label,mod,ns,run_id,job_id,head,art,size,dig,srcblob,srcsha,n,th):
    t=Path(os.environ["RUNNER_TEMP"])
    p=t/(label+".zip")
    r=read(t/(label+"-run.json"));a=read(t/(label+"-artifact.json"))
    j=next(v for v in read(t/(label+"-jobs.json"))["jobs"] if v["id"]==job_id)
    need(r["id"]==run_id and r["head_sha"]==head and r["status"]=="completed" and r["conclusion"]=="success","PARENT_RUN:"+label)
    need(j["head_sha"]==head and j["conclusion"]=="success","PARENT_JOB:"+label)
    need(a["id"]==art and a["workflow_run"]["head_sha"]==head and a["workflow_run"]["id"]==run_id and a["size_in_bytes"]==size and a["digest"]=="sha256:"+dig and not a["expired"],"PARENT_ART:"+label)
    need(p.stat().st_size==size and sha(p)==dig,"PARENT_BYTES:"+label)
    with zipfile.ZipFile(p) as z:
        members=z.namelist()
        need(len(members)==len(set(members)) and z.testzip() is None,"PARENT_CRC:"+label)
        def get(s):
            hits=[x for x in members if x.endswith("/"+s) and x.count("/")==1]
            need(len(hits)==1,"PARENT_MEMBER:"+label+":"+s)
            return z.read(hits[0])
        cert=json.loads(get("independent.json")); ds=json.loads(get("inventory.json")); names=[x["name"] for x in ds]
        axes=cert["mcp"]["axioms"]
        need(cert["head"]==head and cert["run"]==run_id and cert["independent_ci"] and not cert["merge_authority"] and cert["input_stable"] and cert["source_blob"]==srcblob and cert["source_sha256"]==srcsha,"PARENT_CERT:"+label)
        need(len(names)==len(set(names))==n and sum(d["kind"]=="theorem" for d in ds)==th and set(axes)==set(names) and all(set(v)<=AX for v in axes.values()) and axes==cert["direct"]["axioms"]==cert["lake"]["axioms"] and cert["mcp"]["passed"] and cert["direct"]["passed"] and cert["lake"]["passed"],"PARENT_AXES:"+label)
        src=root/"formal"/module_path(mod,".lean")
        need(blob(src)==srcblob and sha(src)==srcsha and src.read_bytes()==get("candidate-source.lean"),"PARENT_SOURCE:"+label)
        full=structured(json.loads(get("mcp-full.json")))
        aa,issues=audit("\n".join(x["message"] for x in full["items"]),ns,names)
        need(aa==axes and good(issues) and full["success"] and not full["partial"] and not full["timed_out"] and full["failed_dependencies"]==[] and all(x["severity"] not in ("error","warning") for x in full["items"]),"PARENT_RAW_MCP:"+label)
        for k,d in enumerate(x for x in ds if x["kind"]=="theorem"):
            v=structured(json.loads(get(f"mcp-theorem-{k:02d}.json")))
            need(v["warnings"]==[] and normalized(v["axioms"])==axes[d["name"]],"PARENT_INDIVIDUAL:"+label)
        for log in ("direct.log","lake-import.log"):
            aa,issues=audit(get(log).decode(),ns,names)
            need(aa==axes and good(issues),"PARENT_LOG:"+label)
        save(out/(label+"-archive-audit.json"),dict(run=run_id,job=job_id,artifact=art,head=head,digest=dig,crc_members=len(members),axioms=axes,source_sha256=srcsha,member_sha256={x:hashlib.sha256(z.read(x)).hexdigest() for x in members}))
        return axes,json.loads(get("inputs-before.json"))

def graph(root,out):
    p=out/"ParseImports.lean";p.write_text(PARSER)
    rc,log,_=run(root,["lake","env","lean","--run",str(p),str(root/"formal"),PARENT,HMOD],out/"dependency-parser.log")
    need(rc==0,"IMPORT_PARSER")
    g={};ext=set()
    for line in log.splitlines():
        q=line.split("\t")
        need(len(q)>=2 and q[0] in ("P","X") and all(VALID.fullmatch(s) for s in q[1:]),"IMPORT_RECORD:"+line)
        m=q[1];need(m not in g and m not in ext,"DUP_MODULE")
        if q[0]=="P":g[m]=q[2:]
        else:need(len(q)==2,"EXTERNAL");ext.add(m)
    need(PARENT in g and HMOD in g and all(d in g or d in ext for ds in g.values() for d in ds),"DEPENDENCY_CLOSURE")
    save(out/"dependency-closure.json",dict(local=g,external=sorted(ext)))
    return g,ext

def replay_r1(out,raw):
    t=Path(os.environ["RUNNER_TEMP"]); p=t/"v657-r1.zip"
    r=read(t/"v657-r1-run.json");a=read(t/"v657-r1-artifact.json")
    j=next(v for v in read(t/"v657-r1-jobs.json")["jobs"] if v["id"]==R1_JOB)
    need(r["id"]==R1_RUN and r["head_sha"]==R1 and r["status"]=="completed" and r["conclusion"]=="failure","R1_RUN")
    need(j["head_sha"]==R1 and j["conclusion"]=="failure","R1_JOB")
    need(any(v["number"]==11 and v["conclusion"]=="failure" for v in j["steps"]) and any(v["number"]==12 and v["conclusion"]=="success" for v in j["steps"]),"R1_FAILED_STAGE")
    need(a["id"]==R1_ART and a["workflow_run"]["id"]==R1_RUN and a["workflow_run"]["head_sha"]==R1 and a["size_in_bytes"]==R1_SIZE and a["digest"]=="sha256:"+R1_DIGEST and not a["expired"],"R1_ART")
    need(p.stat().st_size==R1_SIZE and sha(p)==R1_DIGEST,"R1_BYTES")
    with zipfile.ZipFile(p) as z:
        members=z.namelist();need(len(members)==len(set(members))==17 and z.testzip() is None,"R1_CRC")
        hashes={m:hashlib.sha256(z.read(m)).hexdigest() for m in members}
        pref="qi-v657/"
        old=json.loads(z.read(pref+"binding.json"))
        need(old["head"]==R1 and old["tree"]==R1_TREE and old["base"]==BASE and old["base_tree"]==TREE and old["run"]==R1_RUN and old["source_blob"]=="abb75c1f8e6644e0954623154aac388e44cb61a7" and old["source_sha256"]==R1_SOURCE and not old["merge_authority"],"R1_BINDING")
        need(raw==z.read(pref+"candidate-source.lean") and hashes[pref+"candidate-source.lean"]==R1_SOURCE,"R1_CANDIDATE_BYTES")
        need(hashes[pref+"dependency-closure.json"]==R1_GRAPH and hashes[pref+"v656n-parent-archive-audit.json"]=="156f20b6e9aadf14a4fc9a0a6fd277c141433c00fa83e604460a998de2315df0" and hashes[pref+"v655h-parent-archive-audit.json"]=="0020925a19c708a4c4889fd90f422470bc50e36728334a7df34a2d5d633463c7","R1_FIXED_MEMBERS")
        need(not any(m.startswith(pref) and ("/mcp" in m or m.endswith("/sandbox.json") or m.endswith("/direct.log") or m.endswith("/lake.json")) for m in members),"R1_MCP_NOT_REACHED")
        oldg=json.loads(z.read(pref+"dependency-closure.json"))
        save(out/"r1-archive-audit.json",dict(status="PREFLIGHT_SCOPE_FAILURE_REOBSERVED",head=R1,tree=R1_TREE,run=R1_RUN,job=R1_JOB,artifact=R1_ART,sha256=R1_DIGEST,member_sha256=hashes,source_sha256=R1_SOURCE,mcp="NOT_REACHED",direct="NOT_REACHED",lake="NOT_REACHED"))
        return oldg

def replay_r2(out,raw):
    t=Path(os.environ["RUNNER_TEMP"]); p=t/"v657-r2.zip"
    r=read(t/"v657-r2-run.json");a=read(t/"v657-r2-artifact.json")
    j=next(v for v in read(t/"v657-r2-jobs.json")["jobs"] if v["id"]==R2_JOB)
    need(r["id"]==R2_RUN and r["head_sha"]==R2 and r["status"]=="completed" and r["conclusion"]=="failure","R2_RUN")
    need(j["head_sha"]==R2 and j["conclusion"]=="failure" and any(v["number"]==11 and v["conclusion"]=="failure" for v in j["steps"]) and any(v["number"]==12 and v["conclusion"]=="success" for v in j["steps"]),"R2_JOB")
    need(a["id"]==R2_ART and a["workflow_run"]["id"]==R2_RUN and a["workflow_run"]["head_sha"]==R2 and a["size_in_bytes"]==R2_SIZE and a["digest"]=="sha256:"+R2_DIGEST and not a["expired"],"R2_ART")
    need(p.stat().st_size==R2_SIZE and sha(p)==R2_DIGEST,"R2_BYTES")
    with zipfile.ZipFile(p) as z:
        members=z.namelist();need(len(members)==len(set(members))==26 and z.testzip() is None,"R2_CRC")
        hashes={m:hashlib.sha256(z.read(m)).hexdigest() for m in members}
        pref="qi-v657/"
        fixed={"binding.json":"7c751ca399bbd6f491aed9183226b17b59dcf21f353cc28538b0a7f8bb53711a","candidate-source.lean":R1_SOURCE,"dependency-closure.json":R1_GRAPH,"dependency-scope-partition.json":"ec94df72b028fba1690cd388c7e3682aa07991f016333dfe5d5219c385bfd64e","inputs-before.json":"d49f818da1e24b1532a083d53d8094d83f9e4ee1418df6d2a9453cdec2a96ebb","historical-input-differences.json":"a83e50606adcafd16dcb086a33b64682edfe6331a6dabad07786744e9c8a661b","r1-archive-audit.json":"139f4feef9a1a8266a9449e58e4b6b3efa4be5e7604b0fe7285b5369b4be9dc3","scoped-inputs-before.json":"ccff2cbd8a326ea09b1bda69c3a24a2ac747c5050833c51b1c036e81aa713796","v656n-parent-archive-audit.json":"156f20b6e9aadf14a4fc9a0a6fd277c141433c00fa83e604460a998de2315df0","v655h-parent-archive-audit.json":"0020925a19c708a4c4889fd90f422470bc50e36728334a7df34a2d5d633463c7"}
        need(all(hashes[pref+n]==v for n,v in fixed.items()) and hashes["v657-r1.zip"]==R1_DIGEST and z.read("v657-r1.zip")== (t/"v657-r1.zip").read_bytes(),"R2_FIXED_MEMBERS")
        old=json.loads(z.read(pref+"binding.json"))
        need(old["head"]==R2 and old["tree"]==R2_TREE and old["base"]==BASE and old["base_tree"]==TREE and old["run"]==R2_RUN and old["source_blob"]=="abb75c1f8e6644e0954623154aac388e44cb61a7" and old["source_sha256"]==R1_SOURCE and raw==z.read(pref+"candidate-source.lean") and not old["merge_authority"],"R2_BINDING")
        need(not any(m.startswith(pref) and ("/mcp" in m or m.endswith("/sandbox.json") or m.endswith("/direct.log") or m.endswith("/lake.json")) for m in members),"R2_MCP_NOT_REACHED")
        before=json.loads(z.read(pref+"inputs-before.json"));delta=json.loads(z.read(pref+"historical-input-differences.json"));scope=json.loads(z.read(pref+"dependency-scope-partition.json"))
        absent={m for m,v in before["local"].items() if v["olean"] is None}
        need(len(absent)==52 and len(absent&set(scope["active_local"]))==24 and len(absent&set(scope["historical_only"]))==28 and len(delta)==52 and {v["key"] for v in delta}==absent and all(v["group"]=="local" and v["actual"]==before["local"][v["key"]] and (v["expected"] is None or v["expected"]["source"]==v["actual"]["source"]) for v in delta),"R2_EXACT_MISSING_SCOPE")
        need(all(v["source"] for v in before["local"].values()) and all(v for k,rows in before.items() if k!="local" for v in rows.values()),"R2_SOURCE_NOT_MISSING")
        save(out/"r2-archive-audit.json",dict(status="PREFLIGHT_MISSING_OLEAN_REOBSERVED",head=R2,tree=R2_TREE,run=R2_RUN,job=R2_JOB,artifact=R2_ART,sha256=R2_DIGEST,member_sha256=hashes,source_sha256=R1_SOURCE,missing=sorted(absent),mcp="NOT_REACHED",direct="NOT_REACHED",lake="NOT_REACHED"))
        return before,delta,scope,absent

def recover_capsule(root,out,want,old,old_delta,old_scope,absent):
    t=Path(os.environ["RUNNER_TEMP"])
    # Bind historical absent set to the exact archived expectation, and fill the two
    # newly imported parent modules only from their independent certified imports.
    need(set(want["local"])==set(old["local"]) and len(want["local"])==1003,"R3_SCOPE")
    for d in old_delta:
        need(want["local"][d["key"]]==d["expected"],"R2_EXPECTED:"+d["key"])
    for k,rows in old.items():
        for m,v in rows.items():
            if k!="local" or m not in absent:
                need(want[k][m]==v,"R2_PRESENT_INPUT:"+m)
    want["local"][PARENT]=dict(source="4b3230b9bcfef353ba8e70714db7866aea5afc184c6e1b5664100394949e53c7",olean="3936d5f8f8b4cbe9124fac11b4d31eddbc1ac0dc0ec9d66f5408c6f0854c1403")
    want["local"][HMOD]=dict(source="2a4c0b9b41f19ecde8a723ec1d15f89b21260653f8d9516bda5506045f4a15a2",olean="53736db3bc71c0a76409ea0c3d236dde75c9e6a1c31b1f3072e4cea0cb09d31a")
    # Each nested archive is fixed by its separately observed digest, not merely its filename.
    chain=[
      ("v656n-r3-original.zip","1291b3f4d6e5531d3b873d4191fe44deb723b50c139e1e07e1a58c7e2922a233",98,None),
      ("v656n-r2-original.zip","afb2ab084e6d495b69b0d0e9f89000aa4bcc05c48ff28c9052beb9f94264697a",62,None),
      ("v656n-r1-original.zip","41a08477e196216f49762b288bde2953e7d1d8a807d97f669b66ee4d61094ed0",61,None),
      ("v656-r2-original.zip","c42c80b99c72827fa7c77d0f21cf49d95ebab4c876e83aac2fe2fc9031b54802",69,None),
      ("v656-r1-original.zip","e9235ea695f2f4eb25c8c03ee686bea00a12c4ffc348877a2a531e6b3c48956b",57,None),
      ("v656-w-independent.zip","78a906a2e0ce8b3f1c3ed1f4adf1cf0a20974262d5a751682ff32d6da6baf447",105,("KUOS.Architecture.QiC60WeakIncidenceWitnessTransportV6_55W","qi-v655-W/import.olean")),
      ("v655-r4-original.zip","899874ccd0111e08c2430b997c642fedbc1b0bed4f8b7b85e73eb892e3fd2412",115,None),
      ("v655-r3-original.zip","9de670e5e6e5d1ccf9f5227d087e23d6984f11afd5e3c2d556986a1156d4fa96",103,None),
      ("v655-r2-original.zip","720babbdf4b8927f31d99d6ffdb0756fa0585dcf0ece332a2c40d9fc19561724",91,None),
      ("v655-r1-original.zip","b1a1d03688548e1f4d7b70b496576d1a22840d585895d3a728efd6fd55052ad3",52,None),
      ("v654-parent-independent.zip","0b16f845e878c83897fac620876cb5bd1b489b2d013a8d18d54c988a15750f47",72,("KUOS.Architecture.QiC60SharedEdgeArbitraryNonStrictHomDescentV6_53","qi-v653-independent/import.olean")),
      ("v653-r1-sandbox-original.zip","861bfea35ee62be891e14ee2de47929cd152183b4fd9c4b12a5689d1506f0848",64,None),
      ("v653-parent-independent.zip","96e33388afbb5b450ecfe64473860ba28472ea9648f399e9d7a391577e597adb",72,("KUOS.Architecture.QiC60SharedEdgeNonStrictIsomorphismV6_52","qi-v652-independent/import.olean")),
      ("v652-sandbox-original.zip","e6c18811507ca411f24665900414a7cd2bb5894d2dc968d3d0175684fbc374ad",64,None),
      ("qi-v651-independent-original.zip","398ba68347ca969e5078eb92bb6f43a5426c687936e38e0b27b2872b24f3b583",54,("KUOS.Architecture.QiC60SharedEdgeNonStrictLocalizationV6_51","qi-v651-independent/import.olean")),
      ("qi-v651-r4-original.zip","cb9da60d751b16c8be11c7d76cb5779a6f495db5aa7eb1223367ccedae732717",115,None)]
    payload={};origins={};archives=[]
    def admit(z,m,n,where):
        need(m in absent and m not in payload,"CAPSULE_SCOPE:"+m)
        raw=z.read(n);dig=hashlib.sha256(raw).hexdigest()
        need(dig==want["local"][m]["olean"],"CAPSULE_HASH:"+m)
        payload[m]=raw
        origins[m]=dict(archive=where,member=n,sha256=dig,bytes=len(raw))
    with zipfile.ZipFile(t/"v655h-parent.zip") as zh:
        admit(zh,HMOD,"qi-v655-H/import.olean","v655h-parent.zip")
    z=zipfile.ZipFile(t/"v656n-parent.zip")
    where=["v656n-parent.zip"]
    try:
        admit(z,PARENT,"qi-v656n/import.olean",where[0])
        for n,dig,count,import_pair in chain:
            raw=z.read(n)
            need(hashlib.sha256(raw).hexdigest()==dig,"NESTED_ARCHIVE_SHA:"+n)
            z.close()
            z=zipfile.ZipFile(io.BytesIO(raw))
            names=z.namelist()
            need(len(names)==len(set(names))==count and z.testzip() is None,"NESTED_ARCHIVE_CRC:"+n)
            where.append(n)
            archives.append(dict(path="/".join(where),sha256=dig,crc_members=count))
            if import_pair:
                admit(z,import_pair[0],import_pair[1],"/".join(where))
        members=[n for n in z.namelist() if n.startswith("qi-v651/dependency-capsule/") and n.endswith(".olean")]
        need(len(members)==46,"V651_CAPSULE_COUNT")
        for n in members:
            m=n.removeprefix("qi-v651/dependency-capsule/").removesuffix(".olean").replace("/",".")
            admit(z,m,n,"/".join(where))
    finally:
        z.close()
    need(set(payload)==absent and len(payload)==52,"CAPSULE_EXACT_MISSING_SET")
    save(out/"capsule-provenance.json",dict(archives=archives,members=origins,source_count=52))
    pre,df=snapshot(root,want)
    save(out/"pre-capsule-inputs.json",pre);save(out/"pre-capsule-differences.json",df)
    need(all(d["group"]=="local" and d["key"] in absent and d["actual"]["source"]==d["expected"]["source"] and d["actual"]["olean"] is None for d in df),"LIVE_DIFF_NOT_EXACT_ABSENCE")
    need(all(v["source"] for v in pre["local"].values()),"SOURCE_ABSENT")
    project=(root/".lake/build/lib/lean").resolve()
    search=[(root/p).resolve() for p in cmd(root,"lake","env","printenv","LEAN_PATH").split(os.pathsep) if p]
    need(project in search,"PROJECT_LOAD_PATH")
    restored={}
    for d in df:
        m=d["key"];dest=project/module_path(m)
        need(not dest.exists() and not dest.is_symlink(),"NO_OVERWRITE:"+m)
        dest.parent.mkdir(parents=True,exist_ok=True)
        with dest.open("xb") as f:f.write(payload[m])
        need(sha(dest)==want["local"][m]["olean"],"RESTORED_BYTES:"+m)
        restored[m]=origins[m]
    after,delta=snapshot(root,want)
    save(out/"post-capsule-inputs.json",after);save(out/"post-capsule-differences.json",delta)
    need(not delta and after==want,"EXACT_LIVE_INPUTS")
    save(out/"capsule-reuse.json",dict(status="EXACT_52_CERTIFIED_RECOVERY_SOURCES",r2_missing=sorted(absent),available=52,restored=restored,already_present=sorted(absent-set(restored)),active_restored=len(set(restored)&set(old_scope["active_local"])),historical_restored=len(set(restored)&set(old_scope["historical_only"])),all_monitored=1003,recovery_build_invoked=False,overwrite_count=0))
    return after

def main():
    p=argparse.ArgumentParser();p.add_argument("--root",type=Path,required=True);p.add_argument("--out",type=Path,required=True);a=p.parse_args()
    root=a.root.resolve();out=a.out.resolve();out.mkdir(parents=True,exist_ok=False)
    head=os.environ["GITHUB_SHA"]
    need(cmd(CUR,"git","rev-parse","HEAD")==head and cmd(CUR,"git","rev-parse","HEAD^")==R2 and cmd(CUR,"git","rev-parse",R2+"^{tree}")==R2_TREE,"HEAD")
    need(cmd(CUR,"git","rev-parse",R2+"^")==R1 and cmd(CUR,"git","rev-parse",R1+"^{tree}")==R1_TREE,"R2_PARENT")
    need(cmd(CUR,"git","rev-parse",R1+"^")==BASE,"R1_PARENT")
    need(blob(CUR/SOURCE)=="abb75c1f8e6644e0954623154aac388e44cb61a7" and sha(CUR/SOURCE)==R1_SOURCE,"UNCHANGED_LEAN_SOURCE")
    need(cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",R1,R2).splitlines())=={"A\t"+s for s in R2_ALLOWED},"R2_APPEND_ONLY")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",R2,head).splitlines())=={"A\t"+s for s in R3_ALLOWED},"R3_APPEND_ONLY")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",BASE,head).splitlines())=={"A\t"+s for s in R1_ALLOWED|R2_ALLOWED|R3_ALLOWED},"APPEND_ONLY")
    raw=(CUR/SOURCE).read_bytes();txt=raw.decode();ds=inventory(txt);names=[d["name"] for d in ds]
    (out/"candidate-source.lean").write_bytes(raw);save(out/"inventory.json",ds)
    oldg=replay_r1(out,raw)
    old,old_delta,old_scope,absent=replay_r2(out,raw)
    save(out/"binding.json",dict(base=BASE,base_tree=TREE,head=head,tree=cmd(CUR,"git","rev-parse","HEAD^{tree}"),run=int(os.environ["GITHUB_RUN_ID"]),source_blob=blob(CUR/SOURCE),source_sha256=sha(CUR/SOURCE),source_lines=len(txt.splitlines()),merge_authority=False))
    pa,prior=parent(root,out,"v656n-parent",PARENT,"KUOS.Architecture.QiC60SharedEdgeV656N.",48296381301,148276772418,"ac8e68639d6d7328da4cd931497d5a0249cb4471",16280388982,227138240,"e2cf89dc5d17332d8605e7f92a1f9394c0980f797615e3adf032fa4596b2ead3","4320455bc8b7b8ed028ac5bb54dc7c680b1e6f8a","4b3230b9bcfef353ba8e70714db7866aea5afc184c6e1b5664100394949e53c7",38,14)
    ha,hprior=parent(root,out,"v655h-parent",HMOD,"KUOS.Architecture.QiC60SharedEdgeV655H.",48266655091,148173682828,"cdb99e49bca316d5e9fa211f3f3319c39e46a773",16266580215,146303158,"5491eb8f4c757ede906a31489de4cc88c8a886e9b452a4742844095146c06de2","e13b84daa9f2d6677baa5a277020d4970f181fcc","2a4c0b9b41f19ecde8a723ec1d15f89b21260653f8d9516bda5506045f4a15a2",27,15)
    g,ext=graph(root,out)
    # Distinguish actual import closure from retained historical certification scope.
    # Preserve all historical inputs, not just those reachable from today's imports.
    need(oldg==dict(local=g,external=sorted(ext)),"EXACT_R1_ACTIVE_GRAPH")
    want={k:dict(v) for k,v in prior.items()}
    need(set(want)==set(hprior),"PARENT_SNAPSHOT_GROUPS")
    for k,v in hprior.items():
        for m,val in v.items():
            need(m not in want[k] or want[k][m]==val,"PARENT_SHARED_INPUT_CONFLICT:"+k+":"+m)
            if m not in want[k]:want[k][m]=val
    historical=set(want["local"])
    active=set(g)
    retained=historical-active
    fresh=active-historical
    need(len(historical)==1001 and len(active)==975 and len(retained)==28 and fresh=={PARENT,HMOD} and set(want["external"])==ext and len(ext)==121,"EXACT_SCOPE_PARTITION")
    need(len(historical|active)==1003,"MONITORED_UNION")
    save(out/"dependency-scope-partition.json",dict(r1_graph_sha256=R1_GRAPH,active_local=sorted(active),historical_only=sorted(retained),new_active=sorted(fresh),active_external=sorted(ext),shared_local=sorted(active&historical),monitored_local=sorted(active|historical),retention="all historical sources and oleans monitored, not claimed as active imports",source_unchanged=True))
    for m in g:want["local"].setdefault(m,None)
    for m in ext:want["external"].setdefault(m,None)
    need(read(out/"dependency-scope-partition.json")==old_scope,"EXACT_R2_SCOPE")
    before=recover_capsule(root,out,want,old,old_delta,old_scope,absent)
    save(out/"inputs-before.json",before);save(out/"historical-input-differences.json",[])
    need(set(before["local"])==historical|active and len(before["local"])==1003,"MONITORED_SCOPE_COVERAGE")
    save(out/"scoped-inputs-before.json",dict(active={m:before["local"][m] for m in sorted(active)},historical_only={m:before["local"][m] for m in sorted(retained)}))
    need(all(v["source"] and v["olean"] for v in before["local"].values()) and all(v for k,rows in before.items() if k!="local" for v in rows.values()),"MISSING_DEPENDENCY")
    # A new verified canonical build may change an olean byte sequence;
    # do not admit any changed source or pin, and re-audit both parent axiom inventories.
    for k,rows in prior.items():
        for m,v in rows.items():
            if k=="local":need(before[k][m]["source"]==v["source"],"SOURCE_DRIFT:"+m)
            elif k in ("pins","mathlib_sources","mathlib_blobs"):need(before[k][m]==v,"PIN_DRIFT:"+m)
    for k,rows in hprior.items():
        for m,v in rows.items():
            if k=="local":need(before[k][m]["source"]==v["source"],"H_SOURCE_DRIFT:"+m)
            elif k in ("pins","mathlib_sources","mathlib_blobs"):need(before[k][m]==v,"H_PIN_DRIFT:"+m)
    need(not (root/SOURCE).exists() and not (root/".lake/build/lib/lean"/module_path(MOD)).exists(),"FRESH_CANDIDATE")
    (root/SOURCE).write_bytes(raw)
    mp=evaluate_mcp(root,ds,txt,out)
    mid,md=snapshot(root,before);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
    stable=not md and mid==before and (root/SOURCE).read_bytes()==raw
    receipt=dict(status="HOLD",head=head,base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=blob(root/SOURCE),source_sha256=sha(root/SOURCE),declarations=len(ds),theorems=sum(d["kind"]=="theorem" for d in ds),mcp=mp,input_stable=stable,independent_ci=False,merge_authority=False,historical_X="HOLD",parent_audit=None,direct=None,lake=None)
    if not (mp["passed"] and stable):
        save(out/"sandbox.json",receipt);return 2
    allparents={}
    for label,mod,ns,axes in [("N",PARENT,"KUOS.Architecture.QiC60SharedEdgeV656N.",pa),("H",HMOD,"KUOS.Architecture.QiC60SharedEdgeV655H.",ha)]:
        pf=out/("parent-"+label+".lean");pf.write_text("import "+mod+"\n"+"".join("#print axioms "+ns+n+"\n" for n in axes))
        rc,l,s=run(root,["lake","env","lean",str(pf)],out/("parent-"+label+".log"))
        aa,issues=audit(l,ns,list(axes))
        allparents[label]=dict(passed=rc==0 and aa==axes and good(issues) and not re.search(r"(?m)^.*(?:error|warning):",l),axioms=aa,issues=issues,seconds=s)
    receipt["parent_audit"]=allparents;save(out/"parent-audit.json",allparents)
    if all(x["passed"] for x in allparents.values()):
        dst=out/"candidate.olean";rc,l,s=run(root,["lake","env","lean","-o",str(dst),str(SOURCE)],out/"direct.log")
        aa,issues=audit(l,NS,names)
        d=dict(passed=rc==0 and aa==mp["axioms"] and good(issues) and dst.is_file() and not re.search(r"(?m)^.*(?:error|warning):",l),axioms=aa,issues=issues,seconds=s,exit_code=rc,olean_sha256=sha(dst) if dst.is_file() else None)
        receipt["direct"]=d;save(out/"direct.json",d)
        if d["passed"]:
            rc,l,s=run(root,["lake","build","+"+MOD],out/"lake-build.log")
            ia=out/"import-audit.lean";ia.write_text("import "+MOD+"\n"+"".join("#print axioms "+NS+n+"\n" for n in names))
            ir,il,ss=run(root,["lake","env","lean",str(ia)],out/"lake-import.log")
            aa,issues=audit(il,NS,names);built=re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)",l)
            inherited=sorted(set(built)&set(g));ole=root/".lake/build/lib/lean"/module_path(MOD)
            la=dict(passed=rc==0 and ir==0 and aa==mp["axioms"] and good(issues) and ole.is_file() and MOD in built and not inherited and not re.search(r"(?m)^.*(?:error|warning):",l+"\n"+il),axioms=aa,issues=issues,seconds=s+ss,inherited_rebuilds=inherited,build_exit=rc,import_exit=ir,olean_sha256=sha(ole) if ole.is_file() else None)
            receipt["lake"]=la;save(out/"lake.json",la)
            if ole.is_file():shutil.copyfile(ole,out/"import.olean")
    final,fd=snapshot(root,before);save(out/"inputs-after-direct.json",final);save(out/"after-direct-differences.json",fd)
    receipt["input_stable"]=stable and not fd and final==before and (root/SOURCE).read_bytes()==raw
    ok=receipt["input_stable"] and all(x["passed"] for x in allparents.values()) and bool(receipt["direct"] and receipt["direct"]["passed"] and receipt["lake"] and receipt["lake"]["passed"])
    if ok:receipt["status"]="QI_V657_R3_SANDBOX_GREEN"
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True),flush=True);return 0 if ok else 2
if __name__=="__main__":sys.exit(main())

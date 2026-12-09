#!/usr/bin/env python3
"""Exact canonical cache, retained independently certified parent archives, full MCP before direct Lean and Lake. R4 replays R1/R2 preflight and R3 complete MCP failure, admits an exact two-line CodeAI repair and preserves 17 clean axiom sets; no merge authority."""
import argparse,hashlib,io,json,os,re,shutil,subprocess,sys,time,zipfile
from pathlib import Path
from copy import deepcopy
from dataclasses import asdict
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
R3="796de70ca840fd4e40e0188c34a6dccedb3bb504"
R3_TREE="4ffaebe046f6f6c373756b5d9ee004a4557c2115"
R3_BRANCH="validation/qi-v657-r3-certified-capsule-recovery-20261210"
R4_ALLOWED={"scripts/qi_v657_r4_codeai_sandbox.py",".github/workflows/qi-v657-r4-sandbox.yml"}
R3_RUN=48384218916
R3_JOB=148590147374
R3_ART=16327006216
R3_SIZE=1219729
R3_DIGEST="2e240bbba1804c6afd865038bc90b61f0846ac8d36a18a1b02466f81252b497a"
NATIVE={
 "runtime/kuuos_codeai_intent_repository_observation_envelope_v0_1.py":"8d669080728b79a94814fe8686d57160a69800d9",
 "runtime/kuuos_codeai_autonomous_structured_edit_synthesis_v0_1.py":"72892f2d24820af72855b346b9b35d9e6ea877b7",
 "runtime/kuuos_codeai_autonomous_structured_edit_types_v0_1.py":"7633194d0626045b6d6a2a04822fee4a5aa39f03",
 "runtime/kuuos_codeai_autonomous_structured_edit_provider_v0_1.py":"ae823019fdc8b638189570f2f53c3674f74d181d",
 "runtime/kuuos_codeai_candidate_patch_envelope_v0_1.py":"2b4625277bde47c7575b936ab916551260c0e8f5",
 "examples/codeai_intent_repository_observation_envelope_v0_1.json":"f454b3ba4fe87cb13b97e0705e1b351dadf9e7e4",
 "examples/codeai_autonomous_structured_edit_synthesis_v0_1.json":"b905db81ba729a07ac97cfd3b4ffc6c442cab01d",
 "examples/codeai_candidate_patch_envelope_v0_1.json":"d440b4d8350462f30b6a217df60bebe8e0c0b01c"}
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
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v657-R4-sandbox","version":"1"}})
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

def digest(raw): return hashlib.sha256(raw).hexdigest()

def write(path,raw):
    path.parent.mkdir(parents=True,exist_ok=True)
    with path.open("xb") as f:f.write(raw)

def fixture(n):return read(CUR/"examples"/n)

def repair_form(original):
    anchor="  rw [selectedV655HLoop_count e false false, selectedV655HLoop_count f false false] at hcount\n"
    insertion="  change nativeK5NaturalityCount (selectedV613Word (selectedV655HLoop (n e))) =\n    nativeK5NaturalityCount (selectedV613Word (selectedV655HLoop (n f))) at hcount\n"
    need(digest(original.encode())==R1_SOURCE and original.count(anchor)==1,"EXACT_R3_REWRITE_ANCHOR")
    fixed=original.replace(anchor,insertion+anchor,1)
    need(len(original.splitlines())==210 and len(fixed.splitlines())==212 and fixed.replace(insertion,"",1)==original,"EXACT_TWO_LINE_INSERTION")
    need([(d["kind"],d["name"]) for d in inventory(fixed)]==[(d["kind"],d["name"]) for d in inventory(original)],"RETAIN_ALL_DECLARATIONS")
    return fixed

def replay_r3(out,raw):
    t=Path(os.environ["RUNNER_TEMP"]);p=t/"v657-r3.zip"
    r=read(t/"v657-r3-run.json");a=read(t/"v657-r3-artifact.json")
    j=next(v for v in read(t/"v657-r3-jobs.json")["jobs"] if v["id"]==R3_JOB)
    need(r["id"]==R3_RUN and r["head_sha"]==R3 and r["status"]=="completed" and r["conclusion"]=="failure","R3_RUN")
    need(j["head_sha"]==R3 and j["conclusion"]=="failure" and any(v["number"]==11 and v["conclusion"]=="failure" for v in j["steps"]) and any(v["number"]==12 and v["conclusion"]=="success" for v in j["steps"]),"R3_JOB")
    need(a["id"]==R3_ART and a["workflow_run"]["id"]==R3_RUN and a["workflow_run"]["head_sha"]==R3 and a["size_in_bytes"]==R3_SIZE and a["digest"]=="sha256:"+R3_DIGEST and not a["expired"],"R3_ART")
    need(p.stat().st_size==R3_SIZE and sha(p)==R3_DIGEST,"R3_BYTES")
    with zipfile.ZipFile(p) as z:
        members=z.namelist();need(len(members)==len(set(members))==47 and z.testzip() is None,"R3_CRC")
        hashes={n:digest(z.read(n)) for n in members};pref="qi-v657/"
        fixed={"binding.json":"4a19e2dd8d76fb002871ee42602903e20bf220ab8268be8b4930a0161a73701f","sandbox.json":"bb1c8d01f2047b847592e4f81b9fca526c68e4e4572540fdcb910a05088a8c36","mcp.json":"2eadfcc264ab2792a3b504a211a66e43ab2fdde59da4f6ecca22da5d307a3156","mcp-full.json":"3dd6cc237d622a67cd4ef830c803b934354086ae82d79b7b5637203c66c7d0a9","declaration-observations.json":"b15e6636890a89cfcf5270abe13fdd40265873edee0915e352ec9937f995454c","inventory.json":"b462f33c21af4366e050aa6f365a89cb8f81f2a9af84345f1f4926e35a5495de","candidate-source.lean":R1_SOURCE,"inputs-before.json":"34089b6b80237e4dead3e1f3d05e4cb44b251f832388adc307bf5c9ae6e9c035","inputs-after-mcp.json":"34089b6b80237e4dead3e1f3d05e4cb44b251f832388adc307bf5c9ae6e9c035","post-capsule-inputs.json":"34089b6b80237e4dead3e1f3d05e4cb44b251f832388adc307bf5c9ae6e9c035","capsule-provenance.json":"30c8e8d61867a11ec2a8cd9b259c0b6bb55eb7d3e6cb83f437029ab74d5865e5","capsule-reuse.json":"50e740c30bd5445a7969b289c580c6d48d2b6adc536e62237d9b793a09d2a0ca","r1-archive-audit.json":"139f4feef9a1a8266a9449e58e4b6b3efa4be5e7604b0fe7285b5369b4be9dc3","r2-archive-audit.json":"48a556cd59fccabcdcc59fd886658a839c1b1464067432f5b3af3c9c78869aa0","dependency-scope-partition.json":"ec94df72b028fba1690cd388c7e3682aa07991f016333dfe5d5219c385bfd64e","after-mcp-differences.json":"37517e5f3dc66819f61f5a7bb8ace1921282415f10551d2defa5c3eb0985b570","mcp-theorem-00.json":"a42756fd258370fb8e39b1c0abb627e13619630258ddf1f4e63761049129661b","mcp-theorem-01.json":"be1e9e4d9afa9a0f01137206a78162c9d04b7743d9eda30b57e0f3d8157a7d0a","mcp-theorem-02.json":"dba7e09fb4307ca1776169eaa38509be5ebaf6372d29e0a5130b38d86af1e5db"}
        need(all(hashes[pref+n]==h for n,h in fixed.items()),"R3_FIXED_MEMBERS")
        need(hashes["v657-r1.zip"]==R1_DIGEST and hashes["v657-r2.zip"]==R2_DIGEST and z.read("v657-r1.zip")== (t/"v657-r1.zip").read_bytes() and z.read("v657-r2.zip")== (t/"v657-r2.zip").read_bytes(),"R3_NESTED_FAILURES")
        def q(n):return json.loads(z.read(pref+n))
        binding=q("binding.json");cert=q("sandbox.json");m=q("mcp.json");ds=q("inventory.json");term=q("declaration-observations.json")
        need(binding["head"]==R3 and binding["tree"]==R3_TREE and binding["base"]==BASE and binding["base_tree"]==TREE and binding["run"]==R3_RUN and binding["source_sha256"]==R1_SOURCE and raw==z.read(pref+"candidate-source.lean"),"R3_BINDING")
        need(cert["status"]=="HOLD" and cert["head"]==R3 and cert["run"]==R3_RUN and cert["mcp"]==m and cert["input_stable"] and not cert["independent_ci"] and not cert["merge_authority"] and cert["historical_X"]=="HOLD" and cert["direct"] is None and cert["lake"] is None and cert["parent_audit"] is None,"R3_SCOPE")
        names=[d["name"] for d in ds];bad="selectedV657CycleTermsDistinct"
        need(ds==inventory(raw.decode()) and len(names)==len(set(names))==18 and [d["name"] for d in term]==names and all(d["print_observed"] for d in term),"R3_TERMINAL")
        need(not m["passed"] and m["full_coverage"]==dict(success=False,partial=False,timed_out=False,failed_dependencies=[]),"R3_MCP_COVERAGE")
        full=structured(q("mcp-full.json"))
        need(all(full[k]==v for k,v in m["full_coverage"].items()),"R3_RAW_COVERAGE")
        aa,issues=audit("\n".join(v["message"] for v in full["items"]),NS,names)
        need(aa==m["axioms"] and not issues["missing"] and not issues["extra"] and not issues["duplicate"] and issues["forbidden"]=={bad:["Quot.sound","propext","sorryAx"]},"R3_RAW_AXES")
        preserved={n:v for n,v in aa.items() if n!=bad}
        need(len(preserved)==17 and all(set(v)<=AX for v in preserved.values()) and sum(len(v)==3 for v in preserved.values())==14 and sum(len(v)==2 for v in preserved.values())==3,"R3_PRESERVED_AXES")
        diagnostics=[v for v in full["items"] if v["severity"] in ("error","warning")]
        need(len(diagnostics)==1 and diagnostics[0]["severity"]=="error" and diagnostics[0]["line"]==187 and "Tactic `rewrite` failed" in diagnostics[0]["message"] and "(fun z => nativeK5NaturalityCount (selectedV613Word z))" in diagnostics[0]["message"] and {d["name"] for d in term if d["local_diagnostics"]}=={bad} and term[-1]["local_diagnostics"]==diagnostics and sum(d["state"]=="standard_axioms_observed" for d in term)==17,"R3_EXACT_OBSTRUCTION")
        for i,d in enumerate(v for v in ds if v["kind"]=="theorem"):
            v=structured(q(f"mcp-theorem-{i:02d}.json"))
            need(v["warnings"]==[] and normalized(v["axioms"])==aa[d["name"]],"R3_INDIVIDUAL_RAW")
        need(m["theorems"]=={n:aa[n] for n in ("selectedV657Existence_iff","selectedV657HolonomyObstruction")},"R3_CLEAN_THEOREMS")
        inp=q("inputs-before.json");cap=q("capsule-reuse.json")
        need(inp==q("inputs-after-mcp.json")==q("post-capsule-inputs.json") and len(inp["local"])==1003 and q("after-mcp-differences.json")==[] and q("post-capsule-differences.json")==[],"R3_STABLE")
        need(cap["available"]==52 and len(cap["restored"])==52 and cap["active_restored"]==24 and cap["historical_restored"]==28 and cap["overwrite_count"]==0 and not cap["recovery_build_invoked"],"R3_RECOVERY")
        save(out/"r3-archive-audit.json",dict(status="EXACT_R3_COMPLETE_MCP_REOBSERVED",head=R3,tree=R3_TREE,run=R3_RUN,job=R3_JOB,artifact=R3_ART,sha256=R3_DIGEST,member_sha256=hashes,preserved_axioms=preserved,diagnostics=diagnostics,terminal=term,source_sha256=R1_SOURCE,mcp_seconds=m["seconds"]))
        return full,term,preserved,inp

def admit_repair(out, original, full, terminal):
    out.mkdir()
    head=R3; runid=os.environ["GITHUB_RUN_ID"]; now=int(time.time())
    target=str(SOURCE)
    repo={p:subprocess.check_output(["git","show",head+":"+p],cwd=CUR).decode() for p in (target,"lean-toolchain","lake-manifest.json","formal/KUOS/Architecture/QiC60SharedEdgeRawRecoveryBoundaryV6_55H.lean","formal/KUOS/Architecture/QiC60NativeWitnessedHigherTransportV6_56N.lean")}
    need(repo[target]==original and digest(original.encode())==R1_SOURCE,"R3_ORIGINAL_RETAINED")
    for p,h in NATIVE.items():need(blob(CUR/p)==h,"NATIVE_BLOB:"+p)
    tag="qi-v657-r4-"+runid
    o=fixture("codeai_intent_repository_observation_envelope_v0_1.json")
    it=deepcopy(o["intent_packet"])
    it.update(intent_id=tag,intent_revision="native-r4",source_actor_id="repository-owner-request",source_channel="github-mcp-research",requirements=["complete R3 actual terminal evaluation and retain R1 R2 R3 failures","repair only final cycle count theorem beta-redex in the rewrite target","only actual MCP GREEN permits direct Lean and Lake"],assumptions=["actual raw full MCP response and terminal declaration observations bound to this candidate","bounded authored strategy is not live model inference"],preserved_invariants=["append-only","same-root","no modification of tracked original; retain all statements and source outside exact proof insertion; preserve all 17 clean axiom sets"],forbidden_changes=["no canonical mutation","no axioms or weakening","no skipping MCP"],success_criteria=["exact patch admission","all declarations and individual theorem MCP evaluation","equal direct and Lake axiom sets"],intent_created_epoch=now,prior_intent_digests=[],intent_provenance_confirmed=True)
    it=obs.seal(it,obs.INTENT_DIGEST_FIELD)
    ro=deepcopy(o["repository_observation"])
    ro.update(source_commit_sha=head,source_branch=R3_BRANCH,tree_digest=R3_TREE,dependency_lock_digest=digest(repo["lake-manifest.json"].encode()),toolchain_digest="lean-4.30.0-rc2-python-3.12",toolchain_supported=True,observed_paths=sorted(repo),unavailable_paths=[],declared_path_count=len(repo),baseline_check_digests=[canonical_digest(full),canonical_digest(terminal),canonical_digest(NATIVE)],baseline_checks_complete=True,code_owner_scope_digest="repository-owner-request:itakura-hidetoshi/KuuOS",crosses_unowned_boundary=False,observation_started_epoch=now,observation_completed_epoch=now,session_id=tag,nonce_digest=digest((head+tag).encode()),prior_session_ids=[],prior_nonce_digests=[],prior_observation_digests=[],observation_collected_by_kernel=False)
    ro=obs.seal(ro,obs.REPOSITORY_OBSERVATION_DIGEST_FIELD)
    op=deepcopy(o["observation_policy"]);op.update(expected_source_commit_sha=head,allowed_source_branches=[R3_BRANCH],supported_toolchain_digests=["lean-4.30.0-rc2-python-3.12"]);op=obs.seal(op,obs.POLICY_DIGEST_FIELD)
    save(out/"observation-input.json",dict(intent=it,repository=ro,policy=op,source_sha256={k:digest(x.encode()) for k,x in repo.items()}))
    result=obs.build_codeai_intent_repository_observation_envelope(intent_packet=it,repository_observation=ro,observation_policy=op)
    need(result.status==obs.STATUS_READY and result.receipt is not None,"NATIVE_OBSERVATION:"+repr(result))
    source=result.receipt;save(out/"observation-receipt.json",source)
    strategies={"explicit-count-target":repair_form(original)}
    if not strategies:
        save(out/"portfolio.json",dict(status="HOLD_NO_ADMISSIBLE_BOUNDED_REPAIR",candidate_selected=False,merge_authority=False,complete_terminal_observation=True))
        return []
    f=fixture("codeai_autonomous_structured_edit_synthesis_v0_1.json");c=fixture("codeai_candidate_patch_envelope_v0_1.json")
    req=deepcopy(f["synthesis_request"]); req.update(request_id=tag+"-repair",request_revision="native-r4",intent_text="R3 evaluated all 18 declarations, 17 clean. The sole rewrite failure at line 187 sees a lambda application in hcount. Insert an explicit definitional change of hcount before existing rewrites. Preserve all theorem statements and all other source, all three previous failures and historical X HOLD. Full declaration observation: "+json.dumps(terminal,ensure_ascii=False,sort_keys=True),candidate_count=len(strategies),request_created_epoch=now,requirement_trace_ids=[tag+":actual-mcp-terminal"],test_plan_ids=["exact-diff","proof-token-retention","full-actual-MCP","individual-theorems","direct-after-MCP","Lake-import"],risk_labels=["formal"],unresolved_candidate_questions=[],prior_candidate_digests=[],prior_producer_session_ids=[]);req=seal(req,synth.REQUEST_DIGEST_FIELD)
    pol=deepcopy(f["synthesis_policy"]);pol.update(allowed_provider_ids=["local_model"],maximum_provider_calls=len(strategies),maximum_proposals=len(strategies),maximum_raw_output_bytes=200000,maximum_intent_bytes=200000,maximum_repository_snapshot_bytes=600000,allowed_repository_path_prefixes=sorted(set(repo)|{target}),forbidden_repository_path_prefixes=[],evaluation_epoch=now);pol=seal(pol,synth.POLICY_DIGEST_FIELD)
    cp=deepcopy(c["candidate_policy"]);cp.update(expected_source_observation_receipt_digest=source[SOURCE_RECEIPT_DIGEST_FIELD],expected_source_commit_sha=head,expected_repository_full_name="itakura-hidetoshi/KuuOS",allowed_path_prefixes=[target],forbidden_path_prefixes=[],known_risk_labels=["formal"],handover_risk_labels=[],maximum_patch_bytes=200000,maximum_changed_paths=1,allow_deletions=False,allow_renames=False,evaluation_epoch=now);cp=seal(cp,"codeai_candidate_patch_policy_digest")
    def provider(label,prompt):
        need(prompt["repository_files"]==repo,"PROMPT_SOURCE_BINDING")
        proposal=dict(proposal_id=label,candidate_revision="native-r4",edits=[dict(path=target,operation="modify",new_content=strategies[label])],risk_labels=["formal"],unresolved_candidate_questions=[])
        return dict(provider_response_id=label+"-response-"+tag,producer_session_id=label+"-session-"+tag,response_created_epoch=now,raw_output=json.dumps(proposal,ensure_ascii=False,sort_keys=True,separators=(",",":")),claims_authority=False,hides_uncertainty=False,bypasses_governance=False,evidence_missing=False)
    adapters=[synth.ProviderAdapter(k,"local_model","authored_strategy:"+k,lambda prompt,k=k:provider(k,prompt)) for k in strategies]
    res=synth.build_codeai_autonomous_structured_edit_synthesis(source_observation_receipt=source,repository_files=repo,synthesis_request=req,provider_adapters=adapters,synthesis_policy=pol,candidate_policy=cp)
    save(out/"synthesis-input.json",dict(request=req,policy=pol,candidate_policy=cp,producer="authored_strategy_not_live_model"))
    save(out/"synthesis-result.json",dict(status=res.status,issues=list(res.issues),attempts=[asdict(x) for x in res.attempts],receipt=res.receipt))
    need(res.status==synth.STATUS_READY and res.receipt is not None and len(res.candidates)==len(strategies),"NATIVE_SYNTHESIS")
    need(all(res.receipt[k] is False for k in ("candidate_selected","patch_applied","repository_mutation_performed","verification_authority_granted","execution_authority_granted","merge_authority_granted")),"AUTHORITY")
    save(out/"synthesis-receipt.json",res.receipt)
    rows=[]
    for c in res.candidates:
        label=c.proposal_id;p=c.patch_candidate
        need(label in strategies and p["source_commit_sha"]==head and p["changed_paths"]==[target] and p["added_paths"]==[] and p["modified_paths"]==[target],"PATCH_SCOPE")
        d=out/label;d.mkdir();save(d/"candidate.json",p);save(d/"candidate-receipt.json",c.candidate_receipt)
        diff=d/"candidate.diff";write(diff,c.patch_artifact.encode())
        work=out/("isolated-"+label);work.mkdir()
        subprocess.run(["git","init","-q"],cwd=work,check=True)
        write(work/target,original.encode())
        subprocess.run(["git","apply","--check",str(diff)],cwd=work,check=True)
        subprocess.run(["git","apply",str(diff)],cwd=work,check=True)
        raw=(work/target).read_bytes();need(raw==strategies[label].encode(),"EXACT_MATERIALIZATION")
        need(raw.decode()==repair_form(original),"EXACT_LIMITED_REPAIR");inventory(raw.decode());write(d/"candidate-source.lean",raw)
        rows.append(dict(proposal_id=label,rank=c.rank,source_sha256=digest(raw),source_blob=blob(d/"candidate-source.lean"),candidate_digest=p[CANDIDATE_DIGEST_FIELD],diff_sha256=sha(diff),actual_mcp_evaluated=False))
    save(out/"portfolio.json",dict(status="ADMITTED_NOT_CERTIFIED",candidates=rows,merge_authority=False))
    return [(x["proposal_id"],(out/x["proposal_id"]/"candidate-source.lean").read_bytes()) for x in sorted(rows,key=lambda x:(x["rank"],x["proposal_id"]))]

def main():
    p=argparse.ArgumentParser();p.add_argument("--root",type=Path,required=True);p.add_argument("--out",type=Path,required=True);a=p.parse_args()
    root=a.root.resolve();out=a.out.resolve();out.mkdir(parents=True,exist_ok=False)
    head=os.environ["GITHUB_SHA"]
    need(cmd(CUR,"git","rev-parse","HEAD")==head and cmd(CUR,"git","rev-parse","HEAD^")==R3 and cmd(CUR,"git","rev-parse",R3+"^{tree}")==R3_TREE,"HEAD")
    need(cmd(CUR,"git","rev-parse",R3+"^")==R2 and cmd(CUR,"git","rev-parse",R2+"^{tree}")==R2_TREE,"R3_PARENT")
    need(cmd(CUR,"git","rev-parse",R2+"^")==R1 and cmd(CUR,"git","rev-parse",R1+"^{tree}")==R1_TREE,"R2_PARENT")
    need(cmd(CUR,"git","rev-parse",R1+"^")==BASE,"R1_PARENT")
    need(blob(CUR/SOURCE)=="abb75c1f8e6644e0954623154aac388e44cb61a7" and sha(CUR/SOURCE)==R1_SOURCE,"UNCHANGED_LEAN_SOURCE")
    need(cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",R1,R2).splitlines())=={"A\t"+s for s in R2_ALLOWED},"R2_APPEND_ONLY")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",R2,R3).splitlines())=={"A\t"+s for s in R3_ALLOWED},"R3_APPEND_ONLY")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",R3,head).splitlines())=={"A\t"+s for s in R4_ALLOWED},"R4_APPEND_ONLY")
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",BASE,head).splitlines())=={"A\t"+s for s in R1_ALLOWED|R2_ALLOWED|R3_ALLOWED|R4_ALLOWED},"APPEND_ONLY")
    raw=(CUR/SOURCE).read_bytes();txt=raw.decode();ds=inventory(txt);names=[d["name"] for d in ds]
    write(out/"original-source.lean",raw);save(out/"original-inventory.json",ds)
    oldg=replay_r1(out,raw)
    old,old_delta,old_scope,absent=replay_r2(out,raw)
    full,terminal,preserved,r3inputs=replay_r3(out,raw)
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
    need(before==r3inputs,"R3_EXACT_INPUT_REPLAY")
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
    # CodeAI admits an authored bounded repair, never live-model or proof authority.
    global obs,synth,SOURCE_RECEIPT_DIGEST_FIELD,CANDIDATE_DIGEST_FIELD,canonical_digest,seal
    sys.path.insert(0,str(CUR))
    from runtime import kuuos_codeai_intent_repository_observation_envelope_v0_1 as obs
    from runtime import kuuos_codeai_autonomous_structured_edit_synthesis_v0_1 as synth
    from runtime.kuuos_codeai_candidate_patch_envelope_v0_1 import SOURCE_RECEIPT_DIGEST_FIELD,CANDIDATE_DIGEST_FIELD,canonical_digest,seal
    queue=admit_repair(out/"codeai",txt,full,terminal)
    need(len(queue)==1 and queue[0][0]=="explicit-count-target","SINGLE_ADMITTED_CANDIDATE")
    label,raw=queue[0];txt=raw.decode();ds=inventory(txt);names=[d["name"] for d in ds]
    write(out/"candidate-source.lean",raw);save(out/"inventory.json",ds)
    write(root/SOURCE,raw)
    mp=evaluate_mcp(root,ds,txt,out)
    mid,md=snapshot(root,before);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
    stable=not md and mid==before and (root/SOURCE).read_bytes()==raw
    receipt=dict(status="HOLD",head=head,base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),source_blob=blob(root/SOURCE),source_sha256=sha(root/SOURCE),declarations=len(ds),theorems=sum(d["kind"]=="theorem" for d in ds),mcp=mp,input_stable=stable,independent_ci=False,merge_authority=False,historical_X="HOLD",parent_audit=None,direct=None,lake=None)
    retained_axes=all(mp["axioms"].get(n)==a for n,a in preserved.items())
    eligible=mp["passed"] and stable and retained_axes
    save(out/"repair-selection.json",dict(status="MCP_GREEN" if eligible else "HOLD",selected=label if eligible else None,mcp_passed=mp["passed"],stable_inputs=stable,preserved_corresponding_axiom_sets=retained_axes,preserved_count=17,merge_authority=False))
    receipt.update(r3_reobserved=True,selected=label if eligible else None,preserved_r3_axioms=17 if retained_axes else None,original_source_sha256=R1_SOURCE)
    if not eligible:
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
    if ok:receipt["status"]="QI_V657_R4_SANDBOX_GREEN"
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True),flush=True);return 0 if ok else 2
if __name__=="__main__":sys.exit(main())

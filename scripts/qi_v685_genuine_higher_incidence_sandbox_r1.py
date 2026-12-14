#!/usr/bin/env python3
"""v6.85 sandbox evaluator: preserve complete MCP and direct observations, no proof shortcuts."""
import hashlib,json,os,re,subprocess,sys,time
from pathlib import Path
root=Path.cwd()
sys.path.insert(0,str(root))
from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
out=Path(os.environ["RUNNER_TEMP"])/"qi-v685-sandbox"
f="formal/KUOS/Architecture/QiC60GenuineHigherIncidenceDescentV6_85.lean"
s=Path(f).read_text()
names=re.findall(r"(?m)^#print axioms (\w+)$",s)
ds=[{"kind":m[1],"name":m[2],"line":s.count("\n",0,m.start())+1} for m in re.finditer(r"(?m)^(def|theorem|abbrev|structure|instance) ([sS]electedV685\w+)",s)]
thms=[d["name"] for d in ds if d["kind"]=="theorem"]
assert len(names)==len(set(names))==45 and len(thms)==14 and names==[d["name"] for d in ds]
assert hashlib.sha256(Path(f).read_bytes()).hexdigest()==json.loads((out/"acceptance-receipt.json").read_bytes())["source_sha256"]
assert not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(s))
prints={m[1]:s.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms (\w+)$",s)}
NS="KUOS.Architecture.QiC60SharedEdgeV685."
AX={"Classical.choice","Quot.sound","propext"}
def save(n,x):
 with (out/n).open("x",encoding="utf-8") as w:json.dump(x,w,ensure_ascii=False,sort_keys=True,indent=2);w.write("\n")
def audit(log):
 pairs=re.findall(r"'"+re.escape(NS)+r"(\w+)' (?:does not depend on any axioms|depends on axioms: \[([^\]]*)\])",log)
 obs={};dup=[]
 for n,a in pairs:
  if n in obs:dup.append(n)
  obs[n]=sorted(x.strip() for x in a.split(",") if x.strip())
 issues={"missing":sorted(set(names)-set(obs)),"extra":sorted(set(obs)-set(names)),"duplicate":dup,"forbidden":{n:a for n,a in obs.items() if not set(a)<=AX}}
 return obs,issues
def good(issues):return not any(issues.values())
def structured(raw):
 r=raw["result"];assert r["isError"] is False
 x=r["structuredContent"]
 if set(x)=={"result"}:x=x["result"]
 t=[q["text"] for q in r["content"] if q["type"]=="text"]
 assert len(t)==1 and json.loads(t[0])==x
 return x
def normalized(a):
 assert isinstance(a,list)
 return sorted(x if isinstance(x,str) else x["name"] for x in a)
save("declaration-inventory.json",ds)
launch=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
items=[];axes={};per={};merrors=[];coverage={};issues={};c=None
start=time.monotonic()
try:
 server_version(launch[:-2],root)
 c=MCPClient(launch,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,"LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=2550)
 init=c.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"qi-v685-sandbox","version":"1"}});save("mcp-init.json",init)
 assert init["result"]["serverInfo"]["version"]=="0.30.0"
 c.notify("notifications/initialized")
 assert {"lean_diagnostic_messages","lean_verify"}<=set(tool_map(c.request("tools/list")))
 try:
  raw=c.request("tools/call",{"name":"lean_diagnostic_messages","arguments":{"file_path":f,"start_line":1,"end_line":len(s.splitlines()),"timeout_s":2400}});save("mcp-full.json",raw)
  d=structured(raw);items=d["items"];coverage={k:d.get(k) for k in ("success","partial","timed_out","failed_dependencies")};axes,issues=audit("\n".join(x["message"] for x in items))
  assert d["success"] is True and d["partial"] is False and d["timed_out"] is False and d["failed_dependencies"]==[],"incomplete MCP"
  assert good(issues) and all(x["severity"] not in ("error","warning") for x in items),"MCP diagnostics or axioms"
  assert all(any(n in x["message"] and x["line"]==prints[n] for x in items) for n in names),"unobserved declaration"
 except Exception as e:merrors.append(["full",repr(e)])
 # Observe individual theorems only after a complete clean file. Otherwise
 # retain explicit blocked coverage, and still run the direct compiler below.
 if not merrors:
  for n in thms:
   try:
    raw=c.request("tools/call",{"name":"lean_verify","arguments":{"file_path":f,"theorem_name":NS+n,"scan_source":False}});save("mcp-"+n+".json",raw);v=structured(raw)
    a=normalized(v["axioms"]);assert v["warnings"]==[] and n in axes and a==axes[n] and set(a)<=AX
    per[n]=a
   except Exception as e:merrors.append([n,repr(e)])
except Exception as e:merrors.append(["client",repr(e)])
finally:
 if c:
  try:c.close()
  except Exception as e:merrors.append(["close",repr(e)])
mcp_pass=not merrors and set(axes)==set(names) and set(per)==set(thms)
save("mcp-result.json",{"passed":mcp_pass,"axioms":axes,"theorems":per,"issues":issues,"errors":merrors,"coverage":coverage,"seconds":time.monotonic()-start,"blocked_individual":sorted(set(thms)-set(per))})
start=time.monotonic()
# Direct Lean is observed even if MCP fails. Compile to a retained leaf.
with (out/"direct-lean.log").open("x",encoding="utf-8") as w:
 direct=subprocess.run(["lake","env","lean","-o",str(out/"candidate.olean"),f],stdout=w,stderr=subprocess.STDOUT,timeout=1800)
log=(out/"direct-lean.log").read_text(encoding="utf-8",errors="replace")
da,di=audit(log);direct_pass=direct.returncode==0 and good(di) and not re.search(r"(?:error|warning):",log) and (out/"candidate.olean").is_file()
save("direct-result.json",{"passed":direct_pass,"returncode":direct.returncode,"axioms":da,"issues":di,"seconds":time.monotonic()-start})
passed=mcp_pass and direct_pass and axes==da
save("sandbox-receipt.json",{"status":"SANDBOX_SUCCESS" if passed else "SANDBOX_FAILURE","source_sha256":hashlib.sha256(Path(f).read_bytes()).hexdigest(),"candidate_digest":json.loads((out/"acceptance-receipt.json").read_bytes())["candidate_digest"],"mcp_pass":mcp_pass,"direct_pass":direct_pass,"axioms":da,"exact_axiom_agreement":axes==da,"independent_ci":False,"proof_authority":False,"candidate_changed":False})
assert passed,"real Lean / MCP or exact axiom comparison failed"

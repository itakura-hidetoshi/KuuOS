#!/usr/bin/env python3
"""Actual Lean diagnostics, per-theorem MCP and direct axiom comparison."""
import json,os,re,subprocess,sys
from pathlib import Path
root=Path.cwd()
sys.path.insert(0,str(root))
from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
out=Path(os.environ["RUNNER_TEMP"])/"qi-v682-sandbox"
out.mkdir(exist_ok=True)
f="formal/Kuu/F112/PolygonNativeC60RootLocalContextChargeV6_82.lean"
s=Path(f).read_text()
names=re.findall(r"(?m)^#print axioms (\w+)$",s)
thms=re.findall(r"(?m)^theorem (\w+)",s)
assert len(names)==len(set(names))==10 and len(thms)==9
def save(n,x):(out/n).write_text(json.dumps(x,ensure_ascii=False,sort_keys=True,indent=2))
def audit(log):
 assert not re.search(r"(?:error|warning):",log)
 obs={}
 for n in names:
  m=re.search(r"'(?:Kuu\.F112\.Physical\.)?"+n+r"' depends on axioms: \[([^\]]*)\]",log)
  if m:obs[n]=sorted(v.strip() for v in m.group(1).split(",") if v.strip())
  else:
   assert re.search(r"'(?:Kuu\.F112\.Physical\.)?"+n+r"' does not depend on any axioms",log),n
   obs[n]=[]
  assert set(obs[n])<={"Classical.choice","Quot.sound","propext"},n
 return obs
def structured(raw):
 r=raw["result"];assert not r.get("isError",False)
 x=r["structuredContent"]
 assert isinstance(x,dict)
 return x
launch=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
server_version(launch[:-2],root)
c=MCPClient(launch,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,"LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=2550)
try:
 init=c.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"qi-v682-r1","version":"1"}});save("mcp-init.json",init)
 assert init["result"]["serverInfo"]["version"]=="0.30.0"
 c.notify("notifications/initialized")
 assert {"lean_diagnostic_messages","lean_verify"}<=set(tool_map(c.request("tools/list")))
 raw=c.request("tools/call",{"name":"lean_diagnostic_messages","arguments":{"file_path":f,"start_line":1,"end_line":len(s.splitlines()),"timeout_s":2400}});save("mcp-full.json",raw);d=structured(raw)
 assert d["success"] and d["partial"] is False and d["timed_out"] is False and d["failed_dependencies"]==[]
 assert all(i["severity"] not in ("error","warning") for i in d["items"])
 axes=audit("\n".join(i["message"] for i in d["items"]))
 for n in thms:
  raw=c.request("tools/call",{"name":"lean_verify","arguments":{"file_path":f,"theorem_name":"Kuu.F112.Physical."+n,"scan_source":False}});save("mcp-"+n+".json",raw);v=structured(raw)
  assert v["warnings"]==[] and sorted(v["axioms"])==axes[n],n
finally:c.close()
direct=subprocess.run(["lake","env","lean",f],text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
(out/"direct-lean.log").write_text(direct.stdout)
assert direct.returncode==0
assert audit(direct.stdout)==axes
save("sandbox-receipt.json",{"status":"SANDBOX_SUCCESS","axioms":axes,"direct_lean":True,"real_lean_mcp":True,"independent_ci":False,"proof_authority":False})

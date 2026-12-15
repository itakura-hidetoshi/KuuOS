"""R85I-C. Real Lean and MCP, isolated Std project. Copyright Hidetoshi Itakura. Apache-2.0."""
import hashlib, json, os, re, shutil, subprocess, sys
from pathlib import Path

role, folder = sys.argv[1:]
out = Path(folder)
repo = Path.cwd()
sys.path.insert(0,str(repo))


def need(ok, msg):
    if not ok:
        raise ValueError(msg)


def save(name, x):
    with (out/(name+".json")).open("x") as stream:
        print(json.dumps(x,sort_keys=True,ensure_ascii=False),file=stream)


if role == "audit":
    a,b = [json.loads((out/(k+".json")).read_bytes()) for k in ("sandbox","independent")]
    need(a == b and a["head"] == os.environ["GITHUB_SHA"] and a["axioms"], "arm mismatch")
    save("qualification",dict(decision="HOLD",theorems=13,declarations=len(a["axioms"]),production_activation=False))
    sys.exit()

from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import (
    MCPClient, PROTOCOL_VERSION, EXPECTED_SERVER_VERSION, DISABLED_DURING_PROBE,
    call_tool, server_version, tool_map)
from scripts.check_kuuos_lean_mcp_parent_pr3522_v155_v1 import structured

root = Path(os.environ["RUNNER_TEMP"])/"r85ic_project"
root.mkdir()
shutil.copyfile("lean-toolchain",root/"lean-toolchain")
(root/"lakefile.toml").write_text('name = "trial"\n[[lean_lib]]\nname = "Identification"\n')
source = Path(os.environ["DESIGN"]).read_bytes()
code = source.decode()
need(not re.search(r"\b(sorry|admit|axiom|native_decide|unsafe|set_option)\b",code),"source")
names = ["R85IC."+x for x in re.findall(r"^theorem (\w+)",code,re.M)]
need(len(names)==len(set(names)) and len(names)==13,"inventory")
(root/"Identification.lean").write_bytes(source)


def run(*args):
    p = subprocess.run(args,cwd=root,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=240)
    print(p.stdout,flush=True)
    need(p.returncode==0 and "warning:" not in p.stdout.lower() and "error:" not in p.stdout.lower(),args)
    return p.stdout


version = run("lean","--version").strip()
need("4.30.0-rc2" in version,"Lean pin")
run("lake","build","Identification")
decls = names + ["R85IC."+n for n in re.findall(r"^(?:def|inductive|structure) (\w+)",code,re.M)]
probe = "import Identification\n" + "".join("#print axioms "+n+"\n" for n in decls)
(root/"Probe.lean").write_text(probe)
direct = run("lake","env","lean","Probe.lean")
axes = {}
for name in decls:
    m = re.findall("'"+re.escape(name)+r"' (?:does not depend on any axioms|depends on axioms:\s*\[([^\]]*)\])",direct)
    need(len(m)==1,name)
    used = sorted(x.strip() for x in m[0].split(",") if x.strip())
    need(set(used)<={"Classical.choice","propext","Quot.sound"},used)
    axes[name] = used
cmd = ["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
need(EXPECTED_SERVER_VERSION=="0.30.0","server pin")
server_version(cmd[:-2],root)
client = MCPClient(cmd,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE",
                    "LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,"LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=240)
try:
    init = client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},
                           "clientInfo":{"name":"central-core-native","version":"85.1"}})
    client.notify("notifications/initialized")
    need({"lean_verify","lean_diagnostic_messages"} <= set(tool_map(client.request("tools/list"))),"tools")
    raw = call_tool(client,"lean_diagnostic_messages",{"file_path":"Identification.lean","timeout_s":180})
    save(role+"-diagnostics",raw)
    d = structured(raw)
    need(d.get("success") is True and d.get("partial") is False and d.get("timed_out") is False
         and d.get("failed_dependencies")==[] and isinstance(d.get("items"),list)
         and all(x.get("severity") not in ("error","warning") for x in d["items"]),d)
    for j,name in enumerate(names):
        result = call_tool(client,"lean_verify",{"file_path":"Identification.lean","theorem_name":name,"scan_source":False})
        save(role+"-verify-"+str(j),result)
        v = structured(result)
        need(isinstance(v.get("axioms"),list) and sorted(set(v["axioms"]))==axes[name] and v.get("warnings")==[],(name,v))
finally:
    client.close()
save(role,dict(head=os.environ["GITHUB_SHA"],source=hashlib.sha256(source).hexdigest(),lean=version,
               mcp=EXPECTED_SERVER_VERSION,axioms=axes,decision="HOLD"))

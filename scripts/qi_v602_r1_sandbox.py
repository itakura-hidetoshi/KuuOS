#!/usr/bin/env python3
"""Qi v6.02 R1 source-bound sandbox. Fresh direct Lean, real MCP.
Base cache transport is dependency reuse only, never new proof authority.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import time

BASE="042d0ffcf9ac7aeeda7bb10f68c401b3c69665b3"
PARENT="formal/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeOuterReverseResidualV6_1.lean"
PARENT_BLOB="f5573a1d2fb87d0cd42bfab5243c6d641c9542c2"
SOURCE="formal/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeAllSiteReverseRunV6_2.lean"
BLOB="3d262ff4808ff29a8774fe315c43a52fe9e28267"
NS="KUOS.Architecture.WuxingPentagonUnified.FivefoldP77FiniteRefinement.PentagonAdjoinedSixCell."
LEAN="leanprover/lean4:v4.30.0-rc2"
MATHLIB="5450b53e5ddc75d46418fabb605edbf36bd0beb6"
ALLOWED={"propext","Classical.choice","Quot.sound"}

def need(ok,reason):
    if not ok: raise RuntimeError(reason)

def sha(raw):
    return hashlib.sha256(raw).hexdigest()

def blob(raw):
    return hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()

def save(path,obj):
    path.write_text(json.dumps(obj,sort_keys=True,indent=2,ensure_ascii=False)+"\n")

def normalize(ax):
    need(isinstance(ax,list) and all(isinstance(x,str) for x in ax),"AXIOM_FORMAT")
    aliases={"Classical.choice.{u}":"Classical.choice","Quot.sound.{u}":"Quot.sound"}
    result=[aliases.get(x,x) for x in ax]
    need(len(set(result))==len(result) and set(result)<=ALLOWED,"NONSTANDARD_OR_DUPLICATE_AXIOM")
    return sorted(result)

def inventory(raw):
    need(blob(raw)==BLOB,"CANDIDATE_BLOB")
    s=raw.decode("utf-8")
    names=re.findall(r"(?m)^(?:def|theorem|inductive) ([sS]electedV602\w+)",s)
    thms=re.findall(r"(?m)^theorem (selectedV602\w+)",s)
    need(len(names)==len(set(names))==33 and len(thms)==20,"DECLARATION_INVENTORY")
    need(names==re.findall(r"(?m)^#print axioms ([sS]electedV602\w+)\s*$",s),"AUDIT_INVENTORY")
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide)\b",
                       without_comments_strings(s)),"FORBIDDEN_SOURCE_TOKEN")
    return names,thms

def audits(log,names):
    need(not re.search(r"\b(?:error|warning):|\bsorryAx\b",log),"LEAN_DIAGNOSTIC")
    found=re.findall(r"'([^']+)' (does not depend on any axioms|depends on axioms: \[([^\]]*)\])",log,re.S)
    result={}
    for full,_,raw in found:
        if not full.startswith((NS+"selectedV602",NS+"SelectedV602")):continue
        n=full.removeprefix(NS)
        need(n in names and n not in result,"UNKNOWN_OR_DUPLICATE_AUDIT:"+n)
        result[n]=normalize([a.strip() for a in raw.split(",") if a.strip()])
    need(set(result)==set(names),"MISSING_AUDIT:"+str(sorted(set(names)-set(result))))
    return result

def structured(response):
    value=response.get("result")
    need(isinstance(value,dict) and value.get("isError") is False,"MCP_ERROR")
    items=value.get("content")
    need(isinstance(items,list) and all(isinstance(x,dict) for x in items),"MCP_CONTENT")
    texts=[x.get("text") for x in items if x.get("type")=="text"]
    need(len(texts)==1 and isinstance(texts[0],str),"MCP_TEXT_RESULT")
    txt=json.loads(texts[0])
    obj=value.get("structuredContent")
    need(isinstance(obj,dict),"MCP_STRUCTURED_RESULT")
    if set(obj)=={"result"}:obj=obj["result"]
    need(isinstance(obj,dict) and obj==txt,"MCP_REPRESENTATION_MISMATCH")
    return obj

def diagnostics(response):
    d=structured(response)
    need(d.get("success") is True and d.get("partial") is False
         and d.get("timed_out") is False and d.get("failed_dependencies")==[]
         and d.get("items")==[],"MCP_DIAGNOSTICS")
    return d

def main():
    p=argparse.ArgumentParser()
    p.add_argument("--root",required=True,type=Path)
    p.add_argument("--candidate",required=True,type=Path)
    p.add_argument("--out",required=True,type=Path)
    a=p.parse_args();root=a.root.resolve();out=a.out.resolve()
    out.mkdir(parents=True,exist_ok=False)
    sys.path.insert(0,str(root))
    need(subprocess.check_output(["git","rev-parse","HEAD"],cwd=root,text=True).strip()==BASE,"BASE_DRIFT")
    def pins():
        need((root/"lean-toolchain").read_text().strip()==LEAN,"LEAN_PIN")
        packages=json.loads((root/"lake-manifest.json").read_text())["packages"]
        need([x["rev"] for x in packages if x["name"]=="mathlib"]==[MATHLIB],"MATHLIB_PIN")
        need(blob((root/PARENT).read_bytes())==PARENT_BLOB,"PARENT_SOURCE_DRIFT")
    pins()
    raw=a.candidate.read_bytes();names,thms=inventory(raw)
    version=subprocess.check_output(["lean","--version"],cwd=root,text=True).strip()
    need("version 4.30.0-rc2" in version,"LEAN_VERSION")
    # Restore exact base cache before this script. Only fill absent parent
    # dependency module(s), never request the aggregate KuuOSFormal target.
    parent=root/".lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeOuterReverseResidualV6_1.olean"
    if not parent.is_file():
        with (out/"dependency.log").open("w") as f:
            proc=subprocess.run(["bash","scripts/build_lean4.sh","--no-update","--no-cache",
                 "--target","KUOS.Architecture.QiWuxingGK5CHP77C60GaugeOuterReverseResidualV6_1"],cwd=root,stdout=f,stderr=subprocess.STDOUT)
        print((out/"dependency.log").read_text()[-16000:],flush=True)
        need(proc.returncode==0,"PARENT_DEPENDENCY_FAILED")
        mode="TARGETED_MISSING_PARENT_BUILD"
    else:
        mode="EXACT_CANONICAL_CACHE_PARENT"
    need(parent.is_file(),"PARENT_OLEAN_MISSING")
    ph=sha(parent.read_bytes())
    target=root/SOURCE;need(not target.exists(),"OVERWRITE_FORBIDDEN")
    target.write_bytes(raw)
    result=out/"candidate.olean"
    start=time.monotonic()
    with (out/"direct.log").open("w") as f:
        proc=subprocess.run(["lake","env","lean","-DwarningAsError=true","-Dweak.sorryAsError=true",
               "-o",str(result),SOURCE],cwd=root,stdout=f,stderr=subprocess.STDOUT)
    dt=time.monotonic()-start
    log=(out/"direct.log").read_text();print(log,flush=True)
    need(proc.returncode==0 and result.is_file(),"DIRECT_LEAN_FAILED")
    rows=audits(log,names)
    need(target.read_bytes()==raw and sha(parent.read_bytes())==ph,"DIRECT_INPUT_DRIFT")
    direct={"status":"QI_V602_DIRECT_LOCAL_ONLY","base":BASE,"validation_head":os.environ["GITHUB_SHA"],
       "source_blob":BLOB,"source_sha256":sha(raw),"parent_blob":PARENT_BLOB,
       "parent_olean_sha256":ph,"parent_mode":mode,"lean_version":version,
       "direct_seconds":dt,"axioms":rows,"olean_sha256":sha(result.read_bytes()),
       "independent_ci":False,"merge_authority":False}
    save(out/"direct.json",direct)
    print("QI_V602_DIRECT_LOCAL",json.dumps(direct,sort_keys=True),flush=True)
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import (
        MCPClient,PROTOCOL_VERSION,call_tool,tool_map,DISABLED_DURING_PROBE,server_version)
    cmd=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
    version_mcp=server_version(cmd[:-2],root)
    env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE",
         "LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,"LEAN_MCP_SCRATCH_SLOTS":"1"}
    mp={};start=time.monotonic()
    client=MCPClient(cmd,cwd=root,env=env,timeout_seconds=240)
    try:
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},
             "clientInfo":{"name":"Qi-v602-R1","version":"1"}})
        save(out/"mcp-initialize.json",init)
        need(init["result"]["serverInfo"]["version"]=="0.30.0","MCP_VERSION")
        client.notify("notifications/initialized")
        tools=tool_map(client.request("tools/list"))
        need({"lean_diagnostic_messages","lean_verify"}<=set(tools),"MCP_TOOLS")
        for severity in ("error","warning"):
            r=call_tool(client,"lean_diagnostic_messages",{"file_path":SOURCE,"timeout_s":180,"severity":severity})
            save(out/f"mcp-diagnostics-{severity}.json",r)
            print("QI_V602_MCP_DIAGNOSTIC",severity,json.dumps(structured(r),sort_keys=True),flush=True)
            diagnostics(r)
        for i,n in enumerate(thms):
            need(target.read_bytes()==raw and sha(parent.read_bytes())==ph,"MCP_INPUT_DRIFT")
            r=call_tool(client,"lean_verify",{"file_path":SOURCE,"theorem_name":NS+n,"scan_source":False})
            save(out/f"mcp-verify-{i:02d}.json",r)
            d=structured(r);mp[n]=normalize(d.get("axioms"))
            need(d.get("warnings")==[] and mp[n]==rows[n],"MCP_AXIOM_MISMATCH:"+n)
            print("QI_V602_MCP_AXIOMS",n,json.dumps(mp[n]),flush=True)
    finally:
        client.close()
    mt=time.monotonic()-start
    pins();need(target.read_bytes()==raw and a.candidate.read_bytes()==raw
                and sha(parent.read_bytes())==ph,"FINAL_INPUT_DRIFT")
    need(len(mp)==20 and set(mp)==set(thms),"MCP_INCOMPLETE")
    receipt={"status":"QI_V602_R1_SANDBOX_GREEN","canonical_head":BASE,
        "validation_head":os.environ["GITHUB_SHA"],"source_blob":BLOB,"source_sha256":sha(raw),
        "direct_receipt_sha256":sha((out/"direct.json").read_bytes()),"direct_seconds":dt,
        "mcp_seconds":mt,"direct_audit_count":33,"mcp_theorem_count":20,"mcp_axioms":mp,
        "mcp_version":version_mcp,"error_warning_sorryAx":[0,0,0],
        "independent_ci":False,"merge_authority":False}
    save(out/"sandbox.json",receipt)
    print("QI_V602_R1_SANDBOX_GREEN",json.dumps(receipt,sort_keys=True),flush=True)

if __name__=="__main__":
    main()

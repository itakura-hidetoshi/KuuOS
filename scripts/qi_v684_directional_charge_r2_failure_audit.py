#!/usr/bin/env python3
"""Retain R1 failure and verify exactly one historical-label repair. No proof authority."""
import hashlib,json,os,subprocess,sys,zipfile
from pathlib import Path
inp,harness,out=map(Path,sys.argv[1:4])
def sha(b):return hashlib.sha256(b).hexdigest()
def dg(x):return sha(json.dumps(x,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode())
def read(p):return json.loads(Path(p).read_bytes())
def need(ok,why):
 if not ok:raise RuntimeError("HOLD: "+why)
r=read(inp/"r1-run.json");a=read(inp/"r1-artifact.json");jobs=read(inp/"r1-jobs.json")["jobs"]
need(r["id"]==49223546893 and r["head_sha"]=="da7252085549d8ad9484686a39eaecb511f0df35" and r["status"]=="completed" and r["conclusion"]=="failure" and r["run_attempt"]==1,"R1 run")
need(len(jobs)==1 and jobs[0]["id"]==151430502286 and jobs[0]["runner_id"]==1000449631 and jobs[0]["head_sha"]==r["head_sha"] and jobs[0]["conclusion"]=="failure","R1 job")
steps={x["name"]:x["conclusion"] for x in jobs[0]["steps"]}
need(steps["Require pinned dependencies and actual no-recompute import"]=="success" and steps["Exact source recall and actual 76-theorem Lean MCP reobservation"]=="failure" and steps["Preserve actual source retrieval, raw type and MCP observations or HOLD"]=="success","R1 stage")
p=inp/"r1.zip";h="83b09c870c463cc586d10f842f39d7b41f3c80c46ec560aeb8b130da8487142b"
need(a["id"]==16721358278 and a["workflow_run"]["id"]==r["id"] and a["workflow_run"]["head_sha"]==r["head_sha"] and a["size_in_bytes"]==8406 and a["digest"]=="sha256:"+h and not a["expired"] and p.stat().st_size==8406 and sha(p.read_bytes())==h,"R1 ZIP")
with zipfile.ZipFile(p) as z:
 ns=z.namelist();need(len(ns)==len(set(ns))==15 and z.testzip() is None,"R1 CRC")
 mm={n:sha(z.read(n)) for n in ns}
 need(dg(mm)=="0d0f1b54d1c1453028a5d361f464931b484f343df58ef2dea8230ab72dcb8522","R1 exact map")
 f=json.loads(z.read("failure.json"));need(f["obstruction"]=="RuntimeError('HOLD: v6.83 independent proof')" and f["status"]=="HOLD" and not f["proof_authority"] and not f["candidate_generated"],"exact old failure")
 need(z.read("no-recompute-import.log")==b"" and not any(n.startswith(("direct-","mcp-","LocalRecall_","ImportedRecall_")) for n in ns),"no old Lean attempt")
 (out/"r1-failure.json").write_bytes(z.read("failure.json"))
 (out/"r1-byte-audit.json").write_text(json.dumps({"zip_sha256":h,"members":mm,"member_map_digest":dg(mm)},sort_keys=True,indent=2)+"\n")
oldpath=harness/"scripts/qi_v684_directional_charge_kernel_reobserve_r1.py"
newpath=harness/"scripts/qi_v684_directional_charge_kernel_reobserve_r2.py"
old=oldpath.read_bytes();new=newpath.read_bytes()
before=b'nr["status"]=="QI_V684_R3_INDEPENDENT_GREEN"';after=b'nr["status"]=="QI_V683_R3_INDEPENDENT_GREEN"'
need(old.count(before)==1 and old.replace(before,after)==new,"only historical predicate label corrected")
need(subprocess.check_output(["git","-C",str(harness),"rev-parse","HEAD^"],text=True).strip()==r["head_sha"],"exact R1 parent")
np=inp/"new-proof.zip";need(sha(np.read_bytes())=="afa1c56552fa7ed798314f3d8aa56b44a22b6b6f8ef0492b364b7efbd730039f","fixed v683 proof ZIP")
with zipfile.ZipFile(np) as z:
 nr=json.loads(z.read("independent-receipt.json"))
 need(nr["receipt_digest"]=="bf927f9a2484e5082679913aa656da40b4e84afdc8af9b0219de09e4d23dc37c"==dg({k:v for k,v in nr.items() if k!="receipt_digest"}),"unchanged historical seal")
 need(nr["status"]=="QI_V683_R3_INDEPENDENT_GREEN" and nr["independent_ci"] and nr["distinct_actual_runner"] and nr["declaration_count"]==12 and nr["individual_theorem_count"]==8 and nr["error_count"]==nr["warning_count"]==nr["sorryAx_count"]==0,"all original proof conditions with correct historical label")
rec={"status":"R1_FAILURE_REOBSERVED_EXACT_LABEL_ONLY_REPAIR","historical_status":nr["status"],"old_wrong_expected_status":"QI_V684_R3_INDEPENDENT_GREEN","historical_receipt_digest":nr["receipt_digest"],"r1_member_map_digest":dg(mm),"old_script_sha256":sha(old),"new_script_sha256":sha(new),"other_conditions_changed":False,"old_lean_observations":0,"proof_authority":False}
(out/"r1-repair-audit.json").write_text(json.dumps(rec,sort_keys=True,indent=2)+"\n")

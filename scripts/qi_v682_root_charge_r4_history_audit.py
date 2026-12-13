#!/usr/bin/env python3
"""R4: exact R3 retained bytes and observed stages; no inferred failed command."""
import hashlib,json,sys,zipfile
from pathlib import Path
a,o=map(Path,sys.argv[1:3])
def sha(b):return hashlib.sha256(b).hexdigest()
def rd(p):return json.loads(p.read_bytes())
def dig(x):return sha(json.dumps(x,ensure_ascii=False,sort_keys=True,separators=(",",":")).encode())
r=rd(a/"r3-run.json");j=rd(a/"r3-job.json");art=rd(a/"r3-artifact.json")
assert r["id"]==49176651048 and r["head_sha"]=="691cef52749540a85cbaae26ad913f29ca4a1c51" and r["status"]=="completed" and r["conclusion"]=="failure"
assert j["id"]==151279595776 and j["run_id"]==r["id"] and j["head_sha"]==r["head_sha"] and j["conclusion"]=="failure"
steps={s["name"]:s["conclusion"] for s in j["steps"]}
for n in ["Retrieve exact R1 candidate and actual failure evidence","Audit actual R1 request receipts candidate and failure","Restore fixed Lean dependency workspace","Bootstrap pinned Lean","Restore exact published canonical project cache","Require actual locked dependencies and no-recompute import","Preserve actual R1 and R2 evidence and R3 Sandbox outputs"]:assert steps[n]=="success",n
assert steps["Apply unchanged admitted R1 patch"]=="failure" and steps["Real Lean MCP direct Lean and exact axiom agreement"]=="skipped"
p=a/"r3.zip";h="76c6d9b811ecae49334a5a0d205208a66edd87fcb83438722b14e3e657f4c730"
assert art["id"]==16702183279 and art["workflow_run"]["id"]==r["id"] and art["workflow_run"]["head_sha"]==r["head_sha"] and art["size_in_bytes"]==p.stat().st_size==12415 and art["digest"]=="sha256:"+h and sha(p.read_bytes())==h and not art["expired"]
log=(a/"r3-job.log").read_bytes()
assert b'git apply --check "$a/candidate.patch"' in log and b"Process completed with exit code 1." in log
with zipfile.ZipFile(p) as z:
 assert len(z.namelist())==len(set(z.namelist()))==15 and z.testzip() is None
 member_map={n:sha(z.read(n)) for n in z.namelist()}
 assert dig(member_map)=="07d01b2942917360e532275fb3da8686517d14c032fe2f4f5cca896cefc619db"
 assert z.read("candidate.patch")== (o/"candidate.patch").read_bytes()
 assert z.read("candidate-source.lean")== (o/"candidate-source.lean").read_bytes()
 assert json.loads(z.read("r1-synthesis-reobservation.json"))["candidate_digest"]=="80a21e49afde92a1de22c14a3eceda82ceb09dcda8105d2f3cff95d4dda616c2"
 assert json.loads(z.read("acquisition-exit.json"))["exit_code"]==0
 assert z.read("no-recompute-import.log")==b""
 deps=json.loads(z.read("locked-dependencies.json"))
 assert len(deps)==9 and deps["mathlib"]=="5450b53e5ddc75d46418fabb605edbf36bd0beb6"
 assert b"4.30.0-rc2" in z.read("lean-version.log")
 record={"run":r["id"],"job":j["id"],"artifact":art["id"],"zip_sha256":h,"member_sha256":member_map,"raw_job_log_sha256":sha(log),"steps":steps,"exact_candidate_source_and_patch":True,"locked_dependencies":deps,"actual_failed_shell_command":"NOT_OBSERVED","candidate_changed":False,"proof_authority":False}
with (o/"r3-failure-reobservation.json").open("x",encoding="utf-8") as f:json.dump(record,f,sort_keys=True,indent=2);f.write("\n")

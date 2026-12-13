#!/usr/bin/env python3
"""Reobserve R2 terminal-output refusal and preserve metadata; never print raw escape sequences."""
import hashlib,json,sys
from pathlib import Path
a,o=map(Path,sys.argv[1:3])
r=json.loads((a/"r2-run.json").read_bytes());j=json.loads((a/"r2-job.json").read_bytes());f=json.loads((a/"r2-artifacts.json").read_bytes());b=(a/"r2-job.log").read_bytes()
assert r["id"]==49176473639 and r["head_sha"]=="ed7745754bc5a0f72047ed99aa1eff71520f418b" and r["status"]=="completed" and r["conclusion"]=="failure"
assert j["id"]==151279035286 and j["run_id"]==r["id"] and j["conclusion"]=="failure"
steps={s["name"]:s["conclusion"] for s in j["steps"]}
assert steps["Retrieve exact R1 candidate and actual failure evidence"]=="failure"
assert steps["Audit actual R1 request receipts candidate and failure"]=="skipped"
assert steps["Preserve actual R1 evidence reobservation and R2 Sandbox outputs"]=="failure"
assert f["total_count"]==0 and f["artifacts"]==[]
assert b"the response contains terminal escape sequences; pass --allow-escape-sequences to output it anyway" in b
with (o/"r2-transport-failure-reobservation.json").open("x",encoding="utf-8") as w:
 json.dump({"run":r["id"],"job":j["id"],"head":r["head_sha"],"job_log_sha256":hashlib.sha256(b).hexdigest(),"artifact_count":0,"steps":steps,"failure":"gh refused terminal escape sequences while obtaining R1 raw job log; R2 never attempted source evaluation","repair":"explicitly permit raw bytes only into private temporary file, parse in Python, never emit escape sequences; early receipt and exit marker preserved","candidate_changed":False,"proof_authority":False},w,sort_keys=True,indent=2);w.write("\n")

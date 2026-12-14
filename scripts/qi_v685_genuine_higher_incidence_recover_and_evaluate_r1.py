#!/usr/bin/env python3
"""Use the same certified absent-only v6.79 dependency recovery as v6.84 R2.
Retain exact candidate, actual direct and MCP outputs, and after-input audit.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,json,os,runpy,subprocess,sys
from pathlib import Path
root=Path.cwd().resolve()
harness=Path(sys.argv[1]).resolve()
t=Path(os.environ["RUNNER_TEMP"])
inp=t/"qi-v685-dependencies"
out=t/"qi-v685-sandbox"
sys.path.insert(0,str(inp/"fixed-helpers"))
from qi_v683_depth_charge_recovery_r2 import archive,recover,after
state=None
def save(n,x):
    with (out/n).open("x",encoding="utf-8") as f:json.dump(x,f,sort_keys=True,indent=2);f.write("\n")
try:
    with archive(inp,"v681-kernel",49114891697,16677736433,38019783,"adbe68034725e1df7f9b69846fd313b1cf9bf9fbda19d1521ddb136dce26c356","18d0982ff6228cc31dbf1116469d00fca4c22f56",270,"success") as z:
        state=recover(root,inp,out,z)
    probe=out/"ImportProbe.lean"
    probe.write_text("import KUOS.Architecture.QiC60StrictKuuHigherInvertibilityClassificationV6_79\nimport Mathlib.CategoryTheory.Limits.IsLimit\n",encoding="utf-8")
    with (out/"no-recompute-import.log").open("x",encoding="utf-8") as f:
        subprocess.run(["lake","env","lean",str(probe)],stdout=f,stderr=subprocess.STDOUT,check=True,timeout=1800)
    subprocess.run([sys.executable,str(harness/"scripts/qi_v685_genuine_higher_incidence_submission_r1.py"),"apply",str(root)],check=True)
    runpy.run_path(str(harness/"scripts/qi_v685_genuine_higher_incidence_sandbox_r1.py"),run_name="__main__")
finally:
    if state is not None:
        after(root,out,state)
    if (out/"patch-apply-receipt.json").is_file():
        subprocess.run([sys.executable,str(harness/"scripts/qi_v685_genuine_higher_incidence_submission_r1.py"),"post",str(root)],check=True)
# Only reachable if actual evaluator and both postchecks succeeded.
r=json.loads((out/"sandbox-receipt.json").read_bytes())
p=json.loads((out/"patch-post-receipt.json").read_bytes())
assert r["status"]=="SANDBOX_SUCCESS" and r["mcp_pass"] and r["direct_pass"] and r["exact_axiom_agreement"]
assert p["status"]=="EXACT_CANDIDATE_RETAINED_AFTER_LEAN" and p["candidate_digest"]==r["candidate_digest"] and p["source_sha256"]==r["source_sha256"]
assert len(r["axioms"])==45
save("sandbox-final-local-receipt.json",{"status":"V685_R1_LOCAL_SANDBOX_GREEN","candidate_digest":r["candidate_digest"],"source_sha256":r["source_sha256"],"all_axiom_declarations":45,"individual_theorems":14,"historical_dependencies_unchanged":True,"patch_retained":True,"independent_ci":False,"proof_authority":False,"global_strict_three_category_constructed":False,"hyperdescent_proved":False})

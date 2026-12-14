#!/usr/bin/env python3
"""Reobserve exact failed R2 proof and verify the sole R3 tactic replacement.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0."""
import hashlib,json,sys,zipfile
from pathlib import Path
def need(ok,why):
    if not ok:raise ValueError("HOLD: "+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def dg(o):return sha(json.dumps(o,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode())
def read(p):return json.loads(Path(p).read_bytes())
inp,harness,out=map(Path,sys.argv[1:4])
out.mkdir(parents=True,exist_ok=True)
r=read(inp/"r2-run.json");jobs=read(inp/"r2-jobs.json")["jobs"];a=read(inp/"r2-artifact.json")
need(r["id"]==49208119336 and r["head_sha"]=="bc2fae8edda31f0c74337491dc312954fb7db3b8" and r["conclusion"]=="failure" and r["status"]=="completed" and r["run_attempt"]==1,"actual failed R2")
need(len(jobs)==1 and jobs[0]["id"]==151381208358 and jobs[0]["runner_id"]==1000449597 and jobs[0]["conclusion"]=="failure" and jobs[0]["head_sha"]==r["head_sha"],"R2 job")
steps={s["name"]:s["conclusion"] for s in jobs[0]["steps"]}
need(steps["Apply and audit exact accepted patch in isolated runner index"]=="success" and steps["Real Lean MCP direct Lean and exact axiom agreement"]=="failure" and steps["Confirm exact candidate and unchanged other sources after Lean"]=="success" and steps["Preserve historical evidence and R2 Sandbox outputs"]=="success","R2 proof failure")
p=inp/"r2.zip";pin="b777f299fe5e7bb28c2a58fcf46930bd9364cdb9299945661809080c2774e043"
need(a["id"]==16715667421 and a["workflow_run"]["id"]==r["id"] and a["workflow_run"]["head_sha"]==r["head_sha"] and a["size_in_bytes"]==565749 and a["digest"]=="sha256:"+pin and not a["expired"] and p.stat().st_size==565749 and sha(p.read_bytes())==pin,"R2 ZIP identity")
with zipfile.ZipFile(p) as z:
    ns=z.namelist();need(len(ns)==len(set(ns))==41 and z.testzip() is None,"41 CRC")
    mm={n:sha(z.read(n)) for n in sorted(ns)}
    need(dg(mm)=="e7cc5a11590819adbade342883af17e05bd0d3e54df0a7eacd055d3412a905be","R2 member map")
    j=lambda n:json.loads(z.read(n))
    dr=j("direct-result.json");mr=j("mcp-result.json");sr=j("sandbox-receipt.json")
    need(sr["candidate_digest"]=="c9db810f8f8dc11b7187f7954cbf01d601c267f4291c99da08703ccc7a05d168" and sr["source_sha256"]=="6bba5147429932380c279088cf64645a74c4ce2d4a0524e203400e8c92c96a93" and sr["status"]=="SANDBOX_FAILURE" and sr["exact_axiom_agreement"] is True and dr["axioms"]==mr["axioms"]==sr["axioms"] and len(dr["axioms"])==12 and dr["returncode"]==1,"exact failed result")
    need(set(dr["issues"]["forbidden"])=={"nativeV683_north_necessary","nativeV683_north_classification"} and all("sorryAx" in dr["axioms"][n] for n in dr["issues"]["forbidden"]),"two dependent forbidden axiom observations")
    log=z.read("direct-lean.log").decode()
    need(log.count("error:")==1 and "153:2: error: omega could not prove the goal" in log and "warning:" not in log,"exact omega failure")
    m=j("mcp-full.json")["result"]["structuredContent"];m=m.get("result",m)
    err=[i for i in m["items"] if i["severity"] in ("error","warning")]
    need(len(err)==1 and err[0]["severity"]=="error" and err[0]["line"]==153 and "omega could not prove the goal" in err[0]["message"],"MCP same error")
    for n in ("patch-apply-receipt.json","patch-post-receipt.json"):
        q=j(n);need(q["candidate_digest"]=="c9db810f8f8dc11b7187f7954cbf01d601c267f4291c99da08703ccc7a05d168" and q["source_sha256"]=="6bba5147429932380c279088cf64645a74c4ce2d4a0524e203400e8c92c96a93" and q["canonical_head"]=="d6ce707c07ccf580c707a6ee61e4d4de82386a1d" and not q["remote_canonical_changed"],"historical patch evidence")
    s=z.read("candidate-source.lean")
    need(sha(s)=="6bba5147429932380c279088cf64645a74c4ce2d4a0524e203400e8c92c96a93" and s==(harness/"research/qi/v683-r1/depth-charge-r1-assistant-material.lean.txt").read_bytes(),"exact original material")
    before="        -(weight (d+1+1)) * 0)) at hw\n  omega\n".encode();after="        -(weight (d+1+1)) * 0)) at hw\n  have hd : d+1+1 = d+2 := by omega\n  rw [hd] at hw\n  simpa only [mul_zero, mul_one, add_zero, zero_add, add_neg_cancel] using hw.symm\n".encode()
    need(s.count(before)==1,"unique localized replacement")
    repaired=s.replace(before,after)
    need(sha(repaired)=="8b0b13b3cb670b7e1f15b6945c379838484390e90047c2afddf8fb4ce5f4de74" and repaired==(harness/"research/qi/v683-r1/depth-charge-r3-assistant-material.lean.txt").read_bytes(),"only intended tactic repair")
    for n in ("direct-lean.log","mcp-full.json","direct-result.json","mcp-result.json","sandbox-receipt.json","patch-apply-receipt.json","patch-post-receipt.json","candidate-source.lean"):
        (out/("r2-"+n)).write_bytes(z.read(n))
rec={"status":"EXACT_R2_FAILURE_REOBSERVED_LOCALIZED_R3_REPAIR","source_head":"d6ce707c07ccf580c707a6ee61e4d4de82386a1d","source_tree":"45d894f3884a0d18a457765c053859018ec0a15f","r2_run":r["id"],"r2_artifact":a["id"],"r2_candidate_digest":"c9db810f8f8dc11b7187f7954cbf01d601c267f4291c99da08703ccc7a05d168","old_source_sha256":"6bba5147429932380c279088cf64645a74c4ce2d4a0524e203400e8c92c96a93","repaired_source_sha256":"8b0b13b3cb670b7e1f15b6945c379838484390e90047c2afddf8fb4ce5f4de74","zip_sha256":pin,"crc_members":41,"member_map_digest":dg(mm),"direct_and_mcp_observations_agree":True,"error_line":153,"error_count":1,"warning_count":0,"forbidden_axiom_observations":2,"declaration_statements_changed":False,"assumptions_weakened":False,"proof_authority":False}
for dest in (inp/"r2-repair-audit.json",out/"r2-repair-audit.json"):
    with dest.open("x") as f:json.dump(rec,f,sort_keys=True,indent=2);f.write("\n")

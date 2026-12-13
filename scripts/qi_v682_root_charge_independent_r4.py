#!/usr/bin/env python3
"""Read exact R4 Sandbox bytes, prove runner separation, compare independently produced observations.
The prior candidate .olean is never used as a proof input."""
import hashlib,json,os,re,subprocess,sys,zipfile
from pathlib import Path
BASE="393dbaec6e6cf8edbca0b6d3cbf833ebacb45eb8"
TREE="fd7a2f7f19b4857f0b241cd2b6847bf0c7d23aa3"
R4="f4a539615ea22d00dca9b4bed025757287867626"
CAND="80a21e49afde92a1de22c14a3eceda82ceb09dcda8105d2f3cff95d4dda616c2"
SOURCE="51a1e7aeff9c1722a827822fec9b016c3ea298d83b06d51a6f73b6c3af614cfb"
PATCH="05721733a9143bd197ad62531064bf4a61241595485f352c6ee6970212d00b0d"
ZIP="3f755397d6ae28400a3ca6ef5307d434b6ee8b7de668f7cfd75df5e07a39dd95"
AX={"Quot.sound","propext","Classical.choice"}
def need(c,s):
 if not c:raise RuntimeError(s)
def sha(b):return hashlib.sha256(b).hexdigest()
def dig(x):return sha(json.dumps(x,ensure_ascii=False,sort_keys=True,separators=(",",":")).encode())
def rd(p):return json.loads(p.read_bytes())
def save(p,x):
 with p.open("x",encoding="utf-8") as f:json.dump(x,f,ensure_ascii=False,sort_keys=True,indent=2);f.write("\n")
def git(p,*args):return subprocess.check_output(["git","-C",str(p),*args],text=True).strip()
def structured(raw):
 r=raw["result"];need(r["isError"] is False,"MCP error")
 x=r["structuredContent"]
 if set(x)=={"result"}:x=x["result"]
 need([json.loads(q["text"]) for q in r["content"] if q["type"]=="text"]==[x],"MCP content correspondence")
 return x
def normalized(xs):return sorted(x if isinstance(x,str) else x["name"] for x in xs)
def parse_axes(txt,names):
 pairs=re.findall(r"'Kuu\.F112\.Physical\.(\w+)' (?:does not depend on any axioms|depends on axioms: \[([^\]]*)\])",txt)
 need(len(pairs)==len(names) and set(n for n,_ in pairs)==set(names),"axiom inventory")
 a={n:sorted(x.strip() for x in s.split(",") if x.strip()) for n,s in pairs}
 need(all(set(v)<=AX for v in a.values()),"forbidden axiom")
 return a
def verify_outputs(get):
 s=json.loads(get("sandbox-receipt.json"));m=json.loads(get("mcp-result.json"));d=json.loads(get("direct-result.json"))
 ds=json.loads(get("declaration-inventory.json"));names=[x["name"] for x in ds];th=[x["name"] for x in ds if x["kind"]=="theorem"]
 need(len(names)==len(set(names))==10 and len(th)==9,"declaration inventory")
 need(s["status"]=="SANDBOX_SUCCESS" and s["candidate_digest"]==CAND and s["source_sha256"]==SOURCE and s["mcp_pass"] and s["direct_pass"] and s["exact_axiom_agreement"] and not s["candidate_changed"] and not s["proof_authority"] and not s["independent_ci"],"sandbox receipt")
 need(m["passed"] and d["passed"] and not m["errors"] and not m["blocked_individual"] and d["returncode"]==0 and not any(m["issues"].values()) and not any(d["issues"].values()),"compiler results")
 a=s["axioms"];need(a==m["axioms"]==d["axioms"] and set(a)==set(names) and all(set(v)<=AX for v in a.values()),"axioms")
 need(set(m["theorems"])==set(th),"individual inventory")
 src=get("candidate-source.lean");patch=get("candidate.patch")
 need(sha(src)==SOURCE and sha(patch)==PATCH,"fixed candidate")
 lines={k:src.decode().count("\n",0,v.start())+1 for v in re.finditer(r"(?m)^#print axioms (\w+)$",src.decode()) for k in [v[1]]}
 need(set(lines)==set(names),"print inventory")
 full=structured(json.loads(get("mcp-full.json")))
 need(full["success"] is True and full["partial"] is False and full["timed_out"] is False and full["failed_dependencies"]==[],"MCP complete")
 need(all(x["severity"] not in ("error","warning") for x in full["items"]),"MCP diagnostic error")
 need(all(any(n in i["message"] and i["line"]==lines[n] for i in full["items"]) for n in names),"MCP exact declaration line")
 log=get("direct-lean.log").decode()
 need(not re.search(r"(?:error|warning):",log),"direct diagnostics")
 need(parse_axes(log,names)==a==parse_axes("\n".join(x["message"] for x in full["items"]),names),"raw direct/MCP axes")
 for n in th:
  v=structured(json.loads(get("mcp-"+n+".json")))
  need(v["warnings"]==[] and normalized(v["axioms"])==a[n]==m["theorems"][n],"individual "+n)
 init=json.loads(get("mcp-init.json"));need(init["result"]["serverInfo"]["version"]=="0.30.0","MCP version")
 for phase,status,count in [("apply","EXACT_CANDIDATE_APPLIED",16),("post","EXACT_CANDIDATE_RETAINED_AFTER_LEAN",8)]:
  p=json.loads(get("patch-"+phase+"-receipt.json"));obs=json.loads(get("patch-"+phase+"-observations.json"))
  need(p["status"]==status and p["canonical_head"]==BASE and p["canonical_tree"]==TREE and p["candidate_digest"]==CAND and p["source_sha256"]==SOURCE and p["patch_sha256"]==PATCH and not p["candidate_changed"] and not p["remote_canonical_changed"],"patch "+phase)
  need(sum("ok" in x for x in obs)==count and all(x.get("ok",True) and x.get("returncode",0)==0 for x in obs),"patch observations "+phase)
 deps=json.loads(get("locked-dependencies.json"))
 need(len(deps)==9 and deps["mathlib"]=="5450b53e5ddc75d46418fabb605edbf36bd0beb6","locked dependencies")
 need(b"4.30.0-rc2" in get("lean-version.log") and get("no-recompute-import.log")==b"","Lean version and import")
 cache=json.loads(get("cache-artifact.json"))
 need(cache["id"]==16663811178 and cache["digest"]=="sha256:8428bdec98f5239ffe167b255fdf02da79b4915961440cc9d7371d360044353a" and cache["workflow_run"]["head_sha"]==BASE,"fixed cache")
 leaf=get("candidate.olean");need(len(leaf)>0,"leaf")
 return {"declarations":ds,"axioms":a,"theorems":m["theorems"],"dependencies":deps,"source_sha256":sha(src),"patch_sha256":sha(patch),"leaf_sha256":sha(leaf),"leaf_bytes":len(leaf),"mcp_seconds":m["seconds"],"direct_seconds":d["seconds"]}
def main(mode,root,harness,inp,out):
 need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE,"fixed canonical")
 need(git(harness,"merge-base",R4,"HEAD")==R4,"fixed harness ancestry")
 # The validated R4 execution scripts remain byte-identical.
 for n in ("qi_v682_root_charge_r2_input_audit.py","qi_v682_root_charge_r3_transport_audit.py","qi_v682_root_charge_r4_history_audit.py","qi_v682_root_charge_r4_apply.py","qi_v682_root_charge_sandbox_r2.py"):
  p="scripts/"+n
  need(git(harness,"rev-parse",R4+":"+p)==git(harness,"hash-object",p),"unchanged evaluator "+n)
 r=rd(inp/"r4-run.json");j=rd(inp/"r4-job.json");art=rd(inp/"r4-artifact.json");cur=rd(inp/"independent-jobs.json")
 need(r["id"]==49178139275 and r["head_sha"]==R4 and r["status"]=="completed" and r["conclusion"]=="success","Sandbox run")
 need(j["id"]==151284356629 and j["run_id"]==r["id"] and j["head_sha"]==R4 and j["runner_id"]==1000449532 and j["conclusion"]=="success" and all(x["conclusion"]=="success" for x in j["steps"]),"Sandbox job")
 own=[x for x in cur["jobs"] if x["name"]=="independent"]
 need(len(own)==1,"current independent job")
 own=own[0]
 need(own["run_id"]==int(os.environ["GITHUB_RUN_ID"])!=r["id"] and own["head_sha"]==git(harness,"rev-parse","HEAD") and own["id"]!=j["id"] and own["runner_id"]>0 and own["runner_id"]!=j["runner_id"] and own["runner_name"]!=j["runner_name"] and own["started_at"]>=j["completed_at"],"separate runner")
 p=inp/"r4.zip"
 need(art["id"]==16703560619 and art["workflow_run"]["id"]==r["id"] and art["workflow_run"]["head_sha"]==R4 and art["size_in_bytes"]==p.stat().st_size==170815 and art["digest"]=="sha256:"+ZIP and not art["expired"] and sha(p.read_bytes())==ZIP,"fixed Sandbox ZIP")
 with zipfile.ZipFile(p) as z:
  need(len(z.namelist())==len(set(z.namelist()))==37 and z.testzip() is None,"Sandbox CRC")
  mm={n:sha(z.read(n)) for n in z.namelist()}
  need(dig(mm)=="59367d307162cc32363a241ffd05423105223985d9cb57f9ac24aa096aa92e97","all Sandbox members")
  need(sha(z.read("sandbox-receipt.json"))=="24d020454d3b2d1cbadabc3f686d06b53bde4dcb29f85a336bcff4a4e0dd1bcd","Sandbox receipt bytes")
  old=verify_outputs(z.read)
  need(dig(old["axioms"])=="9c234f75167a60902d60ef5898fb5d0e7f0a0dce9e775b75ef34720d2429e8b6" and old["leaf_bytes"]==413608 and old["leaf_sha256"]=="d20eac6f807d1c898d86b5cda3615a73ca294c8bf4ee27152eb238c24bf76d75","fixed leaf and axes")
  need(z.read("candidate.patch")== (out/"candidate.patch").read_bytes() and z.read("candidate-source.lean")== (out/"candidate-source.lean").read_bytes(),"retained R1 and R4 candidate")
  binding={"source_head":BASE,"source_tree":TREE,"sandbox_run":r["id"],"sandbox_job":j["id"],"sandbox_runner_id":j["runner_id"],"sandbox_artifact":art["id"],"sandbox_archive_sha256":ZIP,"sandbox_member_map_digest":dig(mm),"sandbox_members":len(mm),"independent_run":own["run_id"],"independent_job":own["id"],"independent_runner_id":own["runner_id"],"independent_head":own["head_sha"],"distinct_runner":True,"candidate_digest":CAND,"proof_authority":False}
  if mode=="pre":
   save(out/"independent-input-receipt.json",dict(binding,status="EXACT_SANDBOX_INPUT_RETAINED",prior_leaf_used_for_compilation=False))
   return
  need(mode=="post","mode")
  prev=rd(out/"independent-input-receipt.json")
  need(all(prev[k]==v for k,v in binding.items()),"same independent pre/post binding")
  new=verify_outputs(lambda n:(out/n).read_bytes())
  compared=("declarations","axioms","theorems","dependencies","source_sha256","patch_sha256")
  need(all(old[k]==new[k] for k in compared),"independent exact agreement")
  # All semantic source and axiom evidence must agree. Olean byte identity is
  # reported but is not substituted for proof or required across runners.
  need((root/"formal/Kuu/F112/PolygonNativeC60RootLocalContextChargeV6_82.lean").read_bytes()==z.read("candidate-source.lean"),"actual independent source")
  result=dict(binding,status="INDEPENDENT_SUCCESS",exact_comparison_fields=list(compared),declaration_count=len(new["declarations"]),theorem_count=len(new["theorems"]),axioms=new["axioms"],axiom_digest=dig(new["axioms"]),independent_leaf_bytes=new["leaf_bytes"],independent_leaf_sha256=new["leaf_sha256"],sandbox_leaf_sha256=old["leaf_sha256"],optional_olean_byte_identity=new["leaf_sha256"]==old["leaf_sha256"],mcp_seconds=new["mcp_seconds"],direct_seconds=new["direct_seconds"],prior_leaf_used_for_compilation=False,independent_ci=True,merge_authority=False,formal_merge_performed=False,supplemental_declaration_review_complete=False)
  result["receipt_digest"]=dig(result)
  save(out/"independent-receipt.json",result)
  print("QI_V682_R4_INDEPENDENT_SUCCESS",result["receipt_digest"],flush=True)
if __name__=="__main__":
 mode=sys.argv[1];root,harness,inp,out=map(lambda p:Path(p).resolve(),sys.argv[2:6])
 try:main(mode,root,harness,inp,out)
 except Exception as e:
  save(out/("independent-"+mode+"-failure.json"),{"status":"HOLD","obstruction":repr(e),"proof_authority":False});raise

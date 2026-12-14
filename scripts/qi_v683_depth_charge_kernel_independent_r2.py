#!/usr/bin/env python3
"""Separate-runner replay of 68 selected observations; exact raw comparison.
Stream large compiler logs. No mathematical admission, novelty or packet authority."""
import hashlib,json,os,re,subprocess,sys,zipfile
from pathlib import Path
BASE="d6ce707c07ccf580c707a6ee61e4d4de82386a1d"
TREE="45d894f3884a0d18a457765c053859018ec0a15f"
HEAD="828cb555d77aa58e9d8828095478f893ca312244"
ZIP="31cd7d7ee66060aeac9a94d03ac871cabf05349c1c5103d2aef4895ce7b84aec"
MAP="b74308339fdfbe014e0ecd2aecd8813c7c3843671194162d3deb8e298607c711"
RECEIPT="2c96771ae8ab6ae37cc68ad0c32ca3c5bae778be7b1e3d150a17837d4c0d5398"
DIRECT="bd5ce0e68bf297eb73949a40e844419b2f686a8a8f7384337955756c16b36a0f"
MCP="bab24a6655137829503cbaee911ba26464769cd8fed4f97f308a5f4e3c29f860"
NO={k:False for k in ("candidate_generated","external_model_called","research_admission_granted","mathematical_review_complete","proof_authority","novelty_certified","merge_authority","execution_authority","full_transitive_proof_dependencies_verified","current_packet_constructed")}
def need(c,s):
 if not c:raise RuntimeError("HOLD: "+s)
def sha(b):return hashlib.sha256(b).hexdigest()
def dig(o):return sha(json.dumps(o,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode())
def read(p):return json.loads(p.read_bytes())
def save(p,o):
 with p.open("x",encoding="utf-8") as f:json.dump(o,f,sort_keys=True,ensure_ascii=False,indent=2);f.write("\n")
def git(p,*args):return subprocess.check_output(["git","-C",str(p),*args],text=True).strip()
def zh(z,n):
 with z.open(n) as f:return hashlib.file_digest(f,"sha256").hexdigest()
def fh(p):
 with p.open("rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
def structured(raw):
 r=raw["result"];need(r["isError"] is False,"MCP isError")
 x=r["structuredContent"]
 if set(x)=={"result"}:x=x["result"]
 need([json.loads(q["text"]) for q in r["content"] if q["type"]=="text"]==[x],"MCP text/structured agreement")
 return x
def verify(z):
 J=lambda n:json.loads(z.read(n))
 r=J("reobservation-receipt.json")
 need(r["receipt_digest"]==RECEIPT==dig({k:v for k,v in r.items() if k!="receipt_digest"}),"R2 receipt digest")
 need(r["status"]=="CURRENT_SCOPE_REOBSERVATION_SANDBOX_SUCCESS" and r["source_head"]==BASE and r["source_tree"]==TREE and r["selected_count"]==r["direct_count"]==r["real_mcp_count"]==68 and r["historical_reobserved"]==52 and r["v682_new_theorems"]==9 and r["additional_prerequisites"]==7 and r["old_raw_log_exact_count"]==21 and not r["normalized_hashes_used"] and not r["old_packet_relabelled"] and not r["independent_ci"] and all(r[k] is False for k in NO),"R2 scope")
 d=J("direct-observations-compact.json");m=J("mcp-observations.json");s=J("selection.json")
 need(dig(d)==DIRECT==r["direct_digest"] and dig(m)==MCP==r["mcp_digest"],"R2 observation digests")
 by={x["name"]:x for x in d};mb={x["name"]:x for x in m}
 need(len(by)==len(mb)==len(s)==68 and set(by)==set(mb)=={x["name"] for x in s},"68 exact declarations")
 groups=list(dict.fromkeys(x["path"] for x in s));need(len(groups)==26,"26 source groups")
 for i,p in enumerate(groups):
  ss=[x for x in s if x["path"]==p];a=J(f"direct-group-{i}.json")
  need({x["name"] for x in a}=={x["name"] for x in ss} and all(x==by[x["name"]] for x in a),"direct group "+str(i))
  logh=zh(z,f"direct-{i}.log")
  need(all(by[x["name"]]["compiler_log_sha256"]==logh for x in ss),"raw direct log "+str(i))
  dg=structured(J(f"mcp-diagnostics-{i}.json"))
  need(dg["success"] and dg["partial"] is False and dg["timed_out"] is False and dg["failed_dependencies"]==[] and all(x["severity"] not in ("error","warning") for x in dg["items"]),"MCP diagnostics "+str(i))
  for j,x in enumerate(ss):
   n=x["name"];v=structured(J(f"mcp-verify-{i}-{j}.json"));h=structured(J(f"mcp-hover-{i}-{j}.json"))
   ax=sorted(q if isinstance(q,str) else q["name"] for q in v["axioms"])
   need(ax==by[n]["axioms"]==mb[n]["axioms"] and set(ax)<={"Classical.choice","Quot.sound","propext"} and v["warnings"]==[] and h["info"]==mb[n]["hover_type_and_docs"] and all(q["severity"] not in ("error","warning") for q in h["diagnostics"]) and mb[n]["source_blob"]==by[n]["blob"] and mb[n]["type_expr_sha256_from_direct"]==by[n]["type_expr_sha256"],"raw MCP "+n)
 a=J("dependency-recovery-r2.json")
 need(a["restored_count"]==75 and a["capsules_audited"]==74 and a["leaf_audited"] and a["overwrites"]==a["rebuilds_invoked"]==0,"historical recovery")
 need(z.read("certified-inputs-after-recovery.json")==z.read("certified-inputs-after-observation.json") and z.read("certified-additional-inputs-before.json")==z.read("certified-additional-inputs-after.json") and z.read("selected-inputs-before.json")==z.read("selected-inputs-after.json"),"historical and selected input stability")
 q=J("r1-failure-reassessment.json");need(q["exact_replayed_members"]==133 and len(q["exact_member_sha256"])==133,"R1 replay inventory")
 return r
def main(mode,root,harness,inp,out):
 need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE and not git(root,"status","--porcelain","--untracked-files=no"),"fixed canonical root")
 need(git(harness,"merge-base",HEAD,"HEAD")==HEAD,"R2 ancestry")
 for n in ("qi_v683_depth_charge_kernel_reobserve_r2.py","qi_v683_depth_charge_recovery_r2.py"):
  p="scripts/"+n;need(git(harness,"rev-parse",HEAD+":"+p)==git(harness,"hash-object",p),"unchanged real evaluator "+n)
 r=read(inp/"r2-run.json");j=read(inp/"r2-job.json");a=read(inp/"r2-artifact.json");cur=read(inp/"independent-jobs.json")
 need(r["id"]==49186989819 and r["head_sha"]==HEAD and r["status"]=="completed" and r["conclusion"]=="success","R2 run")
 need(j["id"]==151312895037 and j["head_sha"]==HEAD and j["run_id"]==r["id"] and j["runner_id"]==1000449573 and j["conclusion"]=="success" and all(x["conclusion"]=="success" for x in j["steps"]),"R2 job")
 own=[x for x in cur["jobs"] if x["name"]=="independent"];need(len(own)==1,"independent job");own=own[0]
 need(own["run_id"]==int(os.environ["GITHUB_RUN_ID"])!=r["id"] and own["head_sha"]==git(harness,"rev-parse","HEAD") and own["id"]!=j["id"] and own["runner_id"]>0 and own["runner_id"]!=j["runner_id"] and own["runner_name"]!=j["runner_name"] and own["started_at"]>=j["completed_at"],"actual separate runner")
 p=inp/"r2.zip"
 need(a["id"]==16708145964 and a["workflow_run"]["id"]==r["id"] and a["workflow_run"]["head_sha"]==HEAD and a["size_in_bytes"]==p.stat().st_size==38477831 and a["digest"]=="sha256:"+ZIP and not a["expired"] and fh(p)==ZIP,"fixed downloaded R2 ZIP")
 binding={"source_head":BASE,"source_tree":TREE,"sandbox_run":r["id"],"sandbox_job":j["id"],"sandbox_runner_id":j["runner_id"],"sandbox_artifact":a["id"],"sandbox_zip_sha256":ZIP,"sandbox_member_map_digest":MAP,"sandbox_receipt_digest":RECEIPT,"independent_run":own["run_id"],"independent_job":own["id"],"independent_runner_id":own["runner_id"],"independent_head":own["head_sha"],"distinct_actual_runner":True,**NO}
 with zipfile.ZipFile(p) as z:
  names=z.namelist();need(len(names)==len(set(names))==426,"R2 ZIP inventory")
  if mode=="pre":
   need(z.testzip() is None,"R2 ZIP CRC");mm={n:zh(z,n) for n in names};need(dig(mm)==MAP,"R2 all member hashes")
   verify(z);save(out/"independent-parent-audit.json",dict(binding,status="EXACT_R2_PARENT_AUDITED",crc_members=426,member_sha256=mm))
   return
  need(mode=="post","mode")
  prev=read(out/"independent-parent-audit.json");need(all(prev[k]==v for k,v in binding.items()),"same independent pre/post binding")
  mm=prev["member_sha256"];need(set(mm)==set(names) and dig(mm)==MAP,"fixed parent map")
  fresh=read(out/"reobservation-receipt.json")
  need(fresh["receipt_digest"]==RECEIPT==dig({k:v for k,v in fresh.items() if k!="receipt_digest"}),"actual independent receipt equality")
  selected=[n for n in names if n.startswith(("direct-","mcp-","LocalRecall_","ImportedRecall_","review-sources/"))]
  need(len(selected)==387,"raw/source replay member inventory")
  stable=["reobservation-receipt.json","selection.json","observation.json","source-inventory.json","declaration-worklist.json","research-recall-summary.json","subject-receipt.json","literal-receipt.json","parent-observations.json","canonical-direct-options.json","old-raw-log-comparison.json","certified-inputs-after-recovery.json","certified-inputs-after-observation.json","certified-additional-inputs-before.json","certified-additional-inputs-after.json","selected-inputs-before.json","selected-inputs-after.json","locked-dependencies.json"]+[f"library-{i}.json" for i in range(6)]
  matched={};diff=[]
  for n in sorted(set(selected+stable)):
   f=out/n;need(f.is_file(),"missing independent member "+n)
   actual=fh(f)
   if actual!=mm[n]:diff.append({"member":n,"expected_sha256":mm[n],"actual_sha256":actual})
   else:matched[n]=actual
  save(out/"independent-exact-comparison.json",{"matches":matched,"mismatches":diff,"required_count":len(set(selected+stable)),"normalization_used":False})
  need(not diff,"exact replay member mismatch")
  rec=read(out/"dependency-recovery-r2.json");need(rec["overwrites"]==rec["rebuilds_invoked"]==0 and rec["capsules_audited"]==74 and rec["leaf_audited"],"independent recovery safety")
  rea=read(out/"r1-failure-reassessment.json");need(rea["exact_replayed_members"]==133,"independent R1 failure replay")
  result=dict(binding,status="CURRENT_SCOPE_REOBSERVATION_INDEPENDENT_SUCCESS",selected_count=68,historical_reobserved=52,v682_new_theorems=9,additional_prerequisites=7,raw_direct_groups=26,raw_mcp_theorems=68,raw_source_replay_members=len(selected),exact_member_count=len(matched),exact_member_map_digest=dig(matched),direct_digest=DIRECT,mcp_digest=MCP,raw_type_hashes_equal=True,normalization_used=False,old_packet_relabelled=False,historical_input_map_stable=True,independent_ci=True)
  result["receipt_digest"]=dig(result);save(out/"independent-receipt.json",result);print("QI_V683_INDEPENDENT",result["receipt_digest"],flush=True)
if __name__=="__main__":
 mode=sys.argv[1];root,harness,inp,out=map(lambda p:Path(p).resolve(),sys.argv[2:6])
 try:main(mode,root,harness,inp,out)
 except Exception as e:save(out/("independent-"+mode+"-failure.json"),{"status":"HOLD","obstruction":repr(e),**NO});raise

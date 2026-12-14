#!/usr/bin/env python3
"""Separate-runner replay of 76 selected observations; exact raw comparison.
Stream large compiler logs. No mathematical admission, novelty or packet authority."""
import hashlib,json,os,re,subprocess,sys,zipfile
from pathlib import Path
BASE="699921d822f298cb7c7b6a7925963d4df2da4d04"
TREE="0f5fb44102f6ed4df85e562731b8658907be680a"
HEAD="85eaec6779cd5b334751b1f7d4115342008b2caa"
ZIP="d578f3fd0b51b93b43577a58968079b9af942866e23c058cfa96610945c8c963"
MAP="2259a925fc551134848571b95b328f93d97c55f8b39acd4709b227790c698f0e"
RECEIPT="a36a9cc104374fae5e2859d35c5190219abffb055fbb617a820d5c18193c3755"
DIRECT="d25a8252a1475b0246d1930eb6bd3180513fd9f08bf55a31c25d635382111472"
MCP="112372c2de9e3f6be3a28a2dfe079192e9957a041cd3fb9555c680393d9d79d3"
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
 need(r["status"]=="CURRENT_SCOPE_REOBSERVATION_SANDBOX_SUCCESS" and r["source_head"]==BASE and r["source_tree"]==TREE and r["selected_count"]==r["direct_count"]==r["real_mcp_count"]==76 and r["historical_reobserved"]==68 and r["v683_new_theorems"]==8 and r["additional_prerequisites"]==0 and r["old_raw_log_exact_count"]==26 and not r["normalized_hashes_used"] and not r["old_packet_relabelled"] and not r["independent_ci"] and all(r[k] is False for k in NO),"R2 scope")
 d=J("direct-observations-compact.json");m=J("mcp-observations.json");s=J("selection.json")
 need(dig(d)==DIRECT==r["direct_digest"] and dig(m)==MCP==r["mcp_digest"],"R2 observation digests")
 by={x["name"]:x for x in d};mb={x["name"]:x for x in m}
 need(len(by)==len(mb)==len(s)==76 and set(by)==set(mb)=={x["name"] for x in s},"76 exact declarations")
 groups=list(dict.fromkeys(x["path"] for x in s));need(len(groups)==27,"27 source groups")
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
 q=J("r1-repair-audit.json");need(q["status"]=="R1_FAILURE_REOBSERVED_EXACT_LABEL_ONLY_REPAIR" and q["historical_status"]=="QI_V683_R3_INDEPENDENT_GREEN" and q["old_lean_observations"]==0 and q["other_conditions_changed"] is False and q["r1_member_map_digest"]=="0d0f1b54d1c1453028a5d361f464931b484f343df58ef2dea8230ab72dcb8522","R1 repair inventory")
 old=J("old-raw-log-comparison.json");need(len(old)==26 and all(x["exact_raw_log_match"] and x["historical_source_probe_exact"] for x in old),"26 prior raw groups")
 inv=J("source-inventory.json");need(len(inv)==116 and dig(inv)==r["source_inventory_digest"],"source inventory")
 for x in inv:
  b=z.read("review-sources/"+x["path"]);need(sha(b)==x["sha256"] and hashlib.sha1(b"blob "+str(len(b)).encode()+b"\x00"+b).hexdigest()==x["blob"],"source bytes "+x["path"])
 return r
def main(mode,root,harness,inp,out):
 need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE and not git(root,"status","--porcelain","--untracked-files=no"),"fixed canonical root")
 need(git(harness,"rev-parse","HEAD^")==HEAD,"exact direct R2 parent")
 for n in ("qi_v684_directional_charge_kernel_reobserve_r2.py","qi_v683_depth_charge_recovery_r2.py","qi_v684_directional_charge_r2_failure_audit.py","qi_v684_directional_charge_kernel_reobserve_r1.py"):
  p="scripts/"+n;need(git(harness,"rev-parse",HEAD+":"+p)==git(harness,"hash-object",p),"unchanged real evaluator "+n)
 r=read(inp/"r2-run.json");j=read(inp/"r2-job.json");a=read(inp/"r2-artifact.json");cur=read(inp/"independent-jobs.json")
 need(r["id"]==49234267183 and r["head_sha"]==HEAD and r["status"]=="completed" and r["conclusion"]=="success","R2 run")
 need(j["id"]==151465262619 and j["head_sha"]==HEAD and j["run_id"]==r["id"] and j["runner_id"]==1000449638 and j["conclusion"]=="success" and all(x["conclusion"]=="success" for x in j["steps"]),"R2 job")
 own=[x for x in cur["jobs"] if x["name"]=="independent"];need(len(own)==1,"independent job");own=own[0]
 need(own["runner_name"] and j["runner_name"] and own["run_id"]==int(os.environ["GITHUB_RUN_ID"])!=r["id"] and own["head_sha"]==git(harness,"rev-parse","HEAD") and own["id"]!=j["id"] and own["runner_id"]>0 and own["runner_id"]!=j["runner_id"] and own["runner_name"]!=j["runner_name"] and own["started_at"]>=j["completed_at"],"actual separate runner")
 p=inp/"r2.zip"
 need(a["id"]==16727459036 and a["workflow_run"]["id"]==r["id"] and a["workflow_run"]["head_sha"]==HEAD and a["size_in_bytes"]==p.stat().st_size==38544336 and a["digest"]=="sha256:"+ZIP and not a["expired"] and fh(p)==ZIP,"fixed downloaded R2 ZIP")
 binding={"source_head":BASE,"source_tree":TREE,"sandbox_run":r["id"],"sandbox_job":j["id"],"sandbox_runner_id":j["runner_id"],"sandbox_artifact":a["id"],"sandbox_zip_sha256":ZIP,"sandbox_member_map_digest":MAP,"sandbox_receipt_digest":RECEIPT,"independent_run":own["run_id"],"independent_job":own["id"],"independent_runner_id":own["runner_id"],"independent_head":own["head_sha"],"distinct_actual_runner":True,**NO}
 with zipfile.ZipFile(p) as z:
  names=z.namelist();need(len(names)==len(set(names))==455,"R2 ZIP inventory")
  if mode=="pre":
   need(z.testzip() is None,"R2 ZIP CRC");mm={n:zh(z,n) for n in names};need(dig(mm)==MAP,"R2 all member hashes")
   verify(z);save(out/"independent-parent-audit.json",dict(binding,status="EXACT_R2_PARENT_AUDITED",crc_members=455,member_sha256=mm))
   return
  need(mode=="post","mode")
  prev=read(out/"independent-parent-audit.json");need(all(prev[k]==v for k,v in binding.items()),"same independent pre/post binding")
  mm=prev["member_sha256"];need(set(mm)==set(names) and dig(mm)==MAP,"fixed parent map")
  fresh=read(out/"reobservation-receipt.json")
  need(fresh["receipt_digest"]==RECEIPT==dig({k:v for k,v in fresh.items() if k!="receipt_digest"}),"actual independent receipt equality")
  selected=[n for n in names if n.startswith(("direct-","mcp-","LocalRecall_","ImportedRecall_","review-sources/"))]
  need(len(selected)==406,"raw/source replay member inventory")
  stable=["reobservation-receipt.json","selection.json","observation.json","source-inventory.json","declaration-worklist.json","research-recall-summary.json","subject-receipt.json","literal-receipt.json","parent-observations.json","canonical-direct-options.json","old-raw-log-comparison.json","certified-inputs-after-recovery.json","certified-inputs-after-observation.json","certified-additional-inputs-before.json","certified-additional-inputs-after.json","selected-inputs-before.json","selected-inputs-after.json","locked-dependencies.json"]+[f"library-{i}.json" for i in range(12)]+["r1-repair-audit.json","r1-byte-audit.json","r1-failure.json","main-ref-after.json"]
  need(len(set(selected+stable))==440,"440 exact comparison members")
  matched={};diff=[]
  for n in sorted(set(selected+stable)):
   f=out/n;need(f.is_file(),"missing independent member "+n)
   actual=fh(f)
   if actual!=mm[n]:diff.append({"member":n,"expected_sha256":mm[n],"actual_sha256":actual})
   else:matched[n]=actual
  save(out/"independent-exact-comparison.json",{"matches":matched,"mismatches":diff,"required_count":len(set(selected+stable)),"normalization_used":False})
  need(not diff,"exact replay member mismatch")
  rec=read(out/"dependency-recovery-r2.json");need(rec["restored_count"]==75 and rec["overwrites"]==rec["rebuilds_invoked"]==0 and rec["capsules_audited"]==74 and rec["leaf_audited"],"independent recovery safety")
  rea=read(out/"r1-repair-audit.json");need(rea["status"]=="R1_FAILURE_REOBSERVED_EXACT_LABEL_ONLY_REPAIR" and rea["other_conditions_changed"] is False,"independent R1 failure replay")
  result=dict(binding,status="CURRENT_SCOPE_REOBSERVATION_INDEPENDENT_SUCCESS",selected_count=76,historical_reobserved=68,v683_new_theorems=8,additional_prerequisites=0,raw_direct_groups=27,raw_mcp_theorems=76,old_raw_log_exact_count=26,raw_source_replay_members=len(selected),exact_member_count=len(matched),exact_member_map_digest=dig(matched),direct_digest=DIRECT,mcp_digest=MCP,raw_type_hashes_equal=True,normalization_used=False,old_packet_relabelled=False,historical_input_map_stable=True,independent_ci=True)
  result["receipt_digest"]=dig(result);save(out/"independent-receipt.json",result);print("QI_V684_INDEPENDENT",result["receipt_digest"],flush=True)
if __name__=="__main__":
 mode=sys.argv[1];root,harness,inp,out=map(lambda p:Path(p).resolve(),sys.argv[2:6])
 try:main(mode,root,harness,inp,out)
 except Exception as e:save(out/("independent-"+mode+"-failure.json"),{"status":"HOLD","obstruction":repr(e),**NO});raise

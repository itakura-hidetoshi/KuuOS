#!/usr/bin/env python3
"""Separate-runner replay of 90 selected observations on the prepared native Lake leaf; exact raw comparison.
Stream large compiler logs. No mathematical admission, novelty or packet authority."""
import hashlib,json,os,re,subprocess,sys,zipfile
from pathlib import Path
BASE="2e2c66b6c31128f6a2e9d1270bd50645545c120a"
TREE="fa7121b00e960cc65cb8240ebe30a23e985cde9b"
HEAD="7406218bd5438f25445cb099754282b5cb86183f"
ZIP="555cc6fa4b2eae71f2e789a7033738571b42b52569c1e6373ee8bd96596e41da"
MAP="07421079e05993ddc1fa2371aea7eb481db40263d29ece9f2503593fd94fa316"
RECEIPT="8d91754de607eb3bc7dfd6497ff5fac497cc06de0e917c18bbe7ca6d3728e5ae"
DIRECT="efe00c5893e828eef97140aea7683f62788215cb96cf82c2e225571301a2652c"
MCP="2a6a1fbedac93d2f1fb111ea5d4983342ba7bfdbd5b34c1d2edb782511e58c9f"
STABLE="833947541a8b5d2fc86ff7f381ee17b7c1374a9e51ab2ec3076760894c5242cf"
NATIVE="b155be0ed1acb35def4cdc986f6b1d8e3dd738976aa27039478f52a990b9a6ab"
SOURCE="1fbd3bb86263a65aab4f295689cc1bebff99867e848851aadd2c2f99321af7cf"
EXCLUDED={"acquisition-start.json","cache-artifact.json","cache-restore.log","cache-run.json","certified-input-differences-before.json","certified-inputs-before-recovery.json","dependency-recovery-r2.json","lean-version.log","mcp-init.json","native-leaf-preflight-mcp-init.json","no-recompute-import.log"}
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
 need(r["receipt_digest"]==RECEIPT==dig({k:v for k,v in r.items() if k!="receipt_digest"}),"R3 receipt digest")
 need(r["status"]=="CURRENT_SCOPE_REOBSERVATION_SANDBOX_SUCCESS" and r["source_head"]==BASE and r["source_tree"]==TREE and r["selected_count"]==r["direct_count"]==r["real_mcp_count"]==90 and r["historical_reobserved"]==76 and r["v685_new_theorems"]==14 and r["additional_prerequisites"]==0 and r["old_raw_log_exact_count"]==27 and not r["normalized_hashes_used"] and not r["old_packet_relabelled"] and not r["independent_ci"] and all(r[k] is False for k in NO),"R3 scope")
 d=J("direct-observations-compact.json");m=J("mcp-observations.json");s=J("selection.json")
 need(dig(d)==DIRECT==r["direct_digest"] and dig(m)==MCP==r["mcp_digest"],"R3 observation digests")
 by={x["name"]:x for x in d};mb={x["name"]:x for x in m}
 need(len(by)==len(mb)==len(s)==90 and set(by)==set(mb)=={x["name"] for x in s},"90 exact declarations")
 groups=list(dict.fromkeys(x["path"] for x in s));need(len(groups)==28,"28 source groups")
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
 need(all(r[k] is True for k in ("native_leaf_prepared_before_observation","native_leaf_equal_to_r2_observation","r1_failure_reobserved","r2_failure_reobserved","staged_input_checkpoints","selected_module_inputs_stable","historical_input_map_stable","whole_source_catalog_stable")) and not r["existing_leaf_overwritten"] and not r["standalone_leaf_installed"] and r["native_leaf_sha256"]==NATIVE and r["r1_direct_observations_equal"]==r["r1_mcp_observations_equal"]==90 and r["r1_raw_direct_equal_count"]==28,"native leaf and exact failure replay receipt")
 q=J("r1-failure-reassessment.json");need(q["status"]=="R1_ACTUAL_FAILURE_REOBSERVED" and q["crc_members"]==379 and q["member_map_digest"]=="e5f2fdc23f485e1cfe33600a2c0d7542adeb09e437004c2e552d5945d1803c9d","R1 exact failure")
 q=J("r2-failure-reassessment.json");need(q["status"]=="R2_EXACT_LEAF_CHANGE_REOBSERVED" and q["crc_members"]==445 and q["leaf_after"]==NATIVE and q["source_unchanged"] and q["other_selected_inputs_unchanged"]==27 and q["member_map_digest"]=="7ab294d95c0c7d5341949753be8050376e8ffc05ecae38c4489f806837398f89","R2 exact failure")
 q=J("native-leaf-preflight-after.json");need(q["created_absent_leaf"] and not q["existing_leaf_overwritten"] and not q["standalone_leaf_installed"] and q["native_leaf_sha256"]==NATIVE and q["source_sha256"]==SOURCE and q["native_leaf_bytes"]==886864 and q["equal_to_r2_observed_leaf"] and q["historical_selected_equal"] and q["historical_additional_equal"] and not q["historical_differences"] and q["catalog_equal"] and q["tracked_status"]=="" and zh(z,"native-v685-canonical-leaf.olean")==NATIVE,"native preparation")
 checks=[J(n) for n in z.namelist() if n.startswith("input-checkpoint-")]
 need(len(checks)==104 and all(x["selected_inputs_equal"] and not x["selected_differences"] and x["tracked_clean"] and (not x["catalog_checked"] or x["catalog_equal"]) and (not x["historical_inputs_checked"] or x["historical_inputs_equal"]) for x in checks),"104 staged stability checkpoints")
 old=J("old-raw-log-comparison.json");need(len(old)==27 and all(x["exact_raw_log_match"] and x["historical_source_probe_exact"] for x in old),"27 prior raw groups")
 for n in ("mcp-init.json","native-leaf-preflight-mcp-init.json"):
  need(J(n)["result"]["serverInfo"]["version"]=="0.30.0","actual MCP initialization pin")
 inv=J("source-inventory.json");need(len(inv)==28 and dig(inv)==r["source_inventory_digest"],"source inventory")
 for x in inv:
  b=z.read("review-sources/"+x["path"]);need(sha(b)==x["sha256"] and hashlib.sha1(b"blob "+str(len(b)).encode()+b"\x00"+b).hexdigest()==x["blob"],"source bytes "+x["path"])
 return r
def main(mode,root,harness,inp,out):
 need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE and not git(root,"status","--porcelain","--untracked-files=no"),"fixed canonical root")
 need(git(harness,"rev-parse","HEAD^")==HEAD,"exact direct R3 parent")
 for n,b in (("qi_v686_higher_incidence_kernel_reobserve_r3.py","f72f7a85541190d2a02a2895439212d836f81023"),("qi_v683_depth_charge_recovery_r2.py","c23a3e9184f2800e0e1669f2807abff693d89f7a")):
  p="scripts/"+n;need(git(harness,"rev-parse",HEAD+":"+p)==git(harness,"hash-object",p)==b,"unchanged real evaluator "+n)
 r=read(inp/"r3-run.json");j=read(inp/"r3-job.json");a=read(inp/"r3-artifact.json");cur=read(inp/"independent-jobs.json")
 need(r["id"]==49297420724 and r["head_sha"]==HEAD and r["status"]=="completed" and r["conclusion"]=="success","R3 run")
 need(j["id"]==151680432738 and j["head_sha"]==HEAD and j["run_id"]==r["id"] and j["runner_id"]==1000449750 and j["conclusion"]=="success" and all(x["conclusion"]=="success" for x in j["steps"]),"R3 job")
 own=[x for x in cur["jobs"] if x["name"]=="independent"];need(len(own)==1,"independent job");own=own[0]
 need(own["runner_name"] and j["runner_name"] and own["run_id"]==int(os.environ["GITHUB_RUN_ID"])!=r["id"] and own["head_sha"]==git(harness,"rev-parse","HEAD") and own["id"]!=j["id"] and own["runner_id"]>0 and own["runner_id"]!=j["runner_id"] and own["runner_name"]!=j["runner_name"] and own["started_at"]>=j["completed_at"],"actual separate runner")
 p=inp/"r3.zip"
 need(a["id"]==16762845087 and a["workflow_run"]["id"]==r["id"] and a["workflow_run"]["head_sha"]==HEAD and a["size_in_bytes"]==p.stat().st_size==63332294 and a["digest"]=="sha256:"+ZIP and not a["expired"] and fh(p)==ZIP,"fixed downloaded R3 ZIP")
 binding={"source_head":BASE,"source_tree":TREE,"sandbox_run":r["id"],"sandbox_job":j["id"],"sandbox_runner_id":j["runner_id"],"sandbox_artifact":a["id"],"sandbox_zip_sha256":ZIP,"sandbox_member_map_digest":MAP,"sandbox_receipt_digest":RECEIPT,"independent_run":own["run_id"],"independent_job":own["id"],"independent_runner_id":own["runner_id"],"independent_head":own["head_sha"],"distinct_actual_runner":True,**NO}
 with zipfile.ZipFile(p) as z:
  names=z.namelist();need(len(names)==len(set(names))==509,"R3 ZIP inventory")
  if mode=="pre":
   need(z.testzip() is None,"R3 ZIP CRC");mm={n:zh(z,n) for n in names};need(dig(mm)==MAP,"R2 all member hashes")
   verify(z);save(out/"independent-parent-audit.json",dict(binding,status="EXACT_R3_PARENT_AUDITED",crc_members=509,member_sha256=mm))
   return
  need(mode=="post","mode")
  prev=read(out/"independent-parent-audit.json");need(all(prev[k]==v for k,v in binding.items()),"same independent pre/post binding")
  mm=prev["member_sha256"];need(set(mm)==set(names) and dig(mm)==MAP,"fixed parent map")
  fresh=read(out/"reobservation-receipt.json")
  need(fresh["receipt_digest"]==RECEIPT==dig({k:v for k,v in fresh.items() if k!="receipt_digest"}),"actual independent receipt equality")
  selected=set(names)-EXCLUDED
  need(EXCLUDED<=set(names) and len(selected)==498 and dig({n:mm[n] for n in selected})==STABLE,"fixed 498 exact comparison members")
  matched={};diff=[]
  for n in sorted(selected):
   f=out/n
   if not f.is_file() or f.is_symlink():
    diff.append({"member":n,"expected_sha256":mm[n],"actual_sha256":None});continue
   actual=fh(f)
   if actual!=mm[n]:diff.append({"member":n,"expected_sha256":mm[n],"actual_sha256":actual})
   else:matched[n]=actual
  save(out/"independent-exact-comparison.json",{"matches":matched,"mismatches":diff,"required_count":498,"excluded_runtime_members":sorted(EXCLUDED),"normalization_used":False})
  need(not diff and len(matched)==498 and dig(matched)==STABLE,"exact replay member mismatch")
  rec=read(out/"dependency-recovery-r2.json");need(rec["restored_count"]==75 and rec["overwrites"]==rec["rebuilds_invoked"]==0 and rec["capsules_audited"]==74 and rec["leaf_audited"],"independent recovery safety")
  need(read(out/"r1-failure-reassessment.json")["status"]=="R1_ACTUAL_FAILURE_REOBSERVED" and read(out/"r2-failure-reassessment.json")["status"]=="R2_EXACT_LEAF_CHANGE_REOBSERVED","both actual historical failures")
  for n in ("mcp-init.json","native-leaf-preflight-mcp-init.json"):
   need(read(out/n)["result"]["serverInfo"]["version"]=="0.30.0","fresh actual MCP initialization pin")
  need(fh(out/"native-v685-canonical-leaf.olean")==NATIVE,"independent native leaf exact")
  result=dict(binding,status="CURRENT_SCOPE_REOBSERVATION_INDEPENDENT_SUCCESS",selected_count=90,historical_reobserved=76,v685_new_theorems=14,additional_prerequisites=0,raw_direct_groups=28,raw_mcp_theorems=90,old_raw_log_exact_count=27,raw_source_replay_members=len([n for n in selected if n.startswith(("direct-","mcp-","LocalRecall_","ImportedRecall_","review-sources/"))]),exact_member_count=len(matched),exact_member_map_digest=dig(matched),direct_digest=DIRECT,mcp_digest=MCP,raw_type_hashes_equal=True,normalization_used=False,old_packet_relabelled=False,historical_input_map_stable=True,native_leaf_sha256=NATIVE,native_leaf_byte_equal=True,r1_r2_failure_reobserved=True,staged_input_checkpoints=104,independent_ci=True)
  result["receipt_digest"]=dig(result);save(out/"independent-receipt.json",result);print("QI_V686_INDEPENDENT",result["receipt_digest"],flush=True)
if __name__=="__main__":
 mode=sys.argv[1];root,harness,inp,out=map(lambda p:Path(p).resolve(),sys.argv[2:6])
 try:main(mode,root,harness,inp,out)
 except Exception as e:save(out/("independent-"+mode+"-failure.json"),{"status":"HOLD","obstruction":repr(e),**NO});raise

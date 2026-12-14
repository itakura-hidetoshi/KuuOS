#!/usr/bin/env python3
"""R2: exact absent-only certified dependency recovery and R1 evidence replay.
Preserve every historical source/type observation and never overwrite a compiled module.
"""
import hashlib,json,os,subprocess,sys,zipfile
from pathlib import Path
OLD="qi-v681-kernel-reobserve/"
CAP="qi-v679-candidate-independent-r2/"
V679="KUOS.Architecture.QiC60StrictKuuHigherInvertibilityClassificationV6_79"
R1="8eab383c2739de43f568c848f1381a9e7467ac97"
BASE="d6ce707c07ccf580c707a6ee61e4d4de82386a1d"
def need(x,s):
 if not x:raise RuntimeError("HOLD: "+s)
def sha(b):return hashlib.sha256(b).hexdigest()
def dig(x):return sha(json.dumps(x,ensure_ascii=False,sort_keys=True,separators=(",",":")).encode())
def read(p):return json.loads(p.read_bytes())
def save(p,x):
 with p.open("x",encoding="utf-8") as f:json.dump(x,f,ensure_ascii=False,sort_keys=True,indent=2);f.write("\n")
def archive(inp,label,rid,aid,size,digest,head,count,conclusion):
 r=read(inp/(label+"-run.json"));a=read(inp/(label+"-artifact.json"));p=inp/(label+".zip")
 need(r["id"]==rid and r["head_sha"]==head and r["status"]=="completed" and r["conclusion"]==conclusion,"run "+label)
 need(a["id"]==aid and a["workflow_run"]["id"]==rid and a["workflow_run"]["head_sha"]==head and a["size_in_bytes"]==size and a["digest"]=="sha256:"+digest and not a["expired"],"artifact "+label)
 with p.open("rb") as f:h=hashlib.file_digest(f,"sha256").hexdigest()
 need(p.stat().st_size==size and h==digest,"ZIP bytes "+label)
 z=zipfile.ZipFile(p);need(len(z.namelist())==len(set(z.namelist()))==count and z.testzip() is None,"CRC "+label);return z
def replay_failure(inp,out):
 with archive(inp,"r1-failure",49185297698,16706610138,608525,"fec876e30d5b6e3f9c7a7996814351f16654cd3882fb143e10f20c6f2128d9dc",R1,146,"failure") as z:
  mm={n:sha(z.read(n)) for n in z.namelist()}
  need(dig(mm)=="50131320ad6eea7cb161f181ebf8e95afc43135eab19fdb180ea93552f2497d7","R1 all members")
  fail=json.loads(z.read("failure.json"))
  need(fail["status"]=="HOLD" and fail["obstruction"]=="RuntimeError('HOLD: published module missing KUOS.Architecture.QiC60StrictKuuContextualObstructionTransportV6_77')" and not fail["candidate_generated"] and not fail["proof_authority"],"R1 exact failure")
  need(not any(n.startswith(("direct-","mcp-","LocalRecall_","ImportedRecall_")) for n in mm),"R1 never reached Lean observation")
  job=read(inp/"r1-job.json")
  need(job["id"]==151307434713 and job["run_id"]==49185297698 and job["head_sha"]==R1 and job["conclusion"]=="failure","R1 job")
  steps={s["name"]:s["conclusion"] for s in job["steps"]}
  need(steps["Exact source recall and actual 68-theorem Lean MCP reobservation"]=="failure" and steps["Require pinned dependencies and actual no-recompute import"]=="success" and steps["Preserve actual source retrieval, raw type and MCP observations or HOLD"]=="success","R1 stages")
  rawlog=(inp/"r1-job.log").read_bytes();need(b"HOLD: published module missing KUOS.Architecture.QiC60StrictKuuContextualObstructionTransportV6_77" in rawlog,"actual R1 job log")
  names=["observation.json","canonical-direct-options.json","declaration-worklist.json","selection.json","source-inventory.json","subject-receipt.json","literal-receipt.json","research-recall-summary.json","parent-observations.json"]+[f"library-{i}.json" for i in range(6)]+[n for n in mm if n.startswith("review-sources/")]
  need(len(names)==133 and dig({n:mm[n] for n in names})=="3845f1132bbaac9af12094284e34ecc406f6bce6ee58947f81fa1029435a741c","R1 replay inventory")
  for n in names:need((out/n).read_bytes()==z.read(n),"R1 exact source recall replay "+n)
  report={"status":"R1_EXACT_FAILURE_REOBSERVED","run":49185297698,"job":job["id"],"artifact":16706610138,"all_member_map_digest":dig(mm),"crc_members":146,"raw_job_log_sha256":sha(rawlog),"exact_replayed_members":len(names),"exact_member_sha256":{n:mm[n] for n in names},"actual_failure":fail["obstruction"],"no_lean_attempt_in_r1":True,"proof_authority":False}
  save(out/"r1-failure-reassessment.json",report)
def recover(root,inp,out,oldz):
 # Actual historical helper is loaded from the exact Git blob, not modified.
 sys.path.insert(0,str(inp/"fixed-helpers"))
 from qi_v657_r4_codeai_sandbox import snapshot,module_path
 with archive(inp,"v679-capsule",49079293328,16661244188,20592786,"b2869820c98ea0df1a36d30365d8507f33f10f5eb45476b9e983a1f5089ca053","cef90016db141a1044931a87fa7f39ac91abe865",159,"success") as z:
  certb=z.read(CAP+"independent.json");cert=json.loads(certb)
  need(sha(certb)=="66ec38faf596b8bc15d5dc1f94fd9bede5822b0651d96af90c9e56a7303276ce" and cert["independent_ci"] and cert["input_stable"] and len(cert["independent_checks"])==14 and all(cert["independent_checks"].values()),"v679 certified capsule")
  raw=z.read(CAP+"inputs-before.json")
  need(sha(raw)=="cf3d73966023a59f0014e7f8f63cb0c56e5700b357bbb5014362ff9caf04278a" and raw==z.read(CAP+"inputs-after-direct.json")==z.read(CAP+"inputs-after-mcp.json"),"v679 stable exact inputs")
  want=json.loads(raw)
  need({k:len(v) for k,v in want.items()}==dict(local=1025,external=121,mathlib_sources=361,mathlib_oleans=530,mathlib_blobs=7,pins=3),"input inventory")
  source=root/"formal"/module_path(V679,".lean")
  need(source.read_bytes()==z.read(CAP+"candidate-source.lean") and sha(source.read_bytes())=="6f9637d283e3743765fa34516f86debb27d399a3c3e9a7983768dcc311d35b1c","historical v679 exact source")
  leaf=z.read(CAP+"import.olean")
  need(sha(leaf)=="170cf92f8bf305b58452feaa5cec5239ec7b79b86c7fed11cdcab5cc0ce0c67e" and V679 not in want["local"],"certified leaf")
  cap={}
  for member in z.namelist():
   if member.startswith(CAP+"dependency-capsule/") and member.endswith(".olean"):
    m=member.removeprefix(CAP+"dependency-capsule/").removesuffix(".olean").replace("/",".")
    need(m in want["local"] and sha(z.read(member))==want["local"][m]["olean"],"capsule exact "+m);cap[m]=member
  need(len(cap)==74,"all historical 74 capsules");cap[V679]=CAP+"import.olean"
  want["local"][V679]={"source":sha(source.read_bytes()),"olean":sha(leaf)}
  oldinputs=oldz.read(OLD+"inputs-before.json")
  need(sha(oldinputs)=="3b9ab2c45ce41a657b7a3d33b1552ae2f2239c6931cf4f3bf0ded5a5711288ef" and oldinputs==oldz.read(OLD+"inputs-after.json") and json.loads(oldinputs)==want,"exact v681 input map")
  oldcomp=json.loads(oldz.read("qi-v681-independent-audit/independent-comparison.json"))
  need(oldcomp["receipt_digest"]=="286bef3dd42c383788e8b6edfd704c428761d1140a305d2343eb0ec1ac1de827"==dig({k:v for k,v in oldcomp.items() if k!="receipt_digest"}) and oldcomp["independent_ci"],"v681 independent receipt")
  before,delta=snapshot(root,want)
  save(out/"certified-inputs-before-recovery.json",before);save(out/"certified-input-differences-before.json",delta)
  need(all(d["group"]=="local" and d["expected"]["source"]==d["actual"]["source"] and d["actual"]["olean"] is None and d["key"] in cap for d in delta),"only missing exact certified local modules may be recovered")
  restored={}
  for d in delta:
   m=d["key"];member=cap[m];b=z.read(member)
   need(sha(b)==want["local"][m]["olean"],"exact missing module "+m)
   target=root/".lake/build/lib/lean"/module_path(m)
   need(not target.exists() and not target.is_symlink(),"no overwrite "+m)
   target.parent.mkdir(parents=True,exist_ok=True)
   with target.open("xb") as f:f.write(b)
   restored[m]={"member":member,"sha256":sha(b),"bytes":len(b)}
  current,delta=snapshot(root,want);need(current==want and not delta,"exact restored certified inputs")
  save(out/"certified-inputs-after-recovery.json",current)
  addraw=oldz.read(OLD+"additional-module-inputs-before.json")
  need(sha(addraw)=="0afd80dfd6164ce3fa2062650ee0daf2566d4872d8ab71f2df3b8f3cfbad02df" and addraw==oldz.read(OLD+"additional-module-inputs-after.json"),"old additional inputs")
  add=json.loads(addraw)
  def extra():
   d={}
   for m in add:
    s=root/"formal"/module_path(m,".lean");o=root/".lake/build/lib/lean"/module_path(m)
    need(s.is_file() and o.is_file(),"missing additional historical input "+m)
    d[m]={"source":sha(s.read_bytes()),"olean":sha(o.read_bytes())}
   return d
  need(extra()==add,"all historical additional module inputs exact")
  save(out/"certified-additional-inputs-before.json",add)
  save(out/"dependency-recovery-r2.json",{"status":"EXACT_ABSENT_ONLY_RECOVERY","capsules_audited":74,"leaf_audited":True,"restored":restored,"restored_count":len(restored),"overwrites":0,"rebuilds_invoked":0,"local_input_count":len(want["local"]),"all_group_counts":{k:len(v) for k,v in want.items()},"historical_additional_modules":len(add),"proof_authority":False})
  return want,add,snapshot,extra
def after(root,out,state):
 want,add,snapshot,extra=state
 actual,delta=snapshot(root,want);need(actual==want and not delta and extra()==add,"historical full input stability after actual Lean/MCP")
 save(out/"certified-inputs-after-observation.json",actual);save(out/"certified-additional-inputs-after.json",extra())

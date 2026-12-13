#!/usr/bin/env python3
"""R2: revalidate the exact accepted R1 patch and actual infrastructure failure.
No new provider call, new proposal, existing theorem change or proof authority."""
import hashlib,json,re,subprocess,sys,zipfile
from pathlib import Path
BASE="393dbaec6e6cf8edbca0b6d3cbf833ebacb45eb8"
TREE="fd7a2f7f19b4857f0b241cd2b6847bf0c7d23aa3"
R1="df295681c892b200d084c3f34fdc8f0cb8a702ac"
P="formal/Kuu/F112/PolygonNativeC60RootLocalContextChargeV6_82.lean"
SOURCE="51a1e7aeff9c1722a827822fec9b016c3ea298d83b06d51a6f73b6c3af614cfb"
PATCH="05721733a9143bd197ad62531064bf4a61241595485f352c6ee6970212d00b0d"
CAND="80a21e49afde92a1de22c14a3eceda82ceb09dcda8105d2f3cff95d4dda616c2"
def sha(b):return hashlib.sha256(b).hexdigest()
def dig(x):return sha(json.dumps(x,ensure_ascii=False,sort_keys=True,separators=(",",":")).encode())
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def need(c,s):
 if not c:raise RuntimeError(s)
def read(p):return json.loads(p.read_bytes())
def save(p,x):
 with p.open("x",encoding="utf-8") as f:json.dump(x,f,ensure_ascii=False,sort_keys=True,indent=2);f.write("\n")
def git(p,*a):return subprocess.check_output(["git","-C",str(p),*a],text=True).strip()
def sealed(x,k,pin=None):
 need(x[k]==dig({a:b for a,b in x.items() if a!=k}) and (pin is None or x[k]==pin),"digest "+k)
def archive(p,size,h,n):
 need(p.stat().st_size==size and sha(p.read_bytes())==h,"archive bytes "+p.name)
 z=zipfile.ZipFile(p);need(len(z.namelist())==len(set(z.namelist()))==n and z.testzip() is None,"archive CRC "+p.name);return z
def main(root,harness,inp,out):
 need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE and read(inp/"main.json")["object"]["sha"]==BASE,"fixed canonical")
 need(not (root/P).exists() and not git(root,"status","--porcelain"),"clean canonical")
 run=read(inp/"run.json");syn=read(inp/"synthesis-job.json");failed=read(inp/"sandbox-job.json")
 need(run["id"]==49175219060 and run["head_sha"]==R1 and run["status"]=="completed" and run["conclusion"]=="failure","R1 run")
 for j,i,n,c in [(syn,151275039686,"synthesis","success"),(failed,151275455446,"sandbox","failure")]:
  need(j["id"]==i and j["run_id"]==49175219060 and j["head_sha"]==R1 and j["name"]==n and j["conclusion"]==c,"R1 job "+n)
 steps={s["name"]:s["conclusion"] for s in failed["steps"]}
 need(steps["Restore certified canonical cache"]=="failure" and steps["Apply only accepted patch in isolated workspace"]=="skipped" and steps["Real Lean MCP and direct Lean axiom audit"]=="skipped" and steps["Preserve actual sandbox observations"]=="success","R1 failure stage")
 for label,i,size,h in [("synthesis",16701673532,596598,"5668b0de931cfbc1bc676d176ffb014cd450d1196408fb07f530f56785cd754e"),("failure",16701239253,404,"57d947d649686b09a4c78f1acb4b9e174c32b2bcf14d42837fed77c747d7df58")]:
  a=read(inp/(label+"-artifact.json"))
  need(a["id"]==i and a["size_in_bytes"]==size and a["digest"]=="sha256:"+h and a["workflow_run"]["id"]==49175219060 and a["workflow_run"]["head_sha"]==R1 and not a["expired"],"R1 artifact "+label)
 log=(inp/"sandbox-job.log").read_bytes()
 need(b"fatal: cannot change to '.lake/packages/mathlib': No such file or directory" in log and b"KUUOS_VERIFIED_LEAN_PROJECT_RESTORED" in log,"actual R1 failure log")
 with archive(inp/"failure.zip",404,"57d947d649686b09a4c78f1acb4b9e174c32b2bcf14d42837fed77c747d7df58",1) as z:
  line=z.read("cache.log").decode().strip()
  need(line.startswith("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED "),"R1 cache receipt")
  ca=json.loads(line.split(" ",1)[1]);need(ca["source_head"]==BASE and ca["artifact_id"]==16663811178 and ca["artifact_digest"]=="8428bdec98f5239ffe167b255fdf02da79b4915961440cc9d7371d360044353a","R1 exact restored cache")
 save(out/"r1-failure-reobservation.json",{"run":49175219060,"job":151275455446,"artifact":16701239253,"actual_job_log_sha256":sha(log),"cache_restored":ca,"failure":"missing .lake/packages/mathlib after project-cache restoration","candidate_applied":False,"lean_attempted":False,"steps":steps})
 with archive(inp/"synthesis.zip",596598,"5668b0de931cfbc1bc676d176ffb014cd450d1196408fb07f530f56785cd754e",12) as z:
  need(dig({n:sha(z.read(n)) for n in z.namelist()})=="af92583ddf775892944b615b41e75050b0800b4eabc526d389238918d6190f62","all R1 synthesis members")
  get=lambda n:json.loads(z.read(n))
  v=get("actual-v09-result.json");s=v["synthesis"];b=get("candidate-boundary.json");q=get("actual-synthesis-request.json");rev=get("actual-synthesis-review.json");prompt=get("actual-provider-context.json");resp=get("actual-local-adapter-response.json");src=get("source-observation-result.json")["receipt"];sr=s["receipt"]
  need(v["status"]=="FORWARDED_TO_ORIGINAL_CODEAI" and v["provider_forwarded"] and not v["proof_authority"] and s["status"]=="ready" and s["issues"]==[] and len(s["candidates"])==1 and len(s["attempts"])==1,"R1 actual synthesis")
  need(v["kernel_review"]["status"]=="CURRENT_KERNEL_REVIEW_HINT_ONLY" and v["downstream"]["library_review"]["status"]=="LIBRARY_REVIEW_HINT_ONLY" and v["downstream"]["downstream"]["subject_review"]["status"]=="BRIDGE_PROPOSAL_ONLY_NOT_NOVELTY" and get("actual-broad-gate.json")["status"]=="BRIDGE_PROPOSAL_ONLY_NOT_NOVELTY","R1 four gates")
  need(b["status"]=="CANDIDATE_READY_FOR_SANDBOX" and b["candidate_generated"] and b["local_adapter_invoked"] and not b["external_model_called"] and not b["proof_authority"] and not b["research_admission_granted"],"R1 proposal boundary")
  sealed(q,"codeai_autonomous_structured_edit_synthesis_request_digest","36816fe60ec648121623fa1aa321d7949a6bd70a3d173b977cbeb6eb7f351e17")
  sealed(src,"codeai_intent_repository_observation_receipt_digest","1ddcdb96687814793dbb6ab5184475661e3dd72af24767df2a56a3cf4e2c41a1")
  sealed(sr,"codeai_autonomous_structured_edit_synthesis_receipt_digest","bc6592425f8fb81274b133cabb63c2f388822bd5765962102fc2e705acfde72d")
  need(src["source_commit_sha"]==BASE and src["tree_digest"]==TREE and dig(q)==rev["synthesis_request_binding"],"source/request binding")
  at=s["attempts"][0];need(at["provider_id"]=="assistant-authored" and at["model_id"]=="pre-authored-material" and at["boundary_status"]=="CANDIDATE" and dig(prompt)==at["prompt_digest"] and dig(resp)==at["response_digest"],"actual local adapter binding")
  files=prompt["repository_files"];need(len(files)==191 and dig(files)==sr["repository_snapshot_digest"]=="77423105cd0931ca5cd1d054b90b5264ce61ec7e5ec50289b0cafe7c76ec2b00" and prompt["intent_text"]==q["intent_text"],"actual provider context")
  for path,txt in files.items():
   p=root/path;need(not p.is_symlink() and p.resolve().is_relative_to(root) and p.read_bytes()==txt.encode(),"canonical source "+path)
  c=s["candidates"][0];pc=c["patch_candidate"];cr=c["candidate_receipt"];patch=z.read("candidate.patch")
  sealed(pc,"codeai_candidate_patch_digest",CAND);sealed(cr,"codeai_candidate_patch_receipt_digest","a95103ac157f88e86b8ebd5e8971de641416f066c6ec7ab761e120aa3be867f9")
  need(sr["generated_candidate_digests"]==[CAND] and cr["candidate_patch_digest"]==CAND and cr["candidate_patch_ready"] and cr["codeai_disposition"]=="candidate_patch_supported" and not cr["execution_authority_granted"] and pc["source_commit_sha"]==BASE,"candidate receipt")
  need(pc["added_paths"]==pc["changed_paths"]==[P] and pc["modified_paths"]==pc["deleted_paths"]==[] and sha(patch)==PATCH==pc["patch_artifact_digest"]==cr["patch_artifact_digest"] and patch.decode()==c["patch_artifact"],"exact one-file patch")
  material=json.loads(resp["raw_output"])["edits"][0]["new_content"].encode()
  need(sha(material)==SOURCE==b["assistant_material_sha256"] and blob(material)=="f0067cccc75a557372d0797242c1e30da01a43d5" and material==(harness/"research/qi/v682-r1/root-charge-r1-assistant-material.lean.txt").read_bytes(),"exact retained material")
  rem=get("remaining-review.json");need(rem["root_unresolved"]==475 and rem["original_unresolved"]==440 and rem["direct_scope_overlaps"]==[] and not rem["mathematical_review_complete"],"remaining obligations")
  (out/"candidate.patch").write_bytes(patch);(out/"candidate-source.lean").write_bytes(material)
  save(out/"r1-synthesis-reobservation.json",{"status":"EXACT_R1_CANDIDATE_RETAINED","canonical_head":BASE,"canonical_tree":TREE,"source_blob":blob(material),"source_sha256":SOURCE,"patch_sha256":PATCH,"candidate_digest":CAND,"candidate_receipt_digest":cr["codeai_candidate_patch_receipt_digest"],"synthesis_receipt_digest":sr["codeai_autonomous_structured_edit_synthesis_receipt_digest"],"exact_context_sources":len(files),"root_unresolved":475,"original_unresolved":440,"local_adapter_historical":True,"external_model_called":False,"provider_recalled":False,"candidate_changed":False,"proof_authority":False,"research_admission_granted":False})
if __name__=="__main__":
 root,harness,inp,out=map(lambda p:Path(p).resolve(),sys.argv[1:5]);out.mkdir(parents=True,exist_ok=True)
 try:main(root,harness,inp,out)
 except Exception as e:save(out/"input-failure.json",{"status":"HOLD","obstruction":repr(e),"proof_authority":False});raise

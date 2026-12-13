#!/usr/bin/env python3
"""Bind root-charge, subject and broad literal reviews to actual assessment gates; no provider."""
import hashlib, importlib.util, json, sys, zipfile, subprocess
from pathlib import Path
BASE="393dbaec6e6cf8edbca0b6d3cbf833ebacb45eb8"
TREE="fd7a2f7f19b4857f0b241cd2b6847bf0c7d23aa3"
PACKET="f4edff15c5d1e5de6e0c44b9925049f9b3874467fab36b14038f4b8af97f3877"
def sha(b):return hashlib.sha256(b).hexdigest()
def digest(x):return sha(json.dumps(x,ensure_ascii=False,sort_keys=True,separators=(",",":")).encode())
def need(x,s):
 if not x:raise ValueError(s)
def save(p,x):
 with p.open("x",encoding="utf-8") as f:json.dump(x,f,ensure_ascii=False,sort_keys=True,indent=2);f.write("\n")
def read(p):return json.loads(p.read_bytes())
def git(p,*a):return subprocess.check_output(["git","-C",str(p),*a],text=True).strip()
def load(name,path):
 spec=importlib.util.spec_from_file_location(name,path);m=importlib.util.module_from_spec(spec);sys.modules[name]=m;spec.loader.exec_module(m);return m
def receipt(o,pin):need(o["receipt_digest"]==pin==digest({k:v for k,v in o.items() if k!="receipt_digest"}),"receipt")
def zipcheck(p,size,h,count):
 need(p.stat().st_size==size and sha(p.read_bytes())==h,"ZIP identity")
 z=zipfile.ZipFile(p);need(len(z.namelist())==len(set(z.namelist()))==count and z.testzip() is None,"CRC");return z
def main(root,harness,inp,out):
 need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE,"fixed main")
 need(read(inp/"main-ref.json")["object"]["sha"]==BASE,"observed main")
 sys.path.insert(0,str(root))
 from runtime.kuuos_codeai_prior_proof_recall_gate_v0_1 import git_blob,assess
 from runtime.kuuos_codeai_prior_proof_subject_gate_v0_2 import assess_subject
 from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import assess_library
 d=harness/"research/qi/v682-r1"; rev=read(d/"root-context-recall-local-audit-review-batch1.json")
 with zipcheck(inp/"recall.zip",1208941,"1d8882db87690cfbee4f4aa71bb5ae9dae892fb37bed96f546830c6a495fbe34",210) as z:
  rec=json.loads(z.read("root-context-recall-receipt.json"));receipt(rec,rev["recall"]["receipt_digest"])
  need(digest({n:sha(z.read(n)) for n in z.namelist()})==rev["recall"]["all_member_map_digest"],"all source archive members")
  inv=json.loads(z.read("source-inventory.json"));need(len(inv)==191 and digest(inv)==rec["source_inventory_digest"],"source inventory")
  files={}
  for x in inv:
   raw=(root/x["path"]).read_bytes()
   need(raw==z.read("review-sources/"+x["path"]) and sha(raw)==x["sha256"] and git_blob(raw)==x["blob"],"exact source "+x["path"])
   files[x["path"]]=raw.decode("utf-8")
  work=json.loads(z.read("root-context-declaration-worklist.json"));need(len(work)==560,"560 worklist")
  old=json.loads(z.read("review-binding-281.json"));need(len(old["bound"])==281 and sha(z.read("review-binding-281.json"))==rev["recall"]["original_binding_member_sha256"],"281 old binding")
  reviewed=[]; primary=[]
  for g in rev["review_groups"]:
   b=z.read(g["member"]);need(sha(b)==g["member_sha256"],"query bytes")
   q=json.loads(b);receipt(q,g["receipt_digest"]);hits=q["hits"]
   need(digest([x["id"] for x in hits])==g["ordered_lexical_ids_digest"] and len(hits)==len(g["entries"]),"ordered review")
   for row in g["entries"]:
    h=hits[row["ordinal"]];need(h["name_lexical"]==row["declaration"] and h["path"] in files,"actual declaration")
    # Preserve the reviewer's exact mathematical comparison, separately
    # bind the actual signature and source identity instead of inventing claims.
    bound={"id":h["id"],"source_blob":h["source_blob"],"signature_digest":h["signature_digest"],"relation":row["relation"],"reason":row["comparison"],"assumptions_comparison":"Exact observed signature: "+h["signature_preview"]+"; comparison to the fixed root-charge obligation: "+row["comparison"],"conclusion_comparison":row["comparison"]}
    reviewed.append({"review":bound,"worklist":h,"source_text_review":row})
    if g["member"]=="library-0.json":primary.append(bound)
  need(len(reviewed)==len({x["worklist"]["id"] for x in reviewed})==59 and len(primary)==45,"59 distinct reviewed declarations")
  ids={x["worklist"]["id"] for x in reviewed};need(ids<={x["id"] for x in work},"bound worklist")
  k=json.loads(z.read("kernel-0.json"));receipt(k,rev["kernel_receipt_digest"])
  subject=json.loads(z.read("subject-receipt.json"))
  literal=json.loads(z.read("literal-root-context-receipt.json"))
  legacy=json.loads(z.read("subject-legacy-receipt.json"))
  ar=read(d/"root-charge-subject-anchor-review.json")
  need(ar["subject_receipt_digest"]==subject["receipt_digest"]=="d9371ca09607773672194fa19dde2a6714c743eb80d08f8c8a72a03f8efc2ef5","subject review receipt")
  receipt(subject,ar["subject_receipt_digest"])
  receipt(legacy,"77c029f1adfd0e30dea8ac56b3f2fb3e8f2b035b13ed0759c10ebbae57c76d6c")
  need(subject["lexical_receipt"]==legacy,"subject lexical binding")
  anchors=[]; legacy_rows=[]
  need(len(subject["anchors"])==len(ar["anchors"])==67,"67 anchors")
  for i,row in enumerate(ar["anchors"]):
   need(row["ordinal"]==i,"anchor ordinal")
   a=subject["anchors"][i]; raw=files[a["path"]]
   need(git_blob(raw.encode())==a["blob"] and raw.splitlines()[a["line"]-1]==a["declaration_line"],"exact anchor source")
   anchors.append({"path":a["path"],"declaration":a["declaration"],"blob":a["blob"],"line":a["line"],"relation":row["relation"],"reason":row["reason"],"assumptions_comparison":row["reason"],"conclusion_comparison":row["reason"]})
  need(len({(x["path"],x["declaration"]) for x in anchors})==67,"unique anchors")
  need(len(legacy["hits"])==len(ar["subject_legacy_files"])==30,"30 files")
  for i,row in enumerate(ar["subject_legacy_files"]):
   need(row["ordinal"]==i,"file ordinal")
   h=legacy["hits"][i]; raw=files[h["path"]]
   need(git_blob(raw.encode())==h["blob"],"subject legacy blob")
   for hit in h["matches"]:need(raw.splitlines()[hit["line"]-1]==hit["text"],"exact lexical line")
   hit=h["matches"][0]
   legacy_rows.append({"path":h["path"],"blob":h["blob"],"line":hit["line"],"declaration":"file-level comparison of recorded anchor references: "+", ".join(hit["terms"]),"relation":row["relation"],"reason":row["reason"]})
  br=read(d/"root-charge-broad-literal-source-review.json")
  receipt(literal,br["literal_receipt_digest"])
  need(sha(z.read(br["literal_member"]))==br["literal_member_sha256"],"broad literal receipt bytes")
  need(digest([[x["path"],x["blob"]] for x in literal["hits"]])==br["ordered_path_blob_digest"],"broad literal path/blob order")
  need(len(literal["hits"])==len(br["entries"])==90,"90 exact file reviews")
  broad=[]
  for i,row in enumerate(br["entries"]):
   h=literal["hits"][i]
   raw=files[h["path"]];need(row["ordinal"]==i and git_blob(raw.encode())==h["blob"],"literal source "+h["path"])
   for hit in h["matches"]:need(raw.splitlines()[hit["line"]-1]==hit["text"],"literal source line")
   hit=h["matches"][0]
   broad.append({"path":h["path"],"blob":h["blob"],"line":hit["line"],"declaration":"Exact file comparison of "+", ".join(sorted({t for m in h["matches"] for t in m["terms"]})),"relation":row["relation"],"reason":row["reason"]})
  need(len({x["path"] for x in broad})==90,"unique broad file reviews")
  save(out/"broad-literal-review-90.json",broad)
  save(out/"anchor-review-67.json",anchors)
  save(out/"subject-legacy-review-30.json",legacy_rows)
  save(out/"reviewed-59-exact.json",reviewed)
  save(out/"remaining-root-worklist.json",[x for x in work if x["id"] not in ids])
 with zipcheck(inp/"packet.zip",373104,"117553a0e6aa2028aa5982e10415991c8934fe9c290de49058e932207f06b978",53) as z:
  m=json.loads(z.read("qi-v681-packet-v09-independent/mechanism-independent-receipt.json"));receipt(m,"ddcda36ac4e31b09630ddbd43878073ecd1d5fa8af47f8ce99ce8da0141d9dbc")
  packet=json.loads(z.read("qi-v681-packet-v09/current-kernel-packet-v0_9-r1.json"));need(digest(packet)==PACKET,"packet")
  obs=json.loads(z.read("qi-v681-packet-v09/observation.json"))
  need(len(m["exact_output_sha256"])==32 and all(sha(z.read("qi-v681-packet-v09/"+n))==h for n,h in m["exact_output_sha256"].items()),"packet output map")
 for p,h in m["source_blob_pins"].items():need(git_blob((harness/p).read_bytes())==h,"gate code")
 load("runtime.kuuos_codeai_prior_proof_kernel_memory_v0_9",harness/"runtime/kuuos_codeai_prior_proof_kernel_memory_v0_9.py")
 gate=load("runtime.kuuos_codeai_prior_proof_kernel_research_gate_v0_9",harness/"runtime/kuuos_codeai_prior_proof_kernel_research_gate_v0_9.py")
 request={"intent_text":"Assessment only; no provider invocation. Necessary root-local signed-charge preservation and embedding-separation bridge; fixed actual F54/P92B/structural grammar. "+gate.current_kernel_context_text(k),"request":"bridge","scope":"assessment-only"}
 review={"request":"bridge","target":"Root-local signed charge on actual F54 routes is invariant under all actual NativeF55StructuralComparison witnesses, yielding necessary embedding separation.","assumptions":"Independent D/E categories; fixed polygon, exact dependent original Blocks and Nat-depth endpoints, given actual comparison. No new relation or axiom.","reviewer":"source-bound partial mathematical review recorded in fixed GitHub commit; remaining review explicitly incomplete","consumer":"GK4E/GK4I actual structural route quotient, necessary typed embedding obstruction","delta":"Context-sensitive root charge; unlike GK4W total charge, zero on route-level outer contexts.","packet_digest":PACKET,"kernel_receipt_digest":k["receipt_digest"],"library_receipt_digest":k["lexical_receipt"]["receipt_digest"],"library_comparisons":primary,"kernel_comparisons":rev["kernel_comparisons"],"unobserved_kernel_hit_ids":k["without_kernel_observation"],"synthesis_request_binding":digest(request),"subject_receipt_digest":subject["receipt_digest"],"receipt_digest":legacy["receipt_digest"],"anchor_comparisons":anchors,"comparisons":legacy_rows,"parse_gap_reviews":[]}
 save(out/"actual-assessment-request.json",request);save(out/"actual-assessment-review.json",review)
 kr=gate.assess_current_kernel_research(root,obs,packet,k,review,synthesis_request=request,repository_files=files)
 lr=assess_library(root,obs,k["lexical_receipt"],review)
 sr=assess_subject(root,BASE,subject,review)
 lrev=dict(review,receipt_digest=literal["receipt_digest"],comparisons=broad)
 vr=assess(root,BASE,literal,lrev)
 save(out/"kernel-assessment.json",kr);save(out/"library-assessment.json",lr);save(out/"subject-assessment.json",sr);save(out/"literal-assessment.json",vr)
 prior_pin=br["previous_subject_assessment"]
 with zipcheck(inp/"prior-subject.zip",prior_pin["zip_size"],prior_pin["zip_sha256"],prior_pin["crc_count"]) as pz:
  pr=json.loads(pz.read("review-gate-assessment-receipt.json"));receipt(pr,prior_pin["receipt_digest"])
  for n in ("actual-assessment-request.json","actual-assessment-review.json","anchor-review-67.json","subject-legacy-review-30.json","reviewed-59-exact.json","kernel-assessment.json","library-assessment.json","subject-assessment.json"):
   need(pz.read(n)==(out/n).read_bytes(),"unchanged earlier assessment "+n)
  need(pr["literal_assessment_status"]=="HOLD_UNREVIEWED","historical broad HOLD")
 need(kr["status"]=="CURRENT_KERNEL_REVIEW_HINT_ONLY" and not kr["issues"],"v0.9 assessment")
 need(lr["status"]=="LIBRARY_REVIEW_HINT_ONLY" and not lr["issues"],"v0.3 assessment")
 need(sr["status"]=="BRIDGE_PROPOSAL_ONLY_NOT_NOVELTY" and not sr["issues"],"v0.2 assessment")
 need(vr["status"]=="BRIDGE_PROPOSAL_ONLY_NOT_NOVELTY" and not vr["issues"],"broad v0.1 assessment")
 need(git(root,"rev-parse","HEAD")==BASE and not git(root,"status","--porcelain","--untracked-files=no"),"canonical unchanged")
 result={"subject_anchor_review_count":67,"subject_legacy_review_count":30,"broader_literal_hit_count":len(literal["hits"]),"status":"NARROW_ROOT_CHARGE_REVIEW_HINTS_COMPLETE_SUPPLEMENTAL_REVIEW_RETAINED","broad_literal_review_count":90,"prior_subject_exact_member_count":8,"supplemental_declaration_review_complete":False,"source_head":BASE,"source_tree":TREE,"reviewed_root_declarations":59,"primary_library_reviewed":45,"matched_kernel_reviewed":2,"root_unresolved":501,"original_reviewed":281,"original_unresolved":440,"kernel_assessment_status":kr["status"],"kernel_issues":kr["issues"],"library_assessment_status":lr["status"],"library_issues":lr["issues"],"subject_assessment_status":sr["status"],"subject_issues":sr["issues"],"literal_assessment_status":vr["status"],"literal_issues":vr["issues"],"provider_called":False,"proof_authority":False,"research_admission_granted":False,"mathematical_review_complete":False,"candidate_generated":False}
 result["receipt_digest"]=digest(result);save(out/"review-gate-assessment-receipt.json",result);print(json.dumps(result,sort_keys=True),flush=True)
if __name__=="__main__":
 root,harness,inp,out=map(lambda p:Path(p).resolve(),sys.argv[1:5]);out.mkdir(parents=True,exist_ok=True)
 try:main(root,harness,inp,out)
 except Exception as e:save(out/"failure.json",{"status":"HOLD","obstruction":repr(e),"proof_authority":False,"provider_called":False});raise

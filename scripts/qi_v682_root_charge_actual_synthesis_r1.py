#!/usr/bin/env python3
"""Actual v0.9 synthesis boundary for assistant-authored material (no external model)."""
import dataclasses,json,os,re,sys,time
from pathlib import Path
from qi_v682_root_charge_literal_assessment_r1 import BASE,TREE,PACKET,sha,digest,need,save,read,git,load,receipt,zipcheck
PATH="formal/Kuu/F112/PolygonNativeC60RootLocalContextChargeV6_82.lean"
def main(root,harness,inp,out):
 start=int(time.time())
 need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE and read(inp/"main-ref.json")["object"]["sha"]==BASE,"fixed canonical")
 need(not (root/PATH).exists(),"append-only")
 sys.path.insert(0,str(root))
 from runtime.kuuos_codeai_prior_proof_recall_gate_v0_1 import git_blob,assess
 from runtime.kuuos_codeai_candidate_patch_envelope_v0_1 import seal
 from runtime.kuuos_codeai_intent_repository_observation_envelope_v0_1 import build_codeai_intent_repository_observation_envelope
 from runtime.kuuos_codeai_autonomous_structured_edit_synthesis_v0_1 import ProviderAdapter
 with zipcheck(inp/"assessment.zip",155962,"214685336721ee09e3d916c9f65b81dd0e876575dbfb1dac1e5b02949791fb8e",12) as z:
  final=json.loads(z.read("review-gate-assessment-receipt.json"));receipt(final,"8337c33d57ccc7b75eea3c311e2eef160ace3398287bc8277dc7cd5cd0b2bae6")
  need(final["source_head"]==BASE and final["source_tree"]==TREE and not final["candidate_generated"] and not final["provider_called"],"assessment scope")
  review=json.loads(z.read("actual-assessment-review.json"));broad=json.loads(z.read("broad-literal-review-90.json"));remaining=json.loads(z.read("remaining-root-worklist.json"))
  for n,s in [("kernel","CURRENT_KERNEL_REVIEW_HINT_ONLY"),("library","LIBRARY_REVIEW_HINT_ONLY"),("subject","BRIDGE_PROPOSAL_ONLY_NOT_NOVELTY"),("literal","BRIDGE_PROPOSAL_ONLY_NOT_NOVELTY")]:
   need(final[n+"_assessment_status"]==s and not final[n+"_issues"],"prior gate "+n)
 audit=read(inp/"supplemental.json")
 need(audit["source_head"]==BASE and audit["source_tree"]==TREE and not audit["research_admission_granted"],"supplemental scope")
 byid={x["id"]:x for x in remaining};done=set()
 for x in audit["supplemental_review"]["rows"]:
  h=byid[x["id"]];need(h["path"]==x["path"] and h["source_blob"]==x["source_blob"] and h["name_lexical"]==x["declaration"] and bool(x["comparison"]),"bound review")
  done.add(x["id"])
 need(len(done)==26 and len(remaining)==501,"review count")
 unresolved=[x for x in remaining if x["id"] not in done]
 direct=("F54DepthRoutes.lean","F54Chains.lean","GK4NGeneralSeamObserverDescent.lean","GK4EQuotientInfiniteFiber.lean","F55Square.lean","TypedStructuralSeam.lean","GK4WCastChargeInvariant.lean","F55PresentedCells.lean","F55P92AssocComparison.lean")
 overlaps=[x for x in unresolved if any(x["path"].endswith(n) for n in direct)]
 save(out/"remaining-review.json",{"root_unresolved":len(unresolved),"original_unresolved":440,"unresolved":unresolved,"direct_scope_overlaps":overlaps,"mathematical_review_complete":False})
 need(not overlaps,"unreviewed direct source overlap")
 with zipcheck(inp/"recall.zip",1208941,"1d8882db87690cfbee4f4aa71bb5ae9dae892fb37bed96f546830c6a495fbe34",210) as z:
  rec=json.loads(z.read("root-context-recall-receipt.json"));receipt(rec,audit["recall"]["receipt_digest"])
  inv=json.loads(z.read("source-inventory.json"));need(len(inv)==191 and digest(inv)==rec["source_inventory_digest"],"source inventory")
  files={}
  for x in inv:
   raw=(root/x["path"]).read_bytes()
   need(raw==z.read("review-sources/"+x["path"]) and sha(raw)==x["sha256"] and git_blob(raw)==x["blob"],"exact source "+x["path"])
   files[x["path"]]=raw.decode("utf-8")
  k=json.loads(z.read("kernel-0.json"));subject=json.loads(z.read("subject-receipt.json"));literal=json.loads(z.read("literal-root-context-receipt.json"));legacy=json.loads(z.read("subject-legacy-receipt.json"))
  need(subject["lexical_receipt"]==legacy,"legacy")
 with zipcheck(inp/"packet.zip",373104,"117553a0e6aa2028aa5982e10415991c8934fe9c290de49058e932207f06b978",53) as z:
  m=json.loads(z.read("qi-v681-packet-v09-independent/mechanism-independent-receipt.json"));receipt(m,"ddcda36ac4e31b09630ddbd43878073ecd1d5fa8af47f8ce99ce8da0141d9dbc")
  packet=json.loads(z.read("qi-v681-packet-v09/current-kernel-packet-v0_9-r1.json"));need(digest(packet)==PACKET,"packet")
  obs=json.loads(z.read("qi-v681-packet-v09/observation.json"))
  need(len(m["exact_output_sha256"])==32 and all(sha(z.read("qi-v681-packet-v09/"+n))==h for n,h in m["exact_output_sha256"].items()),"independent packet")
 for p,h in m["source_blob_pins"].items():need(git_blob((harness/p).read_bytes())==h,"gate code "+p)
 load("runtime.kuuos_codeai_prior_proof_kernel_memory_v0_9",harness/"runtime/kuuos_codeai_prior_proof_kernel_memory_v0_9.py")
 gate=load("runtime.kuuos_codeai_prior_proof_kernel_research_gate_v0_9",harness/"runtime/kuuos_codeai_prior_proof_kernel_research_gate_v0_9.py")
 now=int(time.time());session="qi-v682-"+os.environ["GITHUB_RUN_ID"]+"-"+os.environ["GITHUB_RUN_ATTEMPT"]
 intent="\n".join(review[n] for n in ["target","assumptions","delta","consumer"])+"\nOnly this necessary bridge; reuse GK4N. One new Lean file, no existing source edits. 475 supplemental root and 440 original transport declarations remain unresolved; no generalization or broader novelty claim. Local callback submits assistant-authored material, not external model generation.\n"+gate.current_kernel_context_text(k)
 req=seal({"request_id":session,"request_revision":"r1","intent_text":intent,"candidate_count":1,"request_created_epoch":now,"requirement_trace_ids":["root-charge:preservation","root-charge:actual-quotient","root-charge:embedding-separation"],"test_plan_ids":["direct-lean","real-lean-mcp","axiom-audit"],"risk_labels":["lean-research-bridge"],"unresolved_candidate_questions":[],"prior_candidate_digests":[],"prior_producer_session_ids":[]},"codeai_autonomous_structured_edit_synthesis_request_digest")
 review["synthesis_request_binding"]=digest(req)
 save(out/"actual-synthesis-request.json",req);save(out/"actual-synthesis-review.json",review)
 vr=assess(root,BASE,literal,dict(review,receipt_digest=literal["receipt_digest"],comparisons=broad));save(out/"actual-broad-gate.json",vr)
 need(vr["status"]=="BRIDGE_PROPOSAL_ONLY_NOT_NOVELTY" and not vr["issues"],"bound broad gate")
 e=read(root/"examples/codeai_intent_repository_observation_envelope_v0_1.json")
 ip=dict(e["intent_packet"],intent_id=session,intent_revision="r1",requirements=[review["target"],review["consumer"]],assumptions=[review["assumptions"]],unresolved_questions=[],preserved_invariants=["genuine grammar","append-only","107 roots","no new logical axioms"],forbidden_changes=["no canonical mutation","no protected PR change","no authority escalation"],success_criteria=["candidate material through v0.9","real direct Lean and Lean MCP before certification"],intent_created_epoch=now,prior_intent_digests=[])
 ip.pop("codeai_intent_packet_digest",None);ip=seal(ip,"codeai_intent_packet_digest")
 tool=(root/"lean-toolchain").read_text().strip();need("v4.30.0-rc2" in tool,"Lean pin")
 lock=(root/"lake-manifest.json").read_bytes();need(b"5450b53e5ddc75d46418fabb605edbf36bd0beb6" in lock,"mathlib pin")
 o=dict(e["repository_observation"],source_commit_sha=BASE,tree_digest=TREE,dependency_lock_digest=sha(lock),toolchain_digest=tool,observed_paths=sorted(files),unavailable_paths=[],declared_path_count=len(files),baseline_check_digests=[final["receipt_digest"],rec["receipt_digest"],m["receipt_digest"]],baseline_checks_complete=True,code_owner_scope_digest=sha((root/"AGENTS.md").read_bytes()),observation_started_epoch=start,observation_completed_epoch=now,session_id=session,nonce_digest=sha(session.encode()))
 o.pop("codeai_repository_observation_digest",None);o=seal(o,"codeai_repository_observation_digest")
 op=dict(e["observation_policy"],expected_source_commit_sha=BASE,supported_toolchain_digests=[tool],allow_partial_observation=False)
 op.pop("codeai_observation_policy_digest",None);op=seal(op,"codeai_observation_policy_digest")
 save(out/"source-observation-input.json",{"intent_packet":ip,"repository_observation":o,"observation_policy":op})
 ob=build_codeai_intent_repository_observation_envelope(intent_packet=ip,repository_observation=o,observation_policy=op)
 save(out/"source-observation-result.json",dataclasses.asdict(ob))
 src=ob.receipt;need(src and src["codeai_disposition"]=="intent_repository_observation_supported","source envelope")
 cp=read(root/"examples/codeai_candidate_patch_envelope_v0_1.json")["candidate_policy"]
 cp.update(expected_source_observation_receipt_digest=src["codeai_intent_repository_observation_receipt_digest"],expected_source_commit_sha=BASE,maximum_patch_bytes=100000,maximum_changed_paths=1,allowed_path_prefixes=[PATH],forbidden_path_prefixes=[],known_risk_labels=["lean-research-bridge"],handover_risk_labels=[],allow_evidence_degradation=False,evaluation_epoch=now)
 cp.pop("codeai_candidate_patch_policy_digest",None);cp=seal(cp,"codeai_candidate_patch_policy_digest")
 sp=seal({"allowed_provider_ids":["assistant-authored"],"maximum_provider_calls":1,"maximum_raw_output_bytes":100000,"maximum_intent_bytes":1000000,"maximum_repository_snapshot_bytes":6000000,"maximum_proposals":1,"evaluation_epoch":now,"maximum_response_age":3600,"maximum_request_age":3600,"allowed_repository_path_prefixes":["formal"],"forbidden_repository_path_prefixes":[]},"codeai_autonomous_structured_edit_synthesis_policy_digest")
 save(out/"actual-policies.json",{"candidate_policy":cp,"synthesis_policy":sp})
 material=(harness/"research/qi/v682-r1/root-charge-r1-assistant-material.lean.txt").read_text()
 need(not re.search(r"\b(sorry|admit|native_decide|axiom|unsafe|implemented_by)\b",material),"forbidden proof tokens")
 def local_adapter(prompt):
  save(out/"actual-provider-context.json",prompt)
  need(prompt["repository_files"]==files and prompt["intent_text"]==intent,"exact provider context")
  proposal={"proposal_id":session+"-assistant-r1","candidate_revision":"r1","edits":[{"path":PATH,"operation":"add","new_content":material}],"risk_labels":["lean-research-bridge"],"unresolved_candidate_questions":[]}
  response={"provider_response_id":session+"-local-response","producer_session_id":session+"-assistant-material","response_created_epoch":now,"raw_output":json.dumps(proposal,ensure_ascii=False),"claims_authority":False,"hides_uncertainty":False,"bypasses_governance":False,"evidence_missing":False}
  save(out/"actual-local-adapter-response.json",response)
  return response
 result=gate.build_current_kernel_research_synthesis(root=root,observation=obs,packet=packet,kernel_receipt=k,mathematical_review=review,recall_receipt=legacy,subject_receipt=subject,source_observation_receipt=src,repository_files=files,synthesis_request=req,provider_adapters=[ProviderAdapter("qi-v682-local","assistant-authored","pre-authored-material",local_adapter)],synthesis_policy=sp,candidate_policy=cp)
 def plain(x):
  if dataclasses.is_dataclass(x):return plain(dataclasses.asdict(x))
  if isinstance(x,dict):return {k:plain(v) for k,v in x.items()}
  if isinstance(x,(list,tuple)):return [plain(v) for v in x]
  return x
 save(out/"actual-v09-result.json",plain(result))
 syn=result.get("synthesis")
 accepted=bool(result.get("provider_forwarded") and syn is not None and syn.status=="ready" and len(syn.candidates)==1)
 save(out/"candidate-boundary.json",{"status":"CANDIDATE_READY_FOR_SANDBOX" if accepted else "HOLD","assistant_material_sha256":sha(material.encode()),"external_model_called":False,"local_adapter_invoked":(out/"actual-local-adapter-response.json").exists(),"candidate_generated":accepted,"proof_authority":False,"research_admission_granted":False,"mathematical_review_complete":False,"root_unresolved":len(unresolved),"original_unresolved":440})
 need(accepted,"actual synthesis blocked")
 (out/"candidate.patch").write_text(syn.candidates[0].patch_artifact)
 need(git(root,"rev-parse","HEAD")==BASE and not git(root,"status","--porcelain","--untracked-files=no"),"canonical unchanged")
if __name__=="__main__":
 root,harness,inp,out=map(lambda p:Path(p).resolve(),sys.argv[1:5]);out.mkdir(parents=True,exist_ok=True)
 try:main(root,harness,inp,out)
 except Exception as e:save(out/"failure.json",{"status":"HOLD","obstruction":repr(e),"external_model_called":False,"proof_authority":False});raise

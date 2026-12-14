#!/usr/bin/env python3
"""Validate actual R3 CodeAI acceptance and material before isolated application."""
import hashlib,json,sys
from pathlib import Path
a,out,harness=map(Path,sys.argv[1:4])
def need(ok,why):
    if not ok:raise ValueError("HOLD: "+why)
def h(b):return hashlib.sha256(b).hexdigest()
def d(o):return h(json.dumps(o,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode())
def read(n):return json.loads((a/n).read_bytes())
def seal(o,k):
    pin=o[k];need(pin==d({a:b for a,b in o.items() if a!=k}),"sealed "+k);return pin
boundary=read("candidate-boundary.json");res=read("actual-v010-result.json")
need(boundary["status"]=="CANDIDATE_READY_FOR_SANDBOX" and boundary["candidate_generated"] is True and boundary["local_adapter_invoked"] is True and not boundary["external_model_called"] and boundary["assistant_material_sha256"]=="8b0b13b3cb670b7e1f15b6945c379838484390e90047c2afddf8fb4ce5f4de74" and not boundary["proof_authority"],"actual R3 accepted boundary")
g=read("gate-assessments.json")
need(len(g["six"])==6 and all(x["kernel"]["status"]=="CURRENT_KERNEL_REVIEW_HINT_ONLY" and not x["kernel"]["issues"] and x["library"]["status"]=="LIBRARY_REVIEW_HINT_ONLY" and not x["library"]["issues"] for x in g["six"]) and g["subject"]["status"]==g["literal"]["status"]=="BRIDGE_PROPOSAL_ONLY_NOT_NOVELTY" and not g["subject"]["issues"] and not g["literal"]["issues"],"actual six and lower gates")
s=res["synthesis"];need(res["provider_forwarded"] and res["status"]=="FORWARDED_TO_ORIGINAL_CODEAI" and s["status"]=="ready" and len(s["candidates"])==1,"actual synthesis")
c=s["candidates"][0];cp=c["patch_candidate"];cr=c["candidate_receipt"];sr=s["receipt"]
C=seal(cp,"codeai_candidate_patch_digest");CR=seal(cr,"codeai_candidate_patch_receipt_digest");SR=seal(sr,"codeai_autonomous_structured_edit_synthesis_receipt_digest")
req=read("actual-synthesis-request.json");REQ=seal(req,"codeai_autonomous_structured_edit_synthesis_request_digest")
need(req["request_revision"]=="r3" and req["prior_candidate_digests"]==["c9db810f8f8dc11b7187f7954cbf01d601c267f4291c99da08703ccc7a05d168"] and sr["generated_candidate_digests"]==[C] and sr["synthesis_request_digest"]==REQ and sr["provider_call_count"]==1 and not sr["patch_applied"] and not sr["verification_authority_granted"],"R3 request ancestry")
need(read("actual-synthesis-review.json")["synthesis_request_binding"]==d(req),"review request")
f="formal/Kuu/F112/PolygonNativeC60DepthContextChargeV6_83.lean";patch=(a/"candidate.patch").read_bytes();P=h(patch)
need(cp["source_commit_sha"]=="d6ce707c07ccf580c707a6ee61e4d4de82386a1d" and cp["added_paths"]==cp["changed_paths"]==[f] and not cp["modified_paths"] and not cp["deleted_paths"] and cp["patch_artifact_digest"]==P and patch==c["patch_artifact"].encode() and cr["candidate_patch_digest"]==C and cr["candidate_patch_ready"] and not cr["execution_authority_granted"],"one accepted addition")
edits=json.loads(read("actual-local-adapter-response.json")["raw_output"])["edits"]
need(len(edits)==1 and edits[0]["operation"]=="add" and edits[0]["path"]==f,"actual edit")
source=edits[0]["new_content"].encode();need(h(source)=="8b0b13b3cb670b7e1f15b6945c379838484390e90047c2afddf8fb4ce5f4de74" and source==(harness/"research/qi/v683-r1/depth-charge-r3-assistant-material.lean.txt").read_bytes(),"exact repair material")
need(read("r2-repair-audit.json")["repaired_source_sha256"]=="8b0b13b3cb670b7e1f15b6945c379838484390e90047c2afddf8fb4ce5f4de74" and read("r2-repair-audit.json")["declaration_statements_changed"] is False,"R2 reobservation")
(out/"candidate-source.lean").write_bytes(source);(out/"candidate.patch").write_bytes(patch)
for p in a.iterdir():
    if p.is_file() and p.name not in ("candidate.patch",):
        (out/("synthesis-"+p.name)).write_bytes(p.read_bytes())
rec={"status":"EXACT_R3_CANDIDATE_ACCEPTED","source_head":"d6ce707c07ccf580c707a6ee61e4d4de82386a1d","source_tree":"45d894f3884a0d18a457765c053859018ec0a15f","candidate_digest":C,"candidate_receipt_digest":CR,"synthesis_receipt_digest":SR,"request_digest":REQ,"source_sha256":"8b0b13b3cb670b7e1f15b6945c379838484390e90047c2afddf8fb4ce5f4de74","source_blob":"41dbcf612229c1667b9a90cd031afc6400363eac","patch_sha256":P,"prior_candidate_digest":"c9db810f8f8dc11b7187f7954cbf01d601c267f4291c99da08703ccc7a05d168","candidate_changed":True,"declaration_statements_changed":False,"proof_authority":False}
(out/"r3-synthesis-reobservation.json").write_text(json.dumps(rec,sort_keys=True,indent=2)+"\n")

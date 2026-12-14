#!/usr/bin/env python3
"""Qi v6.86 R3A: narrow, reversible diagnostic permutation audit of two actual runs.
No new Lean run, no rewritten raw evidence, no general equivalence or authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,json,os,subprocess,sys,zipfile
from pathlib import Path
import qi_v686_higher_incidence_kernel_independent_r3 as previous
BASE="2e2c66b6c31128f6a2e9d1270bd50645545c120a"
TREE="fa7121b00e960cc65cb8240ebe30a23e985cde9b"
PARENT="59387dde103f054bb4111314139c09eaf581eec1"
SANDBOX_HEAD="7406218bd5438f25445cb099754282b5cb86183f"
PINS={
 "sandbox":(49297420724,151680432738,1000449750,SANDBOX_HEAD,16762845087,63332294,"555cc6fa4b2eae71f2e789a7033738571b42b52569c1e6373ee8bd96596e41da",509,"07421079e05993ddc1fa2371aea7eb481db40263d29ece9f2503593fd94fa316","success"),
 "independent":(49333811204,151809959462,1000449752,PARENT,16784587794,63376706,"dc2fc6ebef04365c46bf55cb6fc4f1c61e16a553016d60722caa33eb9a8f4cb8",512,"589633043571a1108221426f6d601fc61d109343877cf91e3ec46c59489bdfb3","failure")}
MEMBER="mcp-diagnostics-21.json"
LEFT="d5d06401c29287e43ba0c88647ab3903a4477c7097384b5fa571e43f46818543"
RIGHT="ac0c3b96e890e21aaf184908ad9330634d310224c9d67b01910a725a58f67ed9"
EXACT="f6f34eefa3ccff000463a18b573791be051d92e856c49b2ff0a05c4475e93754"
SORTED_ITEMS="f2c85dbe2efa7b158e0fff5fc1f802b3463f6f05b7010cdf0c801980cfd94f55"
NO={k:False for k in ("candidate_generated","external_model_called","research_admission_granted","mathematical_review_complete","proof_authority","novelty_certified","merge_authority","execution_authority","full_transitive_proof_dependencies_verified","current_packet_constructed","global_strict_three_category_constructed","hyperdescent_proved")}
def need(c,s):
 if not c:raise RuntimeError("HOLD: "+s)
def sha(b):return hashlib.sha256(b).hexdigest()
def dig(o):return sha(json.dumps(o,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode())
def read(p):return json.loads(p.read_bytes())
def save(p,o):
 with p.open("x",encoding="utf-8") as f:json.dump(o,f,sort_keys=True,ensure_ascii=False,indent=2);f.write("\n")
def put(p,b):
 with p.open("xb") as f:f.write(b)
def git(p,*args):return subprocess.check_output(["git","-C",str(p),*args],text=True).strip()
def fh(p):
 with p.open("rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
def zh(z,n):
 with z.open(n) as f:return hashlib.file_digest(f,"sha256").hexdigest()
def enc(o):return (json.dumps(o,sort_keys=True,ensure_ascii=False,indent=2)+"\n").encode()
def audit(inp,out,label):
 rid,jid,runner,head,aid,size,h,count,mh,conclusion=PINS[label]
 r=read(inp/(label+"-run.json"));j=read(inp/(label+"-job.json"));a=read(inp/(label+"-artifact.json"));p=inp/(label+".zip")
 need(r["id"]==rid and r["head_sha"]==head and r["status"]=="completed" and r["conclusion"]==conclusion and r["run_attempt"]==1,"exact run "+label)
 need(j["id"]==jid and j["run_id"]==rid and j["head_sha"]==head and j["runner_id"]==runner and j["runner_name"] and j["status"]=="completed" and j["conclusion"]==conclusion and j["run_attempt"]==1,"actual job "+label)
 steps={s["name"]:s["conclusion"] for s in j["steps"]}
 for k in ("Retrieve exact published catalog and certified parent evidence","Restore fixed Lean dependency workspace","Install pinned Lean","Restore exact newly published canonical cache","Require pinned dependencies and actual no-recompute import","Exact source recall and actual 90-theorem Lean MCP reobservation","Reobserve canonical main before publication","Preserve actual source retrieval, raw type and MCP observations or HOLD"):
  need(steps.get(k)=="success","actual job stage "+label+" "+k)
 if label=="independent":
  need(steps.get("Audit exact successful R3 archive and actual distinct runner")=="success" and steps.get("Compare all 498 exact fresh observations and native leaf")=="failure" and all(s["conclusion"]==("failure" if s["name"]=="Compare all 498 exact fresh observations and native leaf" else "success") for s in j["steps"]),"exact independent comparator failure only")
 else:need(all(s["conclusion"]=="success" for s in j["steps"]),"all original sandbox steps")
 need(a["id"]==aid and a["workflow_run"]["id"]==rid and a["workflow_run"]["head_sha"]==head and not a["expired"] and a["size_in_bytes"]==size and a["digest"]=="sha256:"+h and p.stat().st_size==size and fh(p)==h,"actual ZIP "+label)
 z=zipfile.ZipFile(p)
 ns=z.namelist();need(len(ns)==len(set(ns))==count,"ZIP inventory "+label)
 mm={n:zh(z,n) for n in ns}
 need(dig(mm)==mh,"every streamed member SHA and CRC "+label)
 save(out/(label+"-member-map.json"),mm)
 return z,mm,j
def payload(b):
 x=json.loads(b);need(enc(x)==b,"original exact JSON envelope encoding")
 need(set(x)=={"jsonrpc","id","result"} and x["jsonrpc"]=="2.0" and x["id"]==128,"exact original JSON-RPC envelope")
 r=x["result"];need(set(r)=={"isError","structuredContent","content"} and r["isError"] is False and len(r["content"])==1 and set(r["structuredContent"])=={"result"},"exact response envelope")
 c=r["content"][0];need(set(c)=={"type","text"} and c["type"]=="text","one raw text view")
 t=json.loads(c["text"]);s=r["structuredContent"]["result"]
 need(t==s and json.dumps(t,ensure_ascii=False,indent=2)==c["text"],"text and structured exact original encoding")
 need(set(s)=={"partial","still_elaborating_lines","success","timed_out","items","failed_dependencies"} and s["partial"] is False and s["still_elaborating_lines"] is None and s["success"] is True and s["timed_out"] is False and s["failed_dependencies"]==[],"complete diagnostic response")
 items=s["items"];need(len(items)==9 and sorted(q["line"] for q in items)==list(range(3,12)),"exact nine unique diagnostic positions")
 for q in items:
  need(set(q)=={"severity","message","line","column","lean_tags"} and q["severity"]=="info" and q["column"]==1 and q["lean_tags"] is None and isinstance(q["message"],str) and q["message"],"information-only exact item")
 return x,t,s
def permute(raw,order):
 x,t,s=payload(raw);by={q["line"]:q for q in s["items"]};bt={q["line"]:q for q in t["items"]}
 need(sorted(order)==sorted(by) and len(order)==len(set(order))==9,"bijection of positions")
 s["items"]=[by[k] for k in order];t["items"]=[bt[k] for k in order]
 x["result"]["content"][0]["text"]=json.dumps(t,ensure_ascii=False,indent=2)
 return enc(x)
def main(harness,inp,out):
 need(git(harness,"rev-parse","HEAD^")==PARENT,"fixed comparator parent")
 for path,blob in (("scripts/qi_v686_higher_incidence_kernel_independent_r3.py","ddc0296f0ea2e36f39766d42c9bc88ba3869f2bf"),("scripts/qi_v686_higher_incidence_kernel_reobserve_r3.py","f72f7a85541190d2a02a2895439212d836f81023")):
  need(git(harness,"rev-parse",PARENT+":"+path)==git(harness,"hash-object",path)==blob,"unchanged evaluator/comparator")
 need(read(inp/"main-before.json")["object"]["sha"]==BASE and read(inp/"main-commit.json")["tree"]["sha"]==TREE,"fixed canonical main")
 s,sm,sj=audit(inp,out,"sandbox");i,im,ij=audit(inp,out,"independent")
 try:
  need(sj["runner_id"]!=ij["runner_id"] and sj["runner_name"]!=ij["runner_name"] and ij["started_at"]>=sj["completed_at"],"actual distinct Lean runners")
  current=read(inp/"audit-jobs.json")["jobs"];own=[q for q in current if q["name"]=="comparison_audit"];need(len(own)==1,"current audit job");own=own[0]
  need(own["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and own["head_sha"]==git(harness,"rev-parse","HEAD") and own["runner_id"]>0 and own["runner_id"] not in (sj["runner_id"],ij["runner_id"]) and own["runner_name"] not in (sj["runner_name"],ij["runner_name"]) and own["started_at"]>=ij["completed_at"],"third audit runner distinct")
  sr=previous.verify(s);ir=previous.verify(i)
  need(sr==ir and s.read("reobservation-receipt.json")==i.read("reobservation-receipt.json") and sr["receipt_digest"]==previous.RECEIPT,"same actual evaluation receipts")
  need(s.read("native-v685-canonical-leaf.olean")==i.read("native-v685-canonical-leaf.olean") and zh(s,"native-v685-canonical-leaf.olean")==previous.NATIVE,"exact native leaf")
  pa=json.loads(i.read("independent-parent-audit.json"));need(pa["status"]=="EXACT_R3_PARENT_AUDITED" and pa["member_sha256"]==sm and pa["distinct_actual_runner"] and pa["sandbox_runner_id"]==sj["runner_id"] and pa["independent_runner_id"]==ij["runner_id"] and pa["sandbox_job"]==sj["id"] and pa["independent_job"]==ij["id"] and pa["sandbox_receipt_digest"]==sr["receipt_digest"],"saved original runner binding")
  fail=json.loads(i.read("independent-post-failure.json"));need(fail["status"]=="HOLD" and fail["obstruction"]=="RuntimeError('HOLD: exact replay member mismatch')" and all(fail[k] is False for k in previous.NO),"preserve original exact-comparator HOLD")
  comp=json.loads(i.read("independent-exact-comparison.json"))
  required=set(sm)-previous.EXCLUDED
  need(len(required)==498 and comp["required_count"]==498 and comp["excluded_runtime_members"]==sorted(previous.EXCLUDED) and not comp["normalization_used"] and dig({n:sm[n] for n in required})==previous.STABLE,"original exact comparison requirements")
  need(set(im)==set(sm)|{"independent-parent-audit.json","independent-exact-comparison.json","independent-post-failure.json"},"all original members retained and exact extra evidence")
  matches={n:sm[n] for n in required if sm[n]==im[n]}
  mismatches=[{"member":n,"expected_sha256":sm[n],"actual_sha256":im[n]} for n in sorted(required-set(matches))]
  need(matches==comp["matches"] and len(matches)==497 and dig(matches)==EXACT and mismatches==comp["mismatches"]==[{"member":MEMBER,"expected_sha256":LEFT,"actual_sha256":RIGHT}],"497 raw exact plus the single pinned exception")
  need({n for n in sm if sm[n]!=im[n]}=={MEMBER},"even excluded runtime members preserved in this pair")
  raw_s,raw_i=s.read(MEMBER),i.read(MEMBER)
  need(sha(raw_s)==LEFT and sha(raw_i)==RIGHT,"fixed distinct raw bytes")
  _,_,ps=payload(raw_s);_,_,pi=payload(raw_i)
  order_s=[q["line"] for q in ps["items"]];order_i=[q["line"] for q in pi["items"]]
  need(order_s==[4,5,6,7,8,9,10,11,3] and order_i==[3,4,5,6,7,8,9,10,11],"actual observed permutation")
  items=sorted(ps["items"],key=lambda q:q["line"])
  need(items==sorted(pi["items"],key=lambda q:q["line"]) and dig(items)==SORTED_ITEMS,"all nine complete items exactly equal by source position")
  need(permute(raw_s,order_i)==raw_i and permute(raw_i,order_s)==raw_s,"bidirectional reconstruction of entire original byte streams")
  selection=json.loads(s.read("selection.json"));groups=list(dict.fromkeys(q["path"] for q in selection));need(len(groups)==28 and groups[21]=="formal/Kuu/F112/PolygonNativeC60RootLocalContextChargeV6_82.lean","exact affected module")
  names=[q["name"] for q in selection if q["path"]==groups[21]];need(len(names)==9 and all(q["message"].startswith("@"+names[q["line"]-3]+" :") for q in items),"all nine diagnostic items bound to actual selected theorem lines")
  probe=s.read("ImportedRecall_21.lean").decode().splitlines();need(len(probe)==11 and all(probe[q["line"]-1]=="#check @"+names[q["line"]-3] for q in items),"exact imported source locations")
  put(out/"sandbox-mcp-diagnostics-21.raw.json",raw_s);put(out/"independent-mcp-diagnostics-21.raw.json",raw_i)
  put(out/"original-independent-post-failure.json",i.read("independent-post-failure.json"))
  put(out/"original-independent-exact-comparison.json",i.read("independent-exact-comparison.json"))
  save(out/"exact-497-member-map.json",matches)
  witness={"member":MEMBER,"source_path":groups[21],"sandbox_raw_sha256":LEFT,"independent_raw_sha256":RIGHT,"sandbox_order":order_s,"independent_order":order_i,"position_bijection":[order_s.index(line) for line in order_i],"item_sha256_by_line":{str(q["line"]):dig(q) for q in items},"all_nine_complete_items_sha256":SORTED_ITEMS,"raw_reconstruction_both_directions":True,"text_structured_views_both_valid":True,"all_other_raw_required_members_identical":True,"only_information_order_differs":True,"general_normalization_allowed":False,"raw_files_overwritten":False}
  save(out/"diagnostic-permutation-witness.json",witness)
  result={"status":"CURRENT_SCOPE_REOBSERVATION_INDEPENDENT_COMPARISON_REPAIRED","source_head":BASE,"source_tree":TREE,"sandbox_run":sj["run_id"],"sandbox_job":sj["id"],"sandbox_runner_id":sj["runner_id"],"sandbox_artifact":PINS["sandbox"][4],"sandbox_member_map_digest":PINS["sandbox"][8],"sandbox_receipt_digest":sr["receipt_digest"],"independent_evaluation_run":ij["run_id"],"independent_evaluation_job":ij["id"],"independent_evaluation_runner_id":ij["runner_id"],"independent_evaluation_artifact":PINS["independent"][4],"independent_evaluation_member_map_digest":PINS["independent"][8],"original_independent_workflow_conclusion":"failure","original_exact_byte_gate_passed":False,"comparison_audit_run":own["run_id"],"comparison_audit_job":own["id"],"comparison_audit_runner_id":own["runner_id"],"comparison_audit_head":own["head_sha"],"distinct_actual_lean_runners":True,"third_audit_runner_distinct":True,"selected_count":90,"historical_reobserved":76,"v685_new_theorems":14,"direct_digest":sr["direct_digest"],"mcp_digest":sr["mcp_digest"],"native_leaf_sha256":sr["native_leaf_sha256"],"native_leaf_byte_equal":True,"staged_input_checkpoints":104,"exact_raw_members":497,"exact_raw_member_map_digest":EXACT,"permutation_equivalent_members":1,"all_required_members_accounted_for":498,"permutation_witness_digest":dig(witness),"normalization_used_for_raw_hash_equality":False,"new_lean_evaluation_in_audit":False,"original_failure_preserved":True,"independent_evaluation_replay_succeeded":True,"comparison_audit_succeeded":True,"independent_ci_original_run":False,"packet_construction_requires_explicit_repaired_comparison_receipt":True,**NO}
  result["receipt_digest"]=dig(result);save(out/"independent-comparison-repair-receipt.json",result)
  print("QI_V686_R3A_COMPARISON_REPAIRED",result["receipt_digest"],flush=True)
 finally:s.close();i.close()
if __name__=="__main__":
 h,inp,out=map(lambda p:Path(p).resolve(),sys.argv[1:4])
 try:main(h,inp,out)
 except Exception as e:save(out/"comparison-audit-failure.json",{"status":"HOLD","obstruction":repr(e),**NO});raise

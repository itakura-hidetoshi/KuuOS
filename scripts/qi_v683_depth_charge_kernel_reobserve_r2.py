#!/usr/bin/env python3
"""R2 exact new-scope kernel reobservation with certified absent-only recovery.
No new mathematical theorem, no provider call, no authority escalation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import collections,gzip,hashlib,json,os,re,subprocess,sys,zipfile
from pathlib import Path
BASE="d6ce707c07ccf580c707a6ee61e4d4de82386a1d"
TREE="45d894f3884a0d18a457765c053859018ec0a15f"
CAT="8c961402733b4d1000873098661f1244ea8c6a181736824bb037a459f19523a1"
OLD="f4edff15c5d1e5de6e0c44b9925049f9b3874467fab36b14038f4b8af97f3877"
P="qi-v681-kernel-reobserve/"
V9="qi-v681-packet-v09/"
NS="Kuu.F112.Physical."
PINS={
 "catalog":(49181891516,16704850869,5091945,"adc130743174f59ad0e1d99a47763babe0c010a607421474fea6f5aba69bdf7c",BASE,6),
 "packet":(49119471898,16678522694,373104,"117553a0e6aa2028aa5982e10415991c8934fe9c290de49058e932207f06b978",None,53),
 "old-kernel":(49114891697,16677736433,38019783,"adbe68034725e1df7f9b69846fd313b1cf9bf9fbda19d1521ddb136dce26c356","18d0982ff6228cc31dbf1116469d00fca4c22f56",270),
 "new-proof":(49179061183,16702923174,172750,"0deaa2ff2a1e0f9bc85dcf8dd11dba7a0c07892b1335cc34dbe045e7a7fea925","5738c008abb74373bde13d95afb7acd9dac78ed9",39)}
EXTRA=[
 ("PolygonNativeC60RootLocalContextChargeV6_82.lean","f0067cccc75a557372d0797242c1e30da01a43d5",[
 "nativeV682RootCharge_trans","nativeV682RootCharge_original_sound","nativeV682RootCharge_p92_sound","nativeV682RootCharge_seam_sound","nativeV682RootCharge_structural_sound","nativeV682RootCharge_factor","nativeV682LeftEmbedding_noComparison","nativeV682RightEmbedding_noComparison","nativeV682SquareLeft_ne_horizontal_class"]),
 ("PolygonNativeC60AQFullPentagonPhysicalNativeGK4WCastChargeInvariant.lean","ae2fd0f9005465a83d76d1d1105c641870ee48c9",["nativeGK4W_charge_trans","nativeGK4W_charge_assocNaturality","nativeGK4W_structural_charge_sound"]),
 ("PolygonNativeC60AQFullPentagonPhysicalNativeGK4NGeneralSeamObserverDescent.lean","0df8786b33d2c777aa3b82aa4c232c9fd519f1f5",["nativeGK4N_rawComparison_sound","nativeGK4N_raw_factor_iff_two_generators"]),
 ("PolygonNativeC60AQFullPentagonPhysicalNativeGK4EQuotientInfiniteFiber.lean","f7ae6064d03e0f00ef0a700c6ce4194c30f1396a",["nativeGK4EStructuralRouteClass_eq_iff"]),
 ("PolygonNativeC60AQFullPentagonPhysicalNativeGK4FTwoInfiniteQuotientFibers.lean","bc47dd37a8d0f51e9820575526fe43fadc9abb9c",["nativeGK4F_physical_north_structural_not_subsingleton"])]
QUERIES=[
 ("depth charge route",["depth","charge","route"]),
 ("context charge route",["context","charge","route"]),
 ("root charge route",["root","charge","route"]),
 ("depth weight route",["depth","weight","route"]),
 ("naturality route p92",["naturality","route","p92"]),
 ("structural route observer",["observer","structural","route"])]
KEYS=("type_expr_sha256","type_pretty","universe_parameters","type_constants","proof_constants","axioms","original_source_sha256")
FLAGS={k:False for k in ("candidate_generated","external_model_called","research_admission_granted","mathematical_review_complete","proof_authority","novelty_certified","merge_authority","execution_authority","full_transitive_proof_dependencies_verified","independent_ci")}
def need(x,s):
 if not x:raise RuntimeError("HOLD: "+s)
def sha(b):return hashlib.sha256(b).hexdigest()
def digest(o):return sha(json.dumps(o,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode())
def read(p):return json.loads(p.read_bytes())
def save(p,x):
 with p.open("x",encoding="utf-8") as f:json.dump(x,f,sort_keys=True,ensure_ascii=False,indent=2);f.write("\n")
def put(p,b):
 p.parent.mkdir(parents=True,exist_ok=True)
 with p.open("xb") as f:f.write(b)
def git(root,*a):return subprocess.check_output(["git","-C",str(root),*a],text=True).strip()
def sealed(r,pin):
 need(r["receipt_digest"]==pin==digest({k:v for k,v in r.items() if k!="receipt_digest"}),"prior receipt")
def archive(inp,out,label):
 rid,aid,size,h,head,count=PINS[label]
 r=read(inp/(label+"-run.json"));a=read(inp/(label+"-artifact.json"));p=inp/(label+".zip")
 need(r["id"]==rid and r["status"]=="completed" and r["conclusion"]=="success" and (head is None or r["head_sha"]==head),"run "+label)
 need(a["id"]==aid and a["workflow_run"]["id"]==rid and a["workflow_run"]["head_sha"]==r["head_sha"] and not a["expired"] and a["size_in_bytes"]==size and a["digest"]=="sha256:"+h,"artifact "+label)
 with p.open("rb") as f:actual=hashlib.file_digest(f,"sha256").hexdigest()
 need(p.stat().st_size==size and actual==h,"ZIP bytes "+label)
 z=zipfile.ZipFile(p);need(len(z.namelist())==len(set(z.namelist()))==count and z.testzip() is None,"CRC "+label)
 save(out/(label+"-byte-audit.json"),{"run":rid,"artifact":aid,"head":r["head_sha"],"sha256":actual,"size":size,"crc_members":count})
 return z
def structured(raw):
 r=raw["result"];need(r["isError"] is False,"MCP error")
 x=r["structuredContent"]
 if set(x)=={"result"}:x=x["result"]
 need([json.loads(q["text"]) for q in r["content"] if q["type"]=="text"]==[x],"MCP response shape")
 return x
def axes(xs):return sorted(x if isinstance(x,str) else x["name"] for x in xs)
def main(root,inp,out):
 need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE and read(inp/"main.json")["object"]["sha"]==BASE,"canonical scope")
 need(not git(root,"status","--porcelain","--untracked-files=no"),"canonical tracked clean")
 sys.path.insert(0,str(root))
 from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import build_catalog,search_catalog
 from runtime.kuuos_codeai_prior_proof_subject_gate_v0_2 import recall_subject
 from runtime.kuuos_codeai_prior_proof_recall_gate_v0_1 import git_blob,scan
 from scripts.codeai_prior_proof_kernel_recall_v0_4 import suffix,read_direct,canonical_direct_options
 from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,DISABLED_DURING_PROBE,call_tool,server_version,tool_map
 z={k:archive(inp,out,k) for k in PINS}
 try:
  cz=z["catalog"];obs=json.loads(cz.read("observation.json"));catalog=json.loads(gzip.decompress(cz.read("catalog.json.gz")))
  need(obs["source_head"]==BASE and obs["source_tree"]==TREE and obs["scope"]=="canonical_main" and catalog["catalog_digest"]==CAT and build_catalog(root,obs)==catalog,"rebuilt exact current catalog")
  need(catalog["lean_source_file_count"]==2897 and catalog["named_declaration_preview_count"]==35253 and catalog["parse_gap_count"]==0,"catalog inventory")
  save(out/"observation.json",obs)
  mz=z["packet"];pr=json.loads(mz.read(V9+"current-kernel-packet-v0_9-r1.json"));mr=json.loads(mz.read("qi-v681-packet-v09-independent/mechanism-independent-receipt.json"))
  sealed(mr,"ddcda36ac4e31b09630ddbd43878073ecd1d5fa8af47f8ce99ce8da0141d9dbc")
  need(digest(pr)==OLD and mr["packet_gate_independent_ci"] is True and mr["packet_digest"]==OLD and pr["source_head"]=="393dbaec6e6cf8edbca0b6d3cbf833ebacb45eb8","historical v0.9 packet")
  need(len(mr["exact_output_sha256"])==32 and all(sha(mz.read(V9+n))==h for n,h in mr["exact_output_sha256"].items()),"v0.9 mechanism exact outputs")
  old={x["name"]:x for x in pr["observations"]};need(len(old)==52,"historical 52")
  oz=z["old-kernel"]
  rawmap={**pr["exact_member_sha256"],**pr["raw_mcp_exact_sha256"]}
  need(len(rawmap)==235 and all(sha(oz.read(P+n))==h for n,h in rawmap.items()),"old 235 raw outputs")
  nz=z["new-proof"];nr=json.loads(nz.read("independent-receipt.json"))
  sealed(nr,"53f28e1509663dccce63fad8855ddac7057ab971bc04528de62e5905fb217025")
  need(nr["status"]=="INDEPENDENT_SUCCESS" and nr["independent_ci"] is True and nr["distinct_runner"] and nr["declaration_count"]==10 and nr["theorem_count"]==9,"v6.82 independent leaf")
  sourcepath="formal/Kuu/F112/"+EXTRA[0][0]
  need((root/sourcepath).read_bytes()==nz.read("candidate-source.lean") and git_blob((root/sourcepath).read_bytes())==EXTRA[0][1],"merged exact source")
  save(out/"parent-observations.json",{"old_packet":OLD,"old_count":52,"old_raw_output_count":235,"mechanism_output_count":32,"v682_receipt":nr["receipt_digest"],"old_source_scope_relabelled":False,**FLAGS})
  files={f["path"]:f for f in catalog["files"]}
  # A broad concept retrieval, and all exact source bytes for every hit.
  work={};paths=set();qs=[]
  for i,(q,t) in enumerate(QUERIES):
   x=search_catalog(catalog,q,terms=t,limit=500);save(out/f"library-{i}.json",x);qs.append({"query":q,"status":x["status"],"hits":x["total_hits"],"omitted":x["omitted_hits"],"receipt_digest":x["receipt_digest"]})
   for d in x["hits"]:
    paths.add(d["path"]);work[d["id"]]=d
  subject=recall_subject(root,BASE,"C60 F45 P92B depth charge context route naturality")
  save(out/"subject-receipt.json",subject)
  paths.update(a["path"] for a in subject["anchors"])
  if subject["lexical_receipt"]:paths.update(h["path"] for h in subject["lexical_receipt"]["hits"])
  literal=scan(root,BASE,["gk4wCastCharge","nativeV682RootCharge","nativeF54P90AssocNaturalityLeftRoute","nativeF54P90AssocNaturalityRightRoute","NativeF55P92AssocComparison.assocNaturality"])
  save(out/"literal-receipt.json",literal);paths.update(h["path"] for h in literal["hits"])
  for n in ("PolygonNativeF54DepthRoutes.lean","PolygonNativeF54Chains.lean","PolygonNativeF55Presented.lean","PolygonNativeF55Square.lean","PolygonNativeF55P90TripleRouteNaturalityBoundary.lean","PolygonNativeF55P92ExplicitAssocNaturalityPresentation.lean","PolygonNativeF55P94DK5TypedStructuralSeam.lean"):
   paths.add("formal/Kuu/F112/"+n)
  paths.update("formal/Kuu/F112/"+p for p,_,_ in EXTRA)
  inventory=[]
  for p in sorted(paths):
   b=(root/p).read_bytes();need(git_blob(b)==files[p]["blob"],"exact retrieval source "+p)
   put(out/"review-sources"/p,b);inventory.append({"path":p,"blob":git_blob(b),"sha256":sha(b)})
  save(out/"source-inventory.json",inventory)
  save(out/"declaration-worklist.json",sorted(work.values(),key=lambda x:(x["path"],x["line"],x["id"])))
  save(out/"research-recall-summary.json",{"source_head":BASE,"source_tree":TREE,"catalog_digest":CAT,"queries":qs,"unique_retrieved_declarations":len(work),"complete_source_files":len(inventory),"subject_status":subject["status"],"subject_anchors":len(subject["anchors"]),"literal_hits":len(literal["hits"]),"unreviewed_declarations":len(work),"old_supplemental_unresolved":475,"old_transport_unresolved":440,**FLAGS})
  # New kernel observations use original source-local proof values, not old olean/packet labels.
  def bind(path,n,refs):
   f=files[path];raw=(root/path).read_bytes();short=n.rsplit(".",1)[-1]
   need(git_blob(raw)==f["blob"],"selected blob "+path)
   q=search_catalog(catalog,short,terms=[short],limit=500)
   hits=[d for d in q["hits"] if d["path"]==path and d["kind"]=="theorem" and d["name_lexical"]==short]
   need(q["status"]=="REVIEW_REQUIRED" and len(hits)==1,"selected theorem "+n)
   d=hits[0]
   return {"name":n,"path":path,"blob":f["blob"],"module":f["module_path_lexical"],"line":d["line"],"lexical_id":d["id"],"signature_preview_digest":d["signature_digest"],"lexical_receipt_digest":q["receipt_digest"],"expected_direct_refs":refs}
  groups=collections.defaultdict(list)
  for n,r in old.items():
   i=int(r["full_type_repr_location"]["member"].split("direct-")[-1].split(".")[0])
   groups[i].append(r)
  need(set(groups)==set(range(21)),"old 21 groups")
  plans=[]
  for i in range(21):
   rs=groups[i];path=rs[0]["path"];need(all(x["path"]==path for x in rs),"old group path")
   raw=(root/path).read_bytes();historical=oz.read(P+f"LocalRecall_{i}.lean")
   need(historical.startswith(raw) and sha(raw)==rs[0]["original_source_sha256"],"old source bytes")
   tail=historical[len(raw):].decode();order=re.findall(r"(?m)^#check @([A-Za-z0-9_'.]+)$",tail)
   need(set(order)=={x["name"] for x in rs} and len(order)==len(rs) and raw+suffix(order).encode()==historical,"old exact source-local probe")
   sel=[bind(path,n,old[n]["expected_direct_refs"]) for n in order]
   for s in sel:
    prev=old[s["name"]]
    need(all(s[k]==prev[k] for k in ("blob","line","lexical_id","signature_preview_digest","module","path")),"old source identity "+s["name"])
   plans.append((path,sel,historical))
  for n,blob,names in EXTRA:
   path="formal/Kuu/F112/"+n;raw=(root/path).read_bytes();need(git_blob(raw)==blob,"extra source")
   ss=[bind(path,NS+x,[]) for x in names]
   plans.append((path,ss,raw+suffix([s["name"] for s in ss]).encode()))
  sel=[s for _,ss,_ in plans for s in ss];need(len(sel)==len({s["name"] for s in sel})==68,"selected 68 theorem inventory")
  save(out/"selection.json",sel)
  opts=canonical_direct_options((root/"lakefile.toml").read_bytes());save(out/"canonical-direct-options.json",opts)
  def inputs():
   d={}
   for path,ss,_ in plans:
    o=root/".lake/build/lib/lean"/(ss[0]["module"].replace(".","/")+".olean")
    need(o.is_file(),"published module missing "+ss[0]["module"])
    d[path]={"source_sha256":sha((root/path).read_bytes()),"module":ss[0]["module"],"olean_sha256":sha(o.read_bytes())}
   return d
  from qi_v683_depth_charge_recovery_r2 import replay_failure,recover,after as verify_recovered_inputs_after
  replay_failure(inp,out)
  recovery=recover(root,inp,out,oz)
  before=inputs();save(out/"selected-inputs-before.json",before)
  scratch=root/"artifacts/qi-v678-kernel-reobserve-r1";scratch.mkdir(parents=True,exist_ok=False)
  rows=[];raw_old_matches=[]
  for i,(path,ss,appended) in enumerate(plans):
   target=scratch/f"LocalRecall_{i}.lean";put(target,appended);put(out/target.name,appended)
   log=out/f"direct-{i}.log"
   with log.open("xb") as f:
    p=subprocess.run(["lake","env","lean",*opts,str(target.relative_to(root))],cwd=root,stdout=f,stderr=subprocess.STDOUT,timeout=1500)
   need(p.returncode==0,"actual direct "+path)
   lb=log.read_bytes();rr=read_direct(lb.decode(),ss)
   for row in rr:
    n=row["name"];row.update(original_source_sha256=sha((root/path).read_bytes()),scratch_source_sha256=sha(appended),compiler_log_sha256=sha(lb))
    row.pop("type_expr_repr")
    if n in old:need(all(row[k]==old[n][k] for k in KEYS),"old exact kernel expression drift "+n)
    elif path==sourcepath:need(row["axioms"]==nr["axioms"][n.rsplit(".",1)[-1]],"certified v682 axiom map "+n)
   if i<21:raw_old_matches.append({"group":i,"exact_raw_log_match":lb==oz.read(P+f"direct-{i}.log"),"historical_source_probe_exact":True})
   rows.extend(rr);save(out/f"direct-group-{i}.json",rr)
   print("QI_V683_DIRECT",i,path,len(rr),flush=True)
  rows.sort(key=lambda x:x["name"]);by={x["name"]:x for x in rows}
  need(len(by)==68 and set(old)<=set(by),"direct inventory")
  save(out/"direct-observations-compact.json",rows);save(out/"old-raw-log-comparison.json",raw_old_matches)
  launch=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
  server_version(launch[:-2],root)
  c=MCPClient(launch,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,"LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=2550)
  m=[]
  try:
   init=c.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v683-current-kernel","version":"1"}})
   save(out/"mcp-init.json",init);need(init["result"]["serverInfo"]["version"]=="0.30.0","MCP pin")
   c.notify("notifications/initialized")
   need({"lean_diagnostic_messages","lean_hover_info","lean_verify"}<=set(tool_map(c.request("tools/list"))),"MCP tools")
   for i,(path,ss,_) in enumerate(plans):
    names=[s["name"] for s in ss];probe="import "+ss[0]["module"]+"\n\n"+"\n".join("#check @"+n for n in names)+"\n"
    target=scratch/f"ImportedRecall_{i}.lean";put(target,probe.encode());put(out/target.name,probe.encode());rel=str(target.relative_to(root))
    r=call_tool(c,"lean_diagnostic_messages",{"file_path":rel,"timeout_s":2400});save(out/f"mcp-diagnostics-{i}.json",r);d=structured(r)
    need(d["success"] is True and d["partial"] is False and d["timed_out"] is False and d["failed_dependencies"]==[] and all(x["severity"] not in ("error","warning") for x in d["items"]),"actual MCP complete "+path)
    for j,n in enumerate(names):
     col=len("#check @")+len(n)-len(n.rsplit(".",1)[-1])+1
     hr=call_tool(c,"lean_hover_info",{"file_path":rel,"line":3+j,"column":col})
     vr=call_tool(c,"lean_verify",{"file_path":rel,"theorem_name":n,"scan_source":False})
     save(out/f"mcp-hover-{i}-{j}.json",hr);save(out/f"mcp-verify-{i}-{j}.json",vr)
     h,v=structured(hr),structured(vr)
     need(isinstance(h["info"],str) and n.rsplit(".",1)[-1] in h["info"] and all(x["severity"] not in ("error","warning") for x in h["diagnostics"]) and axes(v["axioms"])==by[n]["axioms"] and v["warnings"]==[],"actual MCP theorem "+n)
     m.append({"name":n,"axioms":by[n]["axioms"],"source_blob":by[n]["blob"],"type_expr_sha256_from_direct":by[n]["type_expr_sha256"],"hover_type_and_docs":h["info"]})
    print("QI_V683_REAL_MCP",i,path,len(names),flush=True)
  finally:c.close()
  m.sort(key=lambda x:x["name"]);need(len(m)==68 and {x["name"] for x in m}==set(by),"MCP inventory");save(out/"mcp-observations.json",m)
  after=inputs();need(after==before and not git(root,"status","--porcelain","--untracked-files=no") and build_catalog(root,obs)==catalog,"input stability");save(out/"selected-inputs-after.json",after)
  verify_recovered_inputs_after(root,out,recovery)
  r={"status":"CURRENT_SCOPE_REOBSERVATION_SANDBOX_SUCCESS","r1_failure_exact_reassessed":True,"certified_absent_only_recovery":True,"historical_input_map_stable":True,"source_head":BASE,"source_tree":TREE,"catalog_digest":CAT,"predecessor_packet_digest":OLD,"historical_reobserved":52,"v682_new_theorems":9,"additional_prerequisites":7,"selected_count":68,"direct_count":len(rows),"real_mcp_count":len(m),"direct_digest":digest(rows),"mcp_digest":digest(m),"source_inventory_digest":digest(inventory),"old_raw_log_exact_count":sum(x["exact_raw_log_match"] for x in raw_old_matches),"raw_type_expression_hashes_equal_for_old":True,"normalized_hashes_used":False,"old_packet_relabelled":False,"selected_module_inputs_stable":True,"whole_source_catalog_stable":True,"current_packet_constructed":False,"review_complete":False,**FLAGS}
  r["receipt_digest"]=digest(r);save(out/"reobservation-receipt.json",r);print("QI_V683",r["receipt_digest"],flush=True)
 finally:
  for a in z.values():a.close()
if __name__=="__main__":
 root,inp,out=map(lambda p:Path(p).resolve(),sys.argv[1:4]);out.mkdir(parents=True,exist_ok=True)
 try:main(root,inp,out)
 except Exception as e:save(out/"failure.json",{"status":"HOLD","obstruction":repr(e),**FLAGS});raise

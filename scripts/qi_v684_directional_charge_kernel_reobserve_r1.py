#!/usr/bin/env python3
"""v6.84 R1 exact new-scope kernel reobservation with certified absent-only recovery.
No new mathematical theorem, no provider call, no authority escalation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import collections,gzip,hashlib,json,os,re,subprocess,sys,zipfile
from pathlib import Path
BASE="699921d822f298cb7c7b6a7925963d4df2da4d04"
TREE="0f5fb44102f6ed4df85e562731b8658907be680a"
CAT="f798189d535423ed753e1fc83af52a63c942130a5180eb112e1ac1d7b448e1b2"
OLD="eb3374fb8c1f924a5964151e1050ac6e2d7484f079a7c9cd13eeb7779092bac7"
V10="qi-v683-packet-v010/"
QUERY="C60 F45 P92B depth charge context route naturality directional word support"
NS="Kuu.F112.Physical."
PINS={
 "catalog":(49222605686,16721730829,5093821,"e6b140be26cb8d9435a13a00ecac4d069225fe39160ed7848bd879cd5e0e541c",BASE,6),
 "packet":(49202529958,16713576513,300533,"f62abc26ddd492c274d59239956f34a39f6fb487550efee444b23e5117195b76","62dd39b4ec8e60188ddd44cf0e9aaf5a1ec42cc3",55),
 "old-kernel":(49190762834,16708264774,38518288,"c942c3a8b119fd467cdefd223d10f73239345c112d03248697f0313ce87e7089","7603b80de2a22c0a89fcfd3765a264a0a9429616",429),
 "new-proof":(49219795467,16720249523,589597,"afa1c56552fa7ed798314f3d8aa56b44a22b6b6f8ef0492b364b7efbd730039f","ba5955e77ebf297885458da83d9d3f86257b6443",54),
 "v681-kernel":(49114891697,16677736433,38019783,"adbe68034725e1df7f9b69846fd313b1cf9bf9fbda19d1521ddb136dce26c356","18d0982ff6228cc31dbf1116469d00fca4c22f56",270)}
EXTRA=[
 ("PolygonNativeC60DepthContextChargeV6_83.lean","41dbcf612229c1667b9a90cd031afc6400363eac",[
 "nativeV683_tail","nativeV683_linear","nativeV683_structural_sound","nativeV683_factor","nativeV683_north_depthStep","nativeV683_north_necessary","nativeV683_north_classification","nativeV683_coefficients_unique"])]
QUERIES=["charge context word","context weight","charge direction","context support","context idempotent","commutation context","support word","charge context depth","charge naturality p92","context left observer right","context descent word","charge context local root"]
COUNTS=[18,51,1,74,3,0,29,24,1,17,27,10]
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
  need(catalog["lean_source_file_count"]==2898 and catalog["named_declaration_preview_count"]==35265 and catalog["parse_gap_count"]==0,"catalog inventory")
  save(out/"observation.json",obs)
  mz=z["packet"];pr=json.loads(mz.read(V10+"current-kernel-packet-v0_10-r1.json"));mr=json.loads(mz.read("qi-v683-packet-v010-independent/mechanism-independent-receipt.json"))
  sealed(mr,"59e09569e1d6f9a7fb26c58b38bab2578f5282a331126d55777d9fd66482d04f")
  need(digest(pr)==OLD and mr["packet_gate_independent_ci"] is True and mr["packet_digest"]==OLD and pr["source_head"]=="d6ce707c07ccf580c707a6ee61e4d4de82386a1d" and pr["source_tree"]=="45d894f3884a0d18a457765c053859018ec0a15f","historical v0.10 packet")
  need(len(mr["exact_output_sha256"])==32 and all(sha(mz.read(V10+n))==h for n,h in mr["exact_output_sha256"].items()),"v0.10 mechanism exact outputs")
  old={x["name"]:x for x in pr["observations"]};need(len(old)==68,"historical 68")
  oz=z["old-kernel"];orr=json.loads(oz.read("independent-receipt.json"))
  sealed(orr,"4a9575a0d2235fe8a31c5e1586399fd6f176b9533b14c9144441ca6a24ad8698")
  need(orr["independent_ci"] and orr["distinct_actual_runner"] and orr["selected_count"]==68 and orr["source_head"]==pr["source_head"] and orr["source_tree"]==pr["source_tree"],"old independently observed kernel")
  rawmap=pr["exact_member_sha256"]
  need(len(rawmap)==411 and digest(rawmap)==orr["exact_member_map_digest"],"old 411 exact outputs map")
  for name,h in rawmap.items():
   with oz.open(name) as f:need(hashlib.file_digest(f,"sha256").hexdigest()==h,"historical raw output "+name)
  nz=z["new-proof"];nr=json.loads(nz.read("independent-receipt.json"))
  sealed(nr,"bf927f9a2484e5082679913aa656da40b4e84afdc8af9b0219de09e4d23dc37c")
  need(nr["status"]=="QI_V684_R3_INDEPENDENT_GREEN" and nr["independent_ci"] and nr["distinct_actual_runner"] and nr["declaration_count"]==12 and nr["individual_theorem_count"]==8 and nr["error_count"]==nr["warning_count"]==nr["sorryAx_count"]==0,"v6.83 independent proof")
  sourcepath="formal/Kuu/F112/"+EXTRA[0][0]
  need((root/sourcepath).read_bytes()==nz.read("candidate-source.lean") and git_blob((root/sourcepath).read_bytes())==EXTRA[0][1] and sha(nz.read("candidate.olean"))==nr["leaf"]["sha256"],"merged exact source and certified leaf")
  need(len(nr["exact_member_sha256"])==31 and all(sha(nz.read(n))==h for n,h in nr["exact_member_sha256"].items()),"v6.83 exact proof outputs")
  save(out/"parent-observations.json",{"old_packet":OLD,"old_count":68,"old_raw_output_count":411,"mechanism_output_count":32,"old_independent_receipt":orr["receipt_digest"],"v683_receipt":nr["receipt_digest"],"old_source_scope_relabelled":False,**FLAGS})
  files={f["path"]:f for f in catalog["files"]}
  # A broad concept retrieval, and all exact source bytes for every hit.
  work={};paths=set();qs=[]
  for i,q in enumerate(QUERIES):
   x=search_catalog(catalog,QUERY,terms=q.split(),limit=500);need(x["total_hits"]==COUNTS[i] and x["omitted_hits"]==0,"fixed preliminary query inventory "+q);save(out/f"library-{i}.json",x);qs.append({"query":q,"status":x["status"],"hits":x["total_hits"],"omitted":x["omitted_hits"],"receipt_digest":x["receipt_digest"]})
   for d in x["hits"]:
    paths.add(d["path"]);work[d["id"]]=d
  need(len(work)==234 and len(paths)==57 and digest(sorted(work))=="c842bf72c0971cb0e5ad7e85037fcfab4a9196ab6ade5a01afcbb01bca7f9349","preliminary union retained")
  subject=recall_subject(root,BASE,QUERY)
  save(out/"subject-receipt.json",subject)
  paths.update(a["path"] for a in subject["anchors"])
  if subject["lexical_receipt"]:paths.update(h["path"] for h in subject["lexical_receipt"]["hits"])
  literal=scan(root,BASE,["gk4wCastCharge","nativeV682RootCharge","nativeV683DepthCharge","nativeV683_north_classification","nativeF54P90AssocNaturalityLeftRoute","nativeF54P90AssocNaturalityRightRoute","NativeF55P92AssocComparison.assocNaturality"])
  save(out/"literal-receipt.json",literal);paths.update(h["path"] for h in literal["hits"])
  for n in ("PolygonNativeF54DepthRoutes.lean","PolygonNativeF54Chains.lean","PolygonNativeF55Presented.lean","PolygonNativeF55Square.lean","PolygonNativeF55P90TripleRouteNaturalityBoundary.lean","PolygonNativeF55P92ExplicitAssocNaturalityPresentation.lean","PolygonNativeF55P94DK5TypedStructuralSeam.lean"):
   paths.add("formal/Kuu/F112/"+n)
  paths.update("formal/Kuu/F112/"+p for p,_,_ in EXTRA)
  paths.update(["formal/Kuu/F112/PolygonNativeC60RootLocalContextChargeV6_82.lean","formal/Kuu/F112/PolygonNativeC60AQFullPentagonPhysicalNativeGK4WCastChargeInvariant.lean","formal/Kuu/F112/PolygonNativeC60AQFullPentagonPhysicalNativeGK4NGeneralSeamObserverDescent.lean","formal/Kuu/F112/PolygonNativeC60AQFullPentagonPhysicalNativeGK4EQuotientInfiniteFiber.lean"])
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
  need(set(groups)==set(range(26)),"old 26 groups")
  plans=[]
  for i in range(26):
   rs=groups[i];path=rs[0]["path"];need(all(x["path"]==path for x in rs),"old group path")
   raw=(root/path).read_bytes();historical=oz.read(f"LocalRecall_{i}.lean")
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
  sel=[s for _,ss,_ in plans for s in ss];need(len(sel)==len({s["name"] for s in sel})==76,"selected 76 theorem inventory")
  save(out/"selection.json",sel)
  opts=canonical_direct_options((root/"lakefile.toml").read_bytes());save(out/"canonical-direct-options.json",opts)
  def inputs():
   d={}
   for path,ss,_ in plans:
    o=root/".lake/build/lib/lean"/(ss[0]["module"].replace(".","/")+".olean")
    need(o.is_file(),"published module missing "+ss[0]["module"])
    d[path]={"source_sha256":sha((root/path).read_bytes()),"module":ss[0]["module"],"olean_sha256":sha(o.read_bytes())}
   return d
  from qi_v683_depth_charge_recovery_r2 import recover,after as verify_recovered_inputs_after
  recovery=recover(root,inp,out,z["v681-kernel"])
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
    elif path==sourcepath:need(row["axioms"]==nr["axioms"][n.rsplit(".",1)[-1]],"certified v683 axiom map "+n)
   if i<26:
    need(sha(lb)==rawmap[f"direct-{i}.log"],"old raw direct log drift "+str(i))
    raw_old_matches.append({"group":i,"exact_raw_log_match":True,"historical_source_probe_exact":True})
   rows.extend(rr);save(out/f"direct-group-{i}.json",rr)
   print("QI_V684_DIRECT",i,path,len(rr),flush=True)
  rows.sort(key=lambda x:x["name"]);by={x["name"]:x for x in rows}
  need(len(by)==76 and set(old)<=set(by),"direct inventory")
  save(out/"direct-observations-compact.json",rows);save(out/"old-raw-log-comparison.json",raw_old_matches)
  launch=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
  server_version(launch[:-2],root)
  c=MCPClient(launch,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,"LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=2550)
  m=[]
  try:
   init=c.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v684-current-kernel","version":"1"}})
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
    print("QI_V684_REAL_MCP",i,path,len(names),flush=True)
  finally:c.close()
  m.sort(key=lambda x:x["name"]);need(len(m)==76 and {x["name"] for x in m}==set(by),"MCP inventory");save(out/"mcp-observations.json",m)
  after=inputs();need(after==before and not git(root,"status","--porcelain","--untracked-files=no") and build_catalog(root,obs)==catalog,"input stability");save(out/"selected-inputs-after.json",after)
  verify_recovered_inputs_after(root,out,recovery)
  need(len(raw_old_matches)==26 and all(x["exact_raw_log_match"] for x in raw_old_matches),"all 26 historical raw logs")
  r={"status":"CURRENT_SCOPE_REOBSERVATION_SANDBOX_SUCCESS","prior_independent_observations_exact_reassessed":True,"certified_absent_only_recovery":True,"historical_input_map_stable":True,"source_head":BASE,"source_tree":TREE,"catalog_digest":CAT,"predecessor_packet_digest":OLD,"historical_reobserved":68,"v683_new_theorems":8,"additional_prerequisites":0,"selected_count":76,"direct_count":len(rows),"real_mcp_count":len(m),"direct_digest":digest(rows),"mcp_digest":digest(m),"source_inventory_digest":digest(inventory),"old_raw_log_exact_count":sum(x["exact_raw_log_match"] for x in raw_old_matches),"raw_type_expression_hashes_equal_for_old":True,"normalized_hashes_used":False,"old_packet_relabelled":False,"selected_module_inputs_stable":True,"whole_source_catalog_stable":True,"current_packet_constructed":False,"review_complete":False,**FLAGS}
  r["receipt_digest"]=digest(r);save(out/"reobservation-receipt.json",r);print("QI_V684",r["receipt_digest"],flush=True)
 finally:
  for a in z.values():a.close()
if __name__=="__main__":
 root,inp,out=map(lambda p:Path(p).resolve(),sys.argv[1:4]);out.mkdir(parents=True,exist_ok=True)
 try:main(root,inp,out)
 except Exception as e:save(out/"failure.json",{"status":"HOLD","obstruction":repr(e),**FLAGS});raise

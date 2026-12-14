#!/usr/bin/env python3
"""Qi v6.86 R1: exact new-scope 90-theorem reobservation, not packet relabelling.
No new theorem, provider call, admission or authority. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import collections,gzip,hashlib,json,os,re,subprocess,sys,zipfile
from pathlib import Path
BASE="2e2c66b6c31128f6a2e9d1270bd50645545c120a"
TREE="fa7121b00e960cc65cb8240ebe30a23e985cde9b"
CAT="e3f1dcd2124d0090ce8afb13ae7dd184e2a5de02d955d659b4df0fc4d0bbceaa"
OLD="ccb29026fa5f1f9a500f2582050e0a06a2e8b7eed0dc17ed4c2d4fc5891e9b0d"
OLD_BASE="699921d822f298cb7c7b6a7925963d4df2da4d04"
OLD_TREE="0f5fb44102f6ed4df85e562731b8658907be680a"
V11="qi-v684-packet-v011/"
NS="KUOS.Architecture.QiC60SharedEdgeV685."
NEW_PATH="formal/KUOS/Architecture/QiC60GenuineHigherIncidenceDescentV6_85.lean"
NEW_BLOB="a9dc969008027760b79c7bab875bbd0b72a047c8"
NEW_SHA="1fbd3bb86263a65aab4f295689cc1bebff99867e848851aadd2c2f99321af7cf"
NEW_LEAF="0166d7088aa36a9087ae10c34f9b3c6d0409f0e8c9908f48854d3ebeadc2a507"
NEW_NAMES=["selectedV685Hom_ext","selectedV685Reverse_reverse","selectedV685Balance","selectedV685Thicken_weight","selectedV685Thicken_square_ne","selectedV685NoThickeningHom","selectedV685NoThinningHom","selectedV685Lift_fac","selectedV685Lift_uniq","selectedV685GlobalNoThickeningHom","selectedV685GlobalNoThinningHom","selectedV685SelfSquareWeight","selectedV685SelfThickSquareWeight","selectedV685SelfGlobalObstruction"]
PINS={
 "catalog":(49282708583,16749057627,5100203,"c9af843018d515805275d36a7e8f736f09680753686af7c569e816fef92f935e",BASE,6),
 "packet":(49247472995,16732770576,303871,"4030d98f8a43810f2849edc33f398caa52bd32af044cd54c744262f4267a1fe8","d7e3092e0b02e2b256c603ff3ab701c01629503d",54),
 "old-kernel":(49240449974,16730193577,38587377,"01ebf41c391b934c9a624fb9d7e784fbfabc079c1348b67388c014f2dc939e70","c82b9998bd55132095056668e743a93043e99a97",458),
 "new-proof":(49275041574,16747520097,1199027,"680e5593bf71a849568ed00c7eb261c59424c58d8b52d62de775c1f563f3575c","1d6a210078e62070533595c1334e47775743c415",91),
 "v681-kernel":(49114891697,16677736433,38019783,"adbe68034725e1df7f9b69846fd313b1cf9bf9fbda19d1521ddb136dce26c356","18d0982ff6228cc31dbf1116469d00fca4c22f56",270)}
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
  need(catalog["lean_source_file_count"]==2899 and catalog["named_declaration_preview_count"]==35310 and catalog["parse_gap_count"]==0,"catalog inventory")
  save(out/"observation.json",obs)
  mz=z["packet"];pr=json.loads(mz.read(V11+"current-kernel-packet-v0_11-r1.json"));mr=json.loads(mz.read("qi-v684-packet-v011-independent/mechanism-independent-receipt.json"))
  sealed(mr,"2b156d8110be9de02754dae8176d9f7abd9e01404a8d90919da29365cbfb74f3")
  need(digest(pr)==OLD and mr["packet_gate_independent_ci"] is True and mr["distinct_actual_runner"] is True and mr["construction_runner"]!=mr["replay_runner"] and mr["packet_digest"]==OLD and pr["source_head"]==OLD_BASE and pr["source_tree"]==OLD_TREE and mr["selected_count"]==76,"historical v0.11 exact packet")
  need(len(mr["exact_output_sha256"])==31 and all(sha(mz.read(V11+n))==h for n,h in mr["exact_output_sha256"].items()),"v0.11 mechanism exact outputs")
  old={x["name"]:x for x in pr["observations"]};need(len(old)==len(pr["observations"])==76,"historical 76")
  oz=z["old-kernel"];orr=json.loads(oz.read("independent-receipt.json"))
  sealed(orr,"9fb26c75cadc027f19055bacbf44d63beaffb833b863b59fdbf6f81406116dac")
  need(orr["independent_ci"] is True and orr["distinct_actual_runner"] is True and orr["selected_count"]==76 and orr["source_head"]==OLD_BASE and orr["source_tree"]==OLD_TREE,"old independently observed kernel")
  rawmap=pr["exact_member_sha256"]
  need(len(rawmap)==440 and digest(rawmap)==orr["exact_member_map_digest"]=="4c782c56a84eda6ba90b55724e66cffa245a71321ed433e054f55ff36f6098f9","old 440 exact outputs map")
  for name,h in rawmap.items():
   with oz.open(name) as f:need(hashlib.file_digest(f,"sha256").hexdigest()==h,"historical raw output "+name)
  nz=z["new-proof"];nr=json.loads(nz.read("independent-comparison-receipt.json"))
  sealed(nr,"430bff71ddbff7ca514de225cda4751aaff1c3dbe617494f46771361d651c81c")
  need(nr["status"]=="QI_V685_R2_INDEPENDENT_GREEN" and nr["source_head"]==OLD_BASE and nr["source_tree"]==OLD_TREE and nr["independent_ci"] is True and nr["runner_binding"]["distinct_actual_runner"] is True and nr["runner_binding"]["independent_runner"]!=nr["runner_binding"]["original_runner"] and nr["all_axiom_declarations"]==45 and nr["individual_theorems"]==14 and nr["r1_failure_reobserved"] is True and nr["leaf_byte_equal"] is True,"v6.85 independent proof")
  need(nr["source_sha256"]==NEW_SHA and nr["independent_leaf_sha256"]==NEW_LEAF and nr["original_leaf_sha256"]==NEW_LEAF,"independent source/leaf pins")
  sourcepath=NEW_PATH
  raw=(root/sourcepath).read_bytes();leaf=nz.read("candidate.olean")
  need(raw==nz.read("candidate-source.lean") and git_blob(raw)==NEW_BLOB and sha(raw)==NEW_SHA and len(raw)==19421 and sha(leaf)==NEW_LEAF and len(leaf)==887392,"merged exact source and certified leaf")
  need(len(nr["stable_replay_members"])==13 and all(sha(nz.read(n))==h for n,h in nr["stable_replay_members"].items()),"v6.85 exact proof outputs")
  ni=json.loads(nz.read("declaration-inventory.json"))
  need(len(ni)==45 and [x["name"] for x in ni if x["kind"]=="theorem"]==NEW_NAMES,"exact new theorem inventory")
  nd=json.loads(nz.read("direct-result.json"));nm=json.loads(nz.read("mcp-result.json"))
  certified_axes=nd["axioms"]
  need(nd["passed"] is True and nm["passed"] is True and len(certified_axes)==45 and certified_axes==nm["axioms"] and digest(certified_axes)==nr["axiom_digest"] and all(set(v)=={"Classical.choice","Quot.sound","propext"} for v in certified_axes.values()),"certified original direct/MCP axiom map")
  need(not set(old)&{NS+n for n in NEW_NAMES},"no theorem name overlap")
  save(out/"parent-observations.json",{"old_packet":OLD,"old_count":76,"old_raw_output_count":440,"mechanism_output_count":31,"old_independent_receipt":orr["receipt_digest"],"v685_receipt":nr["receipt_digest"],"old_source_scope_relabelled":False,"historical_unobserved_177_retained":True,"historical_search_hold_groups_retained":3,**FLAGS})
  files={f["path"]:f for f in catalog["files"]}
  # Exact selected-source recall only; no mathematical admission or novelty review.
  inventory=[]
  for p in sorted({x["path"] for x in old.values()}|{NEW_PATH}):
   b=(root/p).read_bytes();need(git_blob(b)==files[p]["blob"],"exact selected source "+p)
   put(out/"review-sources"/p,b);inventory.append({"path":p,"blob":git_blob(b),"sha256":sha(b)})
  need(len(inventory)==28,"28 exact selected modules")
  save(out/"source-inventory.json",inventory)
  save(out/"research-recall-summary.json",{"source_head":BASE,"source_tree":TREE,"catalog_digest":CAT,"purpose":"exact_selected_kernel_reobservation_only","complete_source_files":len(inventory),"historical_unobserved_177_retained":True,"historical_search_hold_groups_retained":3,"old_supplemental_unresolved":475,"old_transport_unresolved":440,**FLAGS})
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
  need(set(groups)==set(range(27)),"old 27 groups")
  plans=[]
  for i in range(27):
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
  ss=[bind(NEW_PATH,NS+n,[]) for n in NEW_NAMES]
  plans.append((NEW_PATH,ss,(root/NEW_PATH).read_bytes()+suffix([x["name"] for x in ss]).encode()))
  sel=[x for _,ss,_ in plans for x in ss];need(len(sel)==len({x["name"] for x in sel})==90,"selected 90 theorem inventory")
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
  need((out/"certified-inputs-after-recovery.json").read_bytes()==oz.read("certified-inputs-after-recovery.json")==nz.read("certified-inputs-after-recovery.json"),"historical exact recovered input map")
  need((out/"certified-additional-inputs-before.json").read_bytes()==oz.read("certified-additional-inputs-before.json")==nz.read("certified-additional-inputs-before.json"),"historical exact additional input map")
  module=plans[-1][1][0]["module"];target=root/".lake/build/lib/lean"/(module.replace(".","/")+".olean")
  need(not target.is_symlink(),"no leaf symlink")
  restored=False
  if not target.exists():
   put(target,leaf);restored=True
  actual_leaf=sha(target.read_bytes())
  save(out/"new-leaf-recovery.json",{"absent_only_restored":restored,"overwrites":0,"certified_leaf_sha256":NEW_LEAF,"observed_leaf_sha256":actual_leaf,"leaf_byte_equal":actual_leaf==NEW_LEAF,"source_sha256":NEW_SHA,"proof_authority":False})
  before=inputs();save(out/"selected-inputs-before.json",before)
  historical_inputs=json.loads(oz.read("selected-inputs-before.json"))
  need(len(historical_inputs)==27 and all(before[p]==v for p,v in historical_inputs.items()),"all historical selected module inputs exact")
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
    elif path==sourcepath:need(row["axioms"]==sorted(certified_axes[n.rsplit(".",1)[-1]]),"certified v685 axiom map "+n)
   if i<27:
    need(sha(lb)==rawmap[f"direct-{i}.log"],"old raw direct log drift "+str(i))
    raw_old_matches.append({"group":i,"exact_raw_log_match":True,"historical_source_probe_exact":True})
   rows.extend(rr);save(out/f"direct-group-{i}.json",rr)
   print("QI_V686_DIRECT",i,path,len(rr),flush=True)
  rows.sort(key=lambda x:x["name"]);by={x["name"]:x for x in rows}
  need(len(by)==90 and set(old)<=set(by),"direct inventory")
  save(out/"direct-observations-compact.json",rows);save(out/"old-raw-log-comparison.json",raw_old_matches)
  launch=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
  server_version(launch[:-2],root)
  c=MCPClient(launch,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,"LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=2550)
  m=[]
  try:
   init=c.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v686-current-kernel","version":"1"}})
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
    print("QI_V686_REAL_MCP",i,path,len(names),flush=True)
  finally:c.close()
  m.sort(key=lambda x:x["name"]);need(len(m)==90 and {x["name"] for x in m}==set(by),"MCP inventory");save(out/"mcp-observations.json",m)
  after=inputs();need(after==before and not git(root,"status","--porcelain","--untracked-files=no") and build_catalog(root,obs)==catalog,"input stability");save(out/"selected-inputs-after.json",after)
  verify_recovered_inputs_after(root,out,recovery)
  need(len(raw_old_matches)==27 and all(x["exact_raw_log_match"] for x in raw_old_matches),"all 27 historical raw logs")
  r={"status":"CURRENT_SCOPE_REOBSERVATION_SANDBOX_SUCCESS","prior_independent_observations_exact_reassessed":True,"certified_absent_only_recovery":True,"historical_input_map_stable":True,"source_head":BASE,"source_tree":TREE,"catalog_digest":CAT,"predecessor_packet_digest":OLD,"historical_reobserved":76,"v685_new_theorems":14,"additional_prerequisites":0,"selected_count":90,"direct_count":len(rows),"real_mcp_count":len(m),"direct_digest":digest(rows),"mcp_digest":digest(m),"source_inventory_digest":digest(inventory),"old_raw_log_exact_count":sum(x["exact_raw_log_match"] for x in raw_old_matches),"raw_type_expression_hashes_equal_for_old":True,"normalized_hashes_used":False,"old_packet_relabelled":False,"selected_module_inputs_stable":True,"whole_source_catalog_stable":True,"current_packet_constructed":False,"review_complete":False,"historical_unobserved_177_retained":True,"historical_search_hold_groups_retained":3,**FLAGS}
  r["receipt_digest"]=digest(r);save(out/"reobservation-receipt.json",r);print("QI_V686",r["receipt_digest"],flush=True)
 finally:
  for a in z.values():a.close()
if __name__=="__main__":
 root,inp,out=map(lambda p:Path(p).resolve(),sys.argv[1:4]);out.mkdir(parents=True,exist_ok=True)
 try:main(root,inp,out)
 except Exception as e:save(out/"failure.json",{"status":"HOLD","obstruction":repr(e),**FLAGS});raise

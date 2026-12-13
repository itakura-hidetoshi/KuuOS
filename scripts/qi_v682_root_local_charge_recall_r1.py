#!/usr/bin/env python3
"""Exact-source review binding and root-local charge recall; no proof authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import gzip
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import subprocess
import sys
import zipfile

BASE="393dbaec6e6cf8edbca0b6d3cbf833ebacb45eb8"
TREE="fd7a2f7f19b4857f0b241cd2b6847bf0c7d23aa3"
CAT="0a3ae1404ff458130ad1ed0b3c47d3ae77196d4bdd9664e1e07e581979487f59"
PACKET="f4edff15c5d1e5de6e0c44b9925049f9b3874467fab36b14038f4b8af97f3877"
P="qi-v681-packet-v09/"
I="qi-v681-packet-v09-independent/"
PINS={
 "old-review":(49166648241,16697987145,"69833ed770bbc669ef7c1cc82616ce2578151109",60262,14,"be7fc7f21503dcdafcdc10f855f4a660600143e1b05078c4f51b37a94f26b251"),
 "recall":(49126395858,16681283448,"aef5f2e6dc8ed9360aeb39a8afe6f13ab074007f",1142920,211,"6b153e25198d1757782084c78b3edda05e19f663f5702ea0eac99ed4722e3104"),
 "catalog":(49083969331,16663886099,BASE,5090156,6,"c86e8fb6ba15324eb4e774b4724584f9319bb904e6ab65636e97496bf37e2853"),
 "packet":(49119471898,16678522694,"af4777fbffeebf6e7f3f9e45ae48a26036b24b75",373104,53,"117553a0e6aa2028aa5982e10415991c8934fe9c290de49058e932207f06b978")
}
AUTH={k:False for k in ("candidate_generated","mathematical_review_complete","research_admission_granted","proof_authority","novelty_certified","execution_authority","merge_authority","external_model_called","full_transitive_proof_dependencies_verified")}
QUERY="F45 F54 root-local signed cast charge and local-rotation embedding versus route context"
QUERIES=[
 (QUERY,["gk4wCastCharge","ofLocalRotation","nativeF54P90HorizontalRoute"],"any"),
 ("Typed structural comparison and structural seams",["NativeF55StructuralComparison","NativeF54StructuralSeam"],"any"),
 ("Root-sensitive F54 route source constructions",["root","DepthRotationRoute"],"all"),
 ("Outer context or embedding with signed charge",["context","charge"],"all"),
 ("Original F55 primitive square and route constructor distinction",["squareLeftFirst","squareRightFirst","firstPastingTag"],"any"),
]
def need(ok,why):
 if not ok: raise ValueError("HOLD: "+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def digest(x):return sha(json.dumps(x,ensure_ascii=False,sort_keys=True,separators=(",",":")).encode())
def read(p):return json.loads(p.read_bytes())
def write(p,x):
 p.parent.mkdir(parents=True,exist_ok=True)
 with p.open("x",encoding="utf-8") as f:
  json.dump(x,f,sort_keys=True,ensure_ascii=False,indent=2);f.write("\n")
def git(p,*args):return subprocess.check_output(["git","-C",str(p),*args],text=True).strip()
def archive(label,inp):
 run,aid,head,size,count,h=PINS[label]
 r=read(inp/(label+"-run.json"));a=read(inp/(label+"-artifact.json"))
 need(r["id"]==run and r["head_sha"]==head and r["conclusion"]=="success" and r["status"]=="completed",label+" run")
 need(a["id"]==aid and a["workflow_run"]["id"]==run and a["workflow_run"]["head_sha"]==head and a["size_in_bytes"]==size and a["digest"]=="sha256:"+h and not a["expired"],label+" artifact")
 p=inp/(label+".zip")
 need(p.stat().st_size==size and sha(p.read_bytes())==h,label+" zip")
 z=zipfile.ZipFile(p)
 need(len(z.namelist())==len(set(z.namelist()))==count and z.testzip() is None,label+" CRC")
 return z
def receipt(o,h):need(o["receipt_digest"]==h==digest({k:v for k,v in o.items() if k!="receipt_digest"}),"receipt digest")
def load(name,p):
 spec=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(spec);sys.modules[name]=m;spec.loader.exec_module(m);return m
def main(root,harness,inp,out):
 need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE and not git(root,"status","--porcelain","--untracked-files=no"),"fixed canonical")
 need(read(inp/"main-ref.json")["object"]["sha"]==BASE,"live main")
 sys.path.insert(0,str(root))
 from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import build_catalog,search_catalog
 from runtime.kuuos_codeai_prior_proof_subject_gate_v0_2 import recall_subject
 from runtime.kuuos_codeai_prior_proof_recall_gate_v0_1 import git_blob,scan
 d=harness/"research/qi/v682-r1"
 plan=read(d/"root-local-charge-embedding-obstruction-review.json")
 review=read(d/"declaration-review-batch5.json")
 with archive("old-review",inp) as a,archive("recall",inp) as b:
  rr=json.loads(a.read("independent-observer-receipt.json"))
  receipt(rr,"0a464098b9d904547658bb8821aee77680fff9699ba726ca7826b444c9b0bed0")
  raw=a.read("review-binding-232.json")
  need(sha(raw)==rr["review_binding_sha256"]=="0e59933d9aaa8bad4f40abe601052370b6a65a7fa19be0edb18cd8c0fd6b777f","old binding")
  old=json.loads(raw)["bound"]
  w=b.read("declaration-review-worklist.json")
  need(sha(w)=="adb776f4448b6a3c3cbd1e25ea0d8c4ff20fe98ff02c890d302c49161a8bde9e","worklist")
  work=json.loads(w)
  def key(x):return(x["path"],x.get("source_blob",x.get("blob")),x.get("name_lexical",x.get("declaration")),x["line"])
  idx={key(x):x for x in work}
  rows=[x["review"] for x in old]+review["reviewed_entries"]
  need(len(old)==232 and len(review["reviewed_entries"])==49 and len(rows)==len({key(x) for x in rows})==281 and len(idx)==len(work)==721,"review counts")
  for x in old:need(idx[key(x["review"])]==x["worklist"],"old row binding")
  for x in rows:
   need(key(x) in idx,"actual declaration "+x["declaration"])
   src=(root/x["path"]).read_bytes()
   need(src==b.read("review-sources/"+x["path"]) and git_blob(src)==x["blob"],"actual source "+x["path"])
  bound={"status":"PARTIAL_REVIEW_BINDING_CHECKED","reviewed":281,"unresolved":440,"bound":[{"review":x,"worklist":idx[key(x)]} for x in rows],**AUTH}
  write(out/"review-binding-281.json",bound)
  write(out/"remaining-original-review-worklist.json",[w for w in work if key(w) not in {key(x) for x in rows}])
 with archive("packet",inp) as z,archive("catalog",inp) as c:
  m=json.loads(z.read(I+"mechanism-independent-receipt.json"))
  receipt(m,"ddcda36ac4e31b09630ddbd43878073ecd1d5fa8af47f8ce99ce8da0141d9dbc")
  need(m["packet_gate_independent_ci"] and m["source_head"]==BASE and m["source_tree"]==TREE and m["packet_digest"]==PACKET,"packet scope")
  exact=m["exact_output_sha256"]
  need(len(exact)==32 and all(sha(z.read(P+n))==h for n,h in exact.items()),"packet output map")
  packet=json.loads(z.read(P+"current-kernel-packet-v0_9-r1.json"))
  need(digest(packet)==PACKET,"packet digest")
  obs=json.loads(c.read("observation.json"))
  need(obs==json.loads(z.read(P+"observation.json")),"observation")
  catalog=json.loads(gzip.decompress(c.read("catalog.json.gz")))
  need(catalog["catalog_digest"]==CAT and build_catalog(root,obs)==catalog,"fresh canonical catalog")
 for p,h in m["source_blob_pins"].items():need(git_blob((harness/p).read_bytes())==h,"fixed v0.9 code")
 memory=load("runtime.kuuos_codeai_prior_proof_kernel_memory_v0_9",harness/"runtime/kuuos_codeai_prior_proof_kernel_memory_v0_9.py")
 gate=load("runtime.kuuos_codeai_prior_proof_kernel_research_gate_v0_9",harness/"runtime/kuuos_codeai_prior_proof_kernel_research_gate_v0_9.py")
 selected=memory.bind_packet(root,obs,catalog,packet,expected_packet_digest=PACKET)
 need(len(selected)==52,"52 observations")
 hits={};paths=set();summary=[];primary=None
 for i,(query,terms,mode) in enumerate(QUERIES):
  rec=search_catalog(catalog,query,terms=terms,mode=mode,limit=500)
  joined=memory.join_verified(catalog,rec,selected,PACKET)
  write(out/f"library-{i}.json",rec);write(out/f"kernel-{i}.json",joined)
  if i==0: primary=joined
  for hit in rec["hits"]:
   hits[hit["id"]]=hit;paths.add(hit["path"])
  summary.append({"query":query,"terms":terms,"total_hits":rec["total_hits"],"omitted_hits":rec["omitted_hits"],"kernel_matches":len(joined["matched_observations"]),"unobserved":len(joined["without_kernel_observation"]),"status":rec["status"]})
 subject=recall_subject(root,BASE,QUERY);write(out/"subject-receipt.json",subject)
 terms=["gk4wCastCharge","ofLocalRotation","squareLeftFirst","nativeF54P90HorizontalRoute","NativeF54StructuralSeam","rootStepNormalization","firstPastingTag"]
 literal=scan(root,BASE,terms);write(out/"literal-root-context-receipt.json",literal)
 paths.update(x["path"] for x in literal["hits"])
 paths.update(x["path"] for x in subject["anchors"])
 legacy=subject["lexical_receipt"]
 if legacy:
  write(out/"subject-legacy-receipt.json",legacy)
  paths.update(x["path"] for x in legacy["hits"])
 for f in plan["fixed_sources"]:
  need(git_blob((root/f["path"]).read_bytes())==f["blob"],"obligation exact source "+f["path"])
  paths.add(f["path"])
 bypath={f["path"]:f for f in catalog["files"]}
 inv=[]
 for path in sorted(paths):
  src=root/path
  need(src.is_file() and not src.is_symlink() and src.resolve().is_relative_to(root.resolve()),"safe source")
  raw=src.read_bytes()
  need(git_blob(raw)==bypath[path]["blob"],"catalog source "+path)
  dst=out/"review-sources"/path;dst.parent.mkdir(parents=True,exist_ok=True)
  with dst.open("xb") as f:f.write(raw)
  inv.append({"path":path,"blob":git_blob(raw),"sha256":sha(raw),"bytes":len(raw)})
 write(out/"source-inventory.json",inv)
 # No transfer of earlier target-specific review into this new obligation.
 write(out/"root-context-declaration-worklist.json",[{**x,"relation":"unresolved"} for x in sorted(hits.values(),key=lambda x:(x["path"],x["line"],x["id"]))])
 hold=gate.build_current_kernel_research_synthesis(root=root,observation=obs,packet=packet,kernel_receipt=primary,mathematical_review={"request":"bridge","target":QUERY,"reviewer":"root-context recall only; incomplete comparison"},recall_receipt=legacy or literal,subject_receipt=subject)
 need(hold["status"]=="HOLD_RESEARCH_RECALL" and not hold["provider_forwarded"] and hold["synthesis"] is None,"fail-closed root-context gate")
 write(out/"actual-root-context-gate-hold.json",hold)
 r={"status":"ROOT_CONTEXT_RECALL_INPUTS_ACQUIRED_HOLD","source_head":BASE,"source_tree":TREE,"packet_digest":PACKET,"catalog_digest":CAT,"old_review_count":281,"old_unresolved":440,"new_root_worklist_count":len(hits),"exact_source_count":len(inv),"source_inventory_digest":digest(inv),"literal_hit_files":len(literal["hits"]),"subject_anchor_count":len(subject["anchors"]),"queries":summary,"root_obligation_sha256":sha((d/"root-local-charge-embedding-obstruction-review.json").read_bytes()),"actual_gate_status":hold["status"],"provider_forwarded":False,**AUTH}
 r["receipt_digest"]=digest(r);write(out/"root-context-recall-receipt.json",r);print(json.dumps(r,sort_keys=True),flush=True)
if __name__=="__main__":
 root,harness,inp,out=map(lambda p:Path(p).resolve(),sys.argv[1:5]);out.mkdir(parents=True,exist_ok=True)
 try:main(root,harness,inp,out)
 except Exception as e:
  write(out/"failure.json",{"status":"HOLD","obstruction":repr(e),**AUTH});raise

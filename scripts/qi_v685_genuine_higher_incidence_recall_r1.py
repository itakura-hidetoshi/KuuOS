#!/usr/bin/env python3
"""Current-source prior-proof recall for genuine higher incidence Hom descent.
No mathematical candidate, provider invocation, or Lean certification.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import gzip,hashlib,importlib.util,json,os,subprocess,sys,zipfile
from pathlib import Path
BASE="699921d822f298cb7c7b6a7925963d4df2da4d04"
TREE="0f5fb44102f6ed4df85e562731b8658907be680a"
PARENT="d7e3092e0b02e2b256c603ff3ab701c01629503d"
CAT="f798189d535423ed753e1fc83af52a63c942130a5180eb112e1ac1d7b448e1b2"
PACKET="ccb29026fa5f1f9a500f2582050e0a06a2e8b7eed0dc17ed4c2d4fc5891e9b0d"
MECH="2b156d8110be9de02754dae8176d9f7abd9e01404a8d90919da29365cbfb74f3"
QUERY="C60 genuine higher witness incidence Hom descent modification strict category"
TERMS=["incidence hom descent","higher witness naturality","modification incidence","flag higher descent","strict higher bifunctor","strict incidence limit","C60 strict obstruction","C60 hyperdescent","C60 higher modification","C60 witness preserving","SelectedV671Witnessed","SelectedV675Space","SelectedV623Over","SelectedV665GeneratorNatural","SelectedV670Isomorphism"]
COUNTS=[4,1,0,1,21,20,107,0,0,2,27,8,17,13,2]
MATCHES=[0,0,0,0,3,0,16,0,0,0,1,0,0,0,0]
LITERALS=["SelectedV671Witnessed","SelectedV671Squares","SelectedV675Space","selectedV675Left","selectedV675Right","selectedV676Bifunctor","selectedV676InterchangeStillDistinct","selectedV679IsIso_iff_weight_zero","SelectedV623Over","selectedV625IsLimit","SelectedV665GeneratorNatural","SelectedV670Isomorphism","nativeC60DSNoCompatibleNineteenPentagonFiller","selectedV678ZeroWeightEqToHom"]
PINS={"catalog":(49222605686,16721730829,5093821,"e6b140be26cb8d9435a13a00ecac4d069225fe39160ed7848bd879cd5e0e541c",BASE,6),
      "packet":(49247472995,16732770576,303871,"4030d98f8a43810f2849edc33f398caa52bd32af044cd54c744262f4267a1fe8",PARENT,54)}
T=Path(os.environ["RUNNER_TEMP"]);OUT=T/"qi-v685-higher-incidence-recall"
NO={k:False for k in ("candidate_generated","research_admission_granted","proof_authority","novelty_certified","execution_authority","merge_authority","external_model_called","full_transitive_proof_dependencies_verified","mathematical_review_complete","global_strict_three_category_constructed","hyperdescent_proved")}
def need(ok,why):
    if not ok:raise ValueError("HOLD: "+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def dg(o):return sha(json.dumps(o,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode())
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(Path(p).read_bytes())
def save(n,o):
    p=OUT/n;p.parent.mkdir(parents=True,exist_ok=True)
    with p.open("x",encoding="utf-8") as f:json.dump(o,f,sort_keys=True,ensure_ascii=False,indent=2);f.write("\n")
def git(root,*a):return subprocess.check_output(["git","-C",str(root),*a],text=True).strip()
def receipt(r,h):need(r["receipt_digest"]==h==dg({k:v for k,v in r.items() if k!="receipt_digest"}),"receipt")
def load(n,p):
    s=importlib.util.spec_from_file_location(n,p);m=importlib.util.module_from_spec(s);sys.modules[n]=m;s.loader.exec_module(m);return m
def archive(label):
    run,aid,size,h,head,count=PINS[label]
    r=read(OUT/(label+"-run.json"));a=read(OUT/(label+"-artifact.json"))
    need(r["id"]==run and r["head_sha"]==head and r["status"]=="completed" and r["conclusion"]=="success","archive run "+label)
    need(a["id"]==aid and a["workflow_run"]["id"]==run and a["workflow_run"]["head_sha"]==head and a["size_in_bytes"]==size and a["digest"]=="sha256:"+h and not a["expired"],"artifact "+label)
    p=T/("qi-v685-recall-"+label+".zip")
    need(p.stat().st_size==size and sha(p.read_bytes())==h,"ZIP "+label)
    z=zipfile.ZipFile(p);ns=z.namelist();need(len(ns)==len(set(ns))==count and z.testzip() is None,"CRC "+label)
    save(label+"-byte-audit.json",{"archive":aid,"sha256":h,"member_count":count,"member_sha256":{n:sha(z.read(n)) for n in ns}})
    return z
def main(root,proposal):
    need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE and not git(root,"status","--porcelain","--untracked-files=no"),"fixed clean canonical")
    need(read(OUT/"main-ref.json")["object"]["sha"]==BASE,"main scope")
    need(git(proposal,"rev-parse","HEAD")==os.environ["GITHUB_SHA"] and git(proposal,"rev-parse","HEAD^")==PARENT,"fixed certified proposal parent")
    for f,h in [("runtime/kuuos_codeai_prior_proof_kernel_memory_v0_11.py","8004bc7b94c654b6928a9ac1de45771cae5bd25c"),("runtime/kuuos_codeai_prior_proof_kernel_research_gate_v0_11.py","6c3a1f70f587ad33dac8d5a24a833ad0411ad333")]:
        need(git(proposal,"hash-object",f)==h,"unchanged certified mechanism "+f)
    sys.path.insert(0,str(root))
    from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import build_catalog,search_catalog
    from runtime.kuuos_codeai_prior_proof_subject_gate_v0_2 import recall_subject
    from runtime.kuuos_codeai_prior_proof_recall_gate_v0_1 import scan
    lookup=load("runtime.kuuos_codeai_prior_proof_kernel_memory_v0_11",proposal/"runtime/kuuos_codeai_prior_proof_kernel_memory_v0_11.py")
    with archive("catalog") as c,archive("packet") as p:
        m=json.loads(p.read("qi-v684-packet-v011-independent/mechanism-independent-receipt.json"));receipt(m,MECH)
        need(m["packet_gate_independent_ci"] and m["distinct_actual_runner"] and m["source_head"]==BASE and m["source_tree"]==TREE and m["replay_head"]==PARENT and m["packet_digest"]==PACKET,"certified mechanism")
        packet=json.loads(p.read("qi-v684-packet-v011/current-kernel-packet-v0_11-r1.json"));need(dg(packet)==PACKET,"fixed packet")
        obs=json.loads(c.read("observation.json"));need(obs==json.loads(p.read("qi-v684-packet-v011/observation.json")),"observation agreement")
        old=json.loads(gzip.decompress(c.read("catalog.json.gz")));catalog=build_catalog(root,obs)
        need(catalog==old and catalog["catalog_digest"]==CAT,"actual rebuilt whole catalog")
        rows=lookup.bind_packet(root,obs,catalog,packet,expected_packet_digest=PACKET);need(len(rows)==76,"76 selected observations")
        subject=recall_subject(root,BASE,QUERY);literal=scan(root,BASE,LITERALS)
        save("observation.json",obs);save("subject-receipt.json",subject);save("literal-receipt.json",literal)
        union={};matched={};unknown=set();summary=[];paths=set()
        for n,t in enumerate(TERMS):
            q=search_catalog(catalog,QUERY,terms=t.split(),limit=500)
            k=lookup.join_verified(catalog,q,rows,PACKET)
            save(f"library-{n}.json",q);save(f"kernel-{n}.json",k)
            hs={x["id"]:x for x in q["hits"]};ms={x["lexical_id"]:x for x in k["matched_observations"]};us=set(k["without_kernel_observation"])
            need(not (set(ms)&us) and set(ms)|us==set(hs),"partition")
            for x in hs.values():
                d={a:b for a,b in x.items() if a not in ("matched_terms","lexical_score")}
                need(x["id"] not in union or union[x["id"]]==d,"declaration identity")
                union[x["id"]]=d;paths.add(x["path"])
            matched.update(ms);unknown|=us
            summary.append({"index":n,"terms":q["terms"],"status":q["status"],"kernel_status":k["status"],"hits":q["total_hits"],"omitted":q["omitted_hits"],"matched":len(ms),"unknown":len(us),"receipt_digest":q["receipt_digest"]})
        save("query-summary.json",summary)
        need([x["hits"] for x in summary]==COUNTS and [x["matched"] for x in summary]==MATCHES,"local archived-catalog preview comparison")
        need(set(matched).isdisjoint(unknown) and set(matched)|unknown==set(union) and len(union)==193 and len(matched)==16,"worklist inventory")
        work=sorted(union.values(),key=lambda x:(x["path"],x["line"],x["id"]));save("declaration-worklist.json",work)
        save("matched-kernel-union.json",{"observations":[matched[k] for k in sorted(matched)],"unobserved_kernel_hit_ids":sorted(unknown),"no_data_not_novelty":True})
        paths.update(a["path"] for a in subject["anchors"])
        paths.update(h["path"] for h in (subject["lexical_receipt"] or {}).get("hits",[]))
        paths.update(h["path"] for h in literal["hits"])
        files={f["path"]:f for f in catalog["files"]};inventory=[]
        for n in sorted(paths):
            path=root/n;need(path.is_file() and not path.is_symlink() and path.resolve().is_relative_to(root.resolve()),"source path")
            raw=path.read_bytes();need(blob(raw)==files[n]["blob"],"exact source blob "+n)
            dest=OUT/"review-sources"/n;dest.parent.mkdir(parents=True,exist_ok=True);dest.write_bytes(raw)
            inventory.append({"path":n,"blob":files[n]["blob"],"sha256":sha(raw)})
        save("source-inventory.json",inventory)
        out={"status":"QI_V685_GENUINE_HIGHER_INCIDENCE_RECALL_DIAGNOSTIC","source_head":BASE,"source_tree":TREE,"catalog_digest":CAT,"packet_digest":PACKET,"mechanism_receipt":MECH,"worklist_count":len(work),"worklist_sha256":sha((OUT/"declaration-worklist.json").read_bytes()),"kernel_observed":len(matched),"kernel_unobserved":len(unknown),"source_count":len(inventory),"subject_anchors":len(subject["anchors"]),"subject_status":subject["status"],"subject_issues":subject["issues"],"literal_hits":len(literal["hits"]),"no_data_queries":[q["index"] for q in summary if q["status"]=="HOLD_NO_DATA"],"truncated_queries":[q["index"] for q in summary if q["omitted"]],"previous_directional_classification_not_adopted_as_main_goal":True,**NO}
        out["receipt_digest"]=dg(out);save("recall-receipt.json",out);print(json.dumps(out,sort_keys=True),flush=True)
if __name__=="__main__":
    try:main(*[Path(x).resolve() for x in sys.argv[1:3]])
    except Exception as exc:
        save("failure.json",{"status":"HOLD","obstruction":repr(exc),**NO});raise

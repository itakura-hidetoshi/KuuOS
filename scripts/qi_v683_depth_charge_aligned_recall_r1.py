#!/usr/bin/env python3
"""Exact current-scope query alignment diagnostic; no mathematical admission.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,subprocess,sys,zipfile
from pathlib import Path
BASE="d6ce707c07ccf580c707a6ee61e4d4de82386a1d"
TREE="45d894f3884a0d18a457765c053859018ec0a15f"
PARENT="62dd39b4ec8e60188ddd44cf0e9aaf5a1ec42cc3"
CATALOG="8c961402733b4d1000873098661f1244ea8c6a181736824bb037a459f19523a1"
PACKET="eb3374fb8c1f924a5964151e1050ac6e2d7484f079a7c9cd13eeb7779092bac7"
MECH="59e09569e1d6f9a7fb26c58b38bab2578f5282a331126d55777d9fd66482d04f"
WORKLIST_SHA="bf2eb6d61429a88079d12e63109f278b8967072bd29a52f0ceefcef54765f930"
QUERY="C60 F45 P92B depth charge context route naturality"
SUBJECT="2e99223086ee2404740ae9f0049d9fd36310e4682d85125dfb5a5939fdfc9333"
LITERAL="c1d97b008f3640ea8230abd08137ec86740a4e07608f101c1693be1caa726b3b"
ORIGINAL_DIGESTS=["4a3b23bdace96e82d080e267789f9cac8b06573eacba1805c43094e77add61b5","4d80e64de0835bb9eb9882b10ee652672f0ce719067f33f762eaa9c0bb6db412","0f41b945f3b3ce614e685075e359a029d9f0e3d15d8259c4d028f5b116e0e290","88985e08266321cc6373da7a99566b6b672a447acb0658fa48607e3584da587e","ebdf245e7e4cecd85597b07b3624dd664a4a2970b8c0713778741ad5202b2988","ec8f115d2e39fa67e0d540f20f7cabba59c11b26ac1cfa97ca3527e77b31595a"]
COUNTS=[136,23,7,54,44,36]
MATCHES=[8,6,6,0,3,2]
PINS={"packet":(49202529958,16713576513,300533,"f62abc26ddd492c274d59239956f34a39f6fb487550efee444b23e5117195b76","62dd39b4ec8e60188ddd44cf0e9aaf5a1ec42cc3",55),"reobserve":(49190762834,16708264774,38518288,"c942c3a8b119fd467cdefd223d10f73239345c112d03248697f0313ce87e7089","7603b80de2a22c0a89fcfd3765a264a0a9429616",429)}
T=Path(os.environ["RUNNER_TEMP"])
OUT=T/"qi-v683-aligned-recall"
NO_AUTHORITY={k:False for k in ("mathematical_review_complete","research_admission_granted","candidate_generated","proof_authority","novelty_certified","execution_authority","merge_authority","external_model_called","full_transitive_proof_dependencies_verified")}
def need(ok,why):
    if not ok:raise ValueError("HOLD: "+why)
def digest(o):
    return hashlib.sha256(json.dumps(o,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode()).hexdigest()
def sha(b):return hashlib.sha256(b).hexdigest()
def read(p):return json.loads(Path(p).read_bytes())
def save(name,o):
    with (OUT/name).open("x",encoding="utf-8") as f:json.dump(o,f,sort_keys=True,ensure_ascii=False,indent=2);f.write("\n")
def git(root,*args):return subprocess.check_output(["git","-C",str(root),*args],text=True).strip()
def receipt(x,pin):
    need(x["receipt_digest"]==pin==digest({k:v for k,v in x.items() if k!="receipt_digest"}),"receipt "+pin)
def load(name,p):
    spec=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(spec);sys.modules[name]=m;spec.loader.exec_module(m);return m
def archive(label):
    run,aid,size,h,head,count=PINS[label]
    r=read(OUT/(label+"-run.json"));a=read(OUT/(label+"-artifact.json"))
    need(r["id"]==run and r["head_sha"]==head and r["conclusion"]=="success" and r["status"]=="completed" and r["run_attempt"]==1,"run "+label)
    need(a["id"]==aid and a["workflow_run"]["id"]==run and a["workflow_run"]["head_sha"]==head and a["size_in_bytes"]==size and a["digest"]=="sha256:"+h and not a["expired"],"artifact "+label)
    p=T/("qi-v683-aligned-"+label+".zip")
    with p.open("rb") as f:actual=hashlib.file_digest(f,"sha256").hexdigest()
    need(p.stat().st_size==size and actual==h,"actual ZIP "+label)
    z=zipfile.ZipFile(p);ns=z.namelist();need(len(ns)==len(set(ns))==count,"member inventory "+label)
    if label=="packet":need(z.testzip() is None,"packet CRC")
    return z
def main(root,proposal):
    need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE and not git(root,"status","--porcelain","--untracked-files=no"),"canonical fixed root")
    need(git(proposal,"rev-parse","HEAD")==os.environ["GITHUB_SHA"] and git(proposal,"rev-parse","HEAD^")==PARENT,"certified proposal parent")
    need(read(OUT/"main-ref.json")["object"]["sha"]==BASE,"live main scope")
    sys.path.insert(0,str(root))
    from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import build_catalog,search_catalog
    from runtime.kuuos_codeai_prior_proof_subject_gate_v0_2 import recall_subject
    from runtime.kuuos_codeai_prior_proof_recall_gate_v0_1 import scan
    lookup=load("runtime.kuuos_codeai_prior_proof_kernel_memory_v0_10",proposal/"runtime/kuuos_codeai_prior_proof_kernel_memory_v0_10.py")
    need(lookup.FIXED_PACKET_DIGEST==PACKET,"fixed packet pin")
    with archive("packet") as p, archive("reobserve") as z:
        mech=json.loads(p.read("qi-v683-packet-v010-independent/mechanism-independent-receipt.json"))
        receipt(mech,MECH)
        need(mech["status"]=="QI_V683_V010_CONSTRUCTION_MECHANISM_INDEPENDENT_R2_GREEN" and mech["packet_gate_independent_ci"] is True and mech["packet_digest"]==PACKET and mech["source_head"]==BASE and mech["source_tree"]==TREE and mech["replay_head"]==PARENT and mech["distinct_actual_runner"] is True and mech["replay_runner"]==1000449586 and mech["construction_runner"]==1000449582 and mech["selected_count"]==68,"certified mechanism")
        jobs=read(OUT/"packet-jobs.json")["jobs"]
        need(len(jobs)==1 and jobs[0]["id"]==mech["replay_job"] and jobs[0]["runner_id"]==mech["replay_runner"] and jobs[0]["head_sha"]==PARENT and jobs[0]["conclusion"]=="success","actual independent runner")
        packet=json.loads(p.read("qi-v683-packet-v010/current-kernel-packet-v0_10-r1.json"));need(digest(packet)==PACKET,"packet bytes")
        observation=json.loads(p.read("qi-v683-packet-v010/observation.json"))
        need(observation==json.loads(z.read("observation.json")),"observation binding")
        oldsubject=json.loads(z.read("subject-receipt.json"));receipt(oldsubject,SUBJECT);need(oldsubject["query"]==QUERY,"subject query")
        oldliteral=json.loads(z.read("literal-receipt.json"));receipt(oldliteral,LITERAL)
        raw=z.read("declaration-worklist.json");need(sha(raw)==WORKLIST_SHA,"raw worklist")
        worklist=json.loads(raw);need(len(worklist)==len({x["id"] for x in worklist})==280,"280 worklist")
        catalog=build_catalog(root,observation);need(catalog["catalog_digest"]==CATALOG and catalog["source_tree"]==TREE,"fresh exact catalog")
        rows=lookup.bind_packet(root,observation,catalog,packet,expected_packet_digest=PACKET);need(len(rows)==68,"68 current kernel rows")
        subject=recall_subject(root,BASE,QUERY);need(subject==oldsubject and len(subject["anchors"])==67 and len(subject["lexical_receipt"]["hits"])==30,"fresh subject matches exact archived receipt")
        literal=scan(root,BASE,oldliteral["terms"]);need(literal==oldliteral and len(literal["hits"])==27,"fresh independent literal source search")
        save("subject-receipt.json",subject);save("literal-receipt.json",literal)
        save("observation.json",observation)
        summary=[];union={};matched={};unknown=set()
        for n in range(6):
            old=json.loads(z.read("library-"+str(n)+".json"));receipt(old,ORIGINAL_DIGESTS[n])
            original=search_catalog(catalog,old["query"],terms=old["terms"],mode=old["mode"],limit=old["limit"])
            need(original==old,"original exact retrieval "+str(n))
            aligned=search_catalog(catalog,QUERY,terms=old["terms"],mode=old["mode"],limit=old["limit"])
            need(aligned["query"]==subject["query"] and all(old[k]==aligned[k] for k in old if k not in ("query","receipt_digest")) and aligned["status"]=="REVIEW_REQUIRED","query-only alignment "+str(n))
            receipt(aligned,aligned["receipt_digest"])
            if n==0:
                kernel=lookup.recall_current_kernel(root,observation,packet,expected_packet_digest=PACKET,query=QUERY,terms=old["terms"],mode=old["mode"],limit=old["limit"])
                need(kernel==lookup.join_verified(catalog,aligned,rows,PACKET),"actual public kernel recall")
            else:
                kernel=lookup.join_verified(catalog,aligned,rows,PACKET)
            need(kernel["lexical_receipt"]==aligned and len(aligned["hits"])==COUNTS[n] and len(kernel["matched_observations"])==MATCHES[n],"aligned retrieval counts")
            hs={x["id"]:x for x in aligned["hits"]};ms={x["lexical_id"]:x for x in kernel["matched_observations"]};us=set(kernel["without_kernel_observation"])
            need(set(ms).isdisjoint(us) and set(ms)|us==set(hs),"explicit unknown partition")
            union.update(hs);matched.update(ms);unknown|=us
            summary.append({"index":n,"original_query":old["query"],"original_receipt_digest":old["receipt_digest"],"aligned_query":QUERY,"aligned_receipt_digest":aligned["receipt_digest"],"kernel_receipt_digest":kernel["receipt_digest"],"terms":old["terms"],"hits":len(hs),"kernel_matches":len(ms),"unknown":len(us),"same_hits_and_import_context":True})
            save("aligned-library-"+str(n)+".json",aligned);save("aligned-kernel-"+str(n)+".json",kernel)
        need(set(union)=={x["id"] for x in worklist} and len(matched)==13 and len(unknown)==267 and set(matched).isdisjoint(unknown) and set(matched)|unknown==set(union),"union inventory")
        save("matched-kernel-union.json",{"observations":[matched[k] for k in sorted(matched)],"unobserved_kernel_hit_ids":sorted(unknown),"no_data_not_novelty":True})
        save("query-alignment.json",summary)
        out=dict(status="QI_V683_ALIGNED_RECALL_DIAGNOSTIC_GREEN",source_head=BASE,source_tree=TREE,catalog_digest=CATALOG,packet_digest=PACKET,packet_mechanism_receipt=MECH,query=QUERY,subject_receipt_digest=SUBJECT,subject_anchors=67,subject_legacy_source_hits=30,literal_source_hits=27,original_worklist_sha256=WORKLIST_SHA,union_declarations=280,union_kernel_matches=13,union_without_kernel_observation=267,primary_query_index=0,all_six_retrievals_reproduced=True,query_only_delta=True,actual_public_kernel_recall=True,independent_packet_reused=True,**NO_AUTHORITY)
        out["receipt_digest"]=digest(out);save("aligned-recall-receipt.json",out)
        print(json.dumps(out,sort_keys=True),flush=True)
if __name__=="__main__":
    try:main(*[Path(x).resolve() for x in sys.argv[1:3]])
    except Exception as exc:
        save("failure.json",dict(status="HOLD",obstruction=repr(exc),**NO_AUTHORITY));raise

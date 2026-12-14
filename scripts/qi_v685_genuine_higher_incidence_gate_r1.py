#!/usr/bin/env python3
"""Actual v0.11/v0.3/v0.2/v0.1 review assessment of the fixed v6.85 proposition.
No provider invocation, candidate submission or Lean execution.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,subprocess,sys,zipfile,time
from pathlib import Path
BASE="699921d822f298cb7c7b6a7925963d4df2da4d04"
TREE="0f5fb44102f6ed4df85e562731b8658907be680a"
PARENT="67fb3c821ea67efc2e6f2115fdcdf0f5e7acae3f"
RECORDS="23a70345fbdf1aed9edffb13f63eb5caeb0b4249"
PACKET="ccb29026fa5f1f9a500f2582050e0a06a2e8b7eed0dc17ed4c2d4fc5891e9b0d"
MECH="2b156d8110be9de02754dae8176d9f7abd9e01404a8d90919da29365cbfb74f3"
RECALL="3b6e51a5a0e3a0205ffae9648ecbc1fd3482368ef26a0a5cac5b576a91b43ce7"
WORK="20f745f9f7f9cabd646b90e05efa2fce196ccb5d057ead6dc94a451fb7a5408e"
PINS={"packet":(49247472995,16732770576,303871,"4030d98f8a43810f2849edc33f398caa52bd32af044cd54c744262f4267a1fe8","d7e3092e0b02e2b256c603ff3ab701c01629503d",54),
"recall":(49258095650,16736906822,583861,"9e623ec276f48b22d4dc7a3a8422910542078dde9068b6404f75a35cb8c16e51",PARENT,135)}
REVIEW={"preliminary-review-batch1.json":"76292c55ad18dc78679877a9daaaf91cce212fe7","preliminary-review-batch2.json":"b81e0158b2469759d7279ad5f90aef9c1c58ecc3","selected-kernel-comparison.json":"1f83227c49b54843ba5e038103faf24eb2ea7168","subject-anchor-comparison.json":"5a501ae6ae912ab4ae749c9289dbb601dae73e68","source-hit-comparisons.json":"46325deecdb3dd01bf797ffe111fa083ba566ca4"}
MATERIAL={"assistant-material.lean.txt":"92acf7579fda0fcf8dcbe118e71f74ce763d23c1","self-obstruction-supplement.lean.txt":"d0e76f54cb04ea37558da976bfe28bb14f0fabeb"}
T=Path(os.environ["RUNNER_TEMP"]);OUT=T/"qi-v685-higher-incidence-gate"
NO={k:False for k in ("candidate_generated","research_admission_granted","proof_authority","novelty_certified","execution_authority","merge_authority","external_model_called","full_transitive_proof_dependencies_verified","mathematical_review_complete","global_strict_three_category_constructed","hyperdescent_proved")}
def need(ok,why):
    if not ok:raise ValueError("HOLD: "+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def dg(o):return sha(json.dumps(o,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode())
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(Path(p).read_bytes())
def save(n,o):
    with (OUT/n).open("x",encoding="utf-8") as f:json.dump(o,f,sort_keys=True,ensure_ascii=False,indent=2);f.write("\n")
def git(root,*a):return subprocess.check_output(["git","-C",str(root),*a],text=True).strip()
def receipt(r,h):need(r["receipt_digest"]==h==dg({k:v for k,v in r.items() if k!="receipt_digest"}),"receipt "+h)
def load(n,p):
    s=importlib.util.spec_from_file_location(n,p);m=importlib.util.module_from_spec(s);sys.modules[n]=m;s.loader.exec_module(m);return m
def archive(label):
    run,aid,size,h,head,count=PINS[label]
    r=read(OUT/(label+"-run.json"));a=read(OUT/(label+"-artifact.json"))
    need(r["id"]==run and r["head_sha"]==head and r["status"]=="completed" and r["conclusion"]=="success","archive run "+label)
    need(a["id"]==aid and a["workflow_run"]["id"]==run and a["workflow_run"]["head_sha"]==head and a["size_in_bytes"]==size and a["digest"]=="sha256:"+h and not a["expired"],"artifact "+label)
    p=T/("qi-v685-gate-"+label+".zip");need(p.stat().st_size==size and sha(p.read_bytes())==h,"ZIP "+label)
    z=zipfile.ZipFile(p);ns=z.namelist();need(len(ns)==len(set(ns))==count and z.testzip() is None,"CRC "+label)
    save(label+"-byte-audit.json",{"archive":aid,"sha256":h,"member_count":count,"member_sha256":{n:sha(z.read(n)) for n in ns}})
    return z
def main(root,proposal,records):
    need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE and not git(root,"status","--porcelain","--untracked-files=no"),"fixed canonical")
    need(read(OUT/"main-ref.json")["object"]["sha"]==BASE,"main scope")
    need(git(proposal,"rev-parse","HEAD")==os.environ["GITHUB_SHA"] and git(proposal,"rev-parse","HEAD^")==PARENT,"fixed proposal parent")
    need(git(records,"rev-parse","HEAD")==RECORDS and not git(records,"status","--porcelain","--untracked-files=no"),"fixed review head")
    for f,h in [("runtime/kuuos_codeai_prior_proof_kernel_memory_v0_11.py","8004bc7b94c654b6928a9ac1de45771cae5bd25c"),("runtime/kuuos_codeai_prior_proof_kernel_research_gate_v0_11.py","6c3a1f70f587ad33dac8d5a24a833ad0411ad333")]:
        need(git(proposal,"hash-object",f)==h,"unchanged certified mechanism "+f)
    sys.path.insert(0,str(root))
    from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import build_catalog,search_catalog,assess_library
    from runtime.kuuos_codeai_prior_proof_subject_gate_v0_2 import recall_subject,assess_subject
    from runtime.kuuos_codeai_prior_proof_recall_gate_v0_1 import scan,assess,RELATIONS
    from runtime.kuuos_codeai_candidate_patch_envelope_v0_1 import seal
    lookup=load("runtime.kuuos_codeai_prior_proof_kernel_memory_v0_11",proposal/"runtime/kuuos_codeai_prior_proof_kernel_memory_v0_11.py")
    gate=load("runtime.kuuos_codeai_prior_proof_kernel_research_gate_v0_11",proposal/"runtime/kuuos_codeai_prior_proof_kernel_research_gate_v0_11.py")
    need(lookup.FIXED_PACKET_DIGEST==gate.CERTIFIED_PACKET_DIGEST==PACKET,"fixed packet")
    def get(n,h):
        b=(records/"research/qi/v685-r1"/("genuine-higher-incidence-"+n)).read_bytes()
        need(blob(b)==h,"review/material blob "+n)
        return b
    def review(n):
        x=json.loads(get(n,REVIEW[n]))
        need(x["source_head"]==BASE and x["source_tree"]==TREE and x["candidate_generated"] is False and x["research_admission_granted"] is False,"review scope")
        return x
    material_hashes={n:sha(get(n,h)) for n,h in MATERIAL.items()}
    def rel(x):
        need(x in RELATIONS and x!="unresolved","unresolved comparison");return x
    with archive("packet") as p,archive("recall") as z:
        J=lambda n:json.loads(z.read(n))
        r=J("recall-receipt.json");receipt(r,RECALL)
        need(r["source_head"]==BASE and r["source_tree"]==TREE and r["packet_digest"]==PACKET and r["mechanism_receipt"]==MECH and not r["candidate_generated"],"recall binding")
        m=json.loads(p.read("qi-v684-packet-v011-independent/mechanism-independent-receipt.json"));receipt(m,MECH)
        need(m["packet_gate_independent_ci"] is True and m["distinct_actual_runner"] is True and m["source_head"]==BASE and m["packet_digest"]==PACKET,"independent mechanism")
        packet=json.loads(p.read("qi-v684-packet-v011/current-kernel-packet-v0_11-r1.json"));need(dg(packet)==PACKET,"packet bytes")
        obs=J("observation.json");need(obs==json.loads(p.read("qi-v684-packet-v011/observation.json")),"observation binding")
        raw=z.read("declaration-worklist.json");need(sha(raw)==WORK,"worklist bytes")
        work=json.loads(raw);need(len(work)==len({w["id"] for w in work})==193,"worklist")
        inv=J("source-inventory.json");need(len(inv)==len({x["path"] for x in inv})==89,"source inventory")
        files={}
        for x in inv:
            b=(root/x["path"]).read_bytes();need(b==z.read("review-sources/"+x["path"]) and sha(b)==x["sha256"] and blob(b)==x["blob"],"source "+x["path"])
            files[x["path"]]=b.decode()
        cat=build_catalog(root,obs);need(cat["catalog_digest"]==lookup.CATALOG and cat["source_tree"]==TREE,"fresh catalog")
        selected=lookup.bind_packet(root,obs,cat,packet,expected_packet_digest=PACKET);need(len(selected)==76,"selected count")
        reviews={}
        for n,lo,hi,pin in [(1,0,126,"0823ec45a37da678b5a5ea430f56695acb49049f14d3f1a36dc05c3f1f890114"),(2,126,193,"26e7ff7afd7edbf492f3aa2156ccbb8ace567723efc47f2c2f95c3c828d844a8")]:
            rec=review("preliminary-review-batch"+str(n)+".json")
            need(rec["worklist_sha256"]==WORK and dg(work[lo:hi])==pin==rec["subset"]["digest"] and [x["worklist_index"] for x in rec["comparisons"]]==list(range(lo,hi)),"exact review subset")
            for c in rec["comparisons"]:
                i=c["worklist_index"];w=work[i];need(i not in reviews and c["declaration"]==w["name_lexical"] and w["path"] in files and blob(files[w["path"]].encode())==w["source_blob"],"declaration binding "+str(i))
                reviews[i]={"id":w["id"],"source_blob":w["source_blob"],"signature_digest":w["signature_digest"],"relation":rel(c["relation"]),"reason":c["conclusion_comparison"],"assumptions_comparison":c["assumptions_comparison"],"conclusion_comparison":c["conclusion_comparison"]}
        need(set(reviews)==set(range(193)) and sum(x["relation"]=="prerequisite" for x in reviews.values())==92,"all comparisons")
        byid={x["id"]:x for x in reviews.values()}
        subject=J("subject-receipt.json");legacy=subject["lexical_receipt"];literal=J("literal-receipt.json")
        need(recall_subject(root,BASE,subject["query"])==subject and scan(root,BASE,literal["terms"])==literal,"fresh lower searches")
        ar=review("subject-anchor-comparison.json");receipt(subject,ar["subject_receipt_digest"]);need(dg(subject["anchors"])==ar["anchor_rows_digest"],"anchor array")
        anchors={}
        for c in ar["comparisons"]:
            i=c["anchor_index"];x=subject["anchors"][i];need(i not in anchors and x["path"] in files and blob(files[x["path"]].encode())==x["blob"],"anchor source")
            anchors[i]={**{k:x[k] for k in ("path","blob","line","declaration")},"relation":rel(c["relation"]),"reason":c["reason"],"assumptions_comparison":c["assumptions_comparison"],"conclusion_comparison":c["conclusion_comparison"]}
        need(set(anchors)==set(range(67)),"67 anchors")
        src=review("source-hit-comparisons.json")
        def hit_rows(rec,rr,count):
            receipt(rr,rec["receipt_digest"]);need(dg(rr["hits"])==rec["hits_digest"],"hit array")
            out={}
            for c in rec["comparisons"]:
                i=c["hit_index"];h=rr["hits"][i];need(i not in out and h["path"] in files and blob(files[h["path"]].encode())==h["blob"] and c["line"] in {m["line"] for m in h["matches"]} and c["declaration"] in files[h["path"]],"source hit "+str(i))
                out[i]={"path":h["path"],"blob":h["blob"],"line":c["line"],"declaration":c["declaration"],"relation":rel(c["relation"]),"reason":c["reason"]}
            need(set(out)==set(range(count)),"all source hits")
            return [out[i] for i in range(count)]
        leg=hit_rows(src["legacy"],legacy,30);lit=hit_rows(src["literal"],literal,35)
        kr=review("selected-kernel-comparison.json");u=J("matched-kernel-union.json")
        need(dg(u)==kr["matched_kernel_union_digest"] and len(u["observations"])==16 and len(u["unobserved_kernel_hit_ids"])==177,"kernel union")
        umap={x["lexical_id"]:x for x in u["observations"]};unknown=set(u["unobserved_kernel_hit_ids"])
        need(set(umap).isdisjoint(unknown) and set(umap)|unknown==set(byid),"union partition")
        kval={}
        for c in kr["comparisons"]:
            i=c["worklist_index"];w=work[i];k=w["id"];o=selected[k]
            need(k not in kval and c["declaration"]==w["name_lexical"] and c["relation"]==byid[k]["relation"] and umap[k]["observation"]==o and umap[k]["observation_digest"]==dg(o),"actual kernel comparison")
            kval[k]={"id":k,"observation_digest":dg(o),"type_expr_sha256":o["type_expr_sha256"],"relation":rel(c["relation"]),"type_assumptions_comparison":c["type_assumptions_and_conclusion_comparison"],"type_conclusion_comparison":c["type_assumptions_and_conclusion_comparison"],"proof_reference_review":c["proof_reference_review"]}
        need(set(kval)==set(umap),"16 selected comparisons")
        save("exact-review-join.json",{"library":list(reviews.values()),"anchors":list(anchors.values()),"legacy":leg,"literal":lit,"kernel":list(kval.values()),"unknown_kernel_ids":sorted(unknown),"material_sha256":material_hashes})
        target="For fixed actual v6.71 receivers F,G and chosen step evidence A,B, construct the higher Hom category retaining raw Four terms and actual Five naturality squares, with compatible v6.75 quotient arrows. Its dependent flag-product category realizes the strict ordinary Cat limit of the exact v6.23 face-support incidence diagram, preserving the physical two-cycle no-Hom obstruction even for two actual same-lower-lift self witnesses."
        assumptions="The existing actual NativeV621Four/Five grammar, v6.75 contextual quotient and its descended left/right whisker functors, v6.76/77 weight laws, 182 physical sites, 360 genuine flags, 1200 SharedSite generators. Fixed F,G,A,B. No heterogeneous fibre inhabitation assumption, no new replacement, no geometric six-cell."
        delta="Local objects keep raw Four at each actual edge and Type-valued Five square for every actual generator at fixed flag. Morphisms are families of existing quotient arrows satisfying the exact square equation. Identity/composition use actual functor laws and category associativity. Thicken sigma to sigma then symm(sigma) then sigma. Existing weight balance on both orientations of a genuine SharedSite gives contradiction for a compatible arrow in either direction. Explicit identity raw terms and vRight then symm(vLeft) inhabit the self fibre; lower lifts agree, higher Homs empty. Currying retains raw and square fields. Restrict by actual SelectedV623Include and prove arbitrary-cone Cat IsLimit using supporting faces. No additional observer, no global strict 3/n category, weak descent or hyperdescent claim."
        consumer="Actual evidence-preserving higher Hom bridge toward global strict 3/n and (infinity,3)-hyperdescent. Preserve original noncommutative higher obstructions; no novelty assertion."
        common={"request":"bridge","target":target,"assumptions":assumptions,"delta":delta,"consumer":consumer,"reviewer":"Assistant exact source-local comparison records at "+RECORDS,"receipt_digest":legacy["receipt_digest"],"subject_receipt_digest":subject["receipt_digest"],"anchor_comparisons":[anchors[i] for i in range(67)],"comparisons":leg,"parse_gap_reviews":[]}
        sr=assess_subject(root,BASE,subject,common)
        lr=assess(root,BASE,literal,{**common,"receipt_digest":literal["receipt_digest"],"comparisons":lit})
        save("lower-gate-assessments.json",{"subject":sr,"literal":lr})
        results=[];seen=set();seen_obs=set();seen_unknown=set()
        for n in range(15):
            q=J("library-"+str(n)+".json");k=J("kernel-"+str(n)+".json")
            need(q["query"]==subject["query"] and search_catalog(cat,q["query"],terms=q["terms"],mode=q["mode"],limit=q["limit"])==q and lookup.join_verified(cat,q,selected,PACKET)==k and not q["parse_gaps"],"exact query "+str(n))
            ids={x["id"] for x in q["hits"]};ks={x["lexical_id"] for x in k["matched_observations"]};us=set(k["without_kernel_observation"])
            need(ks.isdisjoint(us) and ks|us==ids,"query partition")
            seen|=ids;seen_obs|=ks;seen_unknown|=us
            intent="\n".join([target,assumptions,delta,consumer,"193 declaration comparisons, 67 anchors, 65 source hits, 16 selected kernel observations, 177 explicit unobserved declarations. Three retrievals HOLD_NO_DATA. Material SHA256 pins: "+json.dumps(material_hashes,sort_keys=True),gate.current_kernel_context_text(k)])
            req=seal({"request_id":"qi-v685-preflight-"+str(n),"request_revision":"r1","intent_text":intent,"candidate_count":1,"request_created_epoch":int(time.time()),"requirement_trace_ids":["higher-hom-category","physical-cycle-obstruction","genuine-incidence-cat-limit"],"test_plan_ids":["direct-lean","real-lean-mcp","axiom-audit"],"risk_labels":["lean-research-bridge"],"unresolved_candidate_questions":[],"prior_candidate_digests":[],"prior_producer_session_ids":[]},"codeai_autonomous_structured_edit_synthesis_request_digest")
            rv={**common,"library_receipt_digest":q["receipt_digest"],"kernel_receipt_digest":k["receipt_digest"],"packet_digest":PACKET,"library_comparisons":[byid[x["id"]] for x in q["hits"]],"kernel_comparisons":[kval[x["lexical_id"]] for x in k["matched_observations"]],"unobserved_kernel_hit_ids":k["without_kernel_observation"],"synthesis_request_binding":dg(req)}
            a=gate.assess_current_kernel_research(root,obs,packet,k,rv,synthesis_request=req,repository_files=files);b=assess_library(root,obs,q,rv)
            save("query-"+str(n)+".json",{"request":req,"review":rv,"kernel_receipt":k,"kernel":a,"library":b})
            results.append({"index":n,"hits":len(ids),"observed":len(ks),"unknown":len(us),"kernel":a["status"],"library":b["status"],"kernel_issues":a["issues"],"library_issues":b["issues"]})
        save("query-gate-summary.json",results)
        need(seen==set(byid) and seen_obs==set(kval) and seen_unknown==unknown,"full query coverage")
        need(sr["status"]==lr["status"]=="BRIDGE_PROPOSAL_ONLY_NOT_NOVELTY" and not sr["issues"] and not lr["issues"],"lower gate result")
        for x in results:
            if x["index"] in (2,7,8):
                need(x["hits"]==0 and x["kernel"]==x["library"]=="HOLD_RESEARCH_RECALL","no-data HOLD retained")
            else:
                need(x["kernel"]=="CURRENT_KERNEL_REVIEW_HINT_ONLY" and x["library"]=="LIBRARY_REVIEW_HINT_ONLY" and not x["kernel_issues"] and not x["library_issues"],"positive query "+str(x["index"]))
        out={"status":"QI_V685_GENUINE_HIGHER_INCIDENCE_PREFLIGHT_GREEN_WITH_NO_DATA_HOLD","source_head":BASE,"source_tree":TREE,"review_head":RECORDS,"packet_digest":PACKET,"mechanism_receipt":MECH,"recall_receipt":RECALL,"material_sha256":material_hashes,"declaration_comparisons":193,"anchors":67,"source_hits":65,"kernel_observed":16,"kernel_unobserved":177,"positive_queries":12,"no_data_queries":[2,7,8],"provider_called":False,**NO}
        out["receipt_digest"]=dg(out);save("preflight-receipt.json",out);print(json.dumps(out,sort_keys=True),flush=True)
if __name__=="__main__":
    try:main(*[Path(x).resolve() for x in sys.argv[1:4]])
    except Exception as exc:
        save("failure.json",{"status":"HOLD","obstruction":repr(exc),**NO});raise

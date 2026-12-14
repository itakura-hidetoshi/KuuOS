#!/usr/bin/env python3
"""Exact proposition-bound assessment for v6.84; no provider or Lean execution.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,subprocess,sys,zipfile
from pathlib import Path
BASE="699921d822f298cb7c7b6a7925963d4df2da4d04"
TREE="0f5fb44102f6ed4df85e562731b8658907be680a"
PARENT="d7e3092e0b02e2b256c603ff3ab701c01629503d"
RECORDS="261ea76dd1bf9a6a6420d591a4d92084e06dce41"
PACKET="ccb29026fa5f1f9a500f2582050e0a06a2e8b7eed0dc17ed4c2d4fc5891e9b0d"
MECH="2b156d8110be9de02754dae8176d9f7abd9e01404a8d90919da29365cbfb74f3"
WORK="f9f02d8d60046f2734d51646996b09bbaef4e84dce7bef796ab40a3f0fd089ab"
PINS={"packet":(49247472995,16732770576,303871,"4030d98f8a43810f2849edc33f398caa52bd32af044cd54c744262f4267a1fe8",PARENT,54),
      "reobserve":(49240449974,16730193577,38587377,"01ebf41c391b934c9a624fb9d7e784fbfabc079c1348b67388c014f2dc939e70","c82b9998bd55132095056668e743a93043e99a97",458)}
BATCH=["b8657c1df981ee60607e4ba65a3f6685b8b3d313","65eb246ee3fdcd1e9e4cb6489ca1d753d99fa801","e0b98077edc13d93846d4c9c3bd3503f328c31e9","b2eb2fead0ccb90dbfcee01a16aa082759f0d5c5","b5a7b47074e0cd95da5385bc3121e035cb1b453f","2b560131eabe152c7d7be84ee608eef7eb4c0afb"]
SUPP={"directional-classification-literal-comparison-part1.json":"77c21ec7a2a95e4d17606ef5285fb59f4796eedf","directional-classification-literal-comparison-part2.json":"6542d9442c8409b0fb7b649d9eb0b6710f53cb1f","directional-classification-selected-kernel-comparison.json":"5ce1968ac0bdd7ad7f6c9232c69ebf0de6426a98","directional-classification-subject-anchor-comparison.json":"9d910c42dcb662aa53c80ddd3284dde9106a4115","directional-classification-subject-source-hit-comparison.json":"f0e0e3489955b0a5d8c8971ca8f6d63387f11a5b"}
# Earlier part1 recorded index/reason but not a selected hit line. Bind a
# real observed line and actual declaration, never silently replace review.
PART1={1:(207,"nativeGK4AD_assocNaturality"),3:(212,"nativeGK4AF_assocNaturality"),4:(209,"nativeGK4AH_assocNaturality"),5:(171,"nativeGK4AU_assocNaturality"),6:(198,"nativeGK4AV_assocNaturality"),7:(170,"nativeGK4C_assocNaturality_unitCount"),8:(64,"KuuNativeF45Tree.DepthRotationRoute.gk4wCastCharge"),11:(157,"nativeGK4ZBackward_assocNaturality"),16:(34,"nativeV683DepthCharge"),17:(21,"nativeV682RootCharge"),18:(80,"nativeF54P90AssocNaturalityLeftRoute"),19:(250,"nativeF55P91AssocNaturalityFullWitnessClass_eq_iff"),21:(111,"nativeF55P91_assocNaturalityCell_pentagonCharge_zero"),22:(87,"NativeF55P92AssocComparison"),23:(125,"nativeF55P92_unit_assoc_left_words"),24:(294,"nativeF55P93TripleLeftClass_spec"),25:(280,"nativeF55P93AssocFour_new_not_old_unit"),26:(97,"nativeF55P93_original_unit_classes_distinct")}
T=Path(os.environ["RUNNER_TEMP"]);OUT=T/"qi-v684-directional-gate"
NO={k:False for k in ("candidate_generated","research_admission_granted","proof_authority","novelty_certified","execution_authority","merge_authority","external_model_called","full_transitive_proof_dependencies_verified","mathematical_review_complete")}
def need(ok,msg):
    if not ok: raise ValueError("HOLD: "+msg)
def sha(b):return hashlib.sha256(b).hexdigest()
def dg(o):return sha(json.dumps(o,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode())
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(Path(p).read_bytes())
def save(n,o):
    with (OUT/n).open("x",encoding="utf-8") as f:json.dump(o,f,sort_keys=True,ensure_ascii=False,indent=2);f.write("\n")
def git(root,*args):return subprocess.check_output(["git","-C",str(root),*args],text=True).strip()
def receipt(o,pin):need(o["receipt_digest"]==pin==dg({k:v for k,v in o.items() if k!="receipt_digest"}),"receipt "+pin)
def load(name,p):
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[name]=m;s.loader.exec_module(m);return m
def archive(label):
    run,aid,size,h,head,count=PINS[label]
    r=read(OUT/(label+"-run.json"));a=read(OUT/(label+"-artifact.json"))
    need(r["id"]==run and r["head_sha"]==head and r["status"]=="completed" and r["conclusion"]=="success" and r["run_attempt"]==1,"run "+label)
    need(a["id"]==aid and a["workflow_run"]["id"]==run and a["workflow_run"]["head_sha"]==head and a["size_in_bytes"]==size and a["digest"]=="sha256:"+h and not a["expired"],"artifact "+label)
    p=T/("qi-v684-gate-"+label+".zip")
    with p.open("rb") as f:actual=hashlib.file_digest(f,"sha256").hexdigest()
    need(p.stat().st_size==size and actual==h,"raw ZIP "+label)
    z=zipfile.ZipFile(p);ns=z.namelist();need(len(ns)==len(set(ns))==count and z.testzip() is None,"CRC "+label)
    return z
def main(root,proposal,records):
    need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE and not git(root,"status","--porcelain","--untracked-files=no"),"fixed canonical")
    need(read(OUT/"main-ref.json")["object"]["sha"]==BASE,"live main")
    need(git(proposal,"rev-parse","HEAD")==os.environ["GITHUB_SHA"] and git(proposal,"rev-parse","HEAD^")==PARENT,"exact independent parent")
    need(git(records,"rev-parse","HEAD")==RECORDS and not git(records,"status","--porcelain","--untracked-files=no"),"fixed review head")
    for f,h in [("runtime/kuuos_codeai_prior_proof_kernel_memory_v0_11.py","8004bc7b94c654b6928a9ac1de45771cae5bd25c"),("runtime/kuuos_codeai_prior_proof_kernel_research_gate_v0_11.py","6c3a1f70f587ad33dac8d5a24a833ad0411ad333")]:
        need(git(proposal,"hash-object",f)==h,"unchanged mechanism "+f)
    sys.path.insert(0,str(root))
    from runtime.kuuos_codeai_prior_proof_recall_gate_v0_1 import assess,scan,RELATIONS
    from runtime.kuuos_codeai_prior_proof_subject_gate_v0_2 import recall_subject,assess_subject
    from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import build_catalog,search_catalog,assess_library
    from runtime.kuuos_codeai_candidate_patch_envelope_v0_1 import seal
    lookup=load("runtime.kuuos_codeai_prior_proof_kernel_memory_v0_11",proposal/"runtime/kuuos_codeai_prior_proof_kernel_memory_v0_11.py")
    gate=load("runtime.kuuos_codeai_prior_proof_kernel_research_gate_v0_11",proposal/"runtime/kuuos_codeai_prior_proof_kernel_research_gate_v0_11.py")
    need(lookup.FIXED_PACKET_DIGEST==gate.CERTIFIED_PACKET_DIGEST==PACKET,"packet pin")
    def record(n,h):
        b=(records/"research/qi/v684-r1"/n).read_bytes();need(blob(b)==h,"review blob "+n)
        v=json.loads(b);need(v["source_head"]==BASE and v["source_tree"]==TREE and v["research_admission_granted"] is False and v["candidate_generated"] is False,"review scope "+n)
        return v
    def supp(n):return record(n,SUPP[n])
    def relation(r):
        need(r in RELATIONS and r!="unresolved","unresolved relation "+str(r));return r
    with archive("packet") as p,archive("reobserve") as z:
        J=lambda n:json.loads(z.read(n))
        mech=json.loads(p.read("qi-v684-packet-v011-independent/mechanism-independent-receipt.json"));receipt(mech,MECH)
        need(mech["packet_gate_independent_ci"] is True and mech["distinct_actual_runner"] is True and mech["replay_head"]==PARENT and mech["source_head"]==BASE and mech["source_tree"]==TREE and mech["packet_digest"]==PACKET,"independent mechanism")
        packet=json.loads(p.read("qi-v684-packet-v011/current-kernel-packet-v0_11-r1.json"));need(dg(packet)==PACKET,"packet bytes")
        obs=J("observation.json");need(obs==json.loads(p.read("qi-v684-packet-v011/observation.json")),"observation binding")
        raw=z.read("declaration-worklist.json");need(sha(raw)==WORK,"worklist bytes")
        work=json.loads(raw);need(len(work)==len({x["id"] for x in work})==234,"worklist count")
        inv=J("source-inventory.json");need(len(inv)==116 and len({x["path"] for x in inv})==116,"source inventory")
        files={}
        for x in inv:
            b=(root/x["path"]).read_bytes()
            need(b==z.read("review-sources/"+x["path"]) and sha(b)==x["sha256"] and blob(b)==x["blob"],"exact source "+x["path"])
            files[x["path"]]=b.decode()
        catalog=build_catalog(root,obs);need(catalog["catalog_digest"]==lookup.CATALOG and catalog["source_tree"]==TREE,"fresh canonical catalog")
        selected=lookup.bind_packet(root,obs,catalog,packet,expected_packet_digest=PACKET);need(len(selected)==76,"selected inventory")
        subject=J("subject-receipt.json");literal=J("literal-receipt.json");legacy=subject["lexical_receipt"];query=subject["query"]
        need(recall_subject(root,BASE,query)==subject and scan(root,BASE,literal["terms"])==literal,"fresh exact lower searches")
        reviews={};problems=[];batchcounts=[]
        for n,h in enumerate(BATCH,1):
            rec=record("directional-charge-preliminary-declaration-review-batch"+str(n)+".json",h);old=len(reviews)
            for g in rec["reviewed_files"]:
                for c in g["comparisons"]:
                    i=c["worklist_index"];w=work[i]
                    if i in reviews or w["path"]!=g["path"] or w["source_blob"]!=g["source_blob"] or w["line"]!=c["line"] or w["name_lexical"]!=c["declaration"]:
                        problems.append({"index":i,"record":c,"actual":w,"group_path":g["path"],"group_blob":g["source_blob"]});continue
                    reviews[i]={"id":w["id"],"source_blob":w["source_blob"],"signature_digest":w["signature_digest"],"relation":relation(c["relation"]),"reason":c["conclusion_comparison"],"assumptions_comparison":g["assumptions_comparison"],"conclusion_comparison":c["conclusion_comparison"]}
            batchcounts.append(len(reviews)-old)
        save("worklist-rejoin-audit.json",{"matched":len(reviews),"batch_counts":batchcounts,"mismatches":problems,"missing":sorted(set(range(234))-set(reviews))})
        need(not problems and set(reviews)==set(range(234)) and sum(x["relation"]=="prerequisite" for x in reviews.values())==22,"exact all worklist comparisons")
        byid={x["id"]:x for x in reviews.values()}
        ac=supp("directional-classification-subject-anchor-comparison.json");receipt(subject,ac["subject_receipt_digest"]);need(dg(subject["anchors"])==ac["anchor_rows_digest"],"anchor array")
        anchors={}
        for c in ac["comparisons"]:
            i=c["anchor_index"];a=subject["anchors"][i]
            need(i not in anchors and a["path"] in files and blob(files[a["path"]].encode())==a["blob"],"anchor source")
            anchors[i]={**{k:a[k] for k in ("path","blob","line","declaration")},"relation":relation(c["relation"]),"reason":c["conclusion_comparison"],"assumptions_comparison":c["assumptions_comparison"],"conclusion_comparison":c["conclusion_comparison"]}
        need(set(anchors)==set(range(67)),"67 anchors")
        def source_rows(rec,rr,out,part1=False):
            receipt(rr,rec.get("literal_receipt_digest",rec.get("receipt_digest")))
            need(dg(rr["hits"])==rec.get("literal_hits_digest",rec.get("hits_digest")),"hit array")
            for c in rec.get("reviewed",rec.get("comparisons",[])):
                i=c["hit_index"];h=rr["hits"][i];line,name=PART1[i] if part1 else (c["line"],c["declaration"])
                need(i not in out and h["path"] in files and blob(files[h["path"]].encode())==h["blob"] and line in {m["line"] for m in h["matches"]} and name in files[h["path"]],"source hit rejoin "+str(i))
                out[i]={"path":h["path"],"blob":h["blob"],"line":line,"declaration":name,"relation":relation(c["relation"]),"reason":c["reason"]}
        lit={};leg={}
        source_rows(supp("directional-classification-literal-comparison-part1.json"),literal,lit,True)
        source_rows(supp("directional-classification-literal-comparison-part2.json"),literal,lit)
        source_rows(supp("directional-classification-subject-source-hit-comparison.json"),legacy,leg)
        need(set(lit)==set(range(28)) and set(leg)==set(range(30)),"58 source hits")
        kr=supp("directional-classification-selected-kernel-comparison.json")
        bind=[{"index":i,"id":x["id"],"observation_digest":dg(selected[x["id"]]),"type_expr_sha256":selected[x["id"]]["type_expr_sha256"]} for i,x in enumerate(work) if x["id"] in selected]
        unknown=[x["id"] for x in work if x["id"] not in selected]
        need(len(bind)==28 and len(unknown)==206 and dg(bind)==kr["binding_array_digest"] and dg(unknown)==kr["unobserved_id_array_digest"],"kernel union bindings")
        kval={}
        for c in kr["comparisons"]:
            i=c["worklist_index"];w=work[i];o=selected[w["id"]]
            need(w["id"] not in kval and c["declaration"]==w["name_lexical"] and c["relation"]==byid[w["id"]]["relation"],"kernel review relation")
            kval[w["id"]]={"id":w["id"],"observation_digest":dg(o),"type_expr_sha256":o["type_expr_sha256"],"relation":relation(c["relation"]),"type_assumptions_comparison":c["type_assumptions_and_conclusion_comparison"],"type_conclusion_comparison":c["type_assumptions_and_conclusion_comparison"],"proof_reference_review":c["proof_reference_review"]}
        need(set(kval)=={x["id"] for x in bind},"28 kernel comparisons")
        save("exact-review-join.json",{"library":list(reviews.values()),"anchors":list(anchors.values()),"literal":list(lit.values()),"legacy":list(leg.values()),"kernel":list(kval.values()),"unknown_kernel_ids":unknown,"prior_root_unresolved":475,"prior_transport_unresolved":440})
        target="For the genuine F54 route-level directional signed charge with weights List Bool -> Int, uniform structural preservation at the empty prefix on the actual inhabited north zero-depth tree family holds iff the weight factors through occurrence support of false and true."
        assumptions="Actual dependent chain, castDepths, trans, leftContext and rightContext constructors; original F55, selected P92B, and existing structural seams only; false=left, true=right; necessity uses actual north hexagon zero-depth trees. No raw proof identification."
        delta="Prove the single classification iff. Supporting obligations: define signed route recursion for arbitrary prefix; actual P92B three-argument naturality puts LL,LR,R versus L,RL,RR. Use actual suffix casts and two units at every argument and close by left/right contexts to derive adjacent duplicate and swap relations at all prefixes/suffixes. Normalize words only at the level of weights. Establish generic preservation for every prefix by actual original/P92/seam induction and use GK4N to factor the resulting observation. Do not infer raw equality or global coherence."
        consumer="Typed bridge for subsequent four-component observation and genuine F45 context transport; no broad novelty or universal observer classification."
        common={"request":"bridge","target":target,"assumptions":assumptions,"delta":delta,"consumer":consumer,"reviewer":"Assistant source-local comparisons at fixed research HEAD "+RECORDS,"receipt_digest":legacy["receipt_digest"],"subject_receipt_digest":subject["receipt_digest"],"anchor_comparisons":[anchors[i] for i in range(67)],"comparisons":[leg[i] for i in range(30)],"parse_gap_reviews":[]}
        subj=assess_subject(root,BASE,subject,common)
        lr=assess(root,BASE,literal,{**common,"receipt_digest":literal["receipt_digest"],"comparisons":[lit[i] for i in range(28)]})
        save("lower-gate-assessments.json",{"subject":subj,"literal":lr})
        results=[];union=set();um=set();uu=set()
        for n in range(12):
            q=J("library-"+str(n)+".json")
            need(q["query"]==query and search_catalog(catalog,query,terms=q["terms"],mode=q["mode"],limit=q["limit"])==q and not q["parse_gaps"],"exact retrieval "+str(n))
            k=lookup.join_verified(catalog,q,selected,PACKET)
            m={r["lexical_id"] for r in k["matched_observations"]};u=set(k["without_kernel_observation"]);hs={x["id"] for x in q["hits"]}
            need(not m&u and m|u==hs,"partition")
            union|=hs;um|=m;uu|=u
            intent="\n".join([target,assumptions,delta,consumer,"All 234 preliminary declaration comparisons, 67 anchors, 58 file hits, 28 selected kernel observations and 206 unobserved declarations retained. Query group 5 is HOLD_NO_DATA. Historical 475/440 worklists remain unresolved. Preflight assessment only; no provider requested in this CI.",gate.current_kernel_context_text(k)])
            # This is the actual scoped assessment request, not a provider response.
            req=seal({"request_id":"qi-v684-directional-preflight-"+str(n),"request_revision":"r1","intent_text":intent,"candidate_count":1,"request_created_epoch":int(__import__("time").time()),"requirement_trace_ids":["directional:classification"],"test_plan_ids":["direct-lean","real-lean-mcp","axiom-audit"],"risk_labels":["lean-research-bridge"],"unresolved_candidate_questions":[],"prior_candidate_digests":[],"prior_producer_session_ids":[]},"codeai_autonomous_structured_edit_synthesis_request_digest")
            review={**common,"library_receipt_digest":q["receipt_digest"],"kernel_receipt_digest":k["receipt_digest"],"packet_digest":PACKET,"library_comparisons":[byid[x["id"]] for x in q["hits"]],"kernel_comparisons":[kval[x["lexical_id"]] for x in k["matched_observations"]],"unobserved_kernel_hit_ids":k["without_kernel_observation"],"synthesis_request_binding":dg(req)}
            kg=gate.assess_current_kernel_research(root,obs,packet,k,review,synthesis_request=req,repository_files=files)
            lg=assess_library(root,obs,q,review)
            save("query-"+str(n)+".json",{"request":req,"review":review,"kernel_receipt":k,"kernel":kg,"library":lg})
            results.append({"index":n,"hits":len(hs),"observed":len(m),"unknown":len(u),"kernel":kg["status"],"library":lg["status"],"kernel_issues":kg["issues"],"library_issues":lg["issues"]})
        save("query-gate-summary.json",results)
        need(union==set(byid) and um==set(kval) and uu==set(unknown),"exact all-query union")
        need(subj["status"]==lr["status"]=="BRIDGE_PROPOSAL_ONLY_NOT_NOVELTY" and not subj["issues"] and not lr["issues"],"actual lower gate assessment")
        for r in results:
            if r["index"]==5:
                need(r["hits"]==0 and r["kernel"]=="HOLD_RESEARCH_RECALL" and r["library"]=="HOLD_RESEARCH_RECALL","no-data HOLD must persist")
            else:
                need(r["kernel"]=="CURRENT_KERNEL_REVIEW_HINT_ONLY" and r["library"]=="LIBRARY_REVIEW_HINT_ONLY" and not r["kernel_issues"] and not r["library_issues"],"positive group assessment "+str(r["index"]))
        out={"status":"QI_V684_DIRECTIONAL_CLASSIFICATION_PREFLIGHT_GREEN_WITH_NO_DATA_HOLD","source_head":BASE,"source_tree":TREE,"review_head":RECORDS,"packet_digest":PACKET,"mechanism_receipt":MECH,"library_reviewed":234,"subject_anchors":67,"source_hits":58,"kernel_observed":28,"kernel_unobserved":206,"positive_query_review_hints":11,"no_data_hold_query":5,"provider_called":False,**NO}
        out["receipt_digest"]=dg(out);save("preflight-receipt.json",out);print(json.dumps(out,sort_keys=True),flush=True)
if __name__=="__main__":
    try:main(*[Path(x).resolve() for x in sys.argv[1:4]])
    except Exception as exc:
        save("failure.json",{"status":"HOLD","obstruction":repr(exc),**NO});raise

#!/usr/bin/env python3
"""Rejoin exact research reviews, run actual v0.10 CodeAI gates, and submit local material only if permitted.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import dataclasses,hashlib,importlib.util,json,os,re,subprocess,sys,time,zipfile
from pathlib import Path
BASE="d6ce707c07ccf580c707a6ee61e4d4de82386a1d"
TREE="45d894f3884a0d18a457765c053859018ec0a15f"
REVIEW_HEAD="dce54b8737ed02325923b0fd585023204c5fcb4b"
PACKET="eb3374fb8c1f924a5964151e1050ac6e2d7484f079a7c9cd13eeb7779092bac7"
ALIGNMENT="326fb8d4d17aee0d0121c128fb0c8738e08ef26fee6212bc186a20f304fdd007"
MECH="59e09569e1d6f9a7fb26c58b38bab2578f5282a331126d55777d9fd66482d04f"
PATH="formal/Kuu/F112/PolygonNativeC60DepthContextChargeV6_83.lean"
PINS={
 "aligned":(49205123974,16714650418,221875,"a98fc92261a5b4bac0f6f87c33bc5d1bd6472c6fdb56d3a1987cfe9139f3b87e","9b58d48890c7bd7afdd9b00323a7cc17ef2f648d",25),
 "packet":(49202529958,16713576513,300533,"f62abc26ddd492c274d59239956f34a39f6fb487550efee444b23e5117195b76","62dd39b4ec8e60188ddd44cf0e9aaf5a1ec42cc3",55),
 "reobserve":(49190762834,16708264774,38518288,"c942c3a8b119fd467cdefd223d10f73239345c112d03248697f0313ce87e7089","7603b80de2a22c0a89fcfd3765a264a0a9429616",429)}
REVIEW_BLOBS={
 "depth-charge-declaration-comparison-batch1.json":"e6f1345d9b4339e39587a7aa67eb5ae04fde4557",
 "depth-charge-declaration-comparison-batch2.json":"1f4d6d1bddd2c19400d08b71e4471d8d37c9c891",
 "depth-charge-declaration-comparison-batch3.json":"09c5c85ad203ed24d4e9c946aab480aa0103bd47",
 "depth-charge-declaration-comparison-batch4.json":"b13f238d0463f1973e2e9372a135bb5cfd91e7ae",
 "depth-charge-declaration-comparison-batch5.json":"382b071d9ab2d3ddb2fd9725ff6edb1ffe7079c3",
 "depth-charge-subject-anchor-comparison.json":"6eaf0f3540085bbf804f5516e57eb13d5db02d99",
 "depth-charge-lower-gate-source-kernel-comparison.json":"ae960228811772048c3e20a54f80da6e07204380"}
SUBSETS=["037d3cb9bbef1c8407c10a77442703100c636e742995fe69d715de95a1e9fde0","99e42bffb968db2f1a43973d72108399e9bc77612dc3ae478b433d45b5a492fd","753a2e10d1f94bae6e22ae98e12b4a7d397c538c804404b125d027d16284e52a","c072b942e9ecb58fbfb68fadcc2f3dd9956b2e9bbbe052757e4f264df8b722e3","b366d4a931aa0601f5919e6ac9167ed14735bbf9f95856ef1438e3335990eaab"]
NO_AUTHORITY={k:False for k in ("mathematical_review_complete","research_admission_granted","proof_authority","novelty_certified","execution_authority","merge_authority","external_model_called","full_transitive_proof_dependencies_verified")}
def need(ok,why):
    if not ok: raise ValueError("HOLD: "+why)
def digest(o):return hashlib.sha256(json.dumps(o,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode()).hexdigest()
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(Path(p).read_bytes())
def save(p,o):
    with Path(p).open("x",encoding="utf-8") as f:json.dump(o,f,sort_keys=True,ensure_ascii=False,indent=2);f.write("\n")
def git(root,*args):return subprocess.check_output(["git","-C",str(root),*args],text=True).strip()
def load(name,p):
    spec=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(spec);sys.modules[name]=m;spec.loader.exec_module(m);return m
def receipt(x,pin):
    need(x["receipt_digest"]==pin==digest({k:v for k,v in x.items() if k!="receipt_digest"}),"receipt "+pin)
def archive(inp,label):
    run,aid,size,h,head,count=PINS[label]
    r=read(inp/(label+"-run.json"));a=read(inp/(label+"-artifact.json"))
    need(r["id"]==run and r["head_sha"]==head and r["conclusion"]=="success" and r["status"]=="completed" and r["run_attempt"]==1,"run "+label)
    need(a["id"]==aid and a["workflow_run"]["id"]==run and a["workflow_run"]["head_sha"]==head and a["size_in_bytes"]==size and a["digest"]=="sha256:"+h and not a["expired"],"artifact "+label)
    p=inp/(label+".zip")
    with p.open("rb") as f:actual=hashlib.file_digest(f,"sha256").hexdigest()
    need(p.stat().st_size==size and actual==h,"actual ZIP "+label)
    z=zipfile.ZipFile(p);ns=z.namelist();need(len(ns)==len(set(ns))==count,"member inventory "+label)
    if label!="reobserve":need(z.testzip() is None,"CRC "+label)
    return z
def main(root,harness,records,inp,out):
    start=int(time.time())
    need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE and read(inp/"main-ref.json")["object"]["sha"]==BASE and not git(root,"status","--porcelain","--untracked-files=no"),"fixed canonical")
    need(git(records,"rev-parse","HEAD")==REVIEW_HEAD and not (root/PATH).exists(),"fixed reviews and append-only")
    sys.path.insert(0,str(root))
    from runtime.kuuos_codeai_prior_proof_recall_gate_v0_1 import assess,RELATIONS
    from runtime.kuuos_codeai_prior_proof_subject_gate_v0_2 import assess_subject
    from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import assess_library
    from runtime.kuuos_codeai_candidate_patch_envelope_v0_1 import seal
    from runtime.kuuos_codeai_intent_repository_observation_envelope_v0_1 import build_codeai_intent_repository_observation_envelope
    from runtime.kuuos_codeai_autonomous_structured_edit_synthesis_v0_1 import ProviderAdapter
    load("runtime.kuuos_codeai_prior_proof_kernel_memory_v0_10",harness/"runtime/kuuos_codeai_prior_proof_kernel_memory_v0_10.py")
    gate=load("runtime.kuuos_codeai_prior_proof_kernel_research_gate_v0_10",harness/"runtime/kuuos_codeai_prior_proof_kernel_research_gate_v0_10.py")
    need(gate.CERTIFIED_PACKET_DIGEST==PACKET,"exact gate")
    def reviewfile(n):
        p=records/"research/qi/v683-r1"/n;raw=p.read_bytes()
        need(blob(raw)==REVIEW_BLOBS[n],"review blob "+n)
        x=json.loads(raw);need(x["source_head"]==BASE and x["source_tree"]==TREE and x["research_admission_granted"] is False,"review scope "+n)
        return x
    def relation(r):
        q="distinct" if r=="distinct_scope" else r
        need(q in RELATIONS and q!="unresolved","unresolved comparison")
        return q
    with archive(inp,"aligned") as z,archive(inp,"packet") as p,archive(inp,"reobserve") as s:
        ar=json.loads(z.read("aligned-recall-receipt.json"));receipt(ar,ALIGNMENT)
        need(ar["source_head"]==BASE and ar["source_tree"]==TREE and ar["packet_digest"]==PACKET and ar["all_six_retrievals_reproduced"] is True and not ar["candidate_generated"],"alignment receipt")
        m=json.loads(p.read("qi-v683-packet-v010-independent/mechanism-independent-receipt.json"));receipt(m,MECH)
        need(m["packet_gate_independent_ci"] is True and m["distinct_actual_runner"] is True and m["source_head"]==BASE and m["packet_digest"]==PACKET,"independent mechanism")
        packet=json.loads(p.read("qi-v683-packet-v010/current-kernel-packet-v0_10-r1.json"));need(digest(packet)==PACKET,"packet")
        obs=json.loads(z.read("observation.json"));need(obs==json.loads(p.read("qi-v683-packet-v010/observation.json"))==json.loads(s.read("observation.json")),"observation")
        workraw=s.read("declaration-worklist.json");need(sha(workraw)==ar["original_worklist_sha256"]=="bf2eb6d61429a88079d12e63109f278b8967072bd29a52f0ceefcef54765f930","worklist")
        work=json.loads(workraw);need(len(work)==len({x["id"] for x in work})==280,"worklist count")
        inv=json.loads(s.read("source-inventory.json"));need(len(inv)==118,"source inventory")
        files={}
        for x in inv:
            raw=(root/x["path"]).read_bytes()
            need(raw==s.read("review-sources/"+x["path"]) and sha(raw)==x["sha256"] and blob(raw)==x["blob"],"exact source "+x["path"])
            files[x["path"]]=raw.decode("utf-8")
        key=lambda x:(x["path"],x["source_blob"],x["line"])
        indices={key(x):i for i,x in enumerate(work)};need(len(indices)==280,"unique worklist keys")
        reviews={};subset_sizes=[]
        for n in range(1,6):
            rec=reviewfile("depth-charge-declaration-comparison-batch"+str(n)+".json");before=set(reviews)
            if n in (1,2,5):
                groups=rec["reviewed_files"]
            else:
                groups=[{"path":r["path"],"source_blob":r["source_blob"],"assumptions_comparison":r["assumptions_and_conclusion_comparison"],"declaration_comparisons":[r]} for r in rec["reviewed"]]
            for g in groups:
                for c in g["declaration_comparisons"]:
                    i=c["worklist_index"] if n==5 else indices[(g["path"],g["source_blob"],c["line"])]
                    w=work[i];need(i not in reviews and w["path"]==g["path"] and w["source_blob"]==g["source_blob"] and w["path"] in files,"exact review join")
                    if "id" in c:need(c["id"]==w["id"] and c["signature_digest"]==w["signature_digest"],"signature binding")
                    if "name" in c:need(c["name"]==w["name_lexical"],"name binding")
                    conclusion=c.get("conclusion_comparison",c.get("assumptions_and_conclusion_comparison"))
                    assumptions=g["assumptions_comparison"];need(bool(conclusion) and bool(assumptions),"nonempty comparison")
                    reviews[i]={"id":w["id"],"source_blob":w["source_blob"],"signature_digest":w["signature_digest"],"relation":relation(c["relation"]),"reason":conclusion,"assumptions_comparison":assumptions,"conclusion_comparison":conclusion}
            sub=sorted(set(reviews)-before)
            need(digest([work[i] for i in sub])==SUBSETS[n-1],"subset digest "+str(n))
            subset_sizes.append(len(sub))
        need(subset_sizes==[123,14,18,19,106] and set(reviews)==set(range(280)),"all exact review subsets")
        byid={c["id"]:c for c in reviews.values()}
        need(sum(c["relation"]=="prerequisite" for c in byid.values())==44 and sum(c["relation"]=="distinct" for c in byid.values())==236,"review relation counts")
        subject=json.loads(z.read("subject-receipt.json"));literal=json.loads(z.read("literal-receipt.json"));legacy=subject["lexical_receipt"]
        sr=reviewfile("depth-charge-subject-anchor-comparison.json");receipt(subject,sr["subject"]["receipt_digest"])
        need(digest(subject["anchors"])==sr["subject"]["anchor_rows_digest"],"anchor array")
        anchors={}
        for g in sr["anchor_comparisons_by_source"]:
            sub=[]
            for c in g["anchor_comparisons"]:
                i=c["anchor_index"];a=subject["anchors"][i]
                need(i not in anchors and a["path"]==g["path"] and a["blob"]==g["source_blob"] and a["line"]==c["line"] and a["declaration"]==c["declaration"],"anchor rejoin")
                sub.append(a)
                anchors[i]={"path":a["path"],"blob":a["blob"],"line":a["line"],"declaration":a["declaration"],"relation":relation(c["relation"]),"reason":c["reason"],"assumptions_comparison":g["assumptions_comparison"],"conclusion_comparison":c["conclusion_comparison"]}
            need(digest(sub)==g["anchor_subset_digest"],"anchor subgroup")
        need(set(anchors)==set(range(67)),"67 exact anchors")
        low=reviewfile("depth-charge-lower-gate-source-kernel-comparison.json")
        def file_reviews(group,r,count):
            a=low[group];receipt(r,a["receipt_digest"]);need(digest(r["hits"])==a["hits_digest"],"file hit digest")
            rows={}
            for c in a["comparisons"]:
                i=c["hit_index"];h=r["hits"][i]
                need(i not in rows and h["path"] in files and blob(files[h["path"]].encode())==h["blob"] and c["line"] in {m["line"] for m in h["matches"]},"file hit rejoin "+group+":"+str(i))
                rows[i]={"path":h["path"],"blob":h["blob"],"line":c["line"],"declaration":c["declaration"],"relation":relation(c["relation"]),"reason":c["reason"]}
            need(set(rows)==set(range(count)),"complete file review "+group)
            return [rows[i] for i in range(count)]
        litrows=file_reviews("literal",literal,27);legrows=file_reviews("subject_legacy",legacy,30)
        union=json.loads(z.read("matched-kernel-union.json"))
        need(digest(union)==low["kernel"]["union_digest"] and len(union["unobserved_kernel_hit_ids"])==267,"explicit kernel unknowns")
        kr={}
        for c in low["kernel"]["comparisons"]:
            x=union["observations"][c["union_index"]];o=x["observation"];i=x["lexical_id"]
            need(i not in kr and o["name"].endswith("."+c["name"]) and digest(o)==x["observation_digest"] and relation(c["relation"])==byid[i]["relation"],"kernel review join "+c["name"])
            kr[i]={"id":i,"relation":relation(c["relation"]),"observation_digest":x["observation_digest"],"type_expr_sha256":o["type_expr_sha256"],"type_assumptions_comparison":c["type_assumptions_and_conclusion_comparison"],"type_conclusion_comparison":c["type_assumptions_and_conclusion_comparison"],"proof_reference_review":c["proof_reference_review"]}
        need(len(kr)==13,"13 selected direct observations")
        ks=[json.loads(z.read("aligned-kernel-"+str(n)+".json")) for n in range(6)]
        need({h["id"] for k in ks for h in k["lexical_receipt"]["hits"]}==set(byid),"all six library receipts covered")
    now=int(time.time());session="qi-v683-"+os.environ["GITHUB_RUN_ID"]+"-"+os.environ["GITHUB_RUN_ATTEMPT"]
    target="Classify depth-dependent signed cast-minus-rotation observers on genuine native F54 routes: uniform preservation at offset zero on the actual north zero-depth self-block family iff a(d+1)=a(d+2) for every d. Prove generic sufficiency, actual structural quotient factor, and two-coefficient uniqueness."
    assumptions="a : Nat → Int; actual dependent F54 route grammar, actual P92B and structural seams; necessity on the inhabited physical north hexagon family, not on an arbitrary empty fiber; no new comparison constructors."
    delta="Return Nat → Int by route induction; chain is -a(d)*length, cast is a(d), trans adds, contexts shift depth. Reuse Q and rho to prove R_a(d,r)=a(1)*Q(r)+(a(d)-a(1))*rho(r). Necessity by actual .leftContext and .assocNaturality cast/unit/unit on zero-depth physical trees. Both associator primitive contributions cancel. Distinct actual self-routes at node t t give (Q,rho)=(1,1) and (1,0) for uniqueness. Do not infer source evidence from scalar equality."
    consumer="Required typed bridge for future directional context-weight classification and genuine F45 transport; not a universal classification of all observers or global strict higher category."
    common=dict(request="bridge",target=target,assumptions=assumptions,delta=delta,consumer=consumer,reviewer="Assistant source-local mathematical comparisons preserved in exact Git review commits",receipt_digest=legacy["receipt_digest"],subject_receipt_digest=subject["receipt_digest"],anchor_comparisons=[anchors[i] for i in range(67)],comparisons=legrows,parse_gap_reviews=[])
    def make_review(k,n):
        lib=k["lexical_receipt"]
        need(not lib["parse_gaps"] and lib["query"]==subject["query"],"query and gap boundary")
        rows=[]
        for x in lib["hits"]:
            c=byid[x["id"]];need(c["source_blob"]==x["source_blob"] and c["signature_digest"]==x["signature_digest"],"library signature")
            rows.append(c)
        return dict(common,library_receipt_digest=lib["receipt_digest"],kernel_receipt_digest=k["receipt_digest"],packet_digest=PACKET,library_comparisons=rows,kernel_comparisons=[kr[x["lexical_id"]] for x in k["matched_observations"]],unobserved_kernel_hit_ids=k["without_kernel_observation"])
    k=ks[0]
    delta += " R3 repair of R2 line 153: explicitly equate d+1+1 and d+2, simplify the actual naturality equality and take its symmetry. No statement or hypothesis change. R2 failed candidate digest c9db810f8f8dc11b7187f7954cbf01d601c267f4291c99da08703ccc7a05d168. The actual R2 proof failure has been reobserved before this synthesis."
    intent="\n".join([target,assumptions,delta,consumer,"Historical 475 root and 440 transport declarations remain unresolved as separate worklists; no broad novelty claim. All current 280 library, 67 anchor, 57 source-hit comparisons and 13 observed kernel comparisons are preserved; 267 have no selected kernel observation. Only one new Lean file. Local callback submits assistant-authored material, not external model generation.",gate.current_kernel_context_text(k)])
    req=seal({"request_id":session,"request_revision":"r3","intent_text":intent,"candidate_count":1,"request_created_epoch":now,"requirement_trace_ids":["depth-charge:recursion","depth-charge:two-invariant-sufficiency","depth-charge:physical-necessity","depth-charge:factor-and-uniqueness"],"test_plan_ids":["direct-lean","real-lean-mcp","axiom-audit"],"risk_labels":["lean-research-bridge"],"unresolved_candidate_questions":[],"prior_candidate_digests":["c9db810f8f8dc11b7187f7954cbf01d601c267f4291c99da08703ccc7a05d168"],"prior_producer_session_ids":[]},"codeai_autonomous_structured_edit_synthesis_request_digest")
    review=make_review(k,0);review["synthesis_request_binding"]=digest(req)
    save(out/"actual-synthesis-request.json",req);save(out/"actual-synthesis-review.json",review)
    save(out/"full-review-join.json",{"library":list(reviews.values()),"anchors":list(anchors.values()),"literal":litrows,"subject_legacy":legrows,"kernel":list(kr.values()),"unobserved_kernel_hit_ids":union["unobserved_kernel_hit_ids"],"previous_root_unresolved":475,"previous_transport_unresolved":440})
    results=[]
    for n,q in enumerate(ks):
        rv=make_review(q,n)
        # Each supplemental assessment has its own matching intent/receipt; only primary is sent to provider.
        rq=req if n==0 else seal(dict({a:b for a,b in req.items() if a!="codeai_autonomous_structured_edit_synthesis_request_digest"},intent_text=intent+"\n"+gate.current_kernel_context_text(q),request_id=session+"-review-"+str(n)),"codeai_autonomous_structured_edit_synthesis_request_digest")
        rv["synthesis_request_binding"]=digest(rq)
        a=gate.assess_current_kernel_research(root,obs,packet,q,rv,synthesis_request=rq,repository_files=files)
        b=assess_library(root,obs,q["lexical_receipt"],rv)
        results.append({"index":n,"kernel":a,"library":b})
    sr=assess_subject(root,BASE,subject,review)
    lr=assess(root,BASE,literal,dict(review,receipt_digest=literal["receipt_digest"],comparisons=litrows))
    save(out/"gate-assessments.json",{"six":results,"subject":sr,"literal":lr})
    need(all(r["kernel"]["status"]=="CURRENT_KERNEL_REVIEW_HINT_ONLY" and not r["kernel"]["issues"] and r["library"]["status"]=="LIBRARY_REVIEW_HINT_ONLY" and not r["library"]["issues"] for r in results),"actual six kernel/library gates")
    need(sr["status"]=="BRIDGE_PROPOSAL_ONLY_NOT_NOVELTY" and not sr["issues"] and lr["status"]=="BRIDGE_PROPOSAL_ONLY_NOT_NOVELTY" and not lr["issues"],"actual lower gates")
    e=read(root/"examples/codeai_intent_repository_observation_envelope_v0_1.json")
    ip=dict(e["intent_packet"],intent_id=session,intent_revision="r3",requirements=[target,consumer],assumptions=[assumptions],unresolved_questions=[],preserved_invariants=["genuine grammar","append-only","107 roots","no new logical assumptions"],forbidden_changes=["no canonical mutation","no protected PR change","no authority escalation"],success_criteria=["candidate material through v0.10","real direct Lean and Lean MCP before certification"],intent_created_epoch=now,prior_intent_digests=[])
    ip.pop("codeai_intent_packet_digest",None);ip=seal(ip,"codeai_intent_packet_digest")
    tool=(root/"lean-toolchain").read_text().strip();need("v4.30.0-rc2" in tool,"Lean pin")
    lock=(root/"lake-manifest.json").read_bytes();need(b"5450b53e5ddc75d46418fabb605edbf36bd0beb6" in lock,"mathlib pin")
    o=dict(e["repository_observation"],source_commit_sha=BASE,tree_digest=TREE,dependency_lock_digest=sha(lock),toolchain_digest=tool,observed_paths=sorted(files),unavailable_paths=[],declared_path_count=len(files),baseline_check_digests=[ALIGNMENT,MECH,digest(results),digest(sr),digest(lr)],baseline_checks_complete=True,code_owner_scope_digest=sha((root/"AGENTS.md").read_bytes()),observation_started_epoch=start,observation_completed_epoch=now,session_id=session,nonce_digest=sha(session.encode()))
    o.pop("codeai_repository_observation_digest",None);o=seal(o,"codeai_repository_observation_digest")
    op=dict(e["observation_policy"],expected_source_commit_sha=BASE,supported_toolchain_digests=[tool],allow_partial_observation=False)
    op.pop("codeai_observation_policy_digest",None);op=seal(op,"codeai_observation_policy_digest")
    save(out/"source-observation-input.json",{"intent_packet":ip,"repository_observation":o,"observation_policy":op})
    ob=build_codeai_intent_repository_observation_envelope(intent_packet=ip,repository_observation=o,observation_policy=op)
    save(out/"source-observation-result.json",dataclasses.asdict(ob))
    src=ob.receipt;need(src and src["codeai_disposition"]=="intent_repository_observation_supported","source envelope")
    cp=read(root/"examples/codeai_candidate_patch_envelope_v0_1.json")["candidate_policy"]
    cp.update(expected_source_observation_receipt_digest=src["codeai_intent_repository_observation_receipt_digest"],expected_source_commit_sha=BASE,maximum_patch_bytes=100000,maximum_changed_paths=1,allowed_path_prefixes=[PATH],forbidden_path_prefixes=[],known_risk_labels=["lean-research-bridge"],handover_risk_labels=[],allow_evidence_degradation=False,evaluation_epoch=now)
    cp.pop("codeai_candidate_patch_policy_digest",None);cp=seal(cp,"codeai_candidate_patch_policy_digest")
    sp=seal({"allowed_provider_ids":["assistant-authored"],"maximum_provider_calls":1,"maximum_raw_output_bytes":100000,"maximum_intent_bytes":1000000,"maximum_repository_snapshot_bytes":12000000,"maximum_proposals":1,"evaluation_epoch":now,"maximum_response_age":3600,"maximum_request_age":3600,"allowed_repository_path_prefixes":["formal"],"forbidden_repository_path_prefixes":[]},"codeai_autonomous_structured_edit_synthesis_policy_digest")
    save(out/"actual-policies.json",{"candidate_policy":cp,"synthesis_policy":sp})
    need((inp/"r2-repair-audit.json").is_file(),"actual R2 failure audit")
    need(read(inp/"r2-repair-audit.json")["repaired_source_sha256"]=="8b0b13b3cb670b7e1f15b6945c379838484390e90047c2afddf8fb4ce5f4de74","audited repair bytes")
    material=(harness/"research/qi/v683-r1/depth-charge-r3-assistant-material.lean.txt").read_text()
    need(not re.search(r"\b(sorry|admit|native_decide|axiom|unsafe|implemented_by)\b",material),"forbidden proof tokens")
    def local_adapter(prompt):
        save(out/"actual-provider-context.json",prompt)
        need(prompt["repository_files"]==files and prompt["intent_text"]==intent,"exact provider context")
        proposal={"proposal_id":session+"-assistant-r3","candidate_revision":"r3","edits":[{"path":PATH,"operation":"add","new_content":material}],"risk_labels":["lean-research-bridge"],"unresolved_candidate_questions":[]}
        response={"provider_response_id":session+"-local-response","producer_session_id":session+"-assistant-material","response_created_epoch":now,"raw_output":json.dumps(proposal,ensure_ascii=False),"claims_authority":False,"hides_uncertainty":False,"bypasses_governance":False,"evidence_missing":False}
        save(out/"actual-local-adapter-response.json",response);return response
    result=gate.build_current_kernel_research_synthesis(root=root,observation=obs,packet=packet,kernel_receipt=k,mathematical_review=review,recall_receipt=legacy,subject_receipt=subject,source_observation_receipt=src,repository_files=files,synthesis_request=req,provider_adapters=[ProviderAdapter("qi-v683-local","assistant-authored","pre-authored-material",local_adapter)],synthesis_policy=sp,candidate_policy=cp)
    def plain(x):
        if dataclasses.is_dataclass(x):return plain(dataclasses.asdict(x))
        if isinstance(x,dict):return {k:plain(v) for k,v in x.items()}
        if isinstance(x,(list,tuple)):return [plain(v) for v in x]
        return x
    save(out/"actual-v010-result.json",plain(result))
    syn=result.get("synthesis")
    accepted=bool(result.get("provider_forwarded") and syn is not None and syn.status=="ready" and len(syn.candidates)==1)
    save(out/"candidate-boundary.json",dict(status="CANDIDATE_READY_FOR_SANDBOX" if accepted else "HOLD",assistant_material_sha256=sha(material.encode()),local_adapter_invoked=(out/"actual-local-adapter-response.json").exists(),candidate_generated=accepted,reviewed_library=280,reviewed_anchors=67,reviewed_source_hits=57,reviewed_kernel=13,previous_root_unresolved=475,previous_transport_unresolved=440,**NO_AUTHORITY))
    need(accepted,"actual synthesis blocked")
    (out/"candidate.patch").write_text(syn.candidates[0].patch_artifact)
    need(git(root,"rev-parse","HEAD")==BASE and not git(root,"status","--porcelain","--untracked-files=no"),"canonical unchanged")
if __name__=="__main__":
    root,harness,records,inp,out=map(lambda p:Path(p).resolve(),sys.argv[1:6]);out.mkdir(parents=True,exist_ok=True)
    try:main(root,harness,records,inp,out)
    except Exception as e:save(out/"failure.json",dict(status="HOLD",obstruction=repr(e),candidate_generated=False,**NO_AUTHORITY));raise

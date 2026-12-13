#!/usr/bin/env python3
"""Build and exercise an externally pinned 38-theorem current-scope packet.
No new mathematical review, candidate, proof authority or novelty.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,gzip,hashlib,importlib.util,json,os,subprocess,sys,zipfile
from contextlib import ExitStack
from pathlib import Path
BASE="393dbaec6e6cf8edbca0b6d3cbf833ebacb45eb8"
TREE="fd7a2f7f19b4857f0b241cd2b6847bf0c7d23aa3"
CATALOG="0a3ae1404ff458130ad1ed0b3c47d3ae77196d4bdd9664e1e07e581979487f59"
PACKET_DIGEST="72b9ba15b07b4a9527de8e767c2cfd4a48976b2466ecd10509f997e2d5f5a6ba"
PREDECESSOR="bbda8d33d1c98fc893c886f874ab9d568adc6862fc4a8a58a728d5511c088c71"
COMP="ed23799c599b38d3fff923ea3c9712a9f24d4f1f10e00080c2d2ccb79e82d315"
DIRECT="e4af83cb9aa9ca1e59a9ab911ab1c628282b1a03527fbfbd15a6f3941fbc5b37"
MCP="72fefa6a8c17a500e5bff61f95b22dc214cd40fb23b1956e8a14751796a44662"
P="qi-v680-kernel-reobserve/"
PROVENANCE={"sandbox":{"run":49085968230,"artifact":16664709590,"size":37784245,"sha256":"157aee61c1cd4a823468428cbb482345d140bfce4577f6b0dc0d446b9dd7225c","crc_count":162},"independent":{"run":49098492724,"artifact":16670613652,"size":37799492,"sha256":"0ecd2dc03d9d9c409afef684953bc49389ceba3339eac40c2457f4d764020b32","crc_count":170},"predecessor":{"run":49073375448,"artifact":16658399141,"size":152703,"sha256":"ed482436203d2a286089cf9414fb8e0a9a1fbb47ef4681fd2f3c9c43011f7608","crc_count":30},"catalog":{"run":49083969331,"artifact":16663886099,"size":5090156,"sha256":"c86e8fb6ba15324eb4e774b4724584f9319bb904e6ab65636e97496bf37e2853","crc_count":6}}
HEADS={"sandbox":"313895d39a07f2ecc25b90afbebfb64a643d1b4c","independent":"6985655c3a02de056445733e2d3c4a826b1dde5b","predecessor":"8c2f76164670cd16414856cc5674607233879095","catalog":BASE}
JOBS={"sandbox":150991363959,"independent":151030951707}
RUNNERS={"sandbox":1000449445,"independent":1000449452}
NO_AUTHORITY={k:False for k in ("candidate_generated","research_admission_granted","proof_authority","novelty_certified","execution_authority","merge_authority","full_transitive_proof_dependencies_verified","mathematical_review_complete")}
T=Path(os.environ["RUNNER_TEMP"]);E=T/"qi-v680-packet-v08"
KEYS=("type_expr_sha256","type_pretty","universe_parameters","type_constants","proof_constants","axioms","original_source_sha256")
def need(ok,why):
    if not ok:raise ValueError("HOLD: "+why)
def digest(o):return hashlib.sha256(json.dumps(o,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode()).hexdigest()
def read(p):return json.loads(Path(p).read_text(encoding="utf-8"))
def save(out,name,o):
    with (out/name).open("x",encoding="utf-8") as f:json.dump(o,f,sort_keys=True,ensure_ascii=False,indent=2);f.write("\n")
def git(root,*args):return subprocess.check_output(["git","-C",str(root),*args],text=True).strip()
def load_module(name,path):
    s=importlib.util.spec_from_file_location(name,path);m=importlib.util.module_from_spec(s);sys.modules[name]=m;s.loader.exec_module(m);return m
def zh(z,n):
    with z.open(n) as f:return hashlib.file_digest(f,"sha256").hexdigest()
def archive(stack,label):
    p=PROVENANCE[label];r=read(E/(label+"-run.json"));a=read(E/(label+"-artifact.json"))
    need(r["id"]==p["run"] and r["head_sha"]==HEADS[label] and r["status"]=="completed" and r["conclusion"]=="success" and r["run_attempt"]==1,"run "+label)
    need(a["id"]==p["artifact"] and a["workflow_run"]["id"]==p["run"] and a["workflow_run"]["head_sha"]==HEADS[label] and not a["expired"] and a["size_in_bytes"]==p["size"] and a["digest"]=="sha256:"+p["sha256"],"artifact "+label)
    if label in JOBS:
        j=read(E/(label+"-job.json"));need(j["id"]==JOBS[label] and j["run_id"]==p["run"] and j["head_sha"]==HEADS[label] and j["runner_id"]==RUNNERS[label] and j["conclusion"]=="success" and j["run_attempt"]==1,"actual runner "+label)
    path=T/("qi-v680-packet-"+label+".zip")
    with path.open("rb") as f:h=hashlib.file_digest(f,"sha256").hexdigest()
    need(path.stat().st_size==p["size"] and h==p["sha256"],"ZIP bytes "+label)
    z=stack.enter_context(zipfile.ZipFile(path));names=z.namelist()
    need(len(names)==len(set(names))==p["crc_count"] and z.testzip() is None,"ZIP CRC "+label)
    save(E,label+"-archive-audit.json",dict(p,head=HEADS[label],runner=RUNNERS.get(label)))
    return z
def construct(root):
    need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE and not git(root,"status","--porcelain","--untracked-files=no"),"fixed clean canonical")
    need(read(E/"main-ref.json")["object"]["sha"]==BASE,"live main")
    need(git(root,"diff","--name-status","e36c1ecb07fea51107cb4eeb7d1476aa445cc47f",BASE)=="A\tformal/KUOS/Architecture/QiC60StrictKuuHigherInvertibilityClassificationV6_79.lean","one exact additive leaf")
    sys.path.insert(0,str(root))
    from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import build_catalog
    from runtime.kuuos_codeai_prior_proof_kernel_memory_v0_5 import load_packets,PACKET_DIGESTS
    with ExitStack() as stack:
        z={x:archive(stack,x) for x in PROVENANCE}
        s,i,o,c=(z[n] for n in ("sandbox","independent","predecessor","catalog"))
        J=lambda n:json.loads(i.read(P+n))
        r=J("independent-audit/independent-comparison.json")
        need(r["receipt_digest"]==COMP==digest({k:v for k,v in r.items() if k!="receipt_digest"}) and r["status"]=="QI_V680_R1_INDEPENDENT_KERNEL_GREEN" and r["independent_ci"] and r["source_head"]==BASE and r["source_tree"]==TREE and r["catalog_digest"]==CATALOG,"independent receipt")
        need(r["runner"]["sandbox_runner"]==RUNNERS["sandbox"] and r["runner"]["independent_runner"]==RUNNERS["independent"] and RUNNERS["sandbox"]!=RUNNERS["independent"] and r["runner"]["sandbox_job"]==JOBS["sandbox"] and r["runner"]["independent_job"]==JOBS["independent"],"distinct actual runner receipt")
        need(all(r[k] for k in ("original_type_hashes_equal","raw_compiler_logs_equal","actual_mcp_observations_equal","input_stable")) and not r["normalized_hashes_used"] and all(r[k] is False for k in NO_AUTHORITY),"observation and authority boundaries")
        exact=r["exact_member_sha256"];need(len(exact)==r["exact_member_count"]==54,"54 exact files")
        need(all(zh(s,P+n)==h==zh(i,P+n) for n,h in exact.items()),"54 actual member hashes")
        save(E,"exact-replay-member-audit.json",{"matches":54,"member_sha256":exact})
        sr=json.loads(s.read(P+"kernel-reobservation-receipt.json"));need(sr==J("kernel-reobservation-receipt.json") and sr["receipt_digest"]==r["sandbox_receipt_digest"]==digest({k:v for k,v in sr.items() if k!="receipt_digest"}) and not sr["independent_ci"],"original Sandbox receipt")
        obs=json.loads(c.read("observation.json"));catalog=json.loads(gzip.decompress(c.read("catalog.json.gz")))
        need(obs==J("observation.json") and catalog["catalog_digest"]==CATALOG and build_catalog(root,obs)==catalog,"fresh canonical catalog")
        save(E,"observation.json",obs);save(E,"independent-comparison.json",r)
        old=json.loads(o.read("current-kernel-packet-v0_7-r1.json"));need(digest(old)==PREDECESSOR and len(old["observations"])==29 and old["historical_packet_digests"]==PACKET_DIGESTS and old["old_v05_gate_status"]=="HOLD_REOBSERVE_KERNEL","immutable old packet")
        old4,old5=load_packets(root)
        rows=J("direct-observations-compact.json");mcp=J("mcp-observations.json");sel=J("selection.json")
        by={x["name"]:x for x in rows};older={x["name"]:x for x in old["observations"]}
        need(len(rows)==len(by)==len(mcp)==len(sel)==38 and digest(rows)==DIRECT==r["direct_compact_digest"] and digest(mcp)==MCP==r["mcp_digest"],"actual observation inventory")
        need(set(by)=={x["name"] for x in mcp}=={x["name"] for x in sel} and set(older)<=set(by) and all(all(by[n][k]==v[k] for k in KEYS) for n,v in older.items()),"29 exact old observations")
        need(len(set(by)-set(older))==9 and "KUOS.Architecture.QiC60SharedEdgeV679.selectedV679IsIso_iff_weight_zero" in set(by)-set(older),"9 new observations")
        for x in mcp:
            d=by[x["name"]];need(d["blob"]==x["source_blob"] and d["type_expr_sha256"]==x["type_expr_sha256_from_direct"] and d["axioms"]==x["axioms"],"actual MCP/direct "+x["name"])
        for x in rows:
            x["observed_lexical_receipt_digest"]=x.pop("lexical_receipt_digest");x["current_lexical_receipt_digest"]=x["observed_lexical_receipt_digest"]
            names=[n for n,h in exact.items() if n.startswith("direct-") and n.endswith(".log") and h==x["compiler_log_sha256"]];need(len(names)==1,"raw log binding")
            x["full_type_repr_location"]={"artifact":PROVENANCE["independent"]["artifact"],"member":P+names[0],"member_sha256":x["compiler_log_sha256"],"record_name":x["name"]}
        packet=dict(schema="kuuos.codeai.current_kernel_observation.v0.8.r1",source_head=BASE,source_tree=TREE,catalog_digest=CATALOG,source_subtrees=catalog["source_subtrees"],pins=catalog["pins"],observed_kernel_head=BASE,observed_kernel_tree=TREE,historical_packet_digests=old["historical_packet_digests"],predecessor_packet_digest=digest(old),old_v05_gate_status="HOLD_REOBSERVE_KERNEL",independent_observations_agree=True,artifact_bytes_verified=True,scope_change_document_only=False,independent_comparison_digest=COMP,direct_digest=DIRECT,mcp_digest=MCP,exact_member_sha256=exact,artifact_provenance=PROVENANCE,observations=rows,**NO_AUTHORITY)
        need(digest(packet)==PACKET_DIGEST,"external reconstruction pin")
        save(E,"current-kernel-packet-v0_8-r1.json",packet)
        lex=[J("subject-recall-"+str(k)+".json") for k in range(6)]
        previous_observer=json.loads(o.read("current-recall-observer.json"))["lexical_receipt"]
        return packet,obs,catalog,old,lex,previous_observer
def exercise(root,proposal,packet,observation,catalog,old,lex,previous_observer,out):
    lookup=load_module("runtime.kuuos_codeai_prior_proof_kernel_memory_v0_8",proposal/"runtime/kuuos_codeai_prior_proof_kernel_memory_v0_8.py")
    gate=load_module("runtime.kuuos_codeai_prior_proof_kernel_research_gate_v0_8",proposal/"runtime/kuuos_codeai_prior_proof_kernel_research_gate_v0_8.py")
    from runtime.kuuos_codeai_prior_proof_kernel_memory_v0_5 import load_packets,join_kernel_memory
    from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import search_catalog
    need(lookup.FIXED_PACKET_DIGEST==gate.CERTIFIED_PACKET_DIGEST==PACKET_DIGEST and lookup.ARTIFACT_PROVENANCE==gate.PACKET_PROVENANCE==PROVENANCE,"fixed gate pins")
    old4,old5=load_packets(root);checked=[];negatives=[];fresh_receipts={}
    bound=lookup.bind_packet(root,observation,catalog,packet,expected_packet_digest=PACKET_DIGEST)
    need(len(bound)==38,"38 exact bindings")
    for k,q in enumerate(lex):
        receipt=lookup.join_verified(catalog,q,bound,PACKET_DIGEST)
        need(len(receipt["matched_observations"])+len(receipt["without_kernel_observation"])==len(q["hits"]),"unknown partition")
        need(join_kernel_memory(root,observation,catalog,q,old4,old5)["status"]=="HOLD_REOBSERVE_KERNEL","historical HOLD")
        save(out,"subject-current-recall-"+str(k)+".json",receipt)
        checked.append("subject:"+q["query"])
    need(lex[4]["status"]=="HOLD_NO_DATA","hyperdescent no-data retained")
    previous_names={x["name"] for x in old["observations"]}
    for k,row in enumerate(x for x in packet["observations"] if x["name"] not in previous_names):
        short=row["name"].rsplit(".",1)[-1]
        q=search_catalog(catalog,short,terms=[short],limit=500)
        r=lookup.join_verified(catalog,q,bound,PACKET_DIGEST)
        need(any(x["lexical_id"]==row["lexical_id"] for x in r["matched_observations"]),"new observed theorem "+short)
        save(out,"new-theorem-recall-"+str(k)+".json",r);checked.append("new:"+short)
    q=previous_observer
    fresh_receipts["observer"]=lookup.recall_current_kernel(root,observation,packet,expected_packet_digest=PACKET_DIGEST,query=q["query"],terms=q["terms"],mode=q["mode"],limit=q["limit"])
    need(fresh_receipts["observer"]["status"]=="CURRENT_KERNEL_REVIEW_REQUIRED","public fresh observer recall")
    save(out,"current-recall-observer.json",fresh_receipts["observer"])
    def rejected(label,fn,why):
        try:fn()
        except (ValueError,KeyError) as exc:
            need(why in str(exc),"unexpected refusal "+label+":"+str(exc));negatives.append({"case":label,"obstruction":str(exc)})
        else:raise ValueError("accepted negative "+label)
    rejected("old_scope_packet",lambda:lookup.bind_packet(root,observation,catalog,old,expected_packet_digest=PREDECESSOR),"exact current source scope")
    rejected("old_public_pin",lambda:lookup.recall_current_kernel(root,observation,old,expected_packet_digest=PREDECESSOR,query="observer"),"fixed externally audited v0.8 pin")
    for label,mutate,why in [
        ("wrong_root",lambda p:p.update(source_head="0"*40),"exact current source scope"),
        ("missing_row",lambda p:p["observations"].pop(),"selected inventory"),
        ("authority",lambda p:p.update(proof_authority=True),"authority and old HOLD boundary"),
        ("premature_review",lambda p:p.update(mathematical_review_complete=True),"authority and old HOLD boundary"),
        ("raw_hash",lambda p:p["observations"][0].update(type_expr_sha256="x"),"kernel inventory"),
        ("raw_location",lambda p:p["observations"][0]["full_type_repr_location"].update(artifact=0),"raw type provenance")]:
        bad=copy.deepcopy(packet);mutate(bad)
        rejected(label,lambda bad=bad:lookup.bind_packet(root,observation,catalog,bad,expected_packet_digest=digest(bad)),why)
    bad=copy.deepcopy(packet);bad["observations"][0]["type_expr_sha256"]="0"*64
    rejected("fixed_pin_tamper",lambda:lookup.bind_packet(root,observation,catalog,bad,expected_packet_digest=PACKET_DIGEST),"externally pinned packet digest")
    # Exercise v0.8 -> v0.3 -> v0.2 -> v0.1 -> original CodeAI using
    # mechanically generated synthetic review assertions and a HOLD provider.
    # No assertion below purports to be a mathematical comparison/admission.
    from runtime.kuuos_codeai_prior_proof_subject_gate_v0_2 import recall_subject
    from runtime.kuuos_codeai_candidate_patch_envelope_v0_1 import (
        seal, SOURCE_RECEIPT_DIGEST_FIELD, POLICY_DIGEST_FIELD as CANDIDATE_POLICY_DIGEST_FIELD)
    from runtime.kuuos_codeai_autonomous_structured_edit_synthesis_v0_1 import (
        ProviderAdapter, REQUEST_DIGEST_FIELD, BOUNDARY_HOLD)
    helpers = load_module("v680_original_synthesis_fixture_helpers",
                         root / "tests/test_kuuos_codeai_autonomous_structured_edit_synthesis_v0_1.py")
    receipt = fresh_receipts["observer"]
    lexical = receipt["lexical_receipt"]
    subject = recall_subject(root, BASE, lexical["query"])
    need(subject["status"] == "REVIEW_REQUIRED" and subject["direct_topics"], "actual subject recall fixture")
    legacy = subject["lexical_receipt"]
    target = "Synthetic context propagation fixture; no mathematical claim"
    assumptions = "The fixture tests exact scope and review bindings only"
    delta = "No new proof; exercise the existing deterministic HOLD callback"
    consumer = "Synthetic fixture for the unchanged original CodeAI provider boundary"
    review = {
        "request": "bridge", "target": target, "assumptions": assumptions,
        "delta": delta, "consumer": consumer, "reviewer": "synthetic independent gate test only",
        "receipt_digest": legacy["receipt_digest"], "subject_receipt_digest": subject["receipt_digest"],
        "library_receipt_digest": lexical["receipt_digest"], "kernel_receipt_digest": receipt["receipt_digest"],
        "packet_digest": PACKET_DIGEST, "unobserved_kernel_hit_ids": receipt["without_kernel_observation"],
        "parse_gap_reviews": [{"path": g["path"], "blob": g["blob"],
            "disposition": "reviewed_irrelevant", "reason": "synthetic fixture only"}
            for g in lexical["parse_gaps"]],
        "comparisons": [{"path": h["path"], "blob": h["blob"], "line": h["matches"][0]["line"],
            "declaration": "synthetic context reference", "relation": "prerequisite",
            "reason": "synthetic test assertion; no mathematical comparison"} for h in legacy["hits"]],
        "anchor_comparisons": [{"path": a["path"], "declaration": a["declaration"],
            "blob": a["blob"], "line": a["line"], "relation": "prerequisite",
            "reason": "synthetic test assertion", "assumptions_comparison": "fixture only",
            "conclusion_comparison": "fixture only"} for a in subject["anchors"]],
        "library_comparisons": [{"id": h["id"], "source_blob": h["source_blob"],
            "signature_digest": h["signature_digest"], "relation": "prerequisite",
            "reason": "synthetic test assertion", "assumptions_comparison": "fixture only",
            "conclusion_comparison": "fixture only"} for h in lexical["hits"]],
        "kernel_comparisons": [{"id": r["lexical_id"], "relation": "prerequisite",
            "observation_digest": r["observation_digest"],
            "type_expr_sha256": r["observation"]["type_expr_sha256"],
            "type_assumptions_comparison": "fixture only", "type_conclusion_comparison": "fixture only",
            "proof_reference_review": "fixture only"} for r in receipt["matched_observations"]],
    }
    paths = {h["path"] for h in lexical["hits"]} | {h["path"] for h in legacy["hits"]}
    paths.update(a["path"] for a in subject["anchors"])
    files = {p: (root / p).read_bytes().decode("utf-8") for p in sorted(paths)}
    intent = "\n".join([target, assumptions, delta, consumer, gate.current_kernel_context_text(receipt)])
    request = seal(dict(helpers.request(1), intent_text=intent), REQUEST_DIGEST_FIELD)
    review["synthesis_request_binding"] = digest(request)
    source, candidate_policy = helpers.source_and_candidate_policy()
    source = seal(dict(source, source_commit_sha=BASE, resulting_commit_sha=BASE,
                       tree_digest=TREE, observed_path_count=len(files), declared_path_count=len(files)),
                  SOURCE_RECEIPT_DIGEST_FIELD)
    candidate_policy = seal(dict(candidate_policy, expected_source_commit_sha=BASE,
        expected_source_observation_receipt_digest=source[SOURCE_RECEIPT_DIGEST_FIELD]),
        CANDIDATE_POLICY_DIGEST_FIELD)
    synthesis_policy = helpers.policy(allowed_provider_ids=["local_model"],
        allowed_repository_path_prefixes=["formal", "lean"], maximum_provider_calls=1, maximum_proposals=1,
        maximum_intent_bytes=len(intent.encode("utf-8")) + 1024,
        maximum_repository_snapshot_bytes=len(json.dumps(files, ensure_ascii=False,
            sort_keys=True, separators=(",", ":")).encode("utf-8")) + 1024)
    calls = []
    def hold_provider(prompt):
        calls.append(prompt)
        return helpers.response(evidence_missing=True)
    kwargs = dict(root=root, observation=observation, packet=packet,
        kernel_receipt=receipt, mathematical_review=review, recall_receipt=legacy,
        subject_receipt=subject, source_observation_receipt=source,
        repository_files=files, synthesis_request=request,
        provider_adapters=[ProviderAdapter("v680-packet-fixture", "local_model", "deterministic-hold", hold_provider)],
        synthesis_policy=synthesis_policy, candidate_policy=candidate_policy)
    result = gate.build_current_kernel_research_synthesis(**kwargs)
    need(result["status"] == "FORWARDED_TO_ORIGINAL_CODEAI" and result["provider_forwarded"] is True,
         "original CodeAI fixture not forwarded:" + repr(result))
    synthesis = result["synthesis"]
    need(len(calls) == 1 and calls[0]["intent_text"] == intent and calls[0]["repository_files"] == files,
         "exact actual original provider context")
    need(len(synthesis.attempts) == 1 and synthesis.attempts[0].boundary_status == BOUNDARY_HOLD
         and len(synthesis.candidates) == 0 and not synthesis.receipt["repository_mutation_performed"]
         and not synthesis.receipt["execution_authority_granted"], "synthetic provider must HOLD without candidate")
    need(result["kernel_review"]["research_admission_granted"] is False, "fixture admission boundary")
    checked.append("actual_v08_v03_v02_v01_original_CodeAI_synthetic_HOLD")
    save(out, "synthetic-provider-boundary.json", {
        "status": result["status"], "provider_calls": len(calls), "candidate_count": 0,
        "boundary_status": synthesis.attempts[0].boundary_status,
        "synthetic_review_assertions": True, "external_model_called": False,
        "source_head": BASE, "source_tree": TREE, "source_scope_relabelled": False,
        "provider_context_path_count": len(files), "subject_anchor_count": len(subject["anchors"]),
        "kernel_review": result["kernel_review"], "library_review": result["downstream"]["library_review"],
        "subject_review": result["downstream"]["downstream"]["subject_review"],
        "legacy_review": result["downstream"]["downstream"]["downstream"]["recall_review"],
        **NO_AUTHORITY,
    })


    # Test the public gate against missing review and a stale exact packet.
    for label,changes in [("missing_review",{"mathematical_review":{}}),("tampered_packet",{"packet":bad})]:
        before=len(calls)
        response=gate.build_current_kernel_research_synthesis(**dict(kwargs,**changes))
        need(response["status"]=="HOLD_RESEARCH_RECALL" and not response["provider_forwarded"] and len(calls)==before,"public refusal "+label)
        negatives.append({"case":label,"result":response})
    need(load_packets(root)==(old4,old5) and not git(root,"status","--porcelain","--untracked-files=no"),"canonical historical inputs unchanged")
    result=dict(status="QI_V680_CURRENT_KERNEL_PACKET_V08_R1_GREEN",source_head=BASE,source_tree=TREE,catalog_digest=CATALOG,packet_digest=PACKET_DIGEST,selected_count=38,old_count=29,new_count=9,subject_recall_count=6,positive_checks=checked,refusal_count=len(negatives),refusals=negatives,synthetic_provider_calls=len(calls),synthetic_provider_candidate_count=0,current_scope_packet_constructed=True,packet_gate_independent_ci=False,external_model_called=False,**NO_AUTHORITY)
    result["receipt_digest"]=digest(result);save(out,"packet-construction-receipt.json",result);print("QI_V680_PACKET",json.dumps({k:v for k,v in result.items() if k!="refusals"},sort_keys=True),flush=True)
if __name__=="__main__":
    try:
        root,proposal=map(lambda p:Path(p).resolve(),sys.argv[1:3])
        p,o,c,old,lex,previous_observer=construct(root);exercise(root,proposal,p,o,c,old,lex,previous_observer,E)
    except Exception as exc:
        save(E,"failure.json",dict(status="HOLD",obstruction=repr(exc),**NO_AUTHORITY));raise

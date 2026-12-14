#!/usr/bin/env python3
"""Construct a new exact-scope 76-theorem packet; do not relabel the old packet.
No new mathematical admission or proof authority. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,gzip,hashlib,importlib.util,json,os,subprocess,sys,zipfile
from contextlib import ExitStack
from pathlib import Path
BASE="699921d822f298cb7c7b6a7925963d4df2da4d04"
TREE="0f5fb44102f6ed4df85e562731b8658907be680a"
CATALOG="f798189d535423ed753e1fc83af52a63c942130a5180eb112e1ac1d7b448e1b2"
PACKET_DIGEST="ccb29026fa5f1f9a500f2582050e0a06a2e8b7eed0dc17ed4c2d4fc5891e9b0d"
PREDECESSOR="eb3374fb8c1f924a5964151e1050ac6e2d7484f079a7c9cd13eeb7779092bac7"
MECHANISM="59e09569e1d6f9a7fb26c58b38bab2578f5282a331126d55777d9fd66482d04f"
COMP="9fb26c75cadc027f19055bacbf44d63beaffb833b863b59fdbf6f81406116dac"
DIRECT="d25a8252a1475b0246d1930eb6bd3180513fd9f08bf55a31c25d635382111472"
MCP="112372c2de9e3f6be3a28a2dfe079192e9957a041cd3fb9555c680393d9d79d3"
PROVENANCE = {"sandbox":{"run":49234267183,"artifact":16727459036,"size":38544336,"sha256":"d578f3fd0b51b93b43577a58968079b9af942866e23c058cfa96610945c8c963","crc_count":455},"independent":{"run":49240449974,"artifact":16730193577,"size":38587377,"sha256":"01ebf41c391b934c9a624fb9d7e784fbfabc079c1348b67388c014f2dc939e70","crc_count":458},"predecessor_mechanism":{"run":49202529958,"artifact":16713576513,"size":300533,"sha256":"f62abc26ddd492c274d59239956f34a39f6fb487550efee444b23e5117195b76","crc_count":55},"catalog":{"run":49222605686,"artifact":16721730829,"size":5093821,"sha256":"e6b140be26cb8d9435a13a00ecac4d069225fe39160ed7848bd879cd5e0e541c","crc_count":6}}
HEADS={"sandbox":"85eaec6779cd5b334751b1f7d4115342008b2caa","independent":"c82b9998bd55132095056668e743a93043e99a97","predecessor_mechanism":"62dd39b4ec8e60188ddd44cf0e9aaf5a1ec42cc3","catalog":BASE}
JOBS={"sandbox":151465262619,"independent":151485420344,"predecessor_mechanism":151363176823}
RUNNERS={"sandbox":1000449638,"independent":1000449648,"predecessor_mechanism":1000449586}
NO_AUTHORITY={k:False for k in ("candidate_generated","research_admission_granted","proof_authority","novelty_certified","execution_authority","merge_authority","full_transitive_proof_dependencies_verified","mathematical_review_complete")}
T=Path(os.environ["RUNNER_TEMP"]);E=T/"qi-v684-packet-v011"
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
def J(z,n):return json.loads(z.read(n))
def archive(stack,label):
    p=PROVENANCE[label];r=read(E/(label+"-run.json"));a=read(E/(label+"-artifact.json"))
    need(r["id"]==p["run"] and r["head_sha"]==HEADS[label] and r["status"]=="completed" and r["conclusion"]=="success" and r["run_attempt"]==1,"run "+label)
    need(a["id"]==p["artifact"] and a["workflow_run"]["id"]==p["run"] and a["workflow_run"]["head_sha"]==HEADS[label] and not a["expired"] and a["size_in_bytes"]==p["size"] and a["digest"]=="sha256:"+p["sha256"],"artifact "+label)
    if label in JOBS:
        j=read(E/(label+"-job.json"));need(j["id"]==JOBS[label] and j["run_id"]==p["run"] and j["head_sha"]==HEADS[label] and j["runner_id"]==RUNNERS[label] and j["conclusion"]=="success" and j["run_attempt"]==1,"runner "+label)
    path=T/("qi-v684-packet-"+label+".zip")
    with path.open("rb") as f:h=hashlib.file_digest(f,"sha256").hexdigest()
    need(path.stat().st_size==p["size"] and h==p["sha256"],"ZIP bytes "+label)
    z=stack.enter_context(zipfile.ZipFile(path));names=z.namelist()
    need(len(names)==len(set(names))==p["crc_count"] and z.testzip() is None,"ZIP CRC "+label)
    save(E,label+"-archive-audit.json",dict(p,head=HEADS[label],runner=RUNNERS.get(label)))
    return z
def receipt(r,pin):
    need(r["receipt_digest"]==pin==digest({k:v for k,v in r.items() if k!="receipt_digest"}),"exact receipt "+pin)
def construct(root):
    need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE and not git(root,"status","--porcelain","--untracked-files=no"),"fixed clean canonical")
    need(read(E/"main-ref.json")["object"]["sha"]==BASE,"live main")
    sys.path.insert(0,str(root))
    from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import build_catalog
    from runtime.kuuos_codeai_prior_proof_kernel_memory_v0_5 import PACKET_DIGESTS
    with ExitStack() as stack:
        z={x:archive(stack,x) for x in PROVENANCE}
        s,i,o,c=(z[k] for k in ("sandbox","independent","predecessor_mechanism","catalog"))
        old=J(o,"qi-v683-packet-v010/current-kernel-packet-v0_10-r1.json")
        mech=J(o,"qi-v683-packet-v010-independent/mechanism-independent-receipt.json")
        r=J(i,"independent-receipt.json");sr=J(s,"reobservation-receipt.json")
        receipt(r,COMP);receipt(mech,MECHANISM);receipt(sr,"a36a9cc104374fae5e2859d35c5190219abffb055fbb617a820d5c18193c3755")
        need(r["status"]=="CURRENT_SCOPE_REOBSERVATION_INDEPENDENT_SUCCESS" and r["independent_ci"] is True and r["source_head"]==BASE and r["source_tree"]==TREE and r["selected_count"]==76 and r["historical_reobserved"]==68 and r["v683_new_theorems"]==8 and r["additional_prerequisites"]==0,"independent scope")
        need(r["distinct_actual_runner"] is True and r["sandbox_runner_id"]==RUNNERS["sandbox"] and r["independent_runner_id"]==RUNNERS["independent"] and RUNNERS["sandbox"]!=RUNNERS["independent"] and r["sandbox_job"]==JOBS["sandbox"] and r["independent_job"]==JOBS["independent"] and r["independent_head"]==HEADS["independent"],"actual distinct runners")
        need(r["sandbox_receipt_digest"]==sr["receipt_digest"] and sr==J(i,"reobservation-receipt.json"),"Sandbox receipt")
        need(digest(old)==PREDECESSOR==mech["packet_digest"] and mech["packet_gate_independent_ci"] is True and mech["replay_run"]==PROVENANCE["predecessor_mechanism"]["run"] and mech["replay_runner"]==RUNNERS["predecessor_mechanism"] and mech["construction_runner"]!=mech["replay_runner"] and mech["exact_output_count"]==32,"old independent mechanism")
        need(old["historical_packet_digests"]==PACKET_DIGESTS and old["old_v05_gate_status"]=="HOLD_REOBSERVE_KERNEL" and old["source_head"]!=BASE and all(old[k] is False for k in NO_AUTHORITY),"old scope and no authority")
        exact=J(i,"independent-exact-comparison.json")["matches"]
        need(len(exact)==440 and digest(exact)==r["exact_member_map_digest"]=="4c782c56a84eda6ba90b55724e66cffa245a71321ed433e054f55ff36f6098f9" and all(zh(s,n)==h==zh(i,n) for n,h in exact.items()),"440 exact actual member hashes")
        need(all(r[k] is False for k in NO_AUTHORITY) and not r["normalization_used"],"no authority")
        save(E,"exact-replay-member-audit.json",{"matches":440,"member_sha256":exact})
        obs=J(c,"observation.json");catalog=json.loads(gzip.decompress(c.read("catalog.json.gz")))
        need(obs==J(i,"observation.json") and catalog["catalog_digest"]==CATALOG and catalog["source_tree"]==TREE and catalog["source_head_as_observed_by_caller"]==BASE and build_catalog(root,obs)==catalog,"fresh canonical catalog")
        rows=J(i,"direct-observations-compact.json");mcp=J(i,"mcp-observations.json");sel=J(i,"selection.json")
        need(digest(rows)==DIRECT==r["direct_digest"] and digest(mcp)==MCP==r["mcp_digest"] and len(rows)==len(mcp)==len(sel)==76,"observation digests")
        by={x["name"]:x for x in rows};older={x["name"]:x for x in old["observations"]}
        need(len(by)==76 and len(older)==68 and older.keys()<=by.keys() and set(by)=={x["name"] for x in mcp}=={x["name"] for x in sel},"old and new inventory")
        for n,v in older.items():
            w=by[n];need(all(v[k]==w[k] for k in set(v)&set(w)),"old exact observation drift "+n)
        for x in mcp:
            d=by[x["name"]];need(d["blob"]==x["source_blob"] and d["type_expr_sha256"]==x["type_expr_sha256_from_direct"] and d["axioms"]==x["axioms"] and set(d["axioms"])<={"Classical.choice","Quot.sound","propext"},"MCP/direct "+x["name"])
        for x in sel:
            need(all(by[x["name"]][k]==v for k,v in x.items()),"selection "+x["name"])
        for x in rows:
            x["historical"]=older.get(x["name"],{}).get("historical",False)
            x["observed_lexical_receipt_digest"]=x.pop("lexical_receipt_digest")
            x["current_lexical_receipt_digest"]=x["observed_lexical_receipt_digest"]
            names=[n for n,h in exact.items() if n.startswith("direct-") and n.endswith(".log") and h==x["compiler_log_sha256"]];need(len(names)==1,"raw log binding")
            x["full_type_repr_location"]={"artifact":PROVENANCE["independent"]["artifact"],"member":names[0],"member_sha256":x["compiler_log_sha256"],"record_name":x["name"]}
        packet=dict(schema="kuuos.codeai.current_kernel_observation.v0.11.r1",source_head=BASE,source_tree=TREE,catalog_digest=CATALOG,source_subtrees=catalog["source_subtrees"],pins=catalog["pins"],historical_packet_digests=old["historical_packet_digests"],old_v05_gate_status="HOLD_REOBSERVE_KERNEL",artifact_bytes_verified=True,independent_observations_agree=True,predecessor_packet_digest=PREDECESSOR,prior_v010_mechanism_receipt=MECHANISM,prior_v010_names=sorted(older),observed_kernel_head=BASE,observed_kernel_tree=TREE,independent_comparison_digest=COMP,scope_change_document_only=False,exact_member_sha256=exact,artifact_provenance=PROVENANCE,direct_digest=DIRECT,mcp_digest=MCP,observations=rows,**NO_AUTHORITY)
        need(digest(packet)==PACKET_DIGEST,"external reconstruction pin")
        save(E,"current-kernel-packet-v0_11-r1.json",packet)
        save(E,"observation.json",obs);save(E,"independent-comparison.json",r)
        lex=[J(i,"library-"+str(k)+".json") for k in range(12)]
        previous_observer=J(o,"qi-v683-packet-v010/current-recall-observer.json")["lexical_receipt"]
        return packet,obs,catalog,old,lex,previous_observer
def exercise(root,proposal,packet,observation,catalog,old,lex,previous_observer,out):
    lookup=load_module("runtime.kuuos_codeai_prior_proof_kernel_memory_v0_11",proposal/"runtime/kuuos_codeai_prior_proof_kernel_memory_v0_11.py")
    gate=load_module("runtime.kuuos_codeai_prior_proof_kernel_research_gate_v0_11",proposal/"runtime/kuuos_codeai_prior_proof_kernel_research_gate_v0_11.py")
    from runtime.kuuos_codeai_prior_proof_kernel_memory_v0_5 import load_packets,join_kernel_memory
    from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import search_catalog
    need(lookup.FIXED_PACKET_DIGEST==gate.CERTIFIED_PACKET_DIGEST==PACKET_DIGEST and lookup.ARTIFACT_PROVENANCE==gate.PACKET_PROVENANCE==PROVENANCE,"fixed gate pins")
    old4,old5=load_packets(root);checked=[];negatives=[];fresh_receipts={}
    bound=lookup.bind_packet(root,observation,catalog,packet,expected_packet_digest=PACKET_DIGEST)
    need(len(bound)==76,"76 exact bindings")
    for k,q in enumerate(lex):
        receipt=lookup.join_verified(catalog,q,bound,PACKET_DIGEST)
        need(len(receipt["matched_observations"])+len(receipt["without_kernel_observation"])==len(q["hits"]),"unknown partition")
        if not q["hits"]:
            need(receipt["status"]=="HOLD_LEXICAL_RECALL" and not receipt["matched_observations"],"zero-hit HOLD retained")
        need(join_kernel_memory(root,observation,catalog,q,old4,old5)["status"]=="HOLD_REOBSERVE_KERNEL","historical HOLD")
        save(out,"subject-current-recall-"+str(k)+".json",receipt)
        checked.append("subject:"+q["query"])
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
    rejected("old_public_pin",lambda:lookup.recall_current_kernel(root,observation,old,expected_packet_digest=PREDECESSOR,query="observer"),"fixed externally audited v0.11 pin")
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
    # Exercise v0.11 -> v0.3 -> v0.2 -> v0.1 -> original CodeAI using
    # mechanically generated synthetic review assertions and a HOLD provider.
    # No assertion below purports to be a mathematical comparison/admission.
    from runtime.kuuos_codeai_prior_proof_subject_gate_v0_2 import recall_subject
    from runtime.kuuos_codeai_candidate_patch_envelope_v0_1 import (
        seal, SOURCE_RECEIPT_DIGEST_FIELD, POLICY_DIGEST_FIELD as CANDIDATE_POLICY_DIGEST_FIELD)
    from runtime.kuuos_codeai_autonomous_structured_edit_synthesis_v0_1 import (
        ProviderAdapter, REQUEST_DIGEST_FIELD, BOUNDARY_HOLD)
    helpers = load_module("v684_original_synthesis_fixture_helpers",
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
        provider_adapters=[ProviderAdapter("v684-packet-fixture", "local_model", "deterministic-hold", hold_provider)],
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
    checked.append("actual_v011_v03_v02_v01_original_CodeAI_synthetic_HOLD")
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
    result=dict(status="QI_V684_CURRENT_KERNEL_PACKET_V011_R1_GREEN",source_head=BASE,source_tree=TREE,catalog_digest=CATALOG,packet_digest=PACKET_DIGEST,selected_count=76,old_count=68,new_count=8,subject_recall_count=12,positive_checks=checked,refusal_count=len(negatives),refusals=negatives,synthetic_provider_calls=len(calls),synthetic_provider_candidate_count=0,current_scope_packet_constructed=True,packet_gate_independent_ci=False,external_model_called=False,**NO_AUTHORITY)
    result["receipt_digest"]=digest(result);save(out,"packet-construction-receipt.json",result);print("QI_V684_PACKET",json.dumps({k:v for k,v in result.items() if k!="refusals"},sort_keys=True),flush=True)
if __name__=="__main__":
    try:
        root,proposal=map(lambda p:Path(p).resolve(),sys.argv[1:3])
        p,o,c,old,lex,previous_observer=construct(root);exercise(root,proposal,p,o,c,old,lex,previous_observer,E)
    except Exception as exc:
        save(E,"failure.json",dict(status="HOLD",obstruction=repr(exc),**NO_AUTHORITY));raise

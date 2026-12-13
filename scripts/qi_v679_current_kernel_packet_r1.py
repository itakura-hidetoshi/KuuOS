#!/usr/bin/env python3
"""Construct the current-scope v0.7 selected packet from exact fixed evidence.

Rebuild actual source bindings. Synthetic HOLD only exercises the real research
entry and unchanged lower CodeAI gates; it is not a mathematical admission.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from __future__ import annotations
import copy, gzip, hashlib, importlib.util, json, os, subprocess, sys, zipfile
from contextlib import ExitStack
from pathlib import Path
from unittest.mock import patch

BASE="e36c1ecb07fea51107cb4eeb7d1476aa445cc47f"
TREE="066d0c86e6f54ee046e9eed844d64664b7b8c599"
CATALOG="df616864dbcb941e3d81c18d1574a226a6b1fc089670cd9f742bb9823b17ff44"
PACKET_DIGEST="bbda8d33d1c98fc893c886f874ab9d568adc6862fc4a8a58a728d5511c088c71"
PREDECESSOR="2ba490addcc322542a267681f811232a4cfe73dcf688848bb40f5e80f43d1e35"
OBSERVED_HEAD="4ba78915642c981052e4d092a2bbe0eb5f08cad0"
OBSERVED_TREE="1e1b27a4f8c9247da373980b7b47c6919230492b"
COMP="3bb1dbd4df7c98fe7479ec5cec196c333de27b064d7e18e8fc681cc2d83c87e8"
SCOPE="488bf3116e50629ebf1fe973d5e9c22e7b23a510bd37051209ee3de14bcc57ec"
DIRECT="d4e7ab9d2a2a865feba5b6ac58a6a2e459bfff0c88b51daffeaae537c6875eb5"
MCP="cd9c51a237c13346ae22c4b5a3bedd8d74606a659174e0b477861ea5686da450"
P="qi-v679-kernel-reobserve/"
PROVENANCE={"sandbox":{"run":49068043262,"artifact":16657169577,"size":36408245,"sha256":"482ca8fc85398cdc0cc742a18b65c4e7fc883bc776d7ef12df6af0f5f1f506a4","crc_count":116},"independent":{"run":49070127004,"artifact":16658672839,"size":41661741,"sha256":"4541e41c7ce8a63dd1241556926e6c8536e02c6b2ecab609baf0f370028b5dff","crc_count":168},"predecessor":{"run":49047260475,"artifact":16647926737,"size":111889,"sha256":"4bed862e52643d55470fdfde40a1859520a3ff1f86d6b7c7fbc65da4982dc3ed","crc_count":19}}
HEADS={"sandbox":"7f53982218685c73eaf1b000ec49ba4c0f609828",
       "independent":"54b30be08ec1dbd9fea0800b74f8cd3c574b81a6",
       "predecessor":"0108034e650cd4a172f5653cd5f06519ec71c24f"}
JOBS={"sandbox":150934884594,"independent":150941515423,"predecessor":150867576289}
RUNNERS={"sandbox":1000449366,"independent":1000449375,"predecessor":1000449305}
NO_AUTHORITY={k:False for k in ("candidate_generated","research_admission_granted",
    "proof_authority","novelty_certified","execution_authority","merge_authority",
    "full_transitive_proof_dependencies_verified")}
T=Path(os.environ["RUNNER_TEMP"])
E=T/"qi-v679-packet-v07"
QUERIES=("observer","inverse-weight","isiso-weight","zero-weight","native-assoc",
         "native-unit","strict-inverse","strict-isomorphism","zero-step","zero-transport","eqtohom-iso")

def need(ok,reason):
    if not ok: raise ValueError("HOLD: "+reason)
def digest(obj):
    return hashlib.sha256(json.dumps(obj,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode()).hexdigest()
def read(path):return json.loads(Path(path).read_text(encoding="utf-8"))
def save(out,name,value):
    with (out/name).open("x",encoding="utf-8") as f:
        json.dump(value,f,sort_keys=True,ensure_ascii=False,indent=2);f.write("\n")
def load_module(name,path):
    spec=importlib.util.spec_from_file_location(name,path)
    m=importlib.util.module_from_spec(spec);sys.modules[name]=m;spec.loader.exec_module(m)
    return m
def git(root,*args):
    return subprocess.check_output(["git","-C",str(root),*args],text=True).strip()
def member_hash(z,n):
    with z.open(n) as f:return hashlib.file_digest(f,"sha256").hexdigest()
def archive(stack,label):
    p=PROVENANCE[label]; r=read(E/(label+"-run.json"));j=read(E/(label+"-job.json"))
    a=read(E/(label+"-artifact.json"))
    need(r["id"]==p["run"] and r["head_sha"]==HEADS[label] and r["run_attempt"]==1
         and r["status"]=="completed" and r["conclusion"]=="success","fixed successful run:"+label)
    need(j["id"]==JOBS[label] and j["run_id"]==p["run"] and j["head_sha"]==HEADS[label]
         and j["runner_id"]==RUNNERS[label] and j["run_attempt"]==1 and j["conclusion"]=="success",
         "fixed successful actual runner:"+label)
    need(a["id"]==p["artifact"] and a["workflow_run"]["id"]==p["run"]
         and a["workflow_run"]["head_sha"]==HEADS[label] and not a["expired"]
         and a["size_in_bytes"]==p["size"] and a["digest"]=="sha256:"+p["sha256"],"artifact:"+label)
    path=T/("qi-v679-packet-"+label+".zip")
    with path.open("rb") as f:h=hashlib.file_digest(f,"sha256").hexdigest()
    need(path.stat().st_size==p["size"] and h==p["sha256"],"ZIP bytes:"+label)
    z=stack.enter_context(zipfile.ZipFile(path));names=z.namelist()
    need(len(names)==len(set(names))==p["crc_count"] and z.testzip() is None,"ZIP CRC:"+label)
    hashes={n:member_hash(z,n) for n in names}
    save(E,label+"-archive-audit.json",dict(p,head=HEADS[label],job=JOBS[label],runner=RUNNERS[label],member_sha256=hashes))
    return z,hashes

def construct(root):
    need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE
         and not git(root,"status","--porcelain","--untracked-files=no"),"fixed clean canonical")
    need(read(E/"main-ref.json")["object"]["sha"]==BASE,"live main changed")
    need(git(root,"diff","--name-status",OBSERVED_HEAD,BASE)=="M\tAGENTS.md","only AGENTS.md changed")
    sys.path.insert(0,str(root))
    from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import build_catalog
    from runtime.kuuos_codeai_prior_proof_kernel_memory_v0_5 import load_packets,PACKET_DIGESTS
    with ExitStack() as stack:
        aa={label:archive(stack,label) for label in PROVENANCE}
        s,sh=aa["sandbox"];z,zh=aa["independent"];o,oh=aa["predecessor"]
        J=lambda a,n:json.loads(a.read(n))
        r=J(z,P+"independent-audit/independent-comparison.json")
        scope=J(z,P+"current-scope/scope-refresh-receipt.json")
        need(r["status"]=="QI_V679_R2_INDEPENDENT_KERNEL_GREEN" and r["independent_ci"] is True
             and r["receipt_digest"]==COMP==digest({k:v for k,v in r.items() if k!="receipt_digest"})
             and r["fixed_observed_head"]==OBSERVED_HEAD and r["fixed_observed_tree"]==OBSERVED_TREE
             and r["current_scope_head"]==BASE and r["current_scope_tree"]==TREE
             and r["current_scope_catalog_digest"]==CATALOG and r["current_scope_receipt_digest"]==SCOPE
             and r["scope_change_document_only"] and r["current_scope_lexical_content_equal"]
             and r["runner"]["sandbox_runner"]==RUNNERS["sandbox"]
             and r["runner"]["independent_runner"]==RUNNERS["independent"] and r["runner"]["distinct"]
             and r["sandbox_artifact"]==PROVENANCE["sandbox"]["artifact"]
             and r["sandbox_sha256"]==PROVENANCE["sandbox"]["sha256"] and r["sandbox_crc_count"]==116
             and r["selected_count"]==29 and r["original_type_hashes_equal"] and not r["normalized_hashes_used"]
             and all(r[k] is False for k in NO_AUTHORITY),"independent result")
        need(len(r["exact_member_sha256"])==24 and all(sh[P+n]==h==zh[P+n]
             for n,h in r["exact_member_sha256"].items()),"24 exact independent files")
        need(scope["status"]=="QI_V679_POST_AGENTS_SCOPE_REFRESH_REVIEW_REQUIRED"
             and scope["receipt_digest"]==SCOPE==digest({k:v for k,v in scope.items() if k!="receipt_digest"})
             and scope["source_head"]==BASE and scope["source_tree"]==TREE
             and scope["catalog_digest"]==CATALOG and scope["selected_source_bindings"]==29
             and scope["lexical_content_equal"] and scope["changed_root_entries"]==["AGENTS.md"]
             and scope["fresh_kernel_reobservation"] is False and not scope["research_admission_granted"],
             "separate current scope")
        obs=J(z,P+"current-scope/observation.json")
        catalog=json.loads(gzip.decompress(z.read(P+"current-scope/catalog.json.gz")))
        need(catalog["catalog_digest"]==CATALOG and build_catalog(root,obs)==catalog,"actual current catalog")
        old=J(o,"current-kernel-packet-v0_6-r1.json")
        old4,old5=load_packets(root)
        need(digest(old)==PREDECESSOR and len(old["observations"])==27
             and old["historical_packet_digests"]==PACKET_DIGESTS and old["old_v05_gate_status"]=="HOLD_REOBSERVE_KERNEL",
             "immutable predecessor")
        rows=J(z,P+"direct-observations-compact.json");mcp=J(z,P+"mcp-observations.json")
        sel={x["name"]:x for x in J(z,P+"current-scope/selection.json")}
        by={x["name"]:x for x in rows};older={x["name"]:x for x in old["observations"]}
        need(len(rows)==len(mcp)==len(sel)==len(by)==29 and len(older)==27
             and set(sel)==set(by)=={x["name"] for x in mcp}
             and digest(rows)==DIRECT==r["direct_compact_digest"] and digest(mcp)==MCP==r["mcp_digest"],
             "29 direct/MCP/current records")
        need(set(by)-set(older)=={
             "KUOS.Architecture.QiC60SharedEdgeV678.selectedV678ZeroWeightStep",
             "KUOS.Architecture.QiC60SharedEdgeV678.selectedV678ZeroWeightEqToHom"},"two new rows")
        keys=("type_expr_sha256","type_pretty","universe_parameters","type_constants","proof_constants","axioms","original_source_sha256")
        need(all(all(by[n][k]==v[k] for k in keys) for n,v in older.items()),"27 original raw observations")
        for x in mcp:
            d=by[x["name"]]
            need(d["blob"]==x["source_blob"] and d["type_expr_sha256"]==x["type_expr_sha256_from_direct"]
                 and d["axioms"]==x["axioms"],"MCP/direct:"+x["name"])
        for x in rows:
            q=sel[x["name"]]
            need(all(x[k]==q[k] for k in ("name","module","path","line","blob","lexical_id",
                      "signature_preview_digest","expected_direct_refs","historical")),"current selection:"+x["name"])
            x["observed_lexical_receipt_digest"]=x.pop("lexical_receipt_digest")
            x["current_lexical_receipt_digest"]=q["lexical_receipt_digest"]
            names=[n for n,h in r["exact_member_sha256"].items()
                   if n.startswith("direct-") and n.endswith(".log") and h==x["compiler_log_sha256"]]
            need(len(names)==1,"exact original raw log")
            x["full_type_repr_location"]={"artifact":16658672839,"member":P+names[0],
                       "member_sha256":x["compiler_log_sha256"],"record_name":x["name"]}
        packet=dict(schema="kuuos.codeai.current_kernel_observation.v0.7.r1",
            source_head=scope["source_head"],source_tree=scope["source_tree"],catalog_digest=scope["catalog_digest"],
            source_subtrees=catalog["source_subtrees"],pins=catalog["pins"],observed_kernel_head=r["fixed_observed_head"],
            observed_kernel_tree=r["fixed_observed_tree"],historical_packet_digests=old["historical_packet_digests"],
            predecessor_packet_digest=digest(old),old_v05_gate_status="HOLD_REOBSERVE_KERNEL",
            independent_observations_agree=True,artifact_bytes_verified=True,scope_change_document_only=True,
            independent_comparison_digest=r["receipt_digest"],scope_refresh_digest=scope["receipt_digest"],
            direct_digest=r["direct_compact_digest"],mcp_digest=r["mcp_digest"],
            exact_member_sha256=r["exact_member_sha256"],artifact_provenance=PROVENANCE,observations=rows,**NO_AUTHORITY)
        need(digest(packet)==PACKET_DIGEST,"deterministic external audit pin")
        save(E,"current-kernel-packet-v0_7-r1.json",packet)
        save(E,"observation.json",obs)
        save(E,"independent-comparison.json",r);save(E,"scope-refresh-receipt.json",scope)
        lexicals={name:J(z,P+"current-scope/recall-v03-"+name+".json") for name in QUERIES}
        return packet,obs,catalog,old,lexicals

def exercise(root,proposal,packet,observation,catalog,old,lexicals,out):
    lookup=load_module("runtime.kuuos_codeai_prior_proof_kernel_memory_v0_7",
                  proposal/"runtime/kuuos_codeai_prior_proof_kernel_memory_v0_7.py")
    gate=load_module("runtime.kuuos_codeai_prior_proof_kernel_research_gate_v0_7",
                  proposal/"runtime/kuuos_codeai_prior_proof_kernel_research_gate_v0_7.py")
    from runtime.kuuos_codeai_prior_proof_kernel_memory_v0_5 import load_packets,join_kernel_memory
    need(lookup.FIXED_PACKET_DIGEST==gate.CERTIFIED_PACKET_DIGEST==PACKET_DIGEST
         and gate.PACKET_PROVENANCE==lookup.ARTIFACT_PROVENANCE==PROVENANCE,"fixed packet pin")
    checked=[];negatives=[];fresh_receipts={}
    old4,old5=load_packets(root)
    bound=lookup.bind_packet(root,observation,catalog,packet,expected_packet_digest=PACKET_DIGEST)
    need(len(bound)==29,"all selected source bindings")
    for name,lexical in lexicals.items():
        fresh=lookup.recall_current_kernel(root,observation,packet,expected_packet_digest=PACKET_DIGEST,
            query=lexical["query"],terms=lexical["terms"],mode=lexical["mode"],limit=lexical["limit"]) if name in (
                "observer","inverse-weight","zero-transport") else lookup.join_verified(catalog,lexical,bound,PACKET_DIGEST)
        need(fresh["lexical_receipt"]==lexical and len(fresh["matched_observations"])+
             len(fresh["without_kernel_observation"])==len(lexical["hits"]),"hit partition:"+name)
        need(join_kernel_memory(root,observation,catalog,lexical,old4,old5)["status"]=="HOLD_REOBSERVE_KERNEL",
             "historical HOLD:"+name)
        fresh_receipts[name]=fresh
        save(out,"current-recall-"+name+".json",fresh)
        checked.append("current_recall_and_historical_hold:"+name)
    need(len(fresh_receipts["zero-transport"]["matched_observations"])==1
         and len(fresh_receipts["zero-step"]["matched_observations"])==1
         and fresh_receipts["isiso-weight"]["status"]=="HOLD_LEXICAL_RECALL","new theorem recall and no-hit HOLD")
    def rejected(name,fn,expected):
        try:fn()
        except ValueError as e:
            need(expected in str(e),"unexpected rejection:"+name+":"+str(e))
            negatives.append({"case":name,"rejected_by":str(e)})
        else:raise ValueError("accepted negative:"+name)
    mutations=[
        ("source_head",lambda p:p.update(source_head="0"*40),"exact current source scope"),
        ("source_tree",lambda p:p.update(source_tree="0"*40),"exact current source scope"),
        ("catalog_digest",lambda p:p.update(catalog_digest="0"*64),"exact current source scope"),
        ("proof_authority",lambda p:p.update(proof_authority=True),"authority and old HOLD boundary"),
        ("old_gate_status",lambda p:p.update(old_v05_gate_status="GREEN"),"authority and old HOLD boundary"),
        ("predecessor",lambda p:p.update(predecessor_packet_digest="0"*64),"authority and old HOLD boundary"),
        ("missing_row",lambda p:p["observations"].pop(),"selected inventory"),
        ("wrong_source_blob",lambda p:p["observations"][0].update(blob="0"*40),"source binding"),
        ("unapproved_axiom",lambda p:p["observations"][0].update(axioms=["Unapproved.axiom"]),"kernel inventory"),
        ("raw_provenance",lambda p:p["observations"][0]["full_type_repr_location"].update(artifact=0),"raw type provenance"),
        ("historical_type_drift",lambda p:next(r for r in p["observations"] if r["historical"]).update(type_expr_sha256="0"*64),"historical observation drift")]
    for name,mutate,reason in mutations:
        bad=copy.deepcopy(packet);mutate(bad)
        rejected("low_level_rehashed_fixture:"+name,lambda bad=bad:lookup.bind_packet(
              root,observation,catalog,bad,expected_packet_digest=digest(bad)),reason)
    bad=copy.deepcopy(packet);bad["observations"][0]["type_expr_sha256"]="0"*64
    rejected("fixed_pin_tamper",lambda:lookup.bind_packet(root,observation,catalog,bad,
             expected_packet_digest=PACKET_DIGEST),"externally pinned packet digest")
    rejected("untrusted_public_pin",lambda:lookup.recall_current_kernel(root,observation,bad,
             expected_packet_digest=digest(bad),query="weight",terms=["weight"]),"fixed externally audited v0.7 pin")
    previous_path=T/"fixed-v06-lookup.py"
    old_lookup=load_module("v06_immutable_lookup",previous_path)
    rejected("old_v06_scope",lambda:old_lookup.bind_packet(root,observation,catalog,old,
              expected_packet_digest=PREDECESSOR),"exact current source scope")
    checked.append("previous_v06_scope_rejected")
    # Exercise v0.7 -> v0.3 -> v0.2 -> v0.1 -> original CodeAI using
    # mechanically generated synthetic review assertions and a HOLD provider.
    # No assertion below purports to be a mathematical comparison/admission.
    from runtime.kuuos_codeai_prior_proof_subject_gate_v0_2 import recall_subject
    from runtime.kuuos_codeai_candidate_patch_envelope_v0_1 import (
        seal, SOURCE_RECEIPT_DIGEST_FIELD, POLICY_DIGEST_FIELD as CANDIDATE_POLICY_DIGEST_FIELD)
    from runtime.kuuos_codeai_autonomous_structured_edit_synthesis_v0_1 import (
        ProviderAdapter, REQUEST_DIGEST_FIELD, BOUNDARY_HOLD)
    helpers = load_module("v679_original_synthesis_fixture_helpers",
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
        provider_adapters=[ProviderAdapter("v679-packet-fixture", "local_model", "deterministic-hold", hold_provider)],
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
    checked.append("actual_v07_v03_v02_v01_original_CodeAI_synthetic_HOLD")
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

    def blocked(name, *, actual_fresh=False, fixture_receipt=None, **changes):
        before = len(calls)
        if actual_fresh:
            response = gate.build_current_kernel_research_synthesis(**dict(kwargs, **changes))
            test_scope = "actual_public_fresh_recall"
        else:
            # Review-contract fixtures isolate negative review cases using a
            # previously actually replayed receipt. Lower gates stay real.
            # These cases are never reported as additional public recalls.
            with patch.object(gate, "recall_current_kernel",
                              return_value=receipt if fixture_receipt is None else fixture_receipt):
                response = gate.build_current_kernel_research_synthesis(**dict(kwargs, **changes))
            test_scope = "synthetic_review_contract_cached_recall_fixture"
        need(response["status"] == "HOLD_RESEARCH_RECALL" and response["synthesis"] is None
             and response["provider_forwarded"] is False and len(calls) == before,
             "negative research boundary accepted:" + name)
        negatives.append({"case": name, "test_scope": test_scope, "result": response})

    blocked("missing_review", mathematical_review={})
    stale = copy.deepcopy(receipt); stale["receipt_digest"] = "0" * 64
    blocked("stale_recall", kernel_receipt=stale)
    no_unknowns = copy.deepcopy(review); no_unknowns["unobserved_kernel_hit_ids"] = []
    blocked("unacknowledged_unknown_hit", mathematical_review=no_unknowns)
    incomplete = copy.deepcopy(review); incomplete["kernel_comparisons"].pop()
    blocked("incomplete_kernel_review", mathematical_review=incomplete)
    wrong_type = copy.deepcopy(review); wrong_type["kernel_comparisons"][0]["type_expr_sha256"] = "0" * 64
    blocked("mismatched_type_review", mathematical_review=wrong_type)
    wrong_observation = copy.deepcopy(review); wrong_observation["kernel_comparisons"][0]["observation_digest"] = "0" * 64
    blocked("mismatched_observation_review", mathematical_review=wrong_observation)
    duplicate = copy.deepcopy(review); duplicate["request"] = "new"
    identity = duplicate["kernel_comparisons"][0]["id"]
    duplicate["kernel_comparisons"][0]["relation"] = "equivalent"
    next(r for r in duplicate["library_comparisons"] if r["id"] == identity)["relation"] = "equivalent"
    blocked("duplicate_NEW", mathematical_review=duplicate)
    blocked("tampered_packet_fixed_pin", actual_fresh=True, packet=bad)
    altered_context = dict(files); altered_context[receipt["matched_observations"][0]["observation"]["path"]] += "\n-- false context\n"
    blocked("changed_provider_source", repository_files=altered_context)
    no_intent = seal(dict(request, intent_text="fixture without current packet context"), REQUEST_DIGEST_FIELD)
    bound_no_intent = dict(review, synthesis_request_binding=digest(no_intent))
    blocked("missing_current_provider_context", synthesis_request=no_intent, mathematical_review=bound_no_intent)
    blocked("missing_subject_gate", subject_receipt=None)
    missing_delta = copy.deepcopy(review); missing_delta["delta"] = ""
    blocked("missing_residual_delta_in_original_gate", mathematical_review=missing_delta)
    incomplete_library = copy.deepcopy(review); incomplete_library["library_comparisons"] = [
        r for r in incomplete_library["library_comparisons"] if r["id"] != receipt["without_kernel_observation"][0]]
    blocked("unreviewed_lexical_only_hit_in_original_gate", mathematical_review=incomplete_library)
    zero_receipt = fresh_receipts["isiso-weight"]
    zero_request = seal(dict(request, intent_text="\n".join([
        target, assumptions, delta, consumer, gate.current_kernel_context_text(zero_receipt)])), REQUEST_DIGEST_FIELD)
    zero_review = dict(review, kernel_receipt_digest=zero_receipt["receipt_digest"],
        library_receipt_digest=zero_receipt["lexical_receipt"]["receipt_digest"],
        library_comparisons=[], kernel_comparisons=[], unobserved_kernel_hit_ids=[],
        synthesis_request_binding=digest(zero_request))
    blocked("zero_hit_not_admission", fixture_receipt=zero_receipt, kernel_receipt=zero_receipt,
            mathematical_review=zero_review, synthesis_request=zero_request)


    need(not git(root,"status","--porcelain","--untracked-files=no"),"canonical unchanged")
    need(load_packets(root)==(old4,old5),"historical packets unchanged")
    result={"status":"QI_V679_CURRENT_KERNEL_PACKET_V07_R1_GREEN","source_head":BASE,"source_tree":TREE,
      "catalog_digest":CATALOG,"packet_digest":PACKET_DIGEST,"selected_count":29,"old_count":27,"new_count":2,
      "verified_query_cases":len(QUERIES),"public_recall_cases":3,"positive_checks":checked,
      "rejection_case_count":len(negatives),"rejections":negatives,"old_v05_gate_status":"HOLD_REOBSERVE_KERNEL",
      "old_v06_scope_rejected":True,"historical_packets_unchanged":True,
      "synthetic_provider_calls":len(calls),"synthetic_provider_candidate_count":0,
      "actual_mathematical_research_admission":False,"external_model_called":False,
      "current_scope_packet_constructed":True,"packet_gate_independent_ci":False,**NO_AUTHORITY}
    result["receipt_digest"]=digest(result)
    save(out,"packet-construction-receipt.json",result)
    print("QI_V679_PACKET_V07",json.dumps({k:v for k,v in result.items() if k!="rejections"},sort_keys=True),flush=True)

if __name__=="__main__":
    try:
        root,proposal=map(lambda p:Path(p).resolve(),sys.argv[1:3])
        p,o,c,old,lex=construct(root)
        exercise(root,proposal,p,o,c,old,lex,E)
    except Exception as exc:
        save(E,"failure.json",dict(status="HOLD",obstruction=repr(exc),**NO_AUTHORITY))
        raise

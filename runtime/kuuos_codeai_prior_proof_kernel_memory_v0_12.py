"""Additive selected current-scope kernel recall; no candidate or proof authority.

An externally pinned packet digest is required. The old v0.4/v0.5 packets
and v0.5 HOLD remain intact. The packet covers selected direct observations,
not the transitive proof closure. Current exact source is always rebuilt.
"""
from __future__ import annotations
from collections.abc import Mapping
import hashlib
import re
from pathlib import Path

from runtime.kuuos_codeai_prior_proof_recall_gate_v0_1 import digest, git_blob
from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import build_catalog, search_catalog
from runtime.kuuos_codeai_prior_proof_kernel_memory_v0_5 import load_packets, PACKET_DIGESTS

HEX = re.compile(r"[0-9a-f]{64}")
STANDARD = {"Classical.choice", "Quot.sound", "propext"}
SCHEMA = "kuuos.codeai.current_kernel_observation.v0.12.preflight-candidate.v1"
BASE = "2e2c66b6c31128f6a2e9d1270bd50645545c120a"
TREE = "fa7121b00e960cc65cb8240ebe30a23e985cde9b"
CATALOG = "e3f1dcd2124d0090ce8afb13ae7dd184e2a5de02d955d659b4df0fc4d0bbceaa"
FIXED_PACKET_DIGEST = "5dd25e14bc69a9d7ef5cfe6b30c234c2d5d79f1e8ccfb6b5e3f9bdf0529db890"
PREDECESSOR_PACKET_DIGEST = "ccb29026fa5f1f9a500f2582050e0a06a2e8b7eed0dc17ed4c2d4fc5891e9b0d"
OBSERVED_HEAD = "2e2c66b6c31128f6a2e9d1270bd50645545c120a"
OBSERVED_TREE = "fa7121b00e960cc65cb8240ebe30a23e985cde9b"
INDEPENDENT_COMPARISON = "ed838cccb9d9337b64d13bf926204b1399a99fa9a7647868b249d8ef51c0dc18"

ARTIFACT_PROVENANCE = {"catalog":{"artifact":16749057627,"members":6,"sha256":"c9af843018d515805275d36a7e8f736f09680753686af7c569e816fef92f935e","zip_bytes":5100203},"comparison_audit":{"artifact":16799695490,"members":10,"sha256":"f14c3cb6e15c90d3648c82c62db47382a3fee1a820468ac0bffd5796073e920a","zip_bytes":92992},"independent_evaluation":{"artifact":16784587794,"members":512,"sha256":"dc2fc6ebef04365c46bf55cb6fc4f1c61e16a553016d60722caa33eb9a8f4cb8","zip_bytes":63376706},"predecessor_mechanism":{"artifact":16732770576,"members":54,"sha256":"4030d98f8a43810f2849edc33f398caa52bd32af044cd54c744262f4267a1fe8","zip_bytes":303871},"sandbox":{"artifact":16762845087,"members":509,"sha256":"555cc6fa4b2eae71f2e789a7033738571b42b52569c1e6373ee8bd96596e41da","zip_bytes":63332294}}
NO_AUTHORITY = ("candidate_generated", "research_admission_granted", "proof_authority",
                "novelty_certified", "execution_authority", "merge_authority",
                "full_transitive_proof_dependencies_verified", "mathematical_review_complete")

def need(ok, why):
    if not ok: raise ValueError("HOLD: "+why)

def bind_packet(root: Path, observation: Mapping, catalog: Mapping,
                packet: Mapping, *, expected_packet_digest: str) -> dict:
    """Internal binding check. Public recall rebuilds catalog from actual source."""
    need(isinstance(expected_packet_digest,str) and HEX.fullmatch(expected_packet_digest)
         and digest(packet)==expected_packet_digest,"externally pinned packet digest")
    need(packet["schema"]==SCHEMA and packet["source_head"]==BASE==observation["source_head"]
         and packet["source_tree"]==TREE==observation["source_tree"]
         and observation["scope"]=="canonical_main"
         and catalog["source_head_as_observed_by_caller"]==BASE
         and catalog["source_tree"]==TREE
         and packet["catalog_digest"]==CATALOG==catalog["catalog_digest"]
         and packet["source_subtrees"]==catalog["source_subtrees"]
         and packet["pins"]==catalog["pins"],"exact current source scope")
    need(expected_packet_digest==FIXED_PACKET_DIGEST,"fixed v0.12 candidate pin")
    r=packet["comparison_repair_receipt"]
    w=packet["permutation_witness"]
    need(r["receipt_digest"]==INDEPENDENT_COMPARISON==digest({k:v for k,v in r.items() if k!="receipt_digest"})
         and r["status"]=="CURRENT_SCOPE_REOBSERVATION_INDEPENDENT_COMPARISON_REPAIRED"
         and r["source_head"]==BASE and r["source_tree"]==TREE
         and r["original_independent_workflow_conclusion"]=="failure"
         and r["original_exact_byte_gate_passed"] is False and r["independent_ci_original_run"] is False
         and r["new_lean_evaluation_in_audit"] is False and r["original_failure_preserved"] is True
         and r["comparison_audit_succeeded"] is True and r["independent_evaluation_replay_succeeded"] is True
         and r["exact_raw_members"]==497 and r["permutation_equivalent_members"]==1
         and r["all_required_members_accounted_for"]==498 and r["selected_count"]==90
         and r["historical_reobserved"]==76 and r["v685_new_theorems"]==14
         and r["sandbox_runner_id"]==1000449750 and r["independent_evaluation_runner_id"]==1000449752
         and r["comparison_audit_runner_id"]==1000449758
         and r["normalization_used_for_raw_hash_equality"] is False
         and r["permutation_witness_digest"]==digest(w)=="4a3713109ee10a92d1f2def34cea5fbdbef25870cd426a4654713cc2a6af6b66"
         and w["member"]=="mcp-diagnostics-21.json" and w["raw_reconstruction_both_directions"] is True
         and w["general_normalization_allowed"] is False and w["raw_files_overwritten"] is False
         and len(packet["exact_member_sha256"])==497 and w["member"] not in packet["exact_member_sha256"]
         and digest(packet["exact_member_sha256"])==r["exact_raw_member_map_digest"]=="f6f34eefa3ccff000463a18b573791be051d92e856c49b2ff0a05c4475e93754",
         "pinned repaired comparison only")
    need(packet["status"]=="LOCAL_PACKET_DATA_CANDIDATE_UNCERTIFIED"
         and packet["historical_packet_digests"]==PACKET_DIGESTS
         and packet["old_v05_gate_status"]=="HOLD_REOBSERVE_KERNEL"
         and packet["independent_observations_agree_with_pinned_repair"] is True
         and packet["artifact_bytes_verified"] is True
         and packet["predecessor_packet_digest"]==PREDECESSOR_PACKET_DIGEST
         and packet["observed_kernel_head"]==OBSERVED_HEAD and packet["observed_kernel_tree"]==OBSERVED_TREE
         and packet["scope_change_document_only"] is False
         and packet["prior_v011_mechanism_receipt"]=="2b156d8110be9de02754dae8176d9f7abd9e01404a8d90919da29365cbfb74f3"
         and packet["artifact_provenance"]==ARTIFACT_PROVENANCE
         and packet["original_independent_workflow_conclusion"]=="failure"
         and packet["comparison_audit_succeeded"] is True and packet["original_failure_preserved"] is True
         and packet["independent_evaluation_replay_succeeded"] is True
         and all(packet[k] is False for k in NO_AUTHORITY+("independent_ci_original_run","original_exact_byte_gate_passed","general_normalization_allowed","packet_gate_independent_ci","external_model_called")),
         "authority and old HOLD boundary")
    old4,old5=load_packets(root)
    historical={x["name"]:x for x in old4["observations"]+old5["observations"]}
    rows=packet["observations"]
    need(len(rows)==90 and len({x["name"] for x in rows})==90
         and len({x["lexical_id"] for x in rows})==90
         and len(packet["prior_v011_names"])==len(set(packet["prior_v011_names"]))==76
         and set(packet["prior_v011_names"])<={x["name"] for x in rows}
         and {x["name"] for x in rows if x["historical"]}==set(historical),"selected inventory")
    files={f["path"]:f for f in catalog["files"]}
    result={}
    for row in rows:
        f=files[row["path"]]
        d=[d for d in f["declarations"] if d["id"]==row["lexical_id"]]
        p=root/row["path"]
        need(p.is_file() and not p.is_symlink() and p.resolve().is_relative_to(root.resolve()),"source path")
        raw=p.read_bytes()
        need(len(d)==1 and d[0]["kind"]=="theorem" and d[0]["name_lexical"]==row["name"].rsplit(".",1)[-1]
             and d[0]["line"]==row["line"] and d[0]["signature_digest"]==row["signature_preview_digest"]
             and f["blob"]==row["blob"]==git_blob(raw)
             and f["module_path_lexical"]==row["module"]
             and hashlib.sha256(raw).hexdigest()==row["original_source_sha256"],"source binding:"+row["name"])
        need(HEX.fullmatch(row["type_expr_sha256"]) and isinstance(row["type_pretty"],str)
             and bool(row["type_pretty"].strip()) and row["proof_body_observed"] is True
             and row["direct_expression_constants_only"] is True
             and all(isinstance(row[k],list) and all(isinstance(v,str) and v for v in row[k])
                     for k in ("type_constants","proof_constants","universe_parameters","axioms"))
             and set(row["axioms"])<=STANDARD
             and set(row["expected_direct_refs"])<=set(row["proof_constants"]),"kernel inventory:"+row["name"])
        loc=row["full_type_repr_location"]
        need(loc["artifact"]==ARTIFACT_PROVENANCE["independent_evaluation"]["artifact"]
             and loc["record_name"]==row["name"]
             and loc["member_sha256"]==row["compiler_log_sha256"]
             and loc["member"]==next(
                 (n for n,h in packet["exact_member_sha256"].items()
                  if n.startswith("direct-") and n.endswith(".log") and h==row["compiler_log_sha256"]), ""),
             "raw type provenance:"+row["name"])
        lex=search_catalog(catalog,row["name"].rsplit(".",1)[-1],
                           terms=[row["name"].rsplit(".",1)[-1]],limit=500)
        need(lex["status"]=="REVIEW_REQUIRED" and lex["receipt_digest"]==row["current_lexical_receipt_digest"]
             and len([v for v in lex["hits"] if v["id"]==row["lexical_id"]])==1,"current lexical receipt")
        if row["historical"]:
            h=historical[row["name"]]
            need(all(row[k]==h[k] for k in ("type_expr_sha256","universe_parameters","type_constants",
                                           "proof_constants","axioms","original_source_sha256")),"historical observation drift")
        result[row["lexical_id"]]=row
    return result

def join_verified(catalog, lexical, rows, packet_digest):
    """Return selected observations and explicit unobserved hits; never admission."""
    fresh=search_catalog(catalog,lexical["query"],terms=lexical["terms"],
                         mode=lexical["mode"],limit=lexical["limit"])
    need(fresh==lexical,"stale lexical recall")
    hits=lexical["hits"]
    matched=[{"lexical_id":h["id"],"observation":rows[h["id"]],
              "observation_digest":digest(rows[h["id"]])} for h in hits if h["id"] in rows]
    unknown=[h["id"] for h in hits if h["id"] not in rows]
    out={"schema":"kuuos.codeai.current_kernel_recall.v0.12.r1","source_head":BASE,"source_tree":TREE,
         "catalog_digest":CATALOG,"packet_digest":packet_digest,"lexical_receipt":lexical,
         "matched_observations":matched,"without_kernel_observation":unknown,
         "old_v05_gate_status":"HOLD_REOBSERVE_KERNEL",
         "comparison_repair_receipt_digest":INDEPENDENT_COMPARISON,"packet_gate_independent_ci":False,
         "original_independent_workflow_conclusion":"failure",
         "status":("HOLD_LEXICAL_RECALL" if lexical["status"]!="REVIEW_REQUIRED" else
                   "CURRENT_KERNEL_REVIEW_REQUIRED" if matched else "NO_DATA_KERNEL_LEXICAL_REVIEW_ONLY"),
         **{k:False for k in NO_AUTHORITY}}
    out["receipt_digest"]=digest(out)
    return out

def recall_current_kernel(root, observation, packet, *, expected_packet_digest, query,
                          terms=None, mode="all", limit=100):
    need(expected_packet_digest==FIXED_PACKET_DIGEST,"fixed v0.12 candidate pin")
    catalog=build_catalog(root,observation)
    rows=bind_packet(root,observation,catalog,packet,expected_packet_digest=expected_packet_digest)
    lexical=search_catalog(catalog,query,terms=terms,mode=mode,limit=limit)
    return join_verified(catalog,lexical,rows,expected_packet_digest)

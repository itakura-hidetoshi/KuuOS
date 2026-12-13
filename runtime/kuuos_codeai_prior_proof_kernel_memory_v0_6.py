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
SCHEMA = "kuuos.codeai.current_kernel_observation.v0.6.r1"
BASE = "dac30d758687068bb4b3816d3847077323d26aa1"
TREE = "57741fbcd5075cad151a5a8b3700e6e0305bccf0"
CATALOG = "36889e6dccc3482a56861fc3c9569566661ebfa8039d67d1faa3d82e4b4e10f0"
NO_AUTHORITY = ("candidate_generated", "research_admission_granted", "proof_authority",
                "novelty_certified", "execution_authority", "merge_authority",
                "full_transitive_proof_dependencies_verified")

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
    need(packet["historical_packet_digests"]==PACKET_DIGESTS
         and packet["old_v05_gate_status"]=="HOLD_REOBSERVE_KERNEL"
         and packet["independent_observations_agree"] is True
         and packet["artifact_bytes_verified"] is True
         and all(packet[k] is False for k in NO_AUTHORITY),"authority and old HOLD boundary")
    old4,old5=load_packets(root)
    historical={x["name"]:x for x in old4["observations"]+old5["observations"]}
    rows=packet["observations"]
    need(len(rows)==27 and len({x["name"] for x in rows})==27
         and len({x["lexical_id"] for x in rows})==27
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
    out={"schema":"kuuos.codeai.current_kernel_recall.v0.6.r1","source_head":BASE,"source_tree":TREE,
         "catalog_digest":CATALOG,"packet_digest":packet_digest,"lexical_receipt":lexical,
         "matched_observations":matched,"without_kernel_observation":unknown,
         "old_v05_gate_status":"HOLD_REOBSERVE_KERNEL",
         "status":("HOLD_LEXICAL_RECALL" if lexical["status"]!="REVIEW_REQUIRED" else
                   "CURRENT_KERNEL_REVIEW_REQUIRED" if matched else "NO_DATA_KERNEL_LEXICAL_REVIEW_ONLY"),
         **{k:False for k in NO_AUTHORITY}}
    out["receipt_digest"]=digest(out)
    return out

def recall_current_kernel(root, observation, packet, *, expected_packet_digest, query,
                          terms=None, mode="all", limit=100):
    catalog=build_catalog(root,observation)
    rows=bind_packet(root,observation,catalog,packet,expected_packet_digest=expected_packet_digest)
    lexical=search_catalog(catalog,query,terms=terms,mode=mode,limit=limit)
    return join_verified(catalog,lexical,rows,expected_packet_digest)

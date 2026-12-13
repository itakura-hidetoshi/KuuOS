#!/usr/bin/env python3
"""Acquire exact-tree prior-proof review inputs. No candidate or proof authority."""
import gzip
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import subprocess
import sys
import zipfile

BASE = "393dbaec6e6cf8edbca0b6d3cbf833ebacb45eb8"
TREE = "fd7a2f7f19b4857f0b241cd2b6847bf0c7d23aa3"
CATALOG = "0a3ae1404ff458130ad1ed0b3c47d3ae77196d4bdd9664e1e07e581979487f59"
PACKET = "f4edff15c5d1e5de6e0c44b9925049f9b3874467fab36b14038f4b8af97f3877"
MECHANISM = "ddcda36ac4e31b09630ddbd43878073ecd1d5fa8af47f8ce99ce8da0141d9dbc"
P = "qi-v681-packet-v09/"
I = "qi-v681-packet-v09-independent/"
AUTH = {k: False for k in ("candidate_generated", "research_admission_granted",
    "proof_authority", "novelty_certified", "execution_authority", "merge_authority",
    "mathematical_review_complete", "full_transitive_proof_dependencies_verified",
    "external_model_called")}
SOURCES = {
    "packet": (49119471898, 16678522694, "af4777fbffeebf6e7f3f9e45ae48a26036b24b75",
        373104, 53, "117553a0e6aa2028aa5982e10415991c8934fe9c290de49058e932207f06b978"),
    "catalog": (49083969331, 16663886099, BASE,
        5090156, 6, "c86e8fb6ba15324eb4e774b4724584f9319bb904e6ab65636e97496bf37e2853"),
}
QUERY = "F45 native outer-tree context transport of the full F55 structural comparison"
QUERIES = [
    (QUERY, ["NativeF55StructuralComparison", "NativeF54StructuralSeam"], "any"),
    ("Structural route quotient and typed category of F45 stages",
     ["NativeGK4EStructuralRouteClasses", "NativeGK4IStage"], "any"),
    ("Original P92B route and P94 four-witness quotients and F45 contexts",
     ["NativeF55P92AssocRouteClasses", "NativeF55P94UnitFourClasses",
      "nativeF55P93LeftContextClass", "nativeF55P93RightContextClass"], "any"),
    ("Higher witness transport and the existing Qi contextual quotient",
     ["NativeV621Four", "SelectedV675Space"], "any"),
    ("Full structural comparison left context", ["NativeF55StructuralComparison", "leftContext"], "all"),
    ("Full structural comparison right context", ["NativeF55StructuralComparison", "rightContext"], "all"),
    ("Structural seam context", ["NativeF54StructuralSeam", "context"], "all"),
    ("Structural comparison context", ["NativeF55StructuralComparison", "context"], "all"),
    ("Structural route quotient context", ["NativeGK4EStructuralRouteClasses", "context"], "all"),
]
def need(ok, why):
    if not ok:
        raise ValueError("HOLD: " + why)
def digest(x):
    return hashlib.sha256(json.dumps(x, sort_keys=True, ensure_ascii=False,
        separators=(",", ":")).encode()).hexdigest()
def sha(b):
    return hashlib.sha256(b).hexdigest()
def read(path):
    return json.loads(path.read_bytes())
def save(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("x", encoding="utf-8") as f:
        json.dump(value, f, sort_keys=True, ensure_ascii=False, indent=2)
        f.write("\n")
def git(root, *args):
    return subprocess.check_output(["git", "-C", str(root), *args], text=True).strip()
def load_module(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    mod = importlib.util.module_from_spec(spec)
    sys.modules[name] = mod
    spec.loader.exec_module(mod)
    return mod
def archive(label, inputs):
    run, aid, head, size, count, h = SOURCES[label]
    runj, art = read(inputs / (label+"-run.json")), read(inputs / (label+"-artifact.json"))
    need(runj["id"] == run and runj["head_sha"] == head and
         runj["status"] == "completed" and runj["conclusion"] == "success", label+" run")
    need(art["id"] == aid and art["workflow_run"]["id"] == run and
         art["workflow_run"]["head_sha"] == head and art["size_in_bytes"] == size and
         art["digest"] == "sha256:"+h and not art["expired"], label+" artifact")
    path = inputs / (label+".zip")
    need(path.stat().st_size == size and sha(path.read_bytes()) == h, label+" ZIP")
    z = zipfile.ZipFile(path)
    need(len(z.namelist()) == len(set(z.namelist())) == count and z.testzip() is None, label+" CRC")
    return z
def acquire(root, harness, inputs, out):
    need(git(root, "rev-parse", "HEAD") == BASE and
         git(root, "rev-parse", "HEAD^{tree}") == TREE and
         not git(root, "status", "--porcelain", "--untracked-files=no"), "canonical root")
    need(read(inputs/"main-ref.json")["object"]["sha"] == BASE, "live main")
    sys.path.insert(0, str(root))
    from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import build_catalog, search_catalog
    from runtime.kuuos_codeai_prior_proof_recall_gate_v0_1 import git_blob
    from runtime.kuuos_codeai_prior_proof_subject_gate_v0_2 import recall_subject
    with archive("packet", inputs) as zp, archive("catalog", inputs) as zc:
        mech = json.loads(zp.read(I+"mechanism-independent-receipt.json"))
        need(mech["receipt_digest"] == MECHANISM == digest({k:v for k,v in mech.items() if k!="receipt_digest"})
            and mech["packet_gate_independent_ci"] is True and mech["selected_count"] == 52
            and mech["source_head"] == BASE and mech["source_tree"] == TREE
            and mech["catalog_digest"] == CATALOG and mech["packet_digest"] == PACKET
            and mech["replay_runner"] != mech["construction_runner"], "independent packet receipt")
        exact = mech["exact_output_sha256"]
        need(len(exact) == mech["exact_output_count"] == 32 and
             digest(exact) == mech["exact_output_map_digest"] and
             all(sha(zp.read(P+n)) == h for n,h in exact.items()), "32 archived output hashes")
        job = read(inputs/"packet-job.json")
        need(job["id"] == mech["replay_job"] and job["run_id"] == mech["replay_run"]
             and job["runner_id"] == mech["replay_runner"] and job["conclusion"] == "success",
             "independent actual runner")
        packet = json.loads(zp.read(P+"current-kernel-packet-v0_9-r1.json"))
        need(digest(packet) == PACKET, "packet digest")
        obs = json.loads(zc.read("observation.json"))
        need(obs == json.loads(zp.read(P+"observation.json")), "scope observation")
        catalog = json.loads(gzip.decompress(zc.read("catalog.json.gz")))
        need(catalog["catalog_digest"] == CATALOG and build_catalog(root, obs) == catalog, "fresh full catalog")
        save(out/"independent-packet-receipt.json", mech)
        save(out/"observation.json", obs)
    for p,h in mech["source_blob_pins"].items():
        need(git_blob((harness/p).read_bytes()) == h, "fixed v0.9 source blob "+p)
    memory = load_module("runtime.kuuos_codeai_prior_proof_kernel_memory_v0_9",
        harness/"runtime/kuuos_codeai_prior_proof_kernel_memory_v0_9.py")
    gate = load_module("runtime.kuuos_codeai_prior_proof_kernel_research_gate_v0_9",
        harness/"runtime/kuuos_codeai_prior_proof_kernel_research_gate_v0_9.py")
    need(memory.FIXED_PACKET_DIGEST == gate.CERTIFIED_PACKET_DIGEST == PACKET, "runtime pin")
    rows = memory.bind_packet(root, obs, catalog, packet, expected_packet_digest=PACKET)
    need(len(rows) == 52, "52 source-bound observations")
    records = {}
    review_digests = {}
    for name in ("native-f45-context-transport-prior-proof-review.json",
                 "native-f45-context-transport-followup-review.json"):
        p = harness/"research/qi/v682-r1"/name
        old = read(p)
        need(old["source_head"] == BASE, "prior source scope")
        review_digests[name] = sha(p.read_bytes())
        for item in old["records"]:
            path = item["path"]
            need(git_blob((root/path).read_bytes()) == item["blob"], "review source drift "+path)
            records[path] = item
    work = {}
    primary = None
    summary = []
    for i,(q,terms,mode) in enumerate(QUERIES):
        lexical = search_catalog(catalog, q, terms=terms, mode=mode, limit=500)
        recall = memory.join_verified(catalog, lexical, rows, PACKET)
        save(out/f"library-{i}.json", lexical)
        save(out/f"kernel-{i}.json", recall)
        if i == 0:
            primary = recall
        for h in lexical["hits"]:
            item = work.setdefault(h["id"], {k:h[k] for k in (
                "id","path","source_blob","line","name_lexical","signature_digest","signature_preview")})
            item.setdefault("query_indices", []).append(i)
        summary.append({"query":q, "terms":terms, "status":lexical["status"],
            "total_hits":lexical["total_hits"], "omitted_hits":lexical["omitted_hits"],
            "kernel_matches":len(recall["matched_observations"]),
            "unobserved":len(recall["without_kernel_observation"]),
            "receipt_digest":recall["receipt_digest"]})
    subject = recall_subject(root, BASE, QUERY)
    save(out/"subject-receipt.json", subject)
    legacy = subject["lexical_receipt"]
    if legacy is not None:
        save(out/"legacy-receipt.json", legacy)
    paths = set(records) | {h["path"] for h in work.values()}
    paths.update(a["path"] for a in subject["anchors"])
    if legacy is not None:
        paths.update(h["path"] for h in legacy["hits"])
    files = {f["path"]:f for f in catalog["files"]}
    inventory = []
    for path in sorted(paths):
        p = root/path
        need(p.is_file() and not p.is_symlink() and p.resolve().is_relative_to(root.resolve()),
             "review source path "+path)
        raw = p.read_bytes()
        need(git_blob(raw) == files[path]["blob"], "review source blob "+path)
        dest = out/"review-sources"/path
        dest.parent.mkdir(parents=True, exist_ok=True)
        with dest.open("xb") as f:
            f.write(raw)
        inventory.append({"path":path,"blob":files[path]["blob"],"sha256":sha(raw),
            "bytes":len(raw),"earlier_file_comparison":path in records})
    for w in work.values():
        w.update(relation="unresolved", kernel_observed=w["id"] in rows,
            earlier_file_comparison=w["path"] in records)
    save(out/"declaration-review-worklist.json", sorted(work.values(),key=lambda x:(x["path"],x["line"],x["id"])))
    save(out/"review-source-inventory.json", inventory)
    hold = gate.build_current_kernel_research_synthesis(root=root, observation=obs,
        packet=packet, kernel_receipt=primary, mathematical_review={
            "request":"bridge","target":QUERY,"reviewer":"INCOMPLETE actual source acquisition; no review assertions"},
        recall_receipt=legacy or {}, subject_receipt=subject)
    need(hold["status"] == "HOLD_RESEARCH_RECALL" and not hold["provider_forwarded"]
         and hold["synthesis"] is None, "actual research gate must not admit incomplete review")
    save(out/"actual-incomplete-review-hold.json", hold)
    need(git(root, "rev-parse", "HEAD") == BASE and not git(root, "status","--porcelain","--untracked-files=no"),
         "canonical unchanged")
    r=dict(status="QI_V682_R1_REVIEW_INPUTS_ACQUIRED_HOLD_INCOMPLETE_RECALL", source_head=BASE,source_tree=TREE,
        catalog_digest=CATALOG,packet_digest=PACKET,independent_receipt_digest=MECHANISM,
        fresh_catalog=True, prior_review_files=len(records),prior_review_digests=review_digests,
        source_count=len(inventory),source_inventory_digest=digest(inventory),unique_declaration_count=len(work),
        subject_status=subject["status"],subject_anchor_count=len(subject["anchors"]),
        legacy_hit_file_count=len(legacy["hits"]) if legacy else 0,
        queries=summary, actual_gate_status=hold["status"],provider_forwarded=False,
        lean_executed=False, **AUTH)
    r["receipt_digest"] = digest(r)
    save(out/"recall-acquisition-receipt.json", r)
    print(json.dumps(r,ensure_ascii=False,sort_keys=True),flush=True)
if __name__ == "__main__":
    root,harness,inputs,out = map(lambda p:Path(p).resolve(),sys.argv[1:5])
    out.mkdir(parents=True, exist_ok=True)
    try:
        acquire(root,harness,inputs,out)
    except Exception as exc:
        save(out/"failure.json", dict(status="HOLD",obstruction=repr(exc),**AUTH))
        raise

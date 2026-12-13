#!/usr/bin/env python3
"""Bounded v6.78 zero-weight candidate: actual CodeAI admission, real Lean
MCP, direct Lean, Lake, and public axiom equality.  Certified dependency
bytes are restored only when absent; historical ZIPs are not re-embedded.
This Sandbox does not confer independent certification or merge authority.
"""
import argparse
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import time
import zipfile
from collections import defaultdict
from copy import deepcopy
from pathlib import Path, PurePosixPath

T = Path(os.environ["RUNNER_TEMP"])
HELPERS = T / "qi-v678-fixed-helpers"
sys.path.insert(0, str(HELPERS))
from qi_v657_r4_codeai_sandbox import (
    need, read, save, sha, blob, cmd, run, audit, structured, good,
    module_path, snapshot, digest, write, AX,
)
import qi_v678_mcp_helper as h

BASE = "dac30d758687068bb4b3816d3847077323d26aa1"
TREE = "57741fbcd5075cad151a5a8b3700e6e0305bccf0"
PROPOSAL_PARENT = "75e4a7dd0cd2d4f9e6d5a9a86651ba34ed3ae13e"
FORMAL = "7ec96d0038919bded842144684d2e2a2fb7457b3"
LEAN = "e96df2a7e90a22bdfbea790e46bef4bad4d3eede"
PROTECTED = "3a09839782ea82661ddbf8e13a0fd08e893079b4"
MOD = "KUOS.Architecture.QiC60StrictKuuHigherInvertibilityObstructionV6_78"
SOURCE = Path("formal") / module_path(MOD, ".lean")
PAYLOAD = Path("research/qi/v678-r1/candidate-source.lean")
NS = "KUOS.Architecture.QiC60SharedEdgeV678."
PARENT = "KUOS.Architecture.QiC60StrictKuuContextualObstructionTransportV6_77"
PNS = "KUOS.Architecture.QiC60SharedEdgeV677."
NAMES = ["selectedV678ZeroWeightStep", "selectedV678ZeroWeightEqToHom"]
CANDIDATE_SHA = "63c0516574eac4041196b9f51a1bb5076d5ea20930a13bcc3f8ef3b1789311cd"
INPUTS_SHA = "52e09350dc85fe694c540c52087ac82d594c5be862e83457705d0751e121669a"
PREFIX = "qi-v678-kernel-reobserve/"
h.MOD = MOD
h.SOURCE = SOURCE
h.NS = NS

# New proposals remain outside the canonical formal tree until the actual
# current-scope CodeAI route admits their exact single-file addition.
ADDITIONS = {
    str(PAYLOAD),
    "research/qi/v678-zero-weight-candidate-r1-generation-provenance.json",
    "research/qi/v678-current-research-preflight-r1-publication-audit.json",
    "research/qi/v678-r1/initial-authored-source.lean",
    "research/qi/v678-r1/initial-authored-admission-receipt.json",
    "research/qi/v678-r1/static-correction-r1.json",
    "research/qi/v678-r1/candidate-admission-plan.json",
    "research/qi/v678-r1/corrected-authored-admission-receipt.json",
    "research/qi/v678-r1/corrected-authored-local-admission-audit.json",
    "research/qi/v678-r1/local-codeai-admission-evidence-pack-r1.json",
    "scripts/qi_v678_candidate_admission_r1.py",
    "scripts/qi_v678_candidate_sandbox_r1.py",
    ".github/workflows/qi-v678-candidate-sandbox-r1.yml",
}
FIXED = {
    "kernel": dict(run=49009061817, artifact=16633151716, size=109448344,
                   sha256="5761355588ea5938f1e172e1da40ffa59542e377b2984fb0f6c0af38e3a2d7c6",
                   head="a4af63427d4b11913dd71f6df826585c20a275c6", count=328),
    "v677-independent": dict(run=48997898075, artifact=16627009702, size=3193888,
                   sha256="4c4d4771802b2ec4cd8e9c6aa3c77b9f74d5ae898cb13c9a0fa8192698171ea4",
                   head="c059a9faa95149c573ce9528b1639ddbcc9604fe", count=305),
    "gate": dict(run=49049792262, artifact=16649011058, size=114316,
                   sha256="7331b9061f33c5208185f4dbdff1cb7cce051786b8db1b536a55696484fb1eaa",
                   head="a0c3ee00403f10c9b9e1834cd6ddbfbb116f04bf", count=19),
    "preflight": dict(run=49051155452, artifact=16648534826, size=107893,
                   sha256="6e17dcb8b194a16e8a53233ab219b609bf0ea2e69e9ec02d91dfb7dbea2f13d0",
                   head=PROPOSAL_PARENT, count=28),
}


def api(endpoint, path):
    """GET only; no token or signed URL is written to audit logs."""
    need(not path.exists(), "APPEND_ONLY_API_OUTPUT:" + str(path))
    with path.open("xb") as f:
        subprocess.run(["gh", "api", "repos/itakura-hidetoshi/KuuOS/" + endpoint],
                       stdout=f, check=True, timeout=1200)


def checked_zip(path, expected, label):
    need(path.stat().st_size == expected["size"] and sha(path) == expected["sha256"],
         "ARCHIVE_BYTES:" + label)
    z = zipfile.ZipFile(path)
    names = z.namelist()
    need(len(names) == len(set(names)), "DUPLICATE_ZIP_MEMBER:" + label)
    need(all(not PurePosixPath(n).is_absolute() and ".." not in PurePosixPath(n).parts
             and "\\" not in n for n in names), "UNSAFE_ZIP_MEMBER:" + label)
    need(expected.get("count", len(names)) == len(names) and z.testzip() is None,
         "ARCHIVE_CRC:" + label)
    return z


def retrieve(label, pin, evidence, out):
    need(re.fullmatch(r"[a-z0-9-]+", label), "ARCHIVE_LABEL")
    evidence.mkdir(parents=True, exist_ok=True)
    for suffix, endpoint in [
        ("run.json", f"actions/runs/{pin['run']}"),
        ("artifact.json", f"actions/artifacts/{pin['artifact']}"),
        ("zip", f"actions/artifacts/{pin['artifact']}/zip"),
    ]:
        p = evidence / f"{label}-{suffix}" if suffix != "zip" else evidence / f"{label}.zip"
        if not p.exists():
            api(endpoint, p)
    r = read(evidence / f"{label}-run.json")
    a = read(evidence / f"{label}-artifact.json")
    need(r["id"] == pin["run"] and r["head_sha"] == pin["head"]
         and r["status"] == "completed" and r["conclusion"] == "success", "RUN:" + label)
    need(a["id"] == pin["artifact"] and a["workflow_run"]["id"] == pin["run"]
         and a["workflow_run"]["head_sha"] == pin["head"] and not a["expired"]
         and a["size_in_bytes"] == pin["size"]
         and a["digest"] == "sha256:" + pin["sha256"], "ARTIFACT:" + label)
    archive = evidence / f"{label}.zip"
    with checked_zip(archive, pin, label) as z:
        report = dict(pin, all_crc_verified=True, crc_count=len(z.namelist()),
                      uncompressed_bytes=sum(i.file_size for i in z.infolist()))
    for suffix in ("run.json", "artifact.json"):
        write(out / f"{label}-{suffix}", (evidence / f"{label}-{suffix}").read_bytes())
    save(out / f"{label}-archive-audit.json", report)
    return archive


def inventory(text, root):
    sys.path.insert(0, str(root))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    stripped = without_comments_strings(text)
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",
                       stripped), "FORBIDDEN_SOURCE_TOKEN")
    ds = [dict(kind=m.group(1), name=m.group(2), line=text.count("\n", 0, m.start()) + 1)
          for m in re.finditer(r"(?m)^(abbrev|def|theorem|inductive|structure|instance) ([sS]electedV678\w+)", text)]
    need([d["name"] for d in ds] == NAMES and all(d["kind"] == "theorem" for d in ds),
         "TWO_TARGET_DECLARATIONS")
    need(re.findall(r"(?m)^#print axioms ([sS]electedV678\w+)\s*$", text) == NAMES
         and re.findall(r"(?m)^import (\S+)", text) == [PARENT], "SOURCE_INVENTORY")
    need(re.findall(r"(?m)^namespace (\S+)", stripped) == [NS[:-1]], "EXACT_NAMESPACE")
    need(re.findall(r"(?m)^theorem (\w+)", stripped) == NAMES, "NO_UNAUDITED_THEOREMS")
    return ds


def parent_contract(kernel_archive, parent_archive, root, out):
    """Read the exact independently observed input contract and ancestry.
    The 27 observations retain their original restricted certification scope.
    """
    with zipfile.ZipFile(kernel_archive) as z:
        q = lambda n: json.loads(z.read(PREFIX + n))
        raw_inputs = z.read(PREFIX + "input-bindings.json")
        need(digest(raw_inputs) == INPUTS_SHA, "CERTIFIED_CURRENT_INPUT_DIGEST")
        expected = json.loads(raw_inputs)
        need({k: len(v) for k, v in expected.items()} == dict(local=1024, external=121,
             mathlib_sources=361, mathlib_oleans=530, mathlib_blobs=7, pins=3), "INPUT_COUNTS")
        need(q("input-recovery-differences.json") == [], "CURRENT_RECOVERY_DRIFT")
        receipt = q("kernel-reobservation-receipt.json")
        need(receipt["status"] == "QI_V678_CURRENT_KERNEL_REOBSERVATION_SANDBOX_GREEN"
             and receipt["source_local_direct_count"] == receipt["real_mcp_count"] == 27
             and receipt["historical_packets_unchanged"] is True
             and receipt["full_transitive_proof_dependencies_verified"] is False,
             "CURRENT_KERNEL_SCOPE")
        routes = {}
        recovery_members = [n for n in z.namelist() if n.endswith("dependency-recovery.json")]
        for member in recovery_members:
            r = json.loads(z.read(member))
            need(r["overwrites"] == 0, "PARENT_OVERWRITE_RECEIPT")
            for m, row in r.get("restored", {}).items():
                need(m in expected["local"] and row["sha256"] == expected["local"][m]["olean"],
                     "CERTIFIED_CAPSULE_ROUTE:" + m)
                need(m not in routes or routes[m] == row, "AMBIGUOUS_CAPSULE_ROUTE")
                routes[m] = dict(row)
        need(len(routes) == 59, "HISTORICAL_CAPSULE_ROUTE_COUNT")
        # Each later native leaf is present in its own exact independent archive.
        for v in range(664, 678):
            matches = [m for m in expected["local"] if m.endswith(f"V6_{v - 600}")]
            need(len(matches) == 1, "LEAF_MODULE:" + str(v))
            m = matches[0]
            routes[m] = dict(archive=f"v{v}-independent.zip", member=f"qi-v{v}/import.olean",
                             sha256=expected["local"][m]["olean"])
        need(len(routes) == 73, "COMPLETE_KNOWN_CAPSULE_ROUTES")
        pins = {}
        for label in {r["archive"].split("!")[0].removesuffix(".zip") for r in routes.values()}:
            rm = json.loads(z.read(label + "-run.json"))
            am = json.loads(z.read(label + "-artifact.json"))
            need(rm["status"] == "completed" and rm["conclusion"] == "success"
                 and am["workflow_run"]["id"] == rm["id"]
                 and am["workflow_run"]["head_sha"] == rm["head_sha"]
                 and re.fullmatch(r"sha256:[0-9a-f]{64}", am["digest"]), "CERTIFIED_ARCHIVE_PIN")
            pins[label] = dict(run=rm["id"], artifact=am["id"], size=am["size_in_bytes"],
                               sha256=am["digest"][7:], head=rm["head_sha"])
        ancestry = q("ancestor-recovery/parent-audit.json")
        old_parent = q("v677-parent-certificate.json")
        historical_artifacts = {
            n: json.loads(z.read(n)) for n in z.namelist()
            if n.count("/") == 0 and n.endswith("-artifact.json")
        }
    with zipfile.ZipFile(parent_archive) as z:
        q = lambda n: json.loads(z.read("qi-v677/" + n))
        cert = q("independent.json")
        need(cert == old_parent and cert["status"] == "QI_V677_R2_INDEPENDENT_LEAN_GREEN"
             and cert["independent_ci"] and cert["input_stable"]
             and len(cert["independent_checks"]) == 11 and all(cert["independent_checks"].values())
             and cert["runner"]["distinct"], "PARENT_CERTIFICATE")
        axes = cert["mcp"]["axioms"]
        need(len(axes) == 12 and axes == cert["direct"]["axioms"] == cert["lake"]["axioms"]
             and all(set(v) <= AX for v in axes.values()) and len(cert["mcp"]["theorems"]) == 11,
             "PARENT_AXIOMS")
        raw = z.read("qi-v677/candidate-source.lean")
        parent_source = root / "formal" / module_path(PARENT, ".lean")
        need(parent_source.read_bytes() == raw and digest(raw) == expected["local"][PARENT]["source"]
             and blob(parent_source) == cert["source_blob"], "PARENT_SOURCE")
        need(digest(z.read("qi-v677/import.olean")) == expected["local"][PARENT]["olean"],
             "PARENT_OLEAN")
        inputs = q("inputs-before.json")
        need(inputs == q("inputs-after-mcp.json") == q("inputs-after-direct.json"), "PARENT_INPUT_STABILITY")
        enlarged = deepcopy(inputs)
        enlarged["local"][PARENT] = expected["local"][PARENT]
        need(enlarged == expected, "EXACT_PARENT_TO_CURRENT_INPUTS")
        pa = q("parent-audit.json")
        need(pa["results"] == ancestry["results"] and pa["declarations"] == 540
             and sum(len(v["axioms"]) for v in pa["results"].values()) == 540
             and all(v["passed"] for v in pa["results"].values()), "PARENT_540_AXIOMS")
        full = structured(q("mcp-full.json"))
        aa, issues = audit("\n".join(v["message"] for v in full["items"]), PNS, list(axes))
        need(aa == axes and good(issues) and full["success"] and not full["partial"]
             and not full["timed_out"] and full["failed_dependencies"] == []
             and all(v["severity"] not in ("error", "warning") for v in full["items"]), "PARENT_MCP")
    save(out / "certified-input-bindings.json", expected)
    save(out / "certified-capsule-routes.json", routes)
    save(out / "certified-parent-certificate.json", cert)
    save(out / "historical-artifact-provenance.json", historical_artifacts)
    save(out / "historical-observation-scope.json", receipt)
    required_axes = {ns: r["axioms"] for ns, r in ancestry["results"].items()}
    required_axes[PNS] = axes
    need(sum(map(len, required_axes.values())) == 552, "PARENT_BATCH_SIZE")
    return expected, routes, pins, required_axes


def recover_missing(root, out, evidence, expected, routes, pins):
    before, diffs = snapshot(root, expected)
    save(out / "inputs-before-recovery.json", before)
    save(out / "differences-before-recovery.json", diffs)
    need(all(d["group"] == "local" and d["actual"]["source"] == d["expected"]["source"]
             and d["actual"]["olean"] is None for d in diffs), "NONMISSING_INPUT_DRIFT")
    missing = {m for m, r in before["local"].items() if r["olean"] is None}
    need(missing <= set(routes), "UNKNOWN_MISSING_CAPSULE:" + repr(sorted(missing - set(routes))))
    initial = sorted(missing)
    grouped = defaultdict(list)
    for m in sorted(missing):
        grouped[routes[m]["archive"].split("!")[0].removesuffix(".zip")].append(m)
    restored, capsules, opened = {}, {}, {}
    base = root / ".lake/build/lib/lean"
    scratch = evidence / "nested-capsules"
    scratch.mkdir(exist_ok=True)

    def nested(parent_path, parent_origin, member):
        origin = parent_origin + "!" + member
        if origin in opened:
            return opened[origin]
        need(member.endswith(".zip") and "/" not in member and "\\" not in member, "CAPSULE_MEMBER")
        dest = scratch / (hashlib.sha256(origin.encode()).hexdigest() + ".zip")
        with zipfile.ZipFile(parent_path) as z, z.open(member) as source, dest.open("xb") as target:
            shutil.copyfileobj(source, target, length=1024 * 1024)
        # A nested byte stream is cryptographically bound by its parent archive's
        # fixed digest; record its own digest and check every internal CRC too.
        pin = dict(size=dest.stat().st_size, sha256=sha(dest))
        with checked_zip(dest, pin, origin) as z:
            capsules[origin] = dict(pin, crc_count=len(z.namelist()), all_crc_verified=True,
                                    parent=parent_origin, member=member, bound_by_fixed_root_digest=True)
        audit_path = out / "capsule-audits" / (hashlib.sha256(origin.encode()).hexdigest() + ".json")
        audit_path.parent.mkdir(exist_ok=True)
        save(audit_path, dict(origin=origin, **capsules[origin]))
        opened[origin] = dest
        return dest

    for label, modules in sorted(grouped.items()):
        if label == "v677-independent":
            arc = evidence / "v677-independent.zip"
        else:
            arc = retrieve(label, pins[label], evidence, out)
        for m in modules:
            route = routes[m]
            components = route["archive"].split("!")
            current, origin = arc, components[0]
            for member in components[1:]:
                current = nested(current, origin, member)
                origin += "!" + member
            with zipfile.ZipFile(current) as z:
                raw = z.read(route["member"])
            need(digest(raw) == expected["local"][m]["olean"] == route["sha256"], "CAPSULE_BYTES:" + m)
            dest = base / module_path(m)
            need(not dest.exists() and not dest.is_symlink(), "NEVER_OVERWRITE:" + m)
            write(dest, raw)
            need(sha(dest) == route["sha256"], "RESTORED_BYTES:" + m)
            # Flat, hash-bound compiled payloads make later independent recovery
            # possible without recursive evidence ZIPs.
            capsule = out / "dependency-capsule" / module_path(m)
            write(capsule, raw)
            restored[m] = dict(route, bytes=len(raw), source_sha256=expected["local"][m]["source"],
                               output_member=str(capsule.relative_to(out)))
            missing.remove(m)
    after, delta = snapshot(root, expected)
    save(out / "capsule-archive-audit.json", capsules)
    save(out / "dependency-recovery.json", dict(initial_absent=initial, restored=restored,
         still_missing=sorted(missing), overwrites=0, rebuilds_invoked=0,
         historical_failures_reexecuted=False, old_evidence_zip_reembedded=False))
    save(out / "inputs-after-recovery.json", after)
    save(out / "differences-after-recovery.json", delta)
    need(not missing and not delta and after == expected, "COMPLETE_EXACT_DEPENDENCY_BYTES")
    return after


def parent_batch(root, out, axes):
    p = out / "parent-all.lean"
    write(p, ("import " + PARENT + "\nset_option warningAsError true\n" +
         "".join("#print axioms " + ns + n + "\n" for ns, rows in axes.items() for n in rows)).encode())
    rc, log, seconds = run(root, ["lake", "env", "lean", str(p)], out / "parent-all.log")
    results = {}
    for ns, expected in axes.items():
        aa, issues = audit(log, ns, list(expected))
        results[ns] = dict(passed=rc == 0 and not h.BAD.search(log) and aa == expected and good(issues),
                           axioms=aa, issues=issues)
    result = dict(declarations=552, processes=1, seconds=seconds, results=results,
                  passed=all(r["passed"] for r in results.values()))
    save(out / "parent-audit.json", result)
    need(result["passed"], "FRESH_PARENT_AXIOM_BATCH")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", type=Path, required=True)
    ap.add_argument("--proposal", type=Path, required=True)
    ap.add_argument("--inputs", type=Path, required=True)
    ap.add_argument("--out", type=Path, required=True)
    a = ap.parse_args()
    root, proposal, evidence, out = [p.resolve() for p in (a.root, a.proposal, a.inputs, a.out)]
    out.mkdir(parents=True, exist_ok=False)
    receipt = dict(status="HOLD", base=BASE, base_tree=TREE,
                   run=int(os.environ["GITHUB_RUN_ID"]), independent_ci=False,
                   proof_authority=False, novelty_certified=False, merge_authority=False,
                   full_transitive_proof_dependencies_verified=False,
                   research_admission_granted=False, sandbox_source_materialized=False)
    try:
        head = cmd(proposal, "git", "rev-parse", "HEAD")
        receipt.update(head=head, tree=cmd(proposal, "git", "rev-parse", "HEAD^{tree}"))
        need(head == os.environ["GITHUB_SHA"] and cmd(proposal, "git", "rev-parse", "HEAD~1") == PROPOSAL_PARENT,
             "PROPOSAL_HEAD_PARENT")
        need(set(cmd(proposal, "git", "diff", "--name-status", PROPOSAL_PARENT, head).splitlines())
             == {"A\t" + p for p in ADDITIONS}, "APPEND_ONLY_PROPOSAL_SCOPE")
        need(cmd(root, "git", "rev-parse", "HEAD") == BASE and cmd(root, "git", "rev-parse", "HEAD^{tree}") == TREE
             and cmd(root, "git", "rev-parse", "HEAD:formal") == FORMAL
             and cmd(root, "git", "rev-parse", "HEAD:lean") == LEAN,
             "EXACT_CANONICAL_SOURCE")
        need(not cmd(root, "git", "status", "--porcelain", "--untracked-files=no"), "CLEAN_CANONICAL")
        need(read(evidence / "main-ref.json")["object"]["sha"] == BASE, "CURRENT_MAIN")
        pr = read(evidence / "protected-pr.json")
        need(pr["state"] == "open" and pr["draft"] is True and pr["head"]["sha"] == PROTECTED,
             "PROTECTED_PR")
        for p in ("main-ref.json", "protected-pr.json", "current-run.json", "current-jobs.json"):
            write(out / p, (evidence / p).read_bytes())
        current_run = read(evidence / "current-run.json")
        jobs = read(evidence / "current-jobs.json")
        need(current_run["id"] == receipt["run"] and current_run["head_sha"] == head
             and current_run["run_attempt"] == int(os.environ["GITHUB_RUN_ATTEMPT"])
             and jobs["total_count"] == len(jobs["jobs"]) == 1, "CURRENT_RUN_IDENTITY")
        job = jobs["jobs"][0]
        need(job["run_id"] == receipt["run"] and job["head_sha"] == head
             and job["run_attempt"] == int(os.environ["GITHUB_RUN_ATTEMPT"])
             and isinstance(job["runner_id"], int) and job["runner_id"] > 0, "CURRENT_RUNNER_IDENTITY")
        receipt["runner"] = dict(run=receipt["run"], attempt=int(os.environ["GITHUB_RUN_ATTEMPT"]),
                                 job=job["id"], runner=job["runner_id"], name=job["runner_name"])
        need(blob(HELPERS / "qi_v657_r4_codeai_sandbox.py") == "7263ad0af7e5143feb5c15518a8086d27648c65e"
             and blob(HELPERS / "original-v663.py") == "5f66e7d39ef9495dfe9566c6ebd8f3149a985f1b",
             "FIXED_HELPER_BLOBS")
        expected_helper = (HELPERS / "original-v663.py").read_text().replace("V663", "V678").replace("v663", "v678")
        need((HELPERS / "qi_v678_mcp_helper.py").read_text() == expected_helper, "EXACT_MCP_HELPER_ADAPTATION")
        raw = (proposal / PAYLOAD).read_bytes()
        need(digest(raw) == CANDIDATE_SHA, "EXACT_AUTHORED_SOURCE")
        ds = inventory(raw.decode(), root)
        need(not (root / SOURCE).exists() and not (root / ".lake/build/lib/lean" / module_path(MOD)).exists(),
             "FRESH_TARGET_ABSENT")
        write(out / "authored-proposal.lean", raw)
        save(out / "inventory.json", ds)
        archives = {label: retrieve(label, pin, evidence, out) for label, pin in FIXED.items()}
        expected, routes, pins, axes = parent_contract(archives["kernel"], archives["v677-independent"], root, out)
        current = recover_missing(root, out, evidence, expected, routes, pins)
        parent_batch(root, out, axes)
        save(out / "inputs-before.json", current)
        metadata = {}
        for label in ("gate", "preflight"):
            jobs_path = evidence / f"{label}-jobs.json"
            if not jobs_path.exists():
                api(f"actions/runs/{FIXED[label]['run']}/attempts/1/jobs?per_page=100", jobs_path)
            metadata[label] = dict(run=read(evidence / f"{label}-run.json"),
                artifact=read(evidence / f"{label}-artifact.json"), jobs=read(jobs_path))
            write(out / f"{label}-jobs.json", jobs_path.read_bytes())
        metadata["observation"] = read(evidence / "observation.json")
        api("git/ref/heads/main", out / "main-before-admission.json")
        api("pulls/1558", out / "protected-before-admission.json")
        latest_pr = read(out / "protected-before-admission.json")
        need(read(out / "main-before-admission.json")["object"]["sha"] == BASE
             and latest_pr["state"] == "open" and latest_pr["draft"] is True
             and latest_pr["head"]["sha"] == PROTECTED, "LIVE_SCOPE_BEFORE_ADMISSION")
        sys.path.insert(0, str(proposal / "scripts"))
        from qi_v678_candidate_admission_r1 import admit
        admitted = admit(root=root, proposal=proposal, candidate=raw, out=out / "codeai",
                         gate_zip=archives["gate"], preflight_zip=archives["preflight"], metadata=metadata)
        need(admitted["admitted_content"] == raw and admitted["source_sha256"] == digest(raw)
             and admitted["declaration_short_names"] == NAMES, "ACTUAL_CODEAI_EXACT_ADMISSION")
        need(not (root / SOURCE).exists(), "NO_PREMATURE_CANDIDATE_MUTATION")
        write(out / "candidate-source.lean", raw)
        write(root / SOURCE, raw)
        receipt.update(research_admission_granted=True, sandbox_source_materialized=True,
                       source_sha256=digest(raw), source_blob=blob(root / SOURCE),
                       declarations=2, theorems=2, codeai_admitted=True,
                       codeai_receipt=admitted["receipt_path"],
                       candidate_origin="authored_after_actual_prior_review_through_current_research_gate")
        mp = h.evaluate_mcp(root, ds, raw.decode(), out)
        receipt["mcp"] = mp
        mid, md = snapshot(root, current)
        save(out / "inputs-after-mcp.json", mid)
        save(out / "after-mcp-differences.json", md)
        need(mp["passed"] and not md and mid == current and (root / SOURCE).read_bytes() == raw,
             "FULL_SOURCE_REAL_MCP")
        need(all(set(v) <= AX for v in mp["axioms"].values()), "STANDARD_AXIOMS_ONLY")
        dst = out / "candidate.olean"
        rc, log, seconds = run(root, ["lake", "env", "lean", "-o", str(dst), str(SOURCE)], out / "direct.log")
        aa, issues = audit(log, NS, NAMES)
        direct = dict(passed=rc == 0 and aa == mp["axioms"] and good(issues) and not h.BAD.search(log)
                      and dst.is_file(), axioms=aa, issues=issues, seconds=seconds, exit_code=rc,
                      olean_sha256=sha(dst) if dst.is_file() else None)
        save(out / "direct.json", direct)
        receipt["direct"] = direct
        need(direct["passed"], "DIRECT_LEAN")
        rc, log, seconds = run(root, ["lake", "build", "+" + MOD], out / "lake-build.log")
        pf = out / "import-audit.lean"
        write(pf, ("import " + MOD + "\nset_option warningAsError true\n" +
                   "".join("#print axioms " + NS + n + "\n" for n in NAMES)).encode())
        ir, il, ss = run(root, ["lake", "env", "lean", str(pf)], out / "lake-import.log")
        aa, issues = audit(il, NS, NAMES)
        built = re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)", log)
        inherited = sorted(set(built) & set(current["local"]))
        ole = root / ".lake/build/lib/lean" / module_path(MOD)
        la = dict(passed=rc == 0 and ir == 0 and aa == mp["axioms"] and good(issues)
                  and not h.BAD.search(log + "\n" + il) and ole.is_file() and MOD in built and not inherited,
                  axioms=aa, issues=issues, seconds=seconds + ss, build_exit=rc, import_exit=ir,
                  inherited_rebuilds=inherited, olean_sha256=sha(ole) if ole.is_file() else None)
        save(out / "lake.json", la)
        receipt["lake"] = la
        if ole.is_file():
            write(out / "import.olean", ole.read_bytes())
        need(la["passed"], "LAKE_AND_IMPORT")
        individual = h.evaluate_import_mcp(root, ds, out, mp, ole, raw)
        receipt["mcp_import"] = individual
        mp["theorems"] = individual["theorems"]
        mp["passed"] = individual["passed"] and set(mp["theorems"]) == set(NAMES)
        save(out / "mcp.json", mp)
        final, fd = snapshot(root, current)
        save(out / "inputs-after-direct.json", final)
        save(out / "after-direct-differences.json", fd)
        receipt["input_stable"] = not fd and final == current and (root / SOURCE).read_bytes() == raw
        need(receipt["input_stable"] and mp["passed"], "FINAL_INPUT_AND_INDIVIDUAL_MCP")
        need(not cmd(root, "git", "status", "--porcelain", "--untracked-files=no"),
             "CANONICAL_TRACKED_SOURCE_UNCHANGED")
        receipt["status"] = "QI_V678_ZERO_WEIGHT_R1_SANDBOX_GREEN"
    except Exception as exc:
        receipt["obstruction"] = repr(exc)
        print("QI_V678_CANDIDATE_HOLD", repr(exc), flush=True)
    finally:
        save(out / "sandbox.json", receipt)
        print(json.dumps(receipt, sort_keys=True, ensure_ascii=False), flush=True)
    return 0 if receipt["status"] == "QI_V678_ZERO_WEIGHT_R1_SANDBOX_GREEN" else 2


if __name__ == "__main__":
    sys.exit(main())

"""Read-only audit of downloaded v6.76 R6 proof evidence; never executes Lean or archive code."""
from __future__ import annotations
import collections
import hashlib
import io
import json
import pathlib
import re
import subprocess
import tempfile
from datetime import datetime, timezone

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = pathlib.Path(__file__).resolve().parent
ARCHIVE = ROOT / "qi-v676-r6-independent-16612471927.zip"
SOURCE = "formal/KUOS/Architecture/QiC60StrictKuuHigherBifunctorObstructionV6_76.lean"
NS = "KUOS.Architecture.QiC60SharedEdgeV676."
ALLOW = {"propext", "Classical.choice", "Quot.sound"}
SOURCE_SHA = "62efe56a05825fd33914d7f2c57be058ee58f993fb204fcc4b077bffd0789a2d"
SOURCE_BLOB = "972d8fb9dce5e53b85ab293ad2bfef8a5e0318cc"
PATCH_SHA = "cc12afcd0f710d07a1ca925add94f3bf4d4b2c30fb1e8f6db336ce7e1ca0289a"
IND_SHA = "8b2cd53f22cff364539d888ae588be5700cb6ab948fd4513fe03b1505e99884f"
SB_SHA = "e7b1b07ba215152654f9641cf92f541a9a560347a06ba78a0b767e0711e9876b"
OLEANS = {
    "candidate.olean": "5eb56b161520fcf1cad9a331a4241768493dc38d38a142e73fa44bd447bbec85",
    "import.olean": "170a3a646605cec8573a9c63faa533577c229e0117854a439dc98ac59cf921b3",
}
AXIOMS = re.compile(r"'([^']+)' (?:depends on axioms:\s*\[([^\]]*)\]|does not depend on any axioms)", re.S)
BAD = re.compile(r"\b(?:sorryAx|sorry|admit|native_decide)\b|\berror:|\bwarning:", re.I)
REPORT = {"schema": "qi_v676_r6_downloaded_bytes_audit_v1", "status": "HOLD", "checks": [], "limitations": ["This is a fresh byte-and-evidence audit of archived executions, not a fresh Lean execution.", "Historical R1-R5 full ZIP archives are not contained in R6; their saved replay receipts, available raw evidence, and source histories are checked here."]}

def digest(raw):
    return hashlib.sha256(raw).hexdigest()

def check(ok, name, detail=None):
    REPORT["checks"].append({"name": name, "passed": bool(ok), "detail": detail})
    if not ok:
        raise AssertionError(name)

def j(z, path):
    return json.loads(z.read(path))

def q(z, path):
    return j(z, "qi-v676/" + path)

def structured(raw, name):
    check(raw.get("jsonrpc") == "2.0" and "error" not in raw, name + ":rpc")
    result = raw["result"]
    check(result.get("isError") is False, name + ":not_error")
    texts = [json.loads(v["text"]) for v in result["content"] if v.get("type") == "text"]
    check(len(texts) == 1, name + ":one_text")
    sc = result["structuredContent"]
    if set(sc) == {"result"}:
        sc = sc["result"]
    check(sc == texts[0], name + ":text_structured_equal")
    return sc

def parse_axioms(text, label, allow_duplicates=False):
    result = {}
    for name, body in AXIOMS.findall(text):
        axes = sorted(v.strip() for v in body.split(",") if v.strip())
        if name in result:
            check(allow_duplicates and result[name] == axes, label + ":duplicate:" + name)
        result[name] = axes
    return result

def archive_audit(z, label, expected_count):
    infos = z.infolist()
    names = [v.filename for v in infos]
    check(len(names) == len(set(names)) == expected_count, label + ":unique_entries", len(names))
    check(all(not pathlib.PurePosixPath(n).is_absolute() and ".." not in pathlib.PurePosixPath(n).parts and not (i.external_attr >> 16) & 0o170000 == 0o120000 for n, i in zip(names, infos)), label + ":safe_paths")
    check(z.testzip() is None, label + ":all_crc", len(names))
    members = {}
    for n in names:
        with z.open(n) as f:
            members[n] = hashlib.file_digest(f, "sha256").hexdigest()
    (OUT / (label + "-member-sha256.json")).write_text(json.dumps(members, indent=2, sort_keys=True) + "\n")
    return members

def proof_audit(z, label, raw, inventory):
    names = [v["name"] for v in inventory]
    theorems = [v["name"] for v in inventory if v["kind"] == "theorem"]
    check(z.read("qi-v676/candidate-source.lean") == raw, label + ":source_bytes")
    check(q(z, "inventory.json") == inventory, label + ":inventory")
    full = structured(q(z, "mcp-full.json"), label + ":mcp_full")
    check(full["success"] and not full["partial"] and not full["timed_out"] and full["failed_dependencies"] == [], label + ":mcp_complete")
    check(all(v["severity"] == "info" for v in full["items"]), label + ":mcp_zero_error_warning")
    text = "\n".join(v["message"] for v in full["items"])
    full_axes = parse_axioms(text, label + ":mcp_axes")
    check(set(full_axes) == {NS + n for n in names} and len(full_axes) == 21, label + ":raw_21")
    axes = {n.removeprefix(NS): v for n, v in full_axes.items()}
    check(all(set(v) <= ALLOW for v in axes.values()), label + ":allowed_axioms")
    check(not BAD.search(text), label + ":mcp_no_forbidden")
    mp, direct, lake = (q(z, n) for n in ("mcp.json", "direct.json", "lake.json"))
    check(mp["passed"] and not mp["errors"] and mp["source_lines"] == 446 and mp["axioms"] == axes, label + ":mcp_summary")
    check(direct["passed"] and direct["exit_code"] == 0 and direct["axioms"] == axes and not any(direct["issues"].values()), label + ":direct_summary")
    check(lake["passed"] and lake["build_exit"] == lake["import_exit"] == 0 and not lake["inherited_rebuilds"] and lake["axioms"] == axes and not any(lake["issues"].values()), label + ":lake_summary")
    for name in ("direct.log", "lake-import.log"):
        log = z.read("qi-v676/" + name).decode()
        check(parse_axioms(log, label + ":" + name) == full_axes and not BAD.search(log), label + ":raw_" + name)
    build_log = z.read("qi-v676/lake-build.log").decode()
    check(not re.search(r"\berror:|\bwarning:|\bsorryAx\b", build_log, re.I), label + ":build_clean")
    build_axes = parse_axioms(build_log, label + ":build_axioms", allow_duplicates=True)
    check({n:a for n,a in build_axes.items() if n.startswith(NS)} == full_axes, label + ":build_candidate_axes")
    historical_native = {n:a for n,a in build_axes.items() if any("native_decide" in v for v in a)}
    REPORT.setdefault("historical_dependency_replay_native_axioms", {})[label] = {"declarations":len(historical_native),"all_outside_candidate":all(not n.startswith(NS) for n in historical_native),"names":sorted(historical_native)}
    check("Built KUOS.Architecture.QiC60StrictKuuHigherBifunctorObstructionV6_76" in build_log, label + ":candidate_built")
    imp = q(z, "mcp-import.json")
    check(imp["passed"] and not imp["errors"], label + ":mcp_import_summary")
    imp_diag = structured(q(z, "mcp-import-diagnostics.json"), label + ":import_diagnostics")
    check(imp_diag["success"] and not imp_diag["partial"] and not imp_diag["timed_out"] and not imp_diag["items"] and not imp_diag["failed_dependencies"], label + ":import_diagnostics_clean")
    individual = {}
    for i, name in enumerate(theorems):
        theorem = structured(q(z, f"mcp-theorem-{i:02d}.json"), label + ":theorem:" + name)
        check(not theorem["warnings"] and sorted(theorem["axioms"]) == axes[name], label + ":theorem_axes:" + name)
        individual[name] = sorted(theorem["axioms"])
    check(len(individual) == 16 and individual == mp["theorems"] == imp["theorems"], label + ":individual_16")
    observations = q(z, "source-declaration-observations.json")
    check([v["name"] for v in observations] == names and all(v["print_observed"] and v["state"] == "standard_axioms_observed" and not v["local_diagnostics"] for v in observations), label + ":declaration_observations")
    before, mid, after = (q(z, n) for n in ("inputs-before.json", "inputs-after-mcp.json", "inputs-after-direct.json"))
    check(before == mid == after and not q(z, "after-mcp-differences.json") and not q(z, "after-direct-differences.json"), label + ":stable_inputs")
    check(len(before["local"]) == 1022 and len(before["external"]) == 121, label + ":input_scope")
    parent = q(z, "parent-audit.json")
    expected_parent = {ns + n: axes for ns, res in parent["results"].items() for n, axes in res["axioms"].items()}
    check(parent["declarations"] == len(expected_parent) == 519 and all(res["passed"] and not any(res["issues"].values()) for res in parent["results"].values()), label + ":parent_519")
    check(all(set(v) <= ALLOW for v in expected_parent.values()), label + ":parent_allowed_axioms")
    parent_raw = {}
    parent_logs = [n for n in z.namelist() if n.startswith("qi-v676/") and (n.endswith("/parent-all.log") or n.endswith("/parent-new.log"))]
    for n in parent_logs:
        log = z.read(n).decode()
        check(not BAD.search(log), label + ":parent_log_clean:" + n)
        for name, axes1 in parse_axioms(log, label + ":parent:" + n).items():
            if name in parent_raw:
                check(parent_raw[name] == axes1, label + ":parent_repeated_consistent:" + name)
            parent_raw[name] = axes1
    check(parent_raw == expected_parent, label + ":parent_raw_519", {"logs": len(parent_logs), "declarations": len(parent_raw)})
    for name, sha in OLEANS.items():
        check(digest(z.read("qi-v676/" + name)) == sha, label + ":binary:" + name)
    check(direct["olean_sha256"] == OLEANS["candidate.olean"] and lake["olean_sha256"] == imp["import_olean_sha256"] == OLEANS["import.olean"], label + ":binary_records")
    return {"axioms": mp["axioms"], "theorems": individual, "inputs": before, "parent": parent["results"]}

def main():
    import zipfile
    with ARCHIVE.open("rb") as f:
        observed_sha = hashlib.file_digest(f, "sha256").hexdigest()
    check(ARCHIVE.stat().st_size == 166219457 and observed_sha == IND_SHA, "independent_archive_size_sha")
    raw = (ROOT / pathlib.Path(SOURCE).name).read_bytes()
    check(len(raw) == 22773 and len(raw.decode().splitlines()) == 446 and digest(raw) == SOURCE_SHA, "source_size_lines_sha")
    git_blob = hashlib.sha1(b"blob " + str(len(raw)).encode() + b"\0" + raw).hexdigest()
    check(git_blob == SOURCE_BLOB, "source_git_blob")
    check(not re.search(r"\b(?:sorry|admit|axiom|native_decide)\b", raw.decode()), "source_no_forbidden_tokens")
    check("set_option warningAsError true" in raw.decode() and not re.search(r"set_option\s+(?:linter\.\S+|warningAsError)\s+false", raw.decode()), "source_warnings_enforced")
    inventory = [{"kind": m.group(1), "name": m.group(2), "line": raw.decode()[:m.start()].count("\n") + 1} for m in re.finditer(r"^(theorem|def) (\w+)", raw.decode(), re.M)]
    check(len(inventory) == 21 and sum(v["kind"] == "theorem" for v in inventory) == 16, "source_declaration_count")
    with zipfile.ZipFile(ARCHIVE) as z:
        members = archive_audit(z, "independent", 306)
        sb_bytes = z.read("v676-r6-sandbox.zip")
        check(len(sb_bytes) == 155951813 and digest(sb_bytes) == SB_SHA, "sandbox_archive_size_sha")
        with zipfile.ZipFile(io.BytesIO(sb_bytes)) as sb:
            sb_members = archive_audit(sb, "sandbox", 311)
            saved = q(z, "sandbox-archive-audit.json")
            check(saved["archive_sha256"] == SB_SHA and saved["artifact"] == 16610249330 and saved["crc_count"] == 311 and saved["patch_replayed"] and saved["member_sha256"] == sb_members, "sandbox_all_member_hashes")
            fixed = q(z, "sandbox-fixed-members.json")
            check(fixed["expected"] == fixed["observed"] == {n: sb_members["qi-v676/" + n] for n in fixed["expected"]}, "sandbox_fixed_members")
            sbcert, cert = q(sb, "sandbox.json"), q(z, "independent.json")
            for c, prefix, head, tree, run, state in (
                (sbcert, "sandbox", "0ee2cfeec86231a1710180b56ff766d3e3320a41", "e1d49952f6c564bc06fb12c4643358c353067abe", 48956991380, "QI_V676_R6_SANDBOX_GREEN"),
                (cert, "independent", "d1ad03ffef980b16b53a4b069935fa00056e2952", "2656c574c91e61a5a9c4e29a73f78ed900c87ea9", 48962531673, "QI_V676_R6_INDEPENDENT_LEAN_GREEN"),
            ):
                check(c["head"] == head and c["tree"] == tree and c["run"] == run and c["status"] == state, prefix + ":receipt_binding")
                check(c["base"] == "cf3b8520b860678f4c0a6f7692124e187ffb11cf" and c["base_tree"] == "fbf0606f6fa1137ca9f7791b2dbe0507b3feb30f" and c["source_sha256"] == SOURCE_SHA and c["source_blob"] == SOURCE_BLOB, prefix + ":receipt_source_base")
                check(c["declarations"] == 21 and c["theorems"] == 16 and c["input_stable"] and not c["merge_authority"], prefix + ":receipt_scope")
                for n in ("mcp", "direct", "lake", "mcp_import"):
                    check(c[n] == q(sb if prefix == "sandbox" else z, n.replace("_", "-") + ".json"), prefix + ":receipt_detail:" + n)
            check(q(z, "historical-sandbox.json") == sbcert, "saved_sandbox_receipt_exact")
            observed_sb = proof_audit(sb, "sandbox", raw, inventory)
            observed_ind = proof_audit(z, "independent", raw, inventory)
            check(observed_sb == observed_ind, "sandbox_independent_all_axioms_inputs_equal")
            check(cert["independent_ci"] and not cert["candidate_regenerated"] and not cert["codeai_reexecuted"], "independent_no_regeneration")
            checks = q(z, "independent-checks.json")
            check(checks == cert["independent_checks"] and len(checks) == 10 and all(checks.values()), "independent_conditions_10")
            binding = q(z, "runner-binding.json")
            sj = [v for v in j(z, "v676-r6-sandbox-jobs.json")["jobs"] if v["id"] == 150577204634]
            ij = [v for v in j(z, "v676-current-jobs.json")["jobs"] if v["id"] == 150594807791]
            check(len(sj) == len(ij) == 1, "runner_job_exact")
            sj, ij = sj[0], ij[0]
            check(sj["runner_id"] == 1000449169 and ij["runner_id"] == 1000449174 and sj["runner_id"] != ij["runner_id"], "distinct_runner_ids")
            check(sj["head_sha"] == sbcert["head"] and ij["head_sha"] == cert["head"] and sj["run_id"] == sbcert["run"] and ij["run_id"] == cert["run"], "runner_head_run_binding")
            check(binding == cert["runner"] and binding["sandbox_runner"] == sj["runner_id"] and binding["independent_runner"] == ij["runner_id"] and binding["distinct"], "runner_receipt_binding")
            patch = sb.read("qi-v676/codeai/native-five-bifunctor-and-obstruction/candidate.diff")
            check(digest(patch) == PATCH_SHA and patch == z.read("qi-v676/sandbox-exact-patch-replay/candidate.diff"), "patch_same_bytes")
            with tempfile.TemporaryDirectory(prefix="v676-fresh-patch-replay-", dir=OUT) as td:
                td = pathlib.Path(td)
                pp = td / "candidate.diff"
                pp.write_bytes(patch)
                subprocess.run(["git", "init", "-q"], cwd=td, check=True)
                stat = subprocess.check_output(["git", "apply", "--numstat", str(pp)], cwd=td, text=True)
                check(stat.strip() == "446\t0\t" + SOURCE, "patch_only_446_line_addition", stat.strip())
                subprocess.run(["git", "apply", "--check", str(pp)], cwd=td, check=True)
                subprocess.run(["git", "apply", str(pp)], cwd=td, check=True)
                check((td / SOURCE).read_bytes() == raw, "patch_fresh_replay_source_equal")
            check(sb.read("qi-v676/authored-proposal.lean") == raw == sb.read("qi-v676/codeai/native-five-bifunctor-and-obstruction/candidate-source.lean") == sb.read("qi-v676/codeai/isolated-native-five-bifunctor-and-obstruction/" + SOURCE) == z.read("qi-v676/sandbox-exact-patch-replay/" + SOURCE), "all_candidate_representations_equal")
            paths = {1:"v676-failure-replay/r1-failure-replay.json", 2:"v676-r2-failure-replay/r2-failure-replay.json", 3:"v676-r3-failure-replay/r3-failure-replay.json", 4:"v676-r4-failure-replay/r4-failure-replay.json", 5:"v676-r5-failure-replay/r5-failure-replay.json"}
            clean_counts = {}
            for i, path in paths.items():
                fr = q(z, path)
                check(fr == q(sb, path) == sbcert[f"r{i}_failure_replay"], "r" + str(i) + ":exact_saved_replay")
                axes = fr.get("clean_axioms", {})
                clean_counts[str(i)] = len(axes)
                check(all(observed_ind["axioms"][n] == a for n, a in axes.items()), "r" + str(i) + ":axioms_retained")
                if i in (1, 3, 4, 5):
                    check(fr["patch_replayed"] and fr["statement_retention"], "r" + str(i) + ":retention_replay")
                if i in (4, 5):
                    check(axes == observed_ind["axioms"], "r" + str(i) + ":all_21_axioms")
                    hist = f"qi-v676/v676-r{i}-failure-replay/"
                    hist_full = structured(j(z, hist + f"r{i}-mcp-full.json"), "r" + str(i) + ":raw_full")
                    ha = parse_axioms("\n".join(v["message"] for v in hist_full["items"]), "r" + str(i) + ":raw_axes")
                    check(ha == {NS+n:a for n,a in axes.items()}, "r" + str(i) + ":raw_mcp_axes_equal")
                    hl = z.read(hist + f"r{i}-direct.log").decode()
                    check(parse_axioms(hl, "r" + str(i) + ":direct") == ha, "r" + str(i) + ":raw_direct_axes_equal")
                    check(len(re.findall(r":\d+:\d+: error:", hl)) == fr["linter_errors"] == (14 if i == 4 else 8), "r" + str(i) + ":saved_linter_count")
            r2 = q(z, paths[2])
            check(r2["old_obstruction_reproduced"] and r2["actual"] == r2["corrected_expected"] and r2["actual"] != r2["old_expected"] and len(r2["actual"]) == 64 and len(r2["old_expected"]) != 64, "r2_digest_obstruction")
            check(clean_counts == {"1": 4, "2": 0, "3": 5, "4": 21, "5": 21} and cert["historical_replays"] == {str(i):True for i in range(1,6)}, "r1_r5_progression")
            REPORT.update(status="PASS", independent_archive={"artifact":16612471927,"bytes":166219457,"sha256":IND_SHA,"crc_entries":306}, sandbox_archive={"artifact":16610249330,"bytes":155951813,"sha256":SB_SHA,"crc_entries":311}, source={"path":SOURCE,"bytes":len(raw),"lines":446,"blob":SOURCE_BLOB,"sha256":SOURCE_SHA}, declarations=21,theorems=16,parent_declarations=519,independent_conditions=10,runner=binding,oleans=OLEANS,errors=0,warnings=0,sorryAx=0,patch_sha256=PATCH_SHA,patch_replayed=True,historical_clean_counts=clean_counts,all_axioms=observed_ind["axioms"],run=48962531673,head=cert["head"])

if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    try:
        main()
    except Exception as exc:
        REPORT["obstruction"] = repr(exc)
        raise
    finally:
        REPORT["completed_at_utc"] = datetime.now(timezone.utc).isoformat()
        REPORT["script_sha256"] = digest(pathlib.Path(__file__).read_bytes())
        path = OUT / "audit-result.json"
        path.write_text(json.dumps(REPORT, indent=2, ensure_ascii=False, sort_keys=True) + "\n")
        print(json.dumps({k:v for k,v in REPORT.items() if k not in ("checks","all_axioms")}, ensure_ascii=False, sort_keys=True))
        print(json.dumps({"checks":len(REPORT["checks"]),"failed":[v for v in REPORT["checks"] if not v["passed"]],"report_path":str(path),"report_sha256":digest(path.read_bytes())}))

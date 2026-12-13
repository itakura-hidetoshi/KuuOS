"""R33 R2: evidence-only repair. Copyright Hidetoshi Itakura / 板倉英俊.
Apache-2.0. No execution, performance, adoption or authority certification.
"""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time
import zipfile

R1 = "9515af9c87439ed3592e7013bfe08b9967b2632e"
SAVED = "5616a0ac70ad309b755a4e10f091588f0a00edde"
SAVED_TREE = "53cafddf3a8407b9936eb7d926565d2668dc1b40"
OLD_DIR = "research/minimal_core/evidence/integration/central-core-native-r66-r17-r33-historical-signed-json-demand-49116037750-1"
OLD_TREE = "35e74910b5f20705237cb457978e3f3ed8b531a9"
OLD_DIGEST = "bd392d5b462c3785034d7867acd09c81242f105a9faae5a84b82f717b1dcdc35"
OLD_RECEIPT = "07e192d894987311e8c89cf6156a61538aff6046"
OLD_RESULT = "bd83ef9e3acfad44a2497237039fbaa5aa7f66be"
OLD_ARTIFACT = 16676998009
OLD_RUN = 49116037750
OLD_JOB = 151086404965
ROOT = "78697db8eae1471c7291e5d3c8d204175c529a73"
TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
DELAYS = (2, 4, 8, 16, 30)
FLAGS = dict(authority=False, execution_permission=False, production_activation=False,
             adoption=False, performance_certified=False, independent_runner_certified=False,
             native_whole_cycle_executed=False, current_main_certified=False)

def need(ok, why):
    if not ok:
        raise ValueError("R33R2:" + why)

def sha(data):
    return hashlib.sha256(data).hexdigest()

def oid(kind, data):
    return hashlib.sha1(kind.encode() + b" " + str(len(data)).encode() + b"\0" + data).hexdigest()

def put(path, value):
    with Path(path).open("x", encoding="utf-8") as f:
        json.dump(value, f, sort_keys=True, indent=2, allow_nan=False)
        f.write("\n")
        f.flush()
        os.fsync(f.fileno())

def git(repo, *args):
    return subprocess.check_output(["git", "-C", str(repo), *args])

def rev(repo, ref):
    return git(repo, "rev-parse", ref).decode().strip()

def download(url, out, report, attempt, sleeper=time.sleep):
    out, report = Path(out), Path(report)
    part = out.with_name(out.name + ".part")
    need(not out.exists() and not part.exists(), "fresh_download_destination")
    rows = []
    success = False
    try:
        for i in range(len(DELAYS) + 1):
            rc, code = attempt(url, part)
            rows.append(dict(attempt=i + 1, curl_exit=rc, http_status=code))
            if rc == 0 and code == "200":
                need(part.is_file() and part.stat().st_size > 0, "empty_download")
                os.replace(part, out)
                success = True
                return
            part.unlink(missing_ok=True)
            if rc != 22 or code != "404" or i == len(DELAYS):
                raise ValueError("R33R2:artifact_http_" + code + "_exit_" + str(rc))
            sleeper(DELAYS[i])
    finally:
        part.unlink(missing_ok=True)
        put(report, dict(success=success, attempts=rows, retry_only_http_404=True,
                         max_attempts=len(DELAYS)+1, delays_seconds=list(DELAYS)))

def real_attempt(url, part):
    p = subprocess.run(
        ["curl", "--fail", "--silent", "--show-error", "--location",
         "--connect-timeout", "10", "--max-time", "90",
         "-H", "Authorization: Bearer " + os.environ["GH_TOKEN"],
         "-H", "Accept: application/vnd.github+json",
         "--output", str(part), "--write-out", "%{http_code}", url],
        capture_output=True, check=False)
    code = p.stdout.decode("ascii", errors="replace").strip()
    return p.returncode, code if code.isdigit() and len(code) == 3 else "unknown"

def selftest(out):
    results = {}
    cases = (
        ("404_then_200", [(22,"404"),(22,"404"),(0,"200")], True, 3, [2,4]),
        ("403_fail_closed", [(22,"403"),(0,"200")], False, 1, []),
        ("200_transport_failure", [(18,"200"),(0,"200")], False, 1, []),
        ("404_exhausted", [(22,"404")]*6, False, 6, list(DELAYS)),
    )
    with tempfile.TemporaryDirectory() as tmp:
        for name, sequence, expected, count, waits in cases:
            path = Path(tmp)/name
            report = path.with_suffix(".json")
            cursor = iter(sequence)
            sleeps = []
            def fake(_url, part):
                rc, code = next(cursor)
                part.write_bytes(b"exact-fixture" if rc == 0 else b"incomplete")
                return rc, code
            try:
                download("fixture", path, report, fake, sleeps.append)
                got = True
            except ValueError:
                got = False
            data = json.loads(report.read_bytes())
            need(got == expected and data["success"] == expected
                 and len(data["attempts"]) == count and sleeps == waits
                 and path.exists() == expected and not path.with_name(path.name+".part").exists(),
                 "retry_selftest_" + name)
            if got:
                need(path.read_bytes() == b"exact-fixture", "retry_exact_bytes")
            results[name] = data
    put(out, dict(status="RETRY_SELFTEST_PASS", cases=results, **FLAGS))

def audit_zip(repo, archive, commit, directory, expected_tree, digest):
    archive = Path(archive)
    need(sha(archive.read_bytes()) == digest, "zip_sha256")
    tree = rev(repo, commit + ":" + directory)
    need(tree == expected_tree, "fixed_git_subtree")
    rows = {}
    for row in git(repo, "ls-tree", "-z", tree).split(b"\0"):
        if not row:
            continue
        meta, name = row.split(b"\t", 1)
        mode, kind, blob = meta.decode().split()
        need(kind == "blob" and mode == "100644" and b"/" not in name, "flat_regular_blob_domain")
        name = name.decode("utf-8")
        need(name not in rows, "git_duplicate")
        rows[name] = (mode, blob)
    with zipfile.ZipFile(archive) as z:
        names = z.namelist()
        need(len(names) == len(set(names)) == len(rows) and set(names) == set(rows)
             and z.testzip() is None, "complete_zip_domain_crc")
        raw_tree = b""
        members = {}
        for name in sorted(rows, key=lambda n:n.encode("utf-8")):
            mode, blob = rows[name]
            data = z.read(name)
            need(oid("blob", data) == blob and git(repo,"cat-file","blob",blob) == data,
                 "zip_git_bytes_" + name)
            raw_tree += mode.encode() + b" " + name.encode() + b"\0" + bytes.fromhex(blob)
            members[name] = dict(blob=blob, sha256=sha(data), bytes=len(data))
        need(oid("tree", raw_tree) == tree, "reconstructed_subtree")
        receipt = json.loads(z.read("receipt.json"))
        need(set(receipt["files"]) == set(names)-{"receipt.json"}
             and all(receipt["files"][n] == members[n]["sha256"] for n in receipt["files"]),
             "receipt_full_member_binding")
    return dict(zip_sha256=digest, zip_bytes=archive.stat().st_size, git_commit=commit,
                git_subtree=tree, members=members, exact_member_count=len(rows),
                crc_pass=True, all_git_zip_bytes_equal=True, reconstructed_subtree_equal=True,
                receipt_hash_domain_equal=True)

def prior(repo, archive, run_path, job_path, log_path, out):
    need(rev(repo, SAVED+"^{tree}") == SAVED_TREE and rev(repo,SAVED+"^") == R1
         and rev(repo,ROOT+"^{tree}") == TREE, "fixed_history")
    r = json.loads(Path(run_path).read_bytes())
    j = json.loads(Path(job_path).read_bytes())
    need(r["id"] == OLD_RUN and r["head_sha"] == R1 and r["conclusion"] == "failure"
         and r["status"] == "completed" and r["run_attempt"] == 1, "old_run_failure")
    need(j["id"] == OLD_JOB and j["run_id"] == OLD_RUN and j["head_sha"] == R1
         and j["conclusion"] == "failure", "old_job_failure")
    steps = {s["name"]:s["conclusion"] for s in j["steps"]}
    for name in ("Bind exact append-only candidate and fixed Native execution root",
                 "Reaudit exact R32 failure evidence and all four censored cycles",
                 "Verify repaired R32 post-cycle timer and obtain exact original signed fixtures",
                 "Compare original signed replay and bounded exact JSON demand in both modes",
                 "Reconcile paired diagnostic results and preserve original adoption gates",
                 "Persist R33 evidence or obstruction append-only", "Run actions/upload-artifact@v6"):
        need(steps.get(name) == "success", "old_step_" + name)
    need(steps.get("Independently check uploaded ZIP exact complete member domain") == "failure",
         "old_final_step")
    log = Path(log_path).read_bytes()
    failure = b"curl: (22) The requested URL returned error: 404"
    need(failure in log, "old_log_404")
    q = audit_zip(repo,archive,SAVED,OLD_DIR,OLD_TREE,OLD_DIGEST)
    need(q["zip_bytes"] == 33588 and q["exact_member_count"] == 11
         and q["members"]["receipt.json"]["blob"] == OLD_RECEIPT
         and q["members"]["result.json"]["blob"] == OLD_RESULT, "R1_exact_evidence")
    with zipfile.ZipFile(archive) as z:
        receipt = json.loads(z.read("receipt.json"))
        result = json.loads(z.read("result.json"))
        need(receipt["tested_head"] == R1 and receipt["status"] == "R33_DIAGNOSTIC_COMPLETE"
             and receipt["result"] == result and receipt["runner"] == "GitHub Actions 1000449481",
             "old_receipt")
        keys = {f"{m}-{p}-{o}" for m in ("normal","optimized")
                for p in ("train","heldout") for o in ("observed","reversed")}
        need(set(result["summary"]) == keys and all(v["pass_margin"] is True
             for v in result["summary"].values())
             and result["next_trial_candidate"] == "exact_historical_json_demand"
             and all(result[k] is v for k,v in FLAGS.items()), "old_result_scope")
    put(out, dict(status="R33_R1_EVIDENCE_REAUDIT_PASS", original_run=OLD_RUN,
                  original_job=OLD_JOB, original_artifact=OLD_ARTIFACT,
                  original_ci_conclusion="failure", original_failure_line=failure.decode(),
                  original_log_sha256=sha(log), original_runner=receipt["runner"],
                  old_measurement_conditions=8, old_performance_not_remeasured=True,
                  audit=q, **FLAGS))

def main():
    op, *args = sys.argv[1:]
    if op == "selftest":
        selftest(args[0])
    elif op == "download":
        artifact, out, report = args
        need(artifact.isdecimal(), "artifact_id")
        url = os.environ["GITHUB_API_URL"] + "/repos/" + os.environ["GITHUB_REPOSITORY"] + "/actions/artifacts/" + artifact + "/zip"
        download(url, out, report, real_attempt)
    elif op == "prior":
        prior(*args)
    elif op == "final":
        repo, archive, commit, directory, tree, digest, out = args
        audit = audit_zip(repo, archive, commit, directory, tree, digest.removeprefix("sha256:"))
        put(out, dict(status="R33_R2_UPLOADED_ZIP_PASS", audit=audit, **FLAGS))
    else:
        raise ValueError("R33R2:unknown_operation")

if __name__ == "__main__":
    main()

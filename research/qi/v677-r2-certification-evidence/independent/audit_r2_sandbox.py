"""Root-side byte audit of fixed Qi v6.77 R2 Sandbox; no network or Lean execution."""
import argparse
import hashlib
import importlib.util
import json
import re
import subprocess
import zipfile
from pathlib import Path, PurePosixPath

HEAD = "0e0a61293d6a59fcf877730e9901d8fbc0966a34"
TREE = "780076a59609dac692228ada238407595e15ae0b"
BASE = "0f1bc92f4460aec84d1265eb9a298633069d36a9"
BASE_TREE = "d1f9303f564da69af3b3d9681952a47230fe4779"
RUN, JOB, RUNNER = 48995602163, 150699925331, 1000449239
SRC = "9149553405491f7ace2d1870dd9f001e447eedd01fb32181de54f9aec5edd9d0"
BLOB = "2cdb1c975919eca35df1d7a5cb74a96a6f5d1b45"
PATH = "formal/KUOS/Architecture/QiC60StrictKuuContextualObstructionTransportV6_77.lean"
NS = "KUOS.Architecture.QiC60SharedEdgeV677."
MOD = "KUOS.Architecture.QiC60StrictKuuContextualObstructionTransportV6_77"
LABEL = "native-five-contextual-obstruction-repair-r2"
AX = {"Classical.choice", "Quot.sound", "propext"}
BAD = re.compile(r"(?im)^.*(?:(?:error|warning)(?:\([^)]*\))?:|PANIC at)")


def require(ok, label):
    if not ok:
        raise RuntimeError("R2_BYTE_AUDIT_" + label)


def sha(b):
    return hashlib.sha256(b).hexdigest()


def git_blob(b):
    return hashlib.sha1(b"blob " + str(len(b)).encode() + b"\0" + b).hexdigest()


def save(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("x", encoding="utf-8") as f:
        json.dump(data, f, sort_keys=True, ensure_ascii=False, indent=2)
        f.write("\n")


def write(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("xb") as f:
        f.write(data)


def mcp(raw):
    result = raw["result"]
    require(result["isError"] is False, "MCP_ENVELOPE")
    result_value = result["structuredContent"]
    if set(result_value) == {"result"}:
        result_value = result_value["result"]
    text_values = [json.loads(v["text"]) for v in result["content"] if v["type"] == "text"]
    require(text_values == [result_value], "MCP_DUAL_ENCODING")
    return result_value


def axiom_sets(text):
    pairs = re.findall(r"'([^']+)' (?:does not depend on any axioms|depends on axioms: \[([^\]]*)\])", text)
    names = [x[0] for x in pairs]
    require(len(names) == len(set(names)), "DUPLICATE_AXIOM_OBSERVATION")
    result = {n: sorted(x.strip() for x in s.split(",") if x.strip()) for n, s in pairs}
    require(all(set(v) <= AX for v in result.values()), "FORBIDDEN_AXIOM")
    return result


def normalize_axioms(xs):
    return sorted(x if isinstance(x, str) else x["name"] for x in xs)


def r1_bound_provenance(archive, replay):
    """Add only the two provenance fields re-read from the already pinned ZIP."""
    raw = Path(archive).read_bytes()
    require(sha(raw) == "cffc16b4055084d6c2b800c712eac226537da3b4aec32ce1f2a4a1f746b1002b"
            and len(raw) == 2192876, "R1_PROVENANCE_ARCHIVE")
    with zipfile.ZipFile(archive) as z:
        prefix = "qi-v677/codeai/native-five-contextual-obstruction-transport/"
        cd = json.loads(z.read(prefix + "candidate.json"))
        cr = json.loads(z.read(prefix + "candidate-receipt.json"))
    expected_digest = "403a2cc8fbb4f8224d5129e20a6bfc9ac14ae4f129ee1ffb92a09acc06613d77"
    expected_session = "native-five-contextual-obstruction-transport-session-qi-v677-r1-48983582969"
    require(cd["codeai_candidate_patch_digest"] == cr["candidate_patch_digest"] == expected_digest
            and cd["producer_session_id"] == expected_session, "R1_PROVENANCE_PINS")
    require("candidate_digest" not in replay and "producer_session_id" not in replay,
            "R1_PROVENANCE_NO_OVERWRITE")
    return {**replay, "candidate_digest": cd["codeai_candidate_patch_digest"],
            "producer_session_id": cd["producer_session_id"]}


def audit_parent_raw(z, expected_parent):
    observed = {}
    logs = []
    for name in z.namelist():
        if name.startswith("qi-v677/") and PurePosixPath(name).name in ("parent-new.log", "parent-all.log"):
            text = z.read(name).decode()
            require(not BAD.search(text), "PARENT_RAW_DIAGNOSTIC:" + name)
            vals = axiom_sets(text)
            require(all(k in expected_parent and expected_parent[k] == a for k, a in vals.items()),
                    "PARENT_RAW_AXIOMS:" + name)
            observed.update(vals)
            logs.append(name)
    require(observed == expected_parent, "PARENT_RAW_COVERAGE")
    return observed, logs


def audit_r2(archive, run_meta, artifact_meta, jobs_meta, out, r1_archive, r1_run, r1_artifact):
    archive, out = Path(archive), Path(out)
    require(not out.exists(), "OUTPUT_EXISTS")
    require(run_meta["id"] == RUN and run_meta["head_sha"] == HEAD
            and run_meta["status"] == "completed" and run_meta["conclusion"] == "success"
            and run_meta["run_attempt"] == 1, "RUN_BINDING")
    require(artifact_meta["workflow_run"]["id"] == RUN and artifact_meta["workflow_run"]["head_sha"] == HEAD
            and not artifact_meta["expired"], "ARTIFACT_BINDING")
    data = archive.read_bytes()
    archive_digest = sha(data)
    require(len(data) == artifact_meta["size_in_bytes"]
            and "sha256:" + archive_digest == artifact_meta["digest"], "ARCHIVE_BYTES")
    jobs = [j for j in jobs_meta["jobs"] if j["id"] == JOB]
    require(len(jobs) == 1, "JOB_COUNT")
    job = jobs[0]
    require(job["run_id"] == RUN and job["head_sha"] == HEAD and job["runner_id"] == RUNNER
            and job["status"] == "completed" and job["conclusion"] == "success", "JOB_BINDING")
    out.mkdir(parents=True)
    spec = importlib.util.spec_from_file_location("r1_auditor", Path(__file__).with_name("replay_r1_failure.py"))
    r1mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(r1mod)
    with zipfile.ZipFile(archive) as z:
        ns = z.namelist()
        require(len(ns) == len(set(ns)) and z.testzip() is None, "ZIP_CRC")
        require(all(not PurePosixPath(n).is_absolute() and ".." not in PurePosixPath(n).parts for n in ns), "ZIP_PATHS")
        b = lambda n: z.read("qi-v677/" + n)
        q = lambda n: json.loads(b(n))
        raw = b("candidate-source.lean")
        txt = raw.decode()
        require(len(raw) == 8302 and len(txt.splitlines()) == 177 and sha(raw) == SRC and git_blob(raw) == BLOB, "SOURCE")
        require(raw == b("authored-proposal.lean") == b("codeai/" + LABEL + "/candidate-source.lean")
                == b("codeai/isolated-" + LABEL + "/" + PATH), "SOURCE_COPIES")
        ds = [dict(kind=m.group(1), name=m.group(2), line=txt.count("\n", 0, m.start()) + 1)
              for m in re.finditer(r"(?m)^(def|theorem) (selectedV677\w+)\b", txt)]
        names = [d["name"] for d in ds]
        th = [d["name"] for d in ds if d["kind"] == "theorem"]
        require(len(names) == 12 and len(th) == 11 and ds == q("inventory.json")
                and names == re.findall(r"(?m)^#print axioms (selectedV677\w+)\s*$", txt), "INVENTORY")
        c = q("sandbox.json")
        require(c["status"] == "QI_V677_R2_SANDBOX_GREEN" and c["head"] == HEAD and c["tree"] == TREE
                and c["base"] == BASE and c["base_tree"] == BASE_TREE and c["run"] == RUN
                and c["source_sha256"] == SRC and c["source_blob"] == BLOB
                and c["declarations"] == 12 and c["theorems"] == 11 and c["input_stable"]
                and not c["independent_ci"] and not c["merge_authority"], "CERTIFICATE")
        require(c["candidate_origin"] == "bounded_repair_of_fixed_r1_candidate"
                and c["codeai_provider"] == "bounded_authored_repair_not_live_model"
                and c["selected_candidate"] == LABEL and c["codeai_admitted"]
                and not c["new_mathematical_proposition"] and not c["novelty_claimed"]
                and not c["prior_proof_recall_execution_claimed"], "REPAIR_PROVENANCE")
        mp = q("mcp.json")
        axes = mp["axioms"]
        full = mcp(q("mcp-full.json"))
        require(full["success"] and not full["partial"] and not full["timed_out"]
                and not full["failed_dependencies"] and all(x["severity"] not in ("error", "warning") for x in full["items"]), "MCP_COMPLETE")
        raw_axes = axiom_sets("\n".join(x["message"] for x in full["items"]))
        require(raw_axes == {NS + n: v for n, v in axes.items()} and set(axes) == set(names), "MCP_RAW_AXIOMS")
        source_mp = q("mcp-source.json")
        require(mp == c["mcp"] and mp["passed"] and not mp["errors"] and source_mp["passed"]
                and source_mp["axioms"] == axes and not source_mp["errors"], "MCP_RECEIPTS")
        term = q("source-declaration-observations.json")
        require([x["name"] for x in term] == names and all(x["state"] == "standard_axioms_observed"
                and x["print_observed"] and not x["local_diagnostics"] for x in term), "DECLARATION_OBSERVATIONS")
        im = q("mcp-import.json")
        require(c["mcp_import"] == im and im["passed"] and set(mp["theorems"]) == set(th), "IMPORT_MCP")
        theorem_members = []
        for i, n in enumerate(th):
            path = f"mcp-theorem-{i:02d}.json"
            v = mcp(q(path))
            require(v["warnings"] == [] and normalize_axioms(v["axioms"]) == axes[n]
                    == mp["theorems"][n] == im["theorems"][n], "INDIVIDUAL_THEOREM:" + n)
            theorem_members.append(path)
        for name, key in [("direct.json", "direct"), ("lake.json", "lake")]:
            d = q(name)
            require(c[key] == d and d["passed"] and d["axioms"] == axes
                    and all(not x for x in d["issues"].values()), "DIRECT_LAKE_RECEIPT:" + key)
        require(c["direct"]["exit_code"] == c["lake"]["build_exit"] == c["lake"]["import_exit"] == 0
                and not c["lake"]["inherited_rebuilds"], "DIRECT_LAKE_STATUS")
        for name in ["direct.log", "lake-import.log"]:
            text = b(name).decode()
            require(not BAD.search(text) and axiom_sets(text) == raw_axes, "RAW_LOG:" + name)
        build_log = b("lake-build.log").decode()
        require(not BAD.search(build_log) and MOD in re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)", build_log), "LAKE_BUILD_LOG")
        direct_sha, import_sha = sha(b("candidate.olean")), sha(b("import.olean"))
        require(direct_sha == c["direct"]["olean_sha256"] and import_sha == c["lake"]["olean_sha256"], "OLEANS")
        inputs = q("inputs-before.json")
        require(inputs == q("inputs-after-mcp.json") == q("inputs-after-direct.json")
                and q("after-mcp-differences.json") == q("after-direct-differences.json") == []
                and len(inputs["local"]) == 1023 and len(inputs["external"]) == 121, "INPUT_STABILITY")
        pa = q("parent-audit.json")
        expected_parent = {ns + n: a for ns, d in pa["results"].items() for n, a in d["axioms"].items()}
        require(pa["declarations"] == len(expected_parent) == 540 and all(v["passed"] for v in pa["results"].values())
                and all(set(v) <= AX for v in expected_parent.values()), "PARENT_RECEIPTS")
        parent_raw, parent_logs = audit_parent_raw(z, expected_parent)
        r1 = r1mod.replay_r1_failure(r1_archive, r1_run, r1_artifact, out / "r1-replayed", raw)
        r1 = r1_bound_provenance(r1_archive, r1)
        save(out / "r1-replayed-with-provenance.json", r1)
        stored_r1 = q("r1-failure-replay/audit.json")
        require(r1 == stored_r1 == c["r1_failure_replay"] and all(axes[n] == a for n, a in r1["clean_axioms"].items()), "R1_REPLAY")
        for name, expected_hash in r1["member_sha256"].items():
            require(sha(b("r1-failure-replay/archived/" + name)) == expected_hash, "R1_RAW_PRESERVED:" + name)
        retention = q("repair-scope.json")
        require(retention == c["repair_scope"] and retention["status"] == "EXACT_R1_STATEMENTS_RETAINED"
                and retention["source_sha256"] == SRC and retention["old_source_sha256"] == r1mod.R1_SOURCE_SHA
                and retention["definition_unchanged"] and retention["prelude_retained"]
                and retention["blocked_proof_retained"] and retention["assumptions_unchanged"]
                and not retention["new_mathematical_proposition"] and not retention["novelty_claimed"], "REPAIR_SCOPE")
        patch = b("codeai/" + LABEL + "/candidate.diff")
        patch_sha = sha(patch)
        port = q("codeai/portfolio.json")
        require(port["status"] == "ADMITTED_NOT_CERTIFIED" and len(port["candidates"]) == 1
                and port["candidates"][0]["diff_sha256"] == patch_sha
                and port["candidates"][0]["source_sha256"] == SRC
                and port["candidates"][0]["source_blob"] == BLOB and not port["merge_authority"], "CODEAI_PATCH")
        work = out / "r2-exact-patch-replay"
        work.mkdir()
        pp = out / "r2-candidate.diff"
        write(pp, patch)
        subprocess.run(["git", "init", "-q"], cwd=work, check=True)
        subprocess.run(["git", "apply", "--check", str(pp.resolve())], cwd=work, check=True)
        subprocess.run(["git", "apply", str(pp.resolve())], cwd=work, check=True)
        require((work / PATH).read_bytes() == raw and git_blob((work / PATH).read_bytes()) == BLOB, "PATCH_REPLAY")
        members = {}
        for name in ns:
            with z.open(name) as f:
                members[name] = hashlib.file_digest(f, "sha256").hexdigest()
        fixed = ["sandbox.json", "candidate-source.lean", "authored-proposal.lean", "inventory.json",
                 "mcp-full.json", "mcp-source.json", "mcp.json", "mcp-import.json", "mcp-init.json",
                 "source-declaration-observations.json", "direct.json", "direct.log", "candidate.olean",
                 "lake.json", "lake-build.log", "lake-import.log", "import.olean", "parent-audit.json",
                 "inputs-before.json", "inputs-after-mcp.json", "inputs-after-direct.json",
                 "after-mcp-differences.json", "after-direct-differences.json", "repair-scope.json",
                 "r1-failure-replay/audit.json", "codeai/portfolio.json", "codeai/synthesis-receipt.json",
                 "codeai/" + LABEL + "/candidate.diff"] + theorem_members
        fixed_members = {n: members["qi-v677/" + n] for n in fixed}
        raw_logs = ["mcp-full.json", "mcp-source.json", "mcp.json", "mcp-import.json", "mcp-init.json",
                    "direct.log", "lake-build.log", "lake-import.log"] + theorem_members
        for name in raw_logs:
            write(out / "raw" / name, b(name))
        for name in parent_logs:
            write(out / "raw" / name, z.read(name))
        summary = dict(status="R2_SANDBOX_BYTES_VERIFIED", run=RUN, job=JOB, runner=RUNNER,
                       head=HEAD, tree=TREE, base=BASE, base_tree=BASE_TREE, artifact=artifact_meta["id"],
                       bytes=len(data), archive_sha256=archive_digest, crc_entries=len(ns),
                       source_sha256=SRC, source_blob=BLOB, source_bytes=8302, source_lines=177,
                       declarations=12, theorems=11, parent_declarations=540,
                       raw_parent_declarations=len(parent_raw), parent_raw_log_count=len(parent_logs),
                       direct_olean_sha256=direct_sha, import_olean_sha256=import_sha,
                       corresponding_binaries_audited=True, direct_lake_byte_equality_required=False,
                       exact_axiom_sets=axes, axes_equal_across_mcp_direct_lake=True,
                       errors=0, warnings=0, sorryAx_declarations=0,
                       patch_sha256=patch_sha, patch_replayed=True, r1_failure_replayed=True,
                       r1_clean_axioms_retained=6, r1_statements_retained=12,
                       r1_direct_failures_repaired=5, r1_downstream_failure_repaired=1,
                       inputs_local=1023, inputs_external=121, input_stable=True,
                       actual_lean_mcp_seconds=mp["seconds"], direct_seconds=c["direct"]["seconds"],
                       lake_import_seconds=c["lake"]["seconds"], individual_mcp_seconds=im.get("seconds"),
                       independent_certification=False, merge_authority=False,
                       root_executed_lean=False, root_audit_scope="downloaded immutable evidence bytes")
        save(out / "summary.json", summary)
        save(out / "member-sha256.json", members)
        save(out / "fixed-members.json", fixed_members)
        save(out / "raw-parent-axioms.json", parent_raw)
        save(out / "sandbox-certificate.json", c)
        save(out / "run.json", run_meta)
        save(out / "artifact.json", artifact_meta)
        save(out / "jobs.json", jobs_meta)
        return summary


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    for arg in ["archive", "run_meta", "artifact_meta", "jobs_meta", "out", "r1_archive", "r1_run_meta", "r1_artifact_meta"]:
        p.add_argument(arg, type=Path)
    a = p.parse_args()
    read = lambda x: json.loads(x.read_text())
    result = audit_r2(a.archive, read(a.run_meta), read(a.artifact_meta), read(a.jobs_meta), a.out,
                      a.r1_archive, read(a.r1_run_meta), read(a.r1_artifact_meta))
    print(json.dumps(result, ensure_ascii=False, sort_keys=True))

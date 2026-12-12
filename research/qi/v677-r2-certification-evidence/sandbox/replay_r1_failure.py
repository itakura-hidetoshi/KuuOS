"""Re-observe fixed R1 failure bytes. This never reruns or certifies old Lean."""
import hashlib
import json
import re
import subprocess
import zipfile
from pathlib import Path, PurePosixPath

R1_HEAD = "e74f28407ccc29e15291129056918694af1bf17e"
R1_TREE = "fab748582bca912d2cd8644b4dfe6d88ef3d151c"
R1_BASE = "0f1bc92f4460aec84d1265eb9a298633069d36a9"
R1_BASE_TREE = "d1f9303f564da69af3b3d9681952a47230fe4779"
R1_RUN = 48983582969
R1_ARTIFACT = 16621372067
R1_SIZE = 2192876
R1_SHA = "cffc16b4055084d6c2b800c712eac226537da3b4aec32ce1f2a4a1f746b1002b"
R1_SOURCE_SHA = "2c66b7704b58e62aa0fbd71f56ca62117fa28e8d32f1eb585ee3e71c2b5d4ab7"
R1_SOURCE_BLOB = "733a471f4d1c45e622912424a6f76395301ccead"
R1_PATCH_SHA = "78d85c595eb6fd2bd0ea74e27220d11d48b59e638be0bd34517a294aa8597371"
R1_MCP_SHA = "74efcbb4783c7eef1495170b1e280dc897e31df4fa4474f3dd6c39063f86e449"
R1_PATH = "formal/KUOS/Architecture/QiC60StrictKuuContextualObstructionTransportV6_77.lean"
R1_NS = "KUOS.Architecture.QiC60SharedEdgeV677."
R1_CLEAN = ["selectedV677Weight", "selectedV677WeightId", "selectedV677WeightComp",
            "selectedV677WeightStep", "selectedV677Transport", "selectedV677ContextSeparated"]
R1_DIRECT = ["selectedV677PreWeight", "selectedV677PostWeight", "selectedV677LeftWeight",
             "selectedV677RightWeight", "selectedV677BifunctorWeight"]
R1_BLOCKED = ["selectedV677BifunctorSeparated"]


def _require(ok, label):
    if not ok:
        raise RuntimeError("R1_REPLAY_" + label)


def _sha(raw):
    return hashlib.sha256(raw).hexdigest()


def declaration_headers(text):
    """Exact statement tokens, including every binder and conclusion, in order."""
    found = list(re.finditer(r"(?m)^(def|theorem) (selectedV677\w+)\b", text))
    result = {}
    for i, m in enumerate(found):
        end = found[i + 1].start() if i + 1 < len(found) else len(text)
        block = text[m.start():end]
        _require(":=" in block, "STATEMENT_BODY_SEPARATOR")
        result[m.group(2)] = " ".join(block.split(":=", 1)[0].split())
    return result


def replay_r1_failure(archive, run_meta, artifact_meta, out, new_source=None):
    """Return audited clean axiom sets for comparison with the new MCP result.

    run_meta and artifact_meta are fresh GitHub REST JSON objects. `out` must
    not exist. Optional `new_source` is bytes/string of the repaired candidate.
    All writes are new files below `out`; the historical archive is read-only.
    """
    archive, out = Path(archive), Path(out)
    _require(not out.exists(), "OUTPUT_ALREADY_EXISTS")
    raw_zip = archive.read_bytes()
    _require(len(raw_zip) == R1_SIZE and _sha(raw_zip) == R1_SHA, "ARCHIVE_BYTES")
    _require(run_meta["id"] == R1_RUN and run_meta["head_sha"] == R1_HEAD
             and run_meta["status"] == "completed" and run_meta["conclusion"] == "failure"
             and run_meta["run_attempt"] == 1, "RUN")
    _require(artifact_meta["id"] == R1_ARTIFACT and artifact_meta["size_in_bytes"] == R1_SIZE
             and artifact_meta["digest"] == "sha256:" + R1_SHA and not artifact_meta["expired"]
             and artifact_meta["workflow_run"]["id"] == R1_RUN
             and artifact_meta["workflow_run"]["head_sha"] == R1_HEAD, "ARTIFACT")
    out.mkdir(parents=True)
    with zipfile.ZipFile(archive) as z:
        names = z.namelist()
        _require(len(names) == len(set(names)) == 261 and z.testzip() is None, "CRC")
        _require(all(not PurePosixPath(n).is_absolute() and ".." not in PurePosixPath(n).parts
                     for n in names), "MEMBER_PATH")
        b = lambda n: z.read("qi-v677/" + n)
        q = lambda n: json.loads(b(n))
        source = b("candidate-source.lean")
        _require(len(source) == 7230 and _sha(source) == R1_SOURCE_SHA
                 and hashlib.sha1(b"blob " + str(len(source)).encode() + b"\0" + source).hexdigest()
                 == R1_SOURCE_BLOB, "SOURCE_BYTES")
        for n in ["authored-proposal.lean",
                  "codeai/native-five-contextual-obstruction-transport/candidate-source.lean",
                  "codeai/isolated-native-five-contextual-obstruction-transport/" + R1_PATH]:
            _require(b(n) == source, "SOURCE_COPY:" + n)
        text = source.decode()
        ds = [dict(kind=m.group(1), name=m.group(2), line=text.count("\n", 0, m.start()) + 1)
              for m in re.finditer(r"(?m)^(def|theorem) (selectedV677\w+)\b", text)]
        declared = [v["name"] for v in ds]
        _require(len(text.splitlines()) == 156 and len(ds) == 12
                 and sum(v["kind"] == "theorem" for v in ds) == 11
                 and ds == q("inventory.json")
                 and declared == re.findall(r"(?m)^#print axioms (selectedV677\w+)\s*$", text),
                 "INVENTORY")
        cert = q("sandbox.json")
        _require(cert["status"] == "HOLD" and cert["obstruction"] == "RuntimeError('SOURCE_MCP')"
                 and cert["base"] == R1_BASE and cert["base_tree"] == R1_BASE_TREE
                 and cert["head"] == R1_HEAD and cert["tree"] == R1_TREE and cert["run"] == R1_RUN
                 and cert["source_sha256"] == R1_SOURCE_SHA and cert["source_blob"] == R1_SOURCE_BLOB
                 and cert["declarations"] == 12 and cert["theorems"] == 11
                 and not cert["independent_ci"] and not cert["merge_authority"], "CERTIFICATE")
        _require(_sha(b("mcp-full.json")) == R1_MCP_SHA, "RAW_MCP_BYTES")
        envelope = q("mcp-full.json")
        _require(envelope["jsonrpc"] == "2.0" and not envelope["result"]["isError"], "RAW_MCP_ENVELOPE")
        full = envelope["result"]["structuredContent"]["result"]
        text_blocks = [json.loads(v["text"]) for v in envelope["result"]["content"] if v["type"] == "text"]
        _require(text_blocks == [full], "RAW_MCP_DUAL_ENCODING")
        _require(full["success"] is False and full["partial"] is False
                 and full["timed_out"] is False and full["failed_dependencies"] == []
                 and full["still_elaborating_lines"] is None, "COVERAGE")
        errors = [v for v in full["items"] if v["severity"] == "error"]
        _require(len(errors) == 5 and not any(v["severity"] == "warning" for v in full["items"])
                 and [(v["line"], v["column"]) for v in errors]
                 == [(80, 52), (88, 53), (96, 53), (105, 54), (116, 55)]
                 and all(v["message"].startswith("Tactic `rewrite` failed:") for v in errors), "DIAGNOSTICS")
        axes = {}
        info = [v for v in full["items"] if v["severity"] == "info"]
        _require(len(info) == 12 and len(full["items"]) == 17, "ITEM_COUNT")
        for v in info:
            m = re.fullmatch(r"'" + re.escape(R1_NS) + r"(selectedV677\w+)' depends on axioms: \[([^]]*)\]",
                             v["message"], re.S)
            _require(m is not None and m.group(1) not in axes, "AXIOM_MESSAGE")
            axes[m.group(1)] = sorted(x.strip() for x in m.group(2).split(",") if x.strip())
        _require(list(axes) == declared, "AXIOM_DECLARATION_ORDER")
        clean = {n: axes[n] for n in R1_CLEAN}
        _require(all(v == ["Quot.sound", "propext"] for v in clean.values())
                 and all(axes[n] == ["Classical.choice", "Quot.sound", "propext", "sorryAx"]
                         for n in R1_DIRECT + R1_BLOCKED), "AXIOM_SETS")
        derived = q("mcp-source.json")
        _require(cert["mcp"] == derived and derived["axioms"] == axes
                 and not derived["passed"] and derived["theorems"] == {}
                 and derived["source_lines"] == 156
                 and derived["errors"] == [["full", "MCP_DIAGNOSTICS_OR_AXIOMS"]]
                 and derived["full_coverage"] == {k: full[k] for k in
                     ["failed_dependencies", "partial", "success", "timed_out"]}, "DERIVED_MCP")
        observations = q("source-declaration-observations.json")
        _require([v["name"] for v in observations] == declared, "OBSERVATION_INVENTORY")
        for v in observations:
            n = v["name"]
            expected_state = ("standard_axioms_observed" if n in R1_CLEAN else
                              "diagnostic_observed" if n in R1_DIRECT else "blocked_observed")
            local_errors = [e for e in errors if v["line"] <= e["line"] <= v["end_line"]]
            _require(v["state"] == expected_state and v["print_observed"] and v["individual"] is None
                     and v["local_diagnostics"] == local_errors, "DECLARATION_OBSERVATION:" + n)
        _require(q("mcp-init.json")["result"]["serverInfo"] == {"name": "Lean LSP", "version": "0.30.0"},
                 "MCP_VERSION")
        inputs = q("inputs-before.json")
        _require(inputs == q("inputs-after-mcp.json") and q("after-mcp-differences.json") == []
                 and len(inputs["local"]) == 1023 and len(inputs["external"]) == 121, "STABLE_INPUTS")
        pa = q("parent-audit.json")
        _require(pa["declarations"] == sum(len(v["axioms"]) for v in pa["results"].values()) == 540
                 and all(v["passed"] for v in pa["results"].values()), "PARENT_SUMMARY")
        patch = b("codeai/native-five-contextual-obstruction-transport/candidate.diff")
        _require(len(patch) == 7700 and _sha(patch) == R1_PATCH_SHA, "PATCH_BYTES")
        cr = q("codeai/native-five-contextual-obstruction-transport/candidate-receipt.json")
        cd = q("codeai/native-five-contextual-obstruction-transport/candidate.json")
        _require(cr["patch_artifact_digest"] == cd["patch_artifact_digest"] == R1_PATCH_SHA
                 and cd["changed_paths"] == cd["added_paths"] == [R1_PATH]
                 and cd["modified_paths"] == cd["deleted_paths"] == []
                 and cr["source_commit_sha"] == cd["source_commit_sha"] == R1_BASE
                 and not cr["candidate_treated_as_correct"] and not cr["merge_authority_granted"]
                 and not cr["candidate_generated_by_kernel"], "PATCH_RECEIPTS")
        work = out / "exact-patch-replay"
        work.mkdir()
        patch_file = out / "candidate.diff"
        patch_file.write_bytes(patch)
        subprocess.run(["git", "init", "-q"], cwd=work, check=True)
        subprocess.run(["git", "apply", "--check", str(patch_file.resolve())], cwd=work, check=True)
        subprocess.run(["git", "apply", str(patch_file.resolve())], cwd=work, check=True)
        _require((work / R1_PATH).read_bytes() == source, "PATCH_APPLICATION")
        headers = declaration_headers(text)
        _require(list(headers) == declared, "HEADERS")
        if new_source is not None:
            new_text = new_source.decode() if isinstance(new_source, bytes) else new_source
            _require(declaration_headers(new_text) == headers, "REPAIR_STATEMENT_RETENTION")
        selected_members = ["sandbox.json", "mcp-full.json", "mcp-source.json", "mcp-init.json",
                            "source-declaration-observations.json", "inventory.json", "candidate-source.lean",
                            "inputs-before.json", "inputs-after-mcp.json", "parent-audit.json"]
        report = dict(status="R1_FAILURE_EVIDENCE_REOBSERVED", old_status="HOLD", old_head=R1_HEAD,
                      old_tree=R1_TREE, old_run=R1_RUN, artifact_id=R1_ARTIFACT,
                      archive_sha256=R1_SHA, archive_bytes=R1_SIZE, crc_count=261,
                      source_sha256=R1_SOURCE_SHA, source_blob=R1_SOURCE_BLOB,
                      patch_sha256=R1_PATCH_SHA, patch_replayed=True,
                      source_lines=156, declarations=12, theorems=11,
                      raw_mcp_sha256=R1_MCP_SHA, mcp_seconds=derived["seconds"],
                      clean_axioms=clean, direct_failures=R1_DIRECT, downstream_blocked=R1_BLOCKED,
                      all_observed_axioms=axes, error_count=5, warning_count=0,
                      sorryAx_declarations=6, failed_dependencies=[], partial=False, timed_out=False,
                      direct_diagnostics=errors, parent_declarations=540,
                      input_local_count=1023, input_external_count=121, input_stable=True,
                      statement_headers=headers, repair_statements_checked=new_source is not None,
                      live_lean_rerun=False, independent_ci=False, merge_authority=False,
                      member_sha256={n: _sha(b(n)) for n in selected_members})
        with (out / "audit.json").open("x") as f:
            json.dump(report, f, indent=2, sort_keys=True, ensure_ascii=False)
            f.write("\n")
        return report


if __name__ == "__main__":
    import argparse
    p = argparse.ArgumentParser()
    p.add_argument("archive", type=Path)
    p.add_argument("run_meta", type=Path)
    p.add_argument("artifact_meta", type=Path)
    p.add_argument("out", type=Path)
    p.add_argument("--new-source", type=Path)
    a = p.parse_args()
    result = replay_r1_failure(a.archive, json.loads(a.run_meta.read_text()),
                              json.loads(a.artifact_meta.read_text()), a.out,
                              a.new_source.read_bytes() if a.new_source else None)
    print(json.dumps({k: result[k] for k in ["status", "archive_sha256", "crc_count", "declarations",
                                           "theorems", "error_count", "warning_count", "sorryAx_declarations"]}))

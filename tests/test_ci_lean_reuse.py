"""Regression tests for evidence and integration scope. No network or credentials."""
import os
import tempfile
import io
import json
from pathlib import Path
import sys
import unittest
from unittest.mock import patch
import zipfile

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
import ci_lean_reuse as reuse

SOURCE = b"theorem t : True := trivial\n#print axioms t\n"
BASE, HEAD, BLOB = "a" * 40, "b" * 40, "c" * 40
PATH = "formal/KUOS/Architecture/QiC60AtomicRefinementV7_59.lean"


def pack(files):
    out = io.BytesIO()
    with zipfile.ZipFile(out, "w") as archive:
        for key, data in files.items():
            archive.writestr(key, data)
    return out.getvalue()


def fixture(axes=None, closure=b"DEP M t", **changes):
    axes = {"t": []} if axes is None else axes
    manifest = json.loads(Path("lake-manifest.json").read_bytes())
    locked = {p["name"]: p["rev"] for p in manifest["packages"] if p["type"] == "git"}
    files = {"base.txt": BASE.encode(), "proposal.txt": HEAD.encode(),
             "candidate-blob.txt": BLOB.encode(), "candidate.lean": SOURCE,
             "locked-dependencies.json": json.dumps(locked).encode(), "parent.lean": b"p",
             "closure.txt": closure, "lean-version.log": b"4.30.0-rc2",
             "direct-axioms.json": json.dumps(axes).encode(), "direct-receipt.json": b"{}"}
    sandbox = pack(files)
    r = dict(status="QI_V759_INDEPENDENT_GREEN", independent_ci=True,
             actual_mcp_evaluation=True, sandbox_runner=1, independent_runner=2,
             sandbox_zip_sha256=reuse.sha(sandbox), candidate_head=HEAD, base=BASE,
             candidate_blob=BLOB, source_sha256=reuse.sha(SOURCE), all_declarations=1,
             exact_compared_members={k: reuse.sha(v) for k, v in files.items()},
             axioms=axes, mcp_axioms=axes)
    r.update(changes)
    r["receipt_digest"] = reuse.sha(json.dumps(r, sort_keys=True, separators=(",", ":")).encode())
    files["sandbox.zip"] = sandbox
    files["independent-receipt.json"] = json.dumps(r).encode()
    files["mcp-axioms.json"] = json.dumps(axes).encode()
    return [pack(files), reuse.sha(sandbox), SOURCE, BLOB, HEAD, [1, 2], "qi"]


class Scope(unittest.TestCase):
    def test_receipt(self):
        self.assertEqual(reuse.verify_bytes(*fixture())[0], BASE)

    def test_reject_inconsistent_or_incomplete_evidence(self):
        for change in [dict(axes={"t": ["sorryAx"]}), dict(closure=b"DEP Gray t"),
                       dict(actual_mcp_evaluation=False), dict(independent_ci=False),
                       dict(independent_runner=1), dict(mcp_axioms={}),
                       dict(exact_compared_members={}), dict(candidate_head=BASE)]:
            with self.subTest(change=change), self.assertRaises(reuse.cache.Miss):
                reuse.verify_bytes(*fixture(**change))

    def test_actual_inputs_are_bound(self):
        for index, replacement in [(1, "bad"), (2, SOURCE + b" "), (3, BASE),
                                   (4, BASE), (5, [1, 1]), (6, "do")]:
            args = fixture()
            args[index] = replacement
            with self.assertRaises(reuse.cache.Miss):
                reuse.verify_bytes(*args)

    def test_producer_logic_is_pinned(self):
        original = "          assert len(m)==22 and verify(m)\n"
        self.assertEqual(reuse.fingerprint(original), reuse.fingerprint(original.replace("22", "31")))
        self.assertNotEqual(reuse.fingerprint(original), reuse.fingerprint(original.replace("and", "or")))

    def test_scope(self):
        target = ["KUOS.Architecture.QiC60AtomicRefinementV7_59"]
        selection = dict(full_audit_required=False, lean_required=True, lean_targets=target)
        for delta, reference, update, ok in [
                ("A\t" + PATH, 1, {}, True), ("M\t" + PATH, 1, {}, False),
                ("A\t" + PATH + "\nM\tlakefile.toml", 1, {}, False),
                ("A\t" + PATH, 0, {}, False), ("A\t" + PATH, 2, {}, False),
                ("A\t" + PATH, 1, dict(full_audit_required=True), False),
                ("A\t" + PATH, 1, dict(lean_execution_targets=["KuuOSFormal"]), False)]:
            with patch.object(reuse, "git", side_effect=[delta, "100644 blob " + BLOB]), \
                    patch.object(reuse.subprocess, "run") as proc:
                proc.return_value.returncode = reference
                if ok:
                    self.assertEqual(reuse.leaf(BASE, selection), PATH)
                else:
                    with self.assertRaises(reuse.cache.Miss):
                        reuse.leaf(BASE, selection | update)

    def test_changed_record_cannot_confirm(self):
        with tempfile.TemporaryDirectory() as tmp:
            record = Path(tmp) / "reuse.json"
            record.write_bytes(b"{}")
            with patch.dict(os.environ, REUSE_RECORD=str(record), RECORD_DIGEST="wrong"):
                with self.assertRaises(reuse.cache.Miss):
                    reuse.confirm()

    def test_failure_defaults_to_build(self):
        workflow = Path(".github/workflows/pr-governance-gate.yml").read_text()
        check = workflow.split("- name: Run selected Lean check", 1)[1].split("# Save only", 1)[0]
        self.assertNotIn("        if:", check)
        self.assertIn('if [[ "$CERTIFIED" == true ]]; then', check)
        self.assertIn("scripts/ci_lean_reuse.py --confirm", check)
        self.assertIn('"build",', check.split("else", 1)[1])
        self.assertIn("timeout 90s python3", workflow)
        main = Path(".github/workflows/lean-formal-validation.yml").read_text()
        self.assertIn("without rewriting dependencies\n        if: steps.reuse.outputs.verified != 'true'", main)

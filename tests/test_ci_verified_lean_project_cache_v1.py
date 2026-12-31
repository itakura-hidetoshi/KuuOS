"""Authority and transport tests. Fixtures grant no proof authority."""
import copy
from datetime import datetime,timedelta,timezone
import io
import json
from pathlib import Path
import tarfile
import tempfile
import unittest
from unittest.mock import patch
import zipfile
from scripts import ci_verified_lean_project_cache_v1 as c

NOW=datetime(2026,11,25,tzinfo=timezone.utc)
HEAD="a"*40
BASE="b"*40
SCOPE={"fixture":True}
ROOT=Path(__file__).resolve().parents[1]

def fixture():
    a={"id":9,"name":c.PREFIX+c.digest(SCOPE),"expired":False,
       "expires_at":(NOW+timedelta(days=20)).isoformat(),"digest":"sha256:"+"c"*64,
       "size_in_bytes":100,"workflow_run":{"id":7,"repository_id":c.REPO_ID,
       "head_repository_id":c.REPO_ID,"head_branch":"main","head_sha":HEAD}}
    r={"id":7,"workflow_id":3,"head_sha":HEAD,"head_branch":"main","event":"push",
       "repository":{"id":c.REPO_ID},"head_repository":{"id":c.REPO_ID},
       "status":"completed","conclusion":"success","path":c.PUBLISHER,"run_attempt":2}
    j={"id":8,"name":c.JOB,"head_sha":HEAD,"status":"completed","conclusion":"success",
       "steps":[{"name":n,"status":"completed","conclusion":"success"} for n in c.STEPS]}
    data={"actions/runs/7":r,"actions/runs/7/attempts/2/jobs?per_page=100":
          {"total_count":1,"jobs":[j]},"actions/artifacts/9":copy.deepcopy(a)}
    return a,r,j,data

class Authority(unittest.TestCase):
    def admit(self,a,d,ancestry=True,scope=SCOPE):
        with patch.object(c,"ancestor",return_value=ancestry),patch.object(c,"remote_scope",return_value=scope):
            return c.admit_artifact(d.__getitem__,a,SCOPE,BASE,3,now=NOW)
    def test_exact_green(self):
        a,r,j,d=fixture()
        self.assertEqual(self.admit(a,d)["artifact_id"],9)
    def test_reject_red_pr_fork_or_wrong_workflow(self):
        for k,v in [("event","pull_request"),("head_branch","research"),("conclusion","failure"),
                    ("status","in_progress"),("workflow_id",4),("path","other.yml"),("head_sha",BASE)]:
            a,r,j,d=fixture()
            r[k]=v
            with self.subTest(k=k),self.assertRaises(c.Miss):
                self.admit(a,d)
        a,r,j,d=fixture()
        j["steps"][0]["conclusion"]="skipped"
        with self.assertRaises(c.Miss):
            self.admit(a,d)
        a,r,j,d=fixture()
        a["workflow_run"]["head_repository_id"]=123
        with self.assertRaises(c.Miss):
            self.admit(a,d)
    def test_reject_expired_missing_digest_or_metadata_drift(self):
        for k,v in [("expired",True),("digest",None),("name","other"),("size_in_bytes",0)]:
            a,r,j,d=fixture()
            a[k]=v
            with self.subTest(k=k),self.assertRaises(c.Miss):
                self.admit(a,d)
        a,r,j,d=fixture()
        d["actions/artifacts/9"]["digest"]="sha256:"+"d"*64
        with self.assertRaises(c.Miss):
            self.admit(a,d)
    def test_wrong_scope_and_nonancestor(self):
        a,r,j,d=fixture()
        for kwargs in [{"ancestry":False},{"scope":{"different":True}}]:
            with self.assertRaises(c.Miss):
                self.admit(a,d,**kwargs)
        def never(path):
            raise AssertionError("discovery after scope mismatch")
        with patch.object(c,"remote_scope",return_value={"changed":True}):
            with self.assertRaises(c.Miss):
                c.find_artifact(never,SCOPE,BASE)
    def test_scope_key_binds_formal_and_pins_not_commit(self):
        entries={p:("040000","tree","d"*40) if p in ("formal","lean")
                 else ("100644","blob",c.FIXED.get(p,"c"*40)) for p in c.PATHS}
        original=c.make_scope(entries)
        self.assertEqual(c.digest(original),c.digest(c.make_scope(dict(entries))))
        self.assertNotEqual(c.digest(original),c.digest(c.make_scope(dict(entries,formal=("040000","tree","e"*40)))))
        changed=dict(entries)
        changed["lake-manifest.json"]=("100644","blob","e"*40)
        with self.assertRaises(c.Miss):
            c.make_scope(changed)

class Transport(unittest.TestCase):
    def payload(self,p):
        build=p/"build"
        (build/c.SENTINEL.parent).mkdir(parents=True)
        (build/c.SENTINEL).write_bytes(b"fixture only")
        log=p/"log"
        log.write_text("Build completed successfully (1 jobs).\n")
        out=p/"payload"
        c.pack_payload(build,out,SCOPE,HEAD,7,2,log)
        return out,{"source_head":HEAD,"run_id":7,"run_attempt":2,"scope_digest":c.digest(SCOPE)}
    def test_only_runner_local_setup_maps_are_excluded_by_default(self):
        with tempfile.TemporaryDirectory() as t:
            root=Path(t)
            build=root/"build"
            (build/"ir/KUOS").mkdir(parents=True)
            (build/"lib/lean").mkdir(parents=True)
            files={"ir/KUOS/X.setup.json":b"path map"*200,
                   "ir/KUOS/X.json":b"other", "ir/KUOS/X.c":b"code",
                   "lib/lean/X.setup.json":b"outside", "lib/lean/X.ilean":b"index",
                   "lib/lean/X.trace":b"trace", "lib/lean/X.olean":b"compiled",
                   c.SENTINEL.as_posix():b"root"}
            for name,data in files.items():
                (build/name).write_bytes(data)
            self.assertEqual(c.overlay_omissions(build),{"ir/KUOS/X.setup.json"})
            log=root/"log"
            log.write_text("Build completed successfully (1 jobs).\n")
            with patch.object(c,"MAX_TAR",128):
                c.pack_payload(build,root/"out",SCOPE,HEAD,7,2,log)
                e={"source_head":HEAD,"run_id":7,"run_attempt":2,"scope_digest":c.digest(SCOPE)}
                c.verify_payload(root/"out",root/"restored",SCOPE,e)
            self.assertFalse((root/"restored/ir/KUOS/X.setup.json").exists())
            for name,data in files.items():
                if name!="ir/KUOS/X.setup.json":
                    self.assertEqual((root/"restored"/name).read_bytes(),data)

    def test_bounded_publication_round_trip(self):
        with tempfile.TemporaryDirectory() as t:
            p=Path(t)
            build=p/"build"
            files={c.SENTINEL.as_posix():b"root", "lib/lean/X.olean":b"olean",
                   "lib/lean/X.trace":b"trace", "lib/lean/X.ir":b"ir",
                   "lib/lean/X.ilean":b"editor", "ir/X.c":b"c"*32,
                   "ir/X.c.hash":b"hash", "ir/Y.c":b"tiny"}
            for name, data in files.items():
                path=build/name
                path.parent.mkdir(parents=True,exist_ok=True)
                path.write_bytes(data)
            self.assertEqual(c.overlay_omissions(build),set())
            budget=sum(map(len,files.values()))-36
            with patch.object(c,"MAX_TAR",budget):
                self.assertEqual(c.overlay_omissions(build),{"ir/X.c","ir/X.c.hash"})
                log=p/"log"
                log.write_text("Build completed successfully (1 jobs).\n")
                out=p/"payload"
                c.pack_payload(build,out,SCOPE,HEAD,7,2,log)
                e={"source_head":HEAD,"run_id":7,"run_attempt":2,"scope_digest":c.digest(SCOPE)}
                c.verify_payload(out,p/"restored",SCOPE,e)
                for name,data in files.items():
                    restored=p/"restored"/name
                    if name in {"ir/X.c","ir/X.c.hash"}:
                        self.assertFalse(restored.exists())
                    else:
                        self.assertEqual(restored.read_bytes(),data)
            with patch.object(c,"MAX_TAR",1):
                with self.assertRaises(c.Miss):
                    c.overlay_omissions(build)

    def test_count_and_editor_fallback(self):
        with tempfile.TemporaryDirectory() as t:
            p=Path(t)
            (p/"lib/lean").mkdir(parents=True)
            (p/c.SENTINEL).write_bytes(b"root")
            (p/"lib/lean/X.ilean").write_bytes(b"editor")
            with patch.object(c,"MAX_MEMBERS",3):
                self.assertEqual(c.overlay_omissions(p),{"lib/lean/X.ilean"})
            (p/"lib/lean/bad.ilean").symlink_to(p/c.SENTINEL)
            with self.assertRaises(c.Miss):
                c.overlay_omissions(p)

    def test_round_trip(self):
        with tempfile.TemporaryDirectory() as t:
            p=Path(t)
            out,e=self.payload(p)
            c.verify_payload(out,p/"restored",SCOPE,e)
            self.assertEqual((p/"restored"/c.SENTINEL).read_bytes(),b"fixture only")
            self.assertFalse(json.loads((out/"manifest.json").read_text())["proof_authority"])
    def test_restore_does_not_scan_or_rewind_gzip(self):
        import gzip
        with tempfile.TemporaryDirectory() as t:
            p=Path(t)
            out,e=self.payload(p)
            with patch.object(tarfile.TarFile,"getmembers",side_effect=AssertionError("rescan")), \
                    patch.object(gzip.GzipFile,"rewind",side_effect=AssertionError("rewind")):
                c.verify_payload(out,p/"restored",SCOPE,e)
            self.assertEqual((p/"restored"/c.SENTINEL).read_bytes(),b"fixture only")

    def test_late_duplicate_cannot_publish_partially_extracted_tree(self):
        with tempfile.TemporaryDirectory() as t:
            root=Path(t)
            old=root/".lake/build"
            old.mkdir(parents=True)
            (old/"keep").write_bytes(b"original")
            out,e=self.payload(root)
            archive=out/"build.tar.gz"
            with tarfile.open(archive,"w:gz") as tar:
                for _ in range(2):
                    tar.add(root/"build"/c.SENTINEL,arcname=str(c.SENTINEL))
            manifest=json.loads((out/"manifest.json").read_text())
            manifest.update(archive_size=archive.stat().st_size,archive_sha256=c.sha_file(archive))
            (out/"manifest.json").write_text(json.dumps(manifest))
            def copy_payload(_,dest):
                import shutil
                shutil.copytree(out,dest)
            with patch.object(c,"download_zip"),patch.object(c,"unpack_zip",copy_payload):
                with self.assertRaisesRegex(c.Miss,"duplicate"):
                    c.restore(root,SCOPE,e)
            self.assertEqual((old/"keep").read_bytes(),b"original")
            self.assertFalse((old/c.SENTINEL).exists())
            self.assertEqual(list((root/".lake").iterdir()),[old])

    def test_digest_and_authority_tamper(self):
        with tempfile.TemporaryDirectory() as t:
            p=Path(t)
            out,e=self.payload(p)
            with (out/"build.tar.gz").open("ab") as f:
                f.write(b"tamper")
            with self.assertRaises(c.Miss):
                c.verify_payload(out,p/"restored",SCOPE,e)
            self.assertFalse((p/"restored").exists())
        with tempfile.TemporaryDirectory() as t:
            p=Path(t)
            out,e=self.payload(p)
            m=json.loads((out/"manifest.json").read_text())
            m["proof_authority"]=True
            (out/"manifest.json").write_text(json.dumps(m))
            with self.assertRaises(c.Miss):
                c.verify_payload(out,p/"restored",SCOPE,e)
    def test_reject_traversal_links_duplicates(self):
        for name,kind in [("../escape",tarfile.REGTYPE),("/absolute",tarfile.REGTYPE),
                          ("link",tarfile.SYMTYPE),("hard",tarfile.LNKTYPE),("same",tarfile.REGTYPE)]:
            with self.subTest(name=name),tempfile.TemporaryDirectory() as t:
                p=Path(t)/"bad.tar.gz"
                with tarfile.open(p,"w:gz") as f:
                    m=tarfile.TarInfo(name)
                    m.type=kind
                    m.linkname="../escape"
                    f.addfile(m,io.BytesIO(b""))
                    if name=="same":
                        f.addfile(m,io.BytesIO(b""))
                with tarfile.open(p,"r:gz") as f:
                    with self.assertRaises(c.Miss):
                        c.safe_members(f)
    def test_invalid_zip_and_red_log(self):
        with tempfile.TemporaryDirectory() as t:
            p=Path(t)
            with zipfile.ZipFile(p/"bad.zip","w") as z:
                z.writestr("../escape","x")
            with self.assertRaises(c.Miss):
                c.unpack_zip(p/"bad.zip",p/"out")
            log=p/"log"
            log.write_text("timeout\n")
            with self.assertRaises(c.Miss):
                c.strict_log_ok(log)

class Workflow(unittest.TestCase):
    def test_main_only_and_unchanged_required_pr_build(self):
        pub=(ROOT/c.PUBLISHER).read_text()
        gate=(ROOT/".github/workflows/pr-governance-gate.yml").read_text()
        self.assertIn("branches: [main]",pub)
        self.assertIn("github.ref == 'refs/heads/main'",pub)
        self.assertIn("steps.strict.outcome == 'success'",pub)
        self.assertNotIn("pull_request_target:",pub)
        self.assertIn("scripts/build_lean4.sh --no-update --no-cache --target KuuOSFormal",pub)
        self.assertIn("steps.lean-pr-build-cache.outputs.cache-matched-key == ''",gate)
        self.assertLess(gate.index("Restore verified canonical Lean project artifact"),gate.index("Run selected Lean check"))
        self.assertIn("-KleanArgs=-DwarningAsError=true",gate)
        self.assertIn("-KleanArgs=-DsorryAsError=true",gate)
        self.assertIn("Save PR-local Lean build overlay",gate)


class ProductionRoutingRegression(unittest.TestCase):
    """Retain old overlay on failure; discover only admitted live artifacts."""
    def test_discovery_skips_newer_noncanonical_candidate(self):
        a,r,j,data=fixture()
        a["expires_at"]=(datetime.now(timezone.utc)+timedelta(days=10)).isoformat()
        data["actions/artifacts/9"]=copy.deepcopy(a)
        bad=copy.deepcopy(a)
        bad["id"]=10
        bad["workflow_run"]["head_branch"]="research"
        data["actions/workflows/"+Path(c.PUBLISHER).name]={"id":3,"path":c.PUBLISHER}
        listing="actions/artifacts?name="+c.PREFIX+c.digest(SCOPE)+"&per_page=100"
        data[listing]={"total_count":2,"artifacts":[a,bad]}
        with patch.object(c,"remote_scope",return_value=SCOPE),patch.object(c,"ancestor",return_value=True):
            selected=c.find_artifact(data.__getitem__,SCOPE,BASE)
        self.assertEqual(selected["artifact_id"],9)
        self.assertEqual(selected["run_id"],7)

    def test_truncated_discovery_is_a_miss_before_admission(self):
        a,r,j,data=fixture()
        data["actions/workflows/"+Path(c.PUBLISHER).name]={"id":3,"path":c.PUBLISHER}
        listing="actions/artifacts?name="+c.PREFIX+c.digest(SCOPE)+"&per_page=100"
        data[listing]={"total_count":2,"artifacts":[a]}
        with patch.object(c,"remote_scope",return_value=SCOPE),patch.object(c,"admit_artifact") as admit:
            with self.assertRaisesRegex(c.Miss,"truncated"):
                c.find_artifact(data.__getitem__,SCOPE,BASE)
            admit.assert_not_called()

    def test_invalid_archive_preserves_existing_project_overlay(self):
        with tempfile.TemporaryDirectory() as t:
            p=Path(t)
            source=p/"source"
            (source/c.SENTINEL.parent).mkdir(parents=True)
            (source/c.SENTINEL).write_bytes(b"isolated fixture, not proof")
            log=p/"log"
            log.write_text("Build completed successfully (1 jobs).\n")
            payload=p/"payload"
            c.pack_payload(source,payload,SCOPE,HEAD,7,2,log)
            with (payload/"build.tar.gz").open("ab") as f:
                f.write(b"tamper")
            archive=p/"invalid.zip"
            with zipfile.ZipFile(archive,"w") as z:
                for item in sorted(payload.iterdir()):
                    z.write(item,arcname=item.name)
            root=p/"checkout"
            old=root/".lake/build"
            old.mkdir(parents=True)
            marker=old/"existing.trace"
            marker.write_bytes(b"preserve exact existing overlay")
            def copy_archive(e,dst):
                dst.write_bytes(archive.read_bytes())
            e={"source_head":HEAD,"run_id":7,"run_attempt":2,"scope_digest":c.digest(SCOPE)}
            with patch.object(c,"download_zip",side_effect=copy_archive):
                with self.assertRaisesRegex(c.Miss,"project digest mismatch"):
                    c.restore(root,SCOPE,e)
            self.assertEqual(marker.read_bytes(),b"preserve exact existing overlay")
            self.assertFalse((old/c.SENTINEL).exists())
            self.assertEqual(sorted(x.name for x in (root/".lake").iterdir()),["build"])


class CacheAuthorityControlRouting(unittest.TestCase):
    def test_producer_verifier_and_registry_changes_require_full_strict(self):
        from scripts import select_impacted_checks as selector
        registry=selector.load_registry(ROOT/"ci/check_registry.yaml")
        for path in (
            "scripts/ci_verified_lean_project_cache_v1.py",
            ".github/workflows/lean-certified-project-cache-v1.yml",
            "ci/check_registry.d/verified_lean_cross_pr_cache_v1.json",
        ):
            with self.subTest(path=path):
                selected=selector.select(registry,[path],None)
                self.assertTrue(selected["full_audit_required"])
                self.assertTrue(selected["lean_required"])
                self.assertEqual(selected["lean_targets"],["KuuOSFormal"])
                self.assertIn(path,selected["full_audit_trigger_paths"])

    def test_test_only_routing_remains_scoped_and_runs_cache_contracts(self):
        from scripts import select_impacted_checks as selector
        registry=selector.load_registry(ROOT/"ci/check_registry.yaml")
        selected=selector.select(registry,[".github/workflows/ci-lean-cache-routing-regression.yml"],None)
        self.assertIn("verified-lean-cross-pr-cache-v1",selected["direct_checks"])
        self.assertFalse(selected["full_audit_required"])
        self.assertFalse(selected["lean_required"])


class FrontierTransportTests(unittest.TestCase):
    def test_strict_frontiers_before_pack(self):
        pub = (ROOT / c.PUBLISHER).read_text()
        warm = pub.index("Warm strict Qi")
        self.assertLess(pub.index("Compile full strict Lean project"), warm)
        section = pub[warm:pub.index("Verify exact source and pack certified overlay")]
        self.assertIn("if: success() && steps.strict.outcome == 'success'", section)
        self.assertIn('bash scripts/build_lean4.sh --no-update --no-cache --target "$target"', section)
        for ext in ("olean", "trace"):
            self.assertIn(f'test -s "$stem.{ext}"', section)

    def test_do_named_leaves_and_numeric_spine_share_one_build(self):
        import subprocess
        import textwrap

        pub = (ROOT / c.PUBLISHER).read_text()
        warm = pub.split("          targets=()\n", 1)[1].split("          start=$SECONDS", 1)[0]
        code = 'set -euo pipefail\ntargets=()\n' + textwrap.dedent(warm)
        code += 'printf "%s\\n" "${targets[@]}"\n'
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp) / "formal/KUOS/Architecture"
            base.mkdir(parents=True)
            subprocess.run(["git", "init", "-q"], cwd=tmp, check=True)
            for name in ("V1", "V2", "V3", "V216Prime", "PrimeLift", "PrimeTorsion"):
                (base / f"DependentOriginationEta{name}.lean").touch()
            subprocess.run(["git", "add", "formal"], cwd=tmp, check=True)
            (base / "DependentOriginationEtaPrimeDraft.lean").touch()
            result = subprocess.run(["bash", "-c", code], cwd=tmp, check=True,
                                    capture_output=True, text=True)
        self.assertCountEqual(result.stdout.splitlines(),
                              ["KUOS.Architecture.DependentOriginationEta" + name
                               for name in ("V3", "V216Prime", "PrimeLift", "PrimeTorsion")])

    def test_tracked_numeric_frontiers_with_ties_and_missing_family(self):
        import subprocess
        import textwrap

        pub = (ROOT / c.PUBLISHER).read_text().split("Warm strict Qi", 1)[1]
        code = textwrap.dedent(pub.split('> "$RUNNER_TEMP/frontiers"\n', 1)[1].split("\n          PY", 1)[0])
        paths = ["QiC60AV7_9", "QiC60BV7_10", "QiC60CV7_10", "QiC60AV6_99",
                 "QiC60AV7_99Extra", "DependentOriginationEtaV9", "DependentOriginationEtaV10"]

        def select(names):
            with tempfile.TemporaryDirectory() as temp:
                root = Path(temp) / "formal/KUOS/Architecture"
                root.mkdir(parents=True)
                subprocess.run(["git", "init", "-q"], cwd=temp, check=True)
                for name in names:
                    (root / (name + ".lean")).touch()
                subprocess.run(["git", "add", "formal"], cwd=temp, check=True)
                (root / "QiC60IgnoredV9_99.lean").touch()
                return subprocess.run(["python3", "-c", code], cwd=temp, check=True,
                                      capture_output=True, text=True).stdout.splitlines()

        self.assertEqual(select(paths), ["KUOS.Architecture." + paths[i] for i in (1, 2)])
        for names in ([], paths[-2:]):
            with self.assertRaises(subprocess.CalledProcessError):
                select(names)

if __name__=="__main__":
    unittest.main()

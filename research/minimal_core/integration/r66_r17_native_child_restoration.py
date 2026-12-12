"""R66 R17: finite, future-only exact restoration in spawned Native children.

Historical R16 R2 diagnostics are retained. Frozen canonical sources, current
reads, Gate/SQLite/locks, real IPC and the original bounded Native oracle remain
the basis. A local shadow gain is not a whole-cycle performance certificate.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import shutil
import sys
import time

HERE = Path(__file__).resolve()
D = "research/minimal_core/integration/"
PARENT = "15cc69bba99fdf06df62af5b9d242ec652eb83d9"
PARENT_TREE = "37ea43b57290a536fe74a29e555646baa9155f77"
MAIN = "78697db8eae1471c7291e5d3c8d204175c529a73"
TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
OBSERVED_MAIN = "0f1bc92f4460aec84d1265eb9a298633069d36a9"
OBSERVED_MAIN_TREE = "d1f9303f564da69af3b3d9681952a47230fe4779"
R15_SOURCE = "r66_r15_parse_slot_rebalance.py"
R15_BLOB = "5fcbecba09bdc4c777ce155e0117c4acd2a4559a"
R16R2_SOURCE = "r66_r16_r2_native_process_cpu_observation.py"
R16R2_BLOB = "f427c60c1906c2c1718831634131334b36ade56a"
I_SOURCE = "r66_r10_exact_memory_restoration_independent.py"
I_BLOB = "8817bcef0e29eaa54227319ee943b61d009f30d9"
REL = "research/minimal_core/evidence/integration/central-core-native-r66-r16-r2-native-process-cpu-observation-48983192308-1/"
EVIDENCE_COMMIT = "20404b200b9a7a325c1e7f391374fb69e0f290ca"
EVIDENCE_SUBTREE = "7da266fedc95d489c402cd4dccaaf0d43393939d"
RECEIPT_BLOB = "9c99dcd25738c7c197793cc1095f2619fe759433"
ZIP_SHA256 = "5e421180d06ee92b1e18f2731950950085b32850e5f10692cd1bf37040109e9b"
OLD_BOOT = "5c2ca1e4-5c07-4867-aebb-c5ea8b111ee3"
OLD_RUNNER = "GitHub Actions 1000449227"
MODES = ("normal", "optimized")
HEADROOM = 135000000
HELPER_PINS = {'r66_r17_child_selection.py': 'b260b36c27955dd8651412f83cb2c4199f727043', 'r66_r17_child_exact_restore_cache.py': '15518ad69a54263d999828bc5b0b674406c334d5', 'r66_r17_native_child_integration.py': '91ab2dc8cfd66aca4162e2d98e80ab5e861731c3'}
FLAGS = dict(authority=False, execution_permission=False, production_activation=False,
             current_native_execution_eligibility="HOLD", current_main_certified=False,
             independent_runner_certified=False, qualification_certified=False)
KW = dict(sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False)


def need(ok, reason):
    if not ok:
        raise ValueError("r66r17:" + reason)


def h(data):
    return hashlib.sha256(data).hexdigest()


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def raw(document):
    return (json.dumps(document, **KW) + "\n").encode()


def read(path):
    return json.loads(path.read_bytes())


def put(path, document):
    with path.open("xb") as stream:
        stream.write(raw(document))
        stream.flush()
        os.fsync(stream.fileno())


def boot():
    return Path("/proc/sys/kernel/random/boot_id").read_text().strip()


def fixed(name, oid):
    path = HERE.parent / name
    need(path.is_file() and not path.is_symlink() and path.resolve() == path
         and blob(path.read_bytes()) == oid, "source:" + name)
    spec = importlib.util.spec_from_file_location("r17_" + name[:-3], path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


def helper(name):
    need(name in HELPER_PINS, "unpinned_helper")
    return fixed(name, HELPER_PINS[name])


def r15_at():
    return fixed(R15_SOURCE, R15_BLOB)


def selection():
    return helper("r66_r17_child_selection.py")


def integration():
    return helper("r66_r17_native_child_integration.py")


def parent(repo, root, out, archive):
    previous = fixed(R16R2_SOURCE, R16R2_BLOB)
    base = previous.load_prior(configured=True)
    m = base.r10_at()
    r = m.r9_at()
    need(r.rev(repo, "HEAD^") == PARENT and r.rev(repo, PARENT + "^{tree}") == PARENT_TREE,
         "candidate_parent")
    need(all(r.rev(repo, ref + ":" + REL.rstrip("/")) == EVIDENCE_SUBTREE
             for ref in (PARENT, "HEAD", EVIDENCE_COMMIT)), "parent_evidence_retained")
    need(boot() != OLD_BOOT and os.environ["RUNNER_NAME"] != OLD_RUNNER, "fresh_runner")
    r.candidate_check(root)
    r.fixture_check(root, out / "reexecution")
    loader = r.load(root / D / r.R62, r.R62_BLOB, "r17_parent_archive")
    receipt = loader.archive(repo, archive, REL, EVIDENCE_COMMIT, RECEIPT_BLOB, ZIP_SHA256, 774)
    need(receipt["status"] == "R66_R16_R2_DIAGNOSTIC_COMPLETE"
         and receipt["runner"] == OLD_RUNNER and receipt["tested_head"] == "806578133165d53aa2d3699a8f5408d69efe481b"
         and receipt["current_main_certified"] is receipt["independent_runner_certified"] is False,
         "diagnostic_parent_scope")
    prior = repo / REL
    historical = fixed(I_SOURCE, I_BLOB).audit(m, r, root, prior, OLD_BOOT, OLD_RUNNER)
    saved = read(prior / "r66-r15-cycle-audit.json")
    need(historical == saved["raw_oracle"] and saved["headroom_observed"] is False,
         "parent_full_raw_oracle")
    observations, budgets = {}, {}
    for mode in MODES:
        observation = base.r16_read_observation(prior / ("r66-r16-process-" + mode + ".jsonl"))
        ledger = read(prior / ("r66-r16-observer-budget-" + mode + ".json"))
        cycle = read(prior / ("r65-cycle-" + mode + ".json"))
        base._r16_validate_stream(observation, ledger, cycle)
        charge = base._r16_charge(cycle["total_cpu_usec"], ledger["collector_wait4_raw"],
                                  ledger["target_wait4"], ledger["charge"]["launcher_own_cpu_ns"])
        need(charge == ledger["charge"] and charge["inclusive_cpu_upper_usec"] <= 180000000,
             "parent_inclusive_budget")
        observations[mode] = observation
        budgets[mode] = charge["inclusive_cpu_upper_usec"]
    roles = base.r16_role_audit(root, prior, observations)
    need(roles == read(prior / "r66-r16-role-cpu-audit.json"), "parent_role_audit")
    put(out / "r66-r17-parent-audit.json", dict(schema="r66-r17-parent-audit-v1",
        artifact_id=16621220513, archive_sha256=ZIP_SHA256, archive_members=774,
        exact_git_bytes=True, raw_native_oracle_rederived=True, role_audit_rederived=True,
        prior_diagnostic_only=True, prior_headroom_observed=False,
        prior_inclusive_cpu_usec=budgets, historical_boot=OLD_BOOT, historical_runner=OLD_RUNNER,
        current_boot=boot(), current_runner=os.environ["RUNNER_NAME"],
        verification_head=os.environ["GITHUB_SHA"], fixed_execution_root=MAIN,
        fixed_execution_tree=TREE, observed_main=OBSERVED_MAIN, observed_main_tree=OBSERVED_MAIN_TREE,
        helper_source_blobs=HELPER_PINS, past_failures_preserved=True, **FLAGS))


def live_plan(out):
    plan_path = out / "r66-r17-child-live-plan.json"
    plan = read(plan_path)
    selector = selection()
    frozen_path = out / "r66-r17-child-frozen.json"
    frozen = read(frozen_path)
    need(raw(frozen) == raw(selector._derive(Path(plan["source_root"]), out))
         and plan["frozen_sha256"] == h(frozen_path.read_bytes())
         and plan["boot"] == frozen["boot"] == boot()
         and plan["runner"] == frozen["runner"]
         and ("RUNNER_NAME" not in os.environ or plan["runner"] == os.environ["RUNNER_NAME"]),
         "live_selection_rederived")
    chosen = frozen["selected"]
    reports = selector._reports(out, "heldout", ("original",) + ((chosen,) if chosen else ()))
    comparisons = {}
    for measured_mode, report in reports.items():
        need(report["frozen_sha256"] == plan["frozen_sha256"] and report["selected"] == chosen
             and report["boot"] == plan["boot"] and report["runner"] == plan["runner"]
             and report["train_keys"] == frozen["train_keys"]
             and report["heldout_keys"] == frozen["heldout_keys"]
             and plan["heldout_receipts"][measured_mode] ==
                 h((out/("r66-r17-heldout-"+measured_mode+".json")).read_bytes()),
             "live_heldout_binding")
        for order in selector.ORDERS:
            old = report["observations"][order]["original"]["median_cpu_ns"]
            new = report["observations"][order][chosen]["median_cpu_ns"] if chosen else None
            comparisons[measured_mode+"-"+order] = dict(original_cpu_ns=old, candidate_cpu_ns=new,
                retained_with_margin=new is not None and new*100 <= old*95)
    admitted = chosen is not None and all(x["retained_with_margin"] for x in comparisons.values())
    selected = chosen if admitted else None
    need(plan["selected"] == selected and plan["provisional"] == chosen
         and plan["selected_config"] == (selector.CONFIGS[selected] if selected else None)
         and plan["budget"] == selector.budget(plan["selected_config"])
         and plan["comparisons"] == comparisons and plan["input_disjoint"] is True
         and plan["experiment_sources"] == selector._own_sources()
         and plan["root"] == MAIN and plan["tree"] == TREE
         and plan["source_pins"] == selector.SOURCES and plan["resource_contract"] == selector.CONTRACT
         and all(plan[key] == value for key,value in selector.FLAGS.items()), "live_plan_contract")
    trial = read(out / "r66-r17-trial.json")
    need(trial["plan_sha256"] == h(plan_path.read_bytes())
         and trial["trial"] in ("control", "candidate") and trial["boot"] == boot(),
         "trial_binding")
    config = plan.get("selected_config") if trial["trial"] == "candidate" and selected else None
    if config is None:
        config = dict(cap_bytes=0, max_entries=0, audit_every=16)
    need(type(config["cap_bytes"]) is int and config["cap_bytes"] in (0, 4*1024*1024, 8*1024*1024)
         and type(config["max_entries"]) is int and config["max_entries"] in (0, 8, 16, 32)
         and (config["cap_bytes"] == 0) == (config["max_entries"] == 0), "finite_live_config")
    return plan, h(plan_path.read_bytes()), trial["trial"], config


def prepare_trials(out, control):
    need(not control.exists(), "control_path_exists")
    selection().qualify(out)
    plan_path = out / "r66-r17-child-live-plan.json"
    need(plan_path.is_file(), "selection_plan_missing")
    shutil.copytree(out, control, copy_function=shutil.copy2)
    for directory, trial in ((out, "candidate"), (control, "control")):
        put(directory / "r66-r17-trial.json", dict(trial=trial, boot=boot(),
            plan_sha256=h(plan_path.read_bytes()), source_root=MAIN, source_tree=TREE,
            same_runner=True, active_now=False, future_only=True, **FLAGS))


def child_entry(payload, *arguments):
    """Top-level spawn target; no memo contents are transferred from the parent."""
    integration().run_child(payload, arguments)


def worker(kind, repo, root, out, mode, *args):
    need(kind in ("old", "fresh") and mode in MODES and repo == root
         and os.geteuid() > 0 and bool(sys.flags.optimize) == (mode == "optimized"), "worker_scope")
    p = r15_at()
    p.HERE = HERE
    parse_plan, parse_sha = p.r15_live(out.parents[2])
    child_plan, child_sha, trial, config = live_plan(out.parents[2])
    parse_config = parse_plan["selected_config"]
    entries = parse_config["max_entries"]
    sites = {filename: site for filename, site in p.parse_sites(root).items()
             if site in parse_plan["accepted_sites"]}
    original = json.loads
    memo = p.PureJsonParseMemo(original, sites=parse_plan["accepted_sites"],
        cap_bytes=p.PARSE_CAP, max_entries=entries, min_input_bytes=parse_config["min_input_bytes"])

    def dispatch(value, *positional, **keywords):
        if not positional and not keywords:
            frame = sys._getframe(1)
            try:
                site = sites.get(frame.f_code.co_filename)
            finally:
                del frame
            if site is not None:
                return memo.parse(site, value)
        return original(value, *positional, **keywords)

    memo.bind_dispatch(dispatch)
    m = p.r10_at()
    m.HERE = HERE
    old_r9 = m.r9_at
    shared_cap = m.SHARED_CAP - p.PARSE_CAP - config["cap_bytes"]
    shared_entries = m.SHARED_ENTRIES - entries - config["max_entries"]
    need(m.RESTORE_CAP + p.PARSE_CAP + shared_cap + config["cap_bytes"] == m.TOTAL
         and m.RESTORE_ENTRIES + entries + shared_entries + config["max_entries"] == 512,
         "joint_resident_budget")

    def wrapped_r9():
        r = old_r9()
        original_worker = r.seal_worker

        def wrapped_worker(*worker_args):
            prior = r.r8_at

            def repartitioned_r8():
                module = prior()
                need((module.CAP, module.ENTRIES) == (m.SHARED_CAP, m.SHARED_ENTRIES),
                     "retained_R10_partition")
                module.CAP, module.ENTRIES = shared_cap, shared_entries
                return module

            r.r8_at = repartitioned_r8
            try:
                return original_worker(*worker_args)
            finally:
                r.r8_at = prior

        r.seal_worker = wrapped_worker
        return r

    m.r9_at = wrapped_r9
    failed, error = False, None
    start = time.process_time_ns()
    json.loads = dispatch
    try:
        with integration().intercept_spawns(entry=child_entry, root=root, out=out,
                mode=mode, kind=kind, config=config, plan_sha256=child_sha, trial=trial):
            m.worker(kind, repo, root, out, mode, *args)
    except BaseException:
        failed = True
        raise
    finally:
        stats = None
        try:
            stats = memo.report()
            need(json.loads is dispatch and memo.active(), "parent_dispatch_identity")
            p.parse_sites(root)
            need(stats["hits"] > 0 and stats["original_rechecks"] > 0
                 and stats["entries"] <= entries and stats["peak_accounted_cache_bytes"] <= p.PARSE_CAP,
                 "parent_reuse_retained")
        except BaseException as exc:
            error = repr(exc)
            if not failed:
                raise
        finally:
            json.loads = original
            try:
                put(out / ("r66-r17-parent-" + mode + ".json"), dict(
                    schema="r66-r17-parent-worker-v1", kind=kind, mode=mode, trial=trial,
                    boot=boot(), pid=os.getpid(), root_head=MAIN, root_tree=TREE,
                    parse_plan_sha256=parse_sha, child_plan_sha256=child_sha,
                    parse_source_pins=p.PARSE_SOURCES, helper_source_blobs=HELPER_PINS,
                    selected_sites=parse_plan["accepted_sites"], selected_parse_config=parse_config,
                    child_config=config, worker_exception=failed, worker_cpu_ns=time.process_time_ns()-start,
                    stats=stats, audit_error=error, parse_bytes=p.PARSE_CAP, parse_entries=entries,
                    shared_bytes=shared_cap, shared_entries=shared_entries,
                    restore_bytes=m.RESTORE_CAP, restore_entries=m.RESTORE_ENTRIES,
                    combined_cache_bytes=m.TOTAL, combined_cache_entries=512,
                    cache_process_local=True, current_read_checks_skipped=False,
                    canonical_checks_skipped=False, qualification_results_cached=False,
                    full_native_oracle_required=True, **FLAGS))
            finally:
                memo.clear()


def audit_trial(repo, ref, hist, root, out):
    p = r15_at()
    m = p.r10_at()
    m.HERE = HERE
    plan, child_sha, trial, config = live_plan(out)
    scope_path = out / "r66-r17-oracle-scope.json"
    try:
        m.finish(repo, ref, hist, root, out)
    finally:
        legacy = {name: h((out/name).read_bytes()) for name in ("r66-result.json", "r66-r10-result.json")
                  if (out/name).is_file()}
        put(scope_path, dict(fixed_execution_root=MAIN, fixed_execution_tree=TREE,
            observed_main=OBSERVED_MAIN, observed_main_tree=OBSERVED_MAIN_TREE,
            legacy_verifier_outputs=legacy, legacy_certification_labels_apply_to_fixed_root_only=True,
            current_base_matches=False, canonical_scoped_live_reexecution_certified=False, **FLAGS))
    current = fixed(I_SOURCE, I_BLOB).audit(m, m.r9_at(), root, out, boot(), os.environ["RUNNER_NAME"])
    prior = read(out/"r66-r10-independent-prior-audit.json")["prior"]
    need(current["oracle"]["raw"]["projection"] == prior["oracle"]["raw"]["projection"]
         and current["oracle"]["history"] == prior["oracle"]["history"]
         and current["restored"] == prior["restored"], "original_native_semantics")
    parse_plan, parse_sha = p.r15_live(out)
    rows, cpus = {}, {}
    for mode in MODES:
        cycle = read(out / ("r65-cycle-"+mode+".json"))
        cpus[mode] = cycle["total_cpu_usec"]
        need(cycle["limits"] == dict(cpu_usec=180000000, wall_ns=240000000000)
             and cycle["poll_interval_ms"] == 20 and 0 < cpus[mode] <= 180000000
             and 0 < cycle["elapsed_ns"] <= 240000000000, "original_resource_contract")
        for kind, sub in (("old","crash"),("fresh","fresh")):
            directory = out/"reexecution/replay"/sub
            path = directory/("r66-r17-parent-"+mode+".json")
            result = read(path)
            shared = read(directory/("r66-r9-shared-"+mode+".json"))
            restored = read(directory/("r66-r10-restore-"+mode+".json"))
            st, sh, re = result["stats"], shared["stats"], restored["stats"]
            need(result["kind"] == kind and result["mode"] == mode and result["trial"] == trial
                 and result["boot"] == shared["boot"] == restored["boot"] == boot()
                 and result["pid"] == shared["pid"] == restored["pid"]
                 and result["root_head"] == MAIN and result["root_tree"] == TREE
                 and result["parse_plan_sha256"] == parse_sha and result["child_plan_sha256"] == child_sha
                 and result["child_config"] == config and result["parse_source_pins"] == p.PARSE_SOURCES
                 and result["audit_error"] is None and result["worker_exception"] is False
                 and result["helper_source_blobs"] == HELPER_PINS, "parent_report_binding")
            entries = parse_plan["selected_config"]["max_entries"]
            need(result["parse_bytes"] == p.PARSE_CAP and result["parse_entries"] == entries
                 and result["restore_bytes"] == m.RESTORE_CAP and result["restore_entries"] == m.RESTORE_ENTRIES
                 and result["shared_bytes"] == m.SHARED_CAP-p.PARSE_CAP-config["cap_bytes"]
                 and result["shared_entries"] == m.SHARED_ENTRIES-entries-config["max_entries"]
                 and st["peak_accounted_cache_bytes"] <= result["parse_bytes"]
                 and sh["peak_accounted_cache_bytes"] <= result["shared_bytes"]
                 and re["peak_accounted_cache_bytes"] <= result["restore_bytes"]
                 and st["entries"] <= entries and sh["entries"] <= result["shared_entries"]
                 and re["entries"] <= result["restore_entries"], "parent_repartition_bound")
            children = integration().audit_child_reports(root, directory, mode, kind,
                config, child_sha, trial, result["pid"])
            need(sum(x["peak_accounted_cache_bytes"] for x in (st, sh, re))
                 + children["peak_accounted_cache_bytes"] <= 64*1024*1024
                 and sum(x["entries"] for x in (st, sh, re)) + children["entries"] <= 512,
                 "simultaneous_parent_child_bound")
            rows[kind+"-"+mode] = dict(report_sha256=h(path.read_bytes()), parent_stats=st,
                shared_stats=sh, restoration_stats=re, child=children)
    result = dict(schema="r66-r17-trial-audit-v1", trial=trial, whole_cycle_cpu_usec=cpus,
        fixed_execution_root=MAIN, fixed_execution_tree=TREE, observed_main=OBSERVED_MAIN,
        boot=boot(), runner=os.environ["RUNNER_NAME"], original_native_oracle_completed=True,
        source_pins=HELPER_PINS, parent_child_reports=rows, raw_oracle=current,
        headroom_target_usec=HEADROOM, headroom_observed=all(x <= HEADROOM for x in cpus.values()),
        child_plan_sha256=child_sha, child_config=config, shared_total_cap_bytes=64*1024*1024,
        shared_total_cap_entries=512, current_reads_preserved=True, **FLAGS)
    put(out/"r66-r17-trial-audit.json", result)
    return result


def finish(repo, ref, hist, root, out, control):
    baseline = audit_trial(repo, ref, hist, root, control)
    plan = read(out/"r66-r17-child-live-plan.json")
    if plan.get("selected") is None:
        result = dict(schema="r66-r17-result-v1", status="R66_R17_NO_CHANGE_DIAGNOSTIC_COMPLETE",
            local_candidate_selected=False, full_original_native_oracle_completed=True,
            control_audit_sha256=h((control/"r66-r17-trial-audit.json").read_bytes()),
            control_cpu_usec=baseline["whole_cycle_cpu_usec"], candidate_live_executed=False,
            candidate_certified=False, performance_certified=False, original_headroom_target_usec=HEADROOM,
            fixed_execution_root=MAIN, fixed_execution_tree=TREE, observed_main=OBSERVED_MAIN, **FLAGS)
        put(out/"r66-r17-result.json", result)
        return result
    candidate = audit_trial(repo, ref, hist, root, out)
    need(candidate["raw_oracle"]["oracle"]["raw"]["projection"]
         == baseline["raw_oracle"]["oracle"]["raw"]["projection"], "matched_native_semantics")
    comparisons = {mode: dict(control_cpu_usec=baseline["whole_cycle_cpu_usec"][mode],
        candidate_cpu_usec=candidate["whole_cycle_cpu_usec"][mode],
        retained_with_margin=candidate["whole_cycle_cpu_usec"][mode]*100
        <= baseline["whole_cycle_cpu_usec"][mode]*95) for mode in MODES}
    improved = all(x["retained_with_margin"] for x in comparisons.values())
    accepted = improved and candidate["headroom_observed"]
    result = dict(schema="r66-r17-result-v1", status="R66_R17_FIXED_ROOT_SANDBOX_PASS" if accepted
        else "R66_R17_LOCAL_GAIN_GLOBAL_OBSTRUCTION", fixed_execution_root=MAIN,
        fixed_execution_tree=TREE, observed_main=OBSERVED_MAIN, observed_main_tree=OBSERVED_MAIN_TREE,
        local_candidate_selected=True, full_original_native_oracle_completed=True,
        same_runner_control_executed=True, measured_mode_order=["control-normal", "candidate-normal",
            "candidate-optimized", "control-optimized"], full_cycle_comparisons=comparisons,
        whole_cycle_improvement_observed=improved, headroom_target_usec=HEADROOM,
        headroom_observed=candidate["headroom_observed"], candidate_certified=accepted,
        fixed_root_performance_candidate_only=True, performance_certified=False,
        rollback_required=not accepted, active_now=False, future_only=True,
        trial_audit_sha256=h((out/"r66-r17-trial-audit.json").read_bytes()),
        control_audit_sha256=h((control/"r66-r17-trial-audit.json").read_bytes()), **FLAGS)
    put(out/"r66-r17-result.json", result)
    need(accepted, "whole_cycle_gain_or_headroom_not_established")
    return result


def summary(out, control):
    for directory in (out, control):
        if directory.is_dir():
            m = r15_at().r10_at()
            m.HERE = HERE
            m.summary(directory)
    target = out/"r17-control-evidence"
    if control.is_dir():
        need(not target.exists(), "control_evidence_exists")
        shutil.copytree(control, target, copy_function=shutil.copy2)
    put(out/"r66-r17-summary.json", dict(schema="r66-r17-summary-v1",
        control_evidence_saved=target.is_dir(), missing_results_retained=True,
        result_present=(out/"r66-r17-result.json").is_file(), **FLAGS))


if __name__ == "__main__":
    command = sys.argv[1]
    if command == "parent":
        parent(*(Path(x).resolve() for x in sys.argv[2:]))
    elif command in ("train", "heldout"):
        selection().observe(*(Path(x).resolve() for x in sys.argv[2:5]), sys.argv[5], command)
    elif command == "freeze":
        selection().freeze(*(Path(x).resolve() for x in sys.argv[2:]))
    elif command == "prepare-trials":
        prepare_trials(*(Path(x).resolve() for x in sys.argv[2:]))
    elif command in ("outer", "inner"):
        out = Path(sys.argv[4]).resolve()
        live_plan(out)
        p = r15_at()
        p.r15_live(out)
        m = p.r10_at()
        m.live_plan(out)
        m.HERE = HERE
        m.r9_at().cycle(command, *(Path(x).resolve() for x in sys.argv[2:5]),
            sys.argv[5], int(sys.argv[6]), int(sys.argv[7]), *sys.argv[8:])
    elif command == "seal-worker":
        worker(sys.argv[2], *(Path(x).resolve() for x in sys.argv[3:6]), *sys.argv[6:])
    elif command == "finish":
        finish(*(Path(x).resolve() for x in sys.argv[2:]))
    elif command == "summary":
        summary(*(Path(x).resolve() for x in sys.argv[2:]))
    elif command == "selftest":
        result = helper("r66_r17_child_exact_restore_cache.py").selftest(Path(sys.argv[2]).resolve())
        print(json.dumps(result, **KW))
    else:
        raise ValueError("r66r17:command")

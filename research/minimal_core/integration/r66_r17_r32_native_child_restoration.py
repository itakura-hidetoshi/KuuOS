"""R66 R17 R20: predeclared original/R19 guarded type-walk Native comparison.

Historical R16/R17 diagnostics and selections are retained. Canonical sources, current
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
import subprocess
import sys
import threading
import time

HERE = Path(__file__).resolve()
D = "research/minimal_core/integration/"
PARENT = "b1882b5ed7c9157ffac04ec9d59356ea57854562"
PARENT_TREE = "4c1704b0d896fa69f2b082588b1d358faf2bb297"
MAIN = "78697db8eae1471c7291e5d3c8d204175c529a73"
TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
OBSERVED_MAIN = "393dbaec6e6cf8edbca0b6d3cbf833ebacb45eb8"
OBSERVED_MAIN_TREE = "fd7a2f7f19b4857f0b241cd2b6847bf0c7d23aa3"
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
HELPER_PINS = {'r66_r17_r5_parse_choice.py': 'f7aa3e49425cc11030bc40dd467f40953b4ff749', 'r66_r17_r5_parent_worker_binding.py': 'f4656cad7aac1143d3ac8dffe491dc392cb8026b', 'r66_r17_r32_trial_audit.py': 'f0be18a67836e6e8b42017d9ff3f5a56507e047c', 'r66_r17_r4_child_selection.py': 'f48ec03f971ccb3bfebbcfb84a4345ac3a8b9b8f', 'r66_r17_child_exact_restore_cache.py': '15518ad69a54263d999828bc5b0b674406c334d5', 'r66_r17_r32_native_child_integration.py': 'b12a143145d0f22bb1e06657ceea834a377161a3', 'r66_r17_r10_native_cost_observer.py': '1c43a976e4d85345ad413e2d5a51a74b2df28413', 'r66_r17_r6_wrapper_cost_observer.py': 'c02bc6922d7f239222a530db69f79b89da12a563', 'r66_r17_r10_parent_cost_checkpoints.py': '56d3650bcd0ee4f9899502d1546e156f0d6b9f47', 'r66_r17_r32_cost_audit.py': '432cec513df4875fea1abc4080e1ed04df6bdf6c', 'r66_r17_r8_wrapper_aux_cost_observer.py': 'a5209776dbe7fcfea75deb5e655bb41a19f1f9c1', 'r66_r17_r11_serializer_selection.py': '3640ea8a551f888c4424d648c6cf9145dce1355f', 'r66_r17_r10_acceptance_serialization.py': '221528f7f25975945047eba0e6bf8cd0031310d8'}
HELPER_PINS["r66_r17_r16_active_observation.py"] = "64c5758873164c33aa6d7db165419c0f77dec724"
HELPER_PINS["r66_r17_r15_active_experiment_model.py"] = "180d848f60aa26ac81f1ffda6cd7d06e597a856f"
HELPER_PINS["r66_r17_r14_native_cost_observer.py"] = "ef6edc70f2fcd93abbe4be69d73b65902ef7b283"
HELPER_PINS["r66_r17_r8_native_cost_observer.py"] = "cb5e1c96714b44ead615cd34a3f14cdc9de6a8e0"
HELPER_PINS["r66_r17_r20_native_cost_observer.py"] = "4199c09144918fc6292c8a12113ebe3ff66f2095"
HELPER_PINS["r66_r17_r20_native_cost_inner.py"] = "a85a75b7848d54c5d2aef6c3cbc7c2668ba8cf3d"
HELPER_PINS["r66_r17_r20_acceptance_guard.py"] = "3ff78bf02bdf5c3fa976a5fe94809b074c82e66e"
HELPER_PINS["r66_r17_r20_type_walk_contract.py"] = "d052421392bfa53ed9f4f014d249bab2a2fae0b5"
HELPER_PINS["r66_r17_r19_exact_json_type_walk.py"] = "a82684544ed941fa36be7f65fd89916432a89f24"
HELPER_PINS["r66_r17_r20_preflight.py"] = "4239b6e6995eceabc5e4e7435969239470c84203"
HELPER_PINS["r66_r17_r32_group_bridge.py"] = "e9a8c5b9cfb2df493513aff4a0a1e22e04f4a667"
HELPER_PINS["r66_r17_r30_exact_image_group_demand_r2.py"] = "31206b96ef7c6c1243de45d5de9e7f1af09d9b55"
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


def parse_live(out):
    return helper("r66_r17_r5_parse_choice.py").live(out)


def selection():
    return helper("r66_r17_r4_child_selection.py")


def integration():
    return helper("r66_r17_r32_native_child_integration.py")


def verification_head():
    repo = HERE.parents[3]
    head = subprocess.check_output(["git", "-c", "safe.directory=" + str(repo),
        "-C", str(repo), "rev-parse", "HEAD"], text=True).strip()
    need(len(head) == 40 and all(c in "0123456789abcdef" for c in head), "verification_head")
    if "GITHUB_SHA" in os.environ:
        need(os.environ["GITHUB_SHA"] == head, "current_verification_head")
    return head


def launch_identity(out, child_plan, child_sha, selector):
    """Recheck an independently observed, current-boot parent launch context.

    The delegated runner label is never installed into the child's environment.
    The live kernel boot and actual source checkout are checked on every entry.
    """
    marker_path = out / "r66-r17-trial.json"
    observation_path = out / "r65-r3-runner-observation.json"
    need(marker_path.is_file() and not marker_path.is_symlink()
         and observation_path.is_file() and not observation_path.is_symlink(),
         "delegated_runner_context_required")
    marker, observation = read(marker_path), read(observation_path)
    current_boot = boot()
    need(marker["same_runner"] is True and marker["active_now"] is False
         and marker["future_only"] is True
         and all(marker[key] is value if type(value) is bool else marker[key] == value
                 for key, value in FLAGS.items()),
         "delegated_runner_context_scope")
    need(marker["schema"] == "r66-r17-r11-trial-context-v1"
         and marker["boot"] == child_plan["boot"] == observation["boot"] == current_boot
         and marker["runner"] == child_plan["runner"] == observation["runner"]
         and type(marker["runner"]) is str and bool(marker["runner"]), "delegated_runner_identity")
    need(observation["authority"] is False and observation["execution_permission"] is False
         and observation["production_activation"] is False and observation["diagnostic_only"] is True
         and observation["runner_selection_by_performance"] is False,
         "independent_runner_observation_scope")
    need(marker["runner_observation_sha256"] == h(observation_path.read_bytes())
         and marker["verification_head"] == verification_head()
         and marker["main_blob"] == blob(HERE.read_bytes())
         and marker["helper_source_blobs"] == HELPER_PINS
         and marker["observer_trial"] == observer_spec(marker["trial"])
         and {name: blob((HERE.parent / name).read_bytes()) for name in HELPER_PINS} == HELPER_PINS,
         "delegated_runner_source_binding")
    need(marker["source_root"] == MAIN and marker["source_tree"] == TREE
         and marker["trial"] in ("control", "candidate")
         and marker["plan_sha256"] == child_sha
         and marker["serializer_plan_sha256"] == h((out / selector.PLAN_FILE).read_bytes())
         and marker["parse_plan_sha256"] == parse_live(out)[1], "delegated_runner_plan_binding")
    if "RUNNER_NAME" in os.environ:
        need(marker["runner"] == os.environ["RUNNER_NAME"], "current_runner_disagrees_with_context")
    return marker["runner"]


def serializer_live(out):
    child_plan, child_sha = validated_child_plan(out)
    selector = helper("r66_r17_r11_serializer_selection.py")
    if (out / "r66-r17-trial.json").exists():
        expected = launch_identity(out, child_plan, child_sha, selector)
    else:
        # Only preparation in the unsanitized current job may precede a trial.
        need(bool(os.environ.get("RUNNER_NAME"))
             and child_plan["runner"] == os.environ["RUNNER_NAME"],
             "fresh_parent_runner_required_before_trial")
        expected = os.environ["RUNNER_NAME"]
    return selector.live(out, expected_runner=expected)


def serializer_context(out, trial):
    need(trial in ("control", "candidate"), "serializer_trial")
    plan, plan_sha = serializer_live(out)
    need(plan["selected"] in (None, "SCOPED_FLAT_CHECKED"), "finite_serializer_choice")
    # The original selection stays intact; this orthogonal observer experiment
    # explicitly deploys neither selected serializer, in either arm.
    return "NO_CHANGE", plan_sha


def observer_spec(trial):
    return integration().expected_observer_trial(trial)


def group_budget(configuration, trial):
    return helper("r66_r17_r32_group_bridge.py").budget(selection().budget(configuration), trial)


def observer_live(out):
    marker = out / "r66-r17-trial.json"
    need(marker.is_file() and not marker.is_symlink(), "observer_trial_marker_required")
    row = read(marker)
    expected = observer_spec(row["trial"])
    need(row["observer_trial"] == expected and row["serializer_choice"] == "NO_CHANGE"
         and row["source_root"] == MAIN and row["source_tree"] == TREE
         and row["boot"] == boot() and row["main_blob"] == blob(HERE.read_bytes())
         and row["helper_source_blobs"] == HELPER_PINS,
         "current_sealed_observer_trial")
    _, admission_sha = helper("r66_r17_r20_preflight.py").live(out, row["runner"])
    need(row["R20_admission_sha256"] == admission_sha, "R20_preflight_marker_binding")
    path = HERE.parent / expected["observer_file"]
    need(path.is_file() and not path.is_symlink() and path.resolve() == path
         and blob(path.read_bytes()) == expected["observer_blob"], "observer_current_source")
    return expected


def validated_child_plan(out):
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
    return plan, h(plan_path.read_bytes())


def live_plan(out):
    plan, child_sha = validated_child_plan(out)
    trial_path = out / "r66-r17-trial.json"
    need(trial_path.is_file() and not trial_path.is_symlink(),
         "delegated_runner_context_required")
    trial = read(trial_path)
    need(trial["plan_sha256"] == child_sha
         and trial["trial"] in ("control", "candidate") and trial["boot"] == boot(),
         "trial_binding")
    choice, serializer_sha = serializer_context(out, trial["trial"])
    need(trial["serializer_plan_sha256"] == serializer_sha
         and trial["serializer_choice"] == choice, "serializer_trial_binding")
    observer_live(out)
    # Restore/parse selections and original serialization are identical.
    # The bound type-check implementation and its explicit observer guard differ.
    config = plan.get("selected_config") if plan["selected"] is not None else None
    if config is None:
        config = dict(cap_bytes=0, max_entries=0, audit_every=16)
    need(type(config["cap_bytes"]) is int and config["cap_bytes"] in (0, 4*1024*1024, 8*1024*1024)
         and type(config["max_entries"]) is int and config["max_entries"] in (0, 8, 16, 32)
         and (config["cap_bytes"] == 0) == (config["max_entries"] == 0), "finite_live_config")
    return plan, child_sha, trial["trial"], config


def prepare_trials(out, control):
    need(not control.exists(), "control_path_exists")
    _, admission_sha = helper("r66_r17_r20_preflight.py").live(out, os.environ["RUNNER_NAME"])
    selection().qualify(out)
    plan_path = out / "r66-r17-child-live-plan.json"
    need(plan_path.is_file(), "selection_plan_missing")
    serializer_live(out)
    shutil.copytree(out, control, copy_function=shutil.copy2)
    for directory, trial in ((out, "candidate"), (control, "control")):
        choice, serializer_sha = serializer_context(directory, trial)
        observed = read(directory / "r65-r3-runner-observation.json")
        need(observed["boot"] == boot() and observed["runner"] == os.environ["RUNNER_NAME"],
             "fresh_parent_runner_observed")
        put(directory / "r66-r17-trial.json", dict(schema="r66-r17-r11-trial-context-v1",
            trial=trial, boot=boot(), runner=os.environ["RUNNER_NAME"],
            verification_head=verification_head(), main_blob=blob(HERE.read_bytes()),
            helper_source_blobs=HELPER_PINS, observer_trial=observer_spec(trial),
            R20_admission_sha256=admission_sha,
            runner_observation_sha256=h((directory / "r65-r3-runner-observation.json").read_bytes()),
            parse_plan_sha256=parse_live(directory)[1],
            serializer_choice=choice, serializer_plan_sha256=serializer_sha,
            plan_sha256=h(plan_path.read_bytes()), source_root=MAIN, source_tree=TREE,
            same_runner=True, active_now=False, future_only=True, **FLAGS))
        live_plan(directory)


def child_entry(payload, *arguments):
    """Top-level spawn target; no memo contents are transferred from the parent."""
    integration().run_child(payload, arguments)


def worker(kind, repo, root, out, mode, *args):
    need(kind in ("old", "fresh") and mode in MODES and repo == root
         and os.geteuid() > 0 and bool(sys.flags.optimize) == (mode == "optimized"), "worker_scope")
    p = r15_at()
    p.HERE = HERE
    parse_plan, parse_sha = parse_live(out.parents[2])
    child_plan, child_sha, trial, config = live_plan(out.parents[2])
    serializer_choice, serializer_sha = serializer_context(out.parents[2], trial)
    observer_trial = observer_live(out.parents[2])
    parse_choice = helper("r66_r17_r5_parse_choice.py")
    parse_enabled = parse_plan["selected"] is not None
    parse_config = parse_plan["selected_config"]
    reserved_config = dict(parse_choice.RESERVED_CONFIG)
    entries = reserved_config["max_entries"]
    need(p.PARSE_CAP == parse_choice.RESERVED_CAP == 8*1024*1024 and entries == 16,
         "unchanged_parse_reservation")
    selected_sites = parse_plan["accepted_sites"] if parse_enabled else []
    sites = {filename: site for filename, site in p.parse_sites(root).items()
             if site in selected_sites}
    original = json.loads
    memo = (p.PureJsonParseMemo(original, sites=selected_sites,
        cap_bytes=p.PARSE_CAP, max_entries=entries, min_input_bytes=parse_config["min_input_bytes"])
        if parse_enabled else None)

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

    if parse_enabled:
        memo.bind_dispatch(dispatch)
    m = p.r10_at()
    m.HERE = HERE
    old_r9 = m.r9_at
    allocation = group_budget(config, trial)
    shared_cap, shared_entries = allocation["shared_bytes"], allocation["shared_entries"]
    group_cap, group_entries = allocation["group_bytes"], allocation["group_entries"]
    need(m.RESTORE_CAP + p.PARSE_CAP + shared_cap + config["cap_bytes"] + group_cap == m.TOTAL
         and m.RESTORE_ENTRIES + entries + shared_entries + config["max_entries"] + group_entries == 512,
         "joint_resident_budget")
    bridge = helper("r66_r17_r32_group_bridge.py").ParentBridge(root, out, mode, kind, trial, allocation)
    bridge.install(m)

    parent_cost_module = helper("r66_r17_r10_parent_cost_checkpoints.py")
    cost_context = dict(integration().process_identity(), boot=boot(),
        kind=kind, mode=mode, trial=trial, root_head=MAIN, root_tree=TREE,
        main_blob=blob(HERE.read_bytes()), helper_source_blobs=HELPER_PINS,
        parse_plan_sha256=parse_sha, child_plan_sha256=child_sha,
        serializer_plan_sha256=serializer_sha, serializer_choice=serializer_choice,
        observer_trial=observer_trial)
    parent_checkpoints = parent_cost_module.ParentCostCheckpoints(out, cost_context)
    auxiliary_cost = helper("r66_r17_r8_wrapper_aux_cost_observer.py").WrapperAuxCostObserver(
        p, m, parse_memo=memo, parse_enabled=parse_enabled)
    auxiliary_cost.install()
    parent_checkpoints.bind_aux(auxiliary_cost)
    cost_observers, selftest_hooks = [], []
    final_wrapper_cost = final_auxiliary_cost = final_group = None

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
                original_selftest = module.selftest
                def observed_selftest(r6):
                    result = original_selftest(r6)
                    need(not cost_observers, "one_wrapper_cost_observer")
                    observer = helper("r66_r17_r6_wrapper_cost_observer.py").SharedCostObserver(
                        module, r6, progress_callback=parent_checkpoints.progress, progress_every=1024)
                    observer.install()
                    bridge.bind_r6(r6, observer)
                    cost_observers.append(observer)
                    parent_checkpoints.bind(observer)
                    return result
                module.selftest = observed_selftest
                selftest_hooks.append((module, original_selftest, observed_selftest))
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
    if parse_enabled:
        json.loads = dispatch
    try:
        with integration().intercept_spawns(entry=child_entry, root=root, out=out,
                mode=mode, kind=kind, config=config, plan_sha256=child_sha, trial=trial,
                serializer_choice=serializer_choice, serializer_plan_sha256=serializer_sha,
                parse_plan_sha256=parse_sha, observer_trial=observer_trial):
            m.worker(kind, repo, root, out, mode, *args)
    except BaseException:
        failed = True
        raise
    finally:
        stats = None
        try:
            final_group = bridge.finish(failed)
            need(final_group["status"] == "PASS", "R32_group_attachment:" + str(final_group["error"]))
            need(len(cost_observers) == 1, "actual_wrapper_observer_installed")
            parent_checkpoints.finish(failed)
            final_wrapper_cost = cost_observers[0].report()
            final_auxiliary_cost = auxiliary_cost.report()
            p.parse_sites(root)
            if parse_enabled:
                stats = memo.report()
                need(json.loads is dispatch and memo.active(), "parent_dispatch_identity")
                need(stats["hits"] > 0 and stats["original_rechecks"] > 0
                     and stats["entries"] <= entries and stats["peak_accounted_cache_bytes"] <= p.PARSE_CAP,
                     "parent_reuse_retained")
            else:
                need(memo is None and json.loads is original, "NO_CHANGE_original_parser_retained")
                stats = parse_choice.empty_stats()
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
                    serializer_plan_sha256=serializer_sha, serializer_choice=serializer_choice,
                    observer_trial=observer_trial, parse_source_pins=p.PARSE_SOURCES, helper_source_blobs=HELPER_PINS,
                    selected_sites=selected_sites, selected_parse_config=parse_config,
                    parse_cache_enabled=parse_enabled, parse_dispatch_installed=parse_enabled,
                    parse_reservation_only=not parse_enabled, reserved_parse_config=reserved_config,
                    child_config=config, worker_exception=failed, worker_cpu_ns=time.process_time_ns()-start,
                    wrapper_cost_observation=final_wrapper_cost,
                    wrapper_aux_cost_observation=final_auxiliary_cost,
                    parent_cost_prefix_file=parent_checkpoints.path.name,
                    parent_cost_prefix_only=True, cost_observer_cpu_in_original_cycle=True,
                    stats=stats, audit_error=error, parse_bytes=p.PARSE_CAP, parse_entries=entries,
                    shared_bytes=shared_cap, shared_entries=shared_entries,
                    group_bytes=group_cap, group_entries=group_entries, root_group=final_group,
                    restore_bytes=m.RESTORE_CAP, restore_entries=m.RESTORE_ENTRIES,
                    combined_cache_bytes=m.TOTAL, combined_cache_entries=512,
                    cache_process_local=True, current_read_checks_skipped=False,
                    canonical_checks_skipped=False, qualification_results_cached=False,
                    full_native_oracle_required=True, **FLAGS))
            finally:
                try:
                    for observer in reversed(cost_observers):
                        observer.close()
                finally:
                    try:
                        for module, original_selftest, installed_selftest in reversed(selftest_hooks):
                            need(module.selftest is installed_selftest, "selftest_hook_identity")
                            module.selftest = original_selftest
                    finally:
                        try:
                            auxiliary_cost.close()
                        finally:
                            parent_checkpoints.close()
                            if memo is not None:
                                memo.clear()


def audit_trial(repo, ref, hist, root, out):
    p = r15_at()
    m = p.r10_at()
    m.HERE = HERE
    plan, child_sha, trial, config = live_plan(out)
    serializer_choice, serializer_sha = serializer_context(out, trial)
    observer_trial = observer_live(out)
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
    parse_plan, parse_sha = parse_live(out)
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
                 and result["serializer_plan_sha256"] == serializer_sha
                 and result["serializer_choice"] == serializer_choice
                 and result["observer_trial"] == observer_trial
                 and result["child_config"] == config and result["parse_source_pins"] == p.PARSE_SOURCES
                 and result["audit_error"] is None
                 and result["helper_source_blobs"] == HELPER_PINS, "parent_report_binding")
            worker_binding = helper("r66_r17_r5_parent_worker_binding.py").audit_parent_worker(
                directory, kind, mode, boot(), result["pid"])
            parse_choice = helper("r66_r17_r5_parse_choice.py")
            parse_enabled = parse_plan["selected"] is not None
            entries = parse_choice.RESERVED_CONFIG["max_entries"]
            need(result["parse_cache_enabled"] is parse_enabled
                 and result["parse_dispatch_installed"] is parse_enabled
                 and result["parse_reservation_only"] is (not parse_enabled)
                 and result["reserved_parse_config"] == parse_choice.RESERVED_CONFIG
                 and result["selected_parse_config"] == parse_plan["selected_config"]
                 and result["selected_sites"] == (parse_plan["accepted_sites"] if parse_enabled else []),
                 "original_parse_choice_or_NO_CHANGE_binding")
            if parse_enabled:
                need(st["hits"] > 0 and st["original_rechecks"] > 0, "admitted_parse_reuse")
            else:
                need(st == parse_choice.empty_stats(), "NO_CHANGE_no_parser_cache_or_invented_counts")
            need(result["parse_bytes"] == p.PARSE_CAP and result["parse_entries"] == entries
                 and result["restore_bytes"] == m.RESTORE_CAP and result["restore_entries"] == m.RESTORE_ENTRIES
                 and result["shared_bytes"] == group_budget(config, trial)["shared_bytes"]
                 and result["shared_entries"] == group_budget(config, trial)["shared_entries"]
                 and result["group_bytes"] == group_budget(config, trial)["group_bytes"]
                 and result["group_entries"] == group_budget(config, trial)["group_entries"]
                 and st["peak_accounted_cache_bytes"] <= result["parse_bytes"]
                 and sh["peak_accounted_cache_bytes"] <= result["shared_bytes"]
                 and re["peak_accounted_cache_bytes"] <= result["restore_bytes"]
                 and st["entries"] <= entries and sh["entries"] <= result["shared_entries"]
                 and re["entries"] <= result["restore_entries"], "parent_repartition_bound")
            group = helper("r66_r17_r32_group_bridge.py").audit_group(result["root_group"],
                trial, mode, kind, result["pid"], boot(), group_budget(config, trial))
            children = integration().audit_child_reports(root, directory, mode, kind,
                config, child_sha, trial, result["pid"],
                serializer_choice=serializer_choice, serializer_plan_sha256=serializer_sha,
                parse_plan_sha256=parse_sha)
            need(sum(x["peak_accounted_cache_bytes"] for x in (st, sh, re))
                 + children["peak_accounted_cache_bytes"] + group["stats"].get("peak_bytes",0) <= 64*1024*1024
                 and sum(x["entries"] for x in (st, sh, re)) + children["entries"]
                     + group["stats"].get("peak_entries",0) <= 512,
                 "simultaneous_parent_child_bound")
            rows[kind+"-"+mode] = dict(report_sha256=h(path.read_bytes()), parent_stats=st,
                shared_stats=sh, restoration_stats=re, child=children,
                original_worker_binding=worker_binding, group=group)
    result = dict(schema="r66-r17-trial-audit-v1", trial=trial, whole_cycle_cpu_usec=cpus,
        fixed_execution_root=MAIN, fixed_execution_tree=TREE, observed_main=OBSERVED_MAIN,
        boot=boot(), runner=os.environ["RUNNER_NAME"], original_native_oracle_completed=True,
        source_pins=HELPER_PINS, parent_child_reports=rows, raw_oracle=current,
        headroom_target_usec=HEADROOM, headroom_observed=all(x <= HEADROOM for x in cpus.values()),
        child_plan_sha256=child_sha, child_config=config,
        serializer_plan_sha256=serializer_sha, serializer_choice=serializer_choice,
        observer_trial=observer_trial, shared_total_cap_bytes=64*1024*1024,
        shared_total_cap_entries=512, current_reads_preserved=True, **FLAGS)
    put(out/"r66-r17-trial-audit.json", result)
    return result


def finish(repo, ref, hist, root, out, control):
    helper("r66_r17_r32_cost_audit.py").audit(sys.modules[__name__], root, out, control)
    return helper("r66_r17_r32_trial_audit.py").finish_r4(
        sys.modules[__name__], repo, ref, hist, root, out, control,
        out / "r66-r17-r4-trial-outcomes.json")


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


def boundary_probe(out, mode):
    need(mode in MODES and bool(sys.flags.optimize) == (mode == "optimized"), "probe_mode")
    before = dict(os.environ)
    child, child_sha, trial, _ = live_plan(out)
    _, parse_sha = parse_live(out)
    p = r15_at()
    m = p.r10_at()
    m.live_plan(out)
    serializer, serializer_sha = serializer_live(out)
    choice, repeated_sha = serializer_context(out, trial)
    need(repeated_sha == serializer_sha and choice == "NO_CHANGE",
         "probe_serializer_context")
    need(dict(os.environ) == before, "probe_environment_unchanged")
    return dict(schema="r66-r17-r11-runner-boundary-probe-v1", status="PASS",
        trial=trial, mode=mode, boot=boot(), runner=child["runner"],
        serializer_selected=serializer["selected"], actual_serializer_choice=choice,
        observer_trial=observer_live(out), child_plan_sha256=child_sha,
        serializer_plan_sha256=serializer_sha, parse_plan_sha256=parse_sha,
        trial_receipt_sha256=h((out / "r66-r17-trial.json").read_bytes()),
        environment_runner_present="RUNNER_NAME" in os.environ, raw_oracle_executed=False)


if __name__ == "__main__":
    command = sys.argv[1]
    if command == "boundary-probe":
        print(json.dumps(boundary_probe(Path(sys.argv[2]).resolve(), sys.argv[3]), **KW))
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
        parse_live(out)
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
        result["bounded_observer_mechanism"] = integration().observer_selftest()
        result["parent_checkpoint_mechanism"] = helper("r66_r17_r10_parent_cost_checkpoints.py").selftest()
        print(json.dumps(result, **KW))
    else:
        raise ValueError("r66r17:command")

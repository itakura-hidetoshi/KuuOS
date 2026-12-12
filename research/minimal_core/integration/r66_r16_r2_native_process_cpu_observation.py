"""R66 R16 R2: lower-density observation of the unchanged R15 Native cycle.

The failed 100 ms R16 trial is retained. Only the next observation interval
changes to 1000 ms; Native limits, source bytes, semantics, selection and
qualification checks remain unchanged. Diagnostic completion grants no
Native authority and does not satisfy the separate 135 CPU-second goal.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import importlib.util
import json
import os
import sys
from pathlib import Path

HERE = Path(__file__).resolve()
R16_SOURCE = "r66_r16_native_process_cpu_observation.py"
R16_BLOB = "cdcb2b67ef2cd5aaf8bbefe839cb1d8fd0efd0b3"
PARENT = "74ecc59c3830426f5be0c2b27ff0bfe348298a3f"
PARENT_TREE = "9551ca6bb58d3895e3c78391124be409ad9fbe97"
TESTED = "7eb7bf0547f09bda202f4f869741e61bc7f7bf35"
TESTED_TREE = "e76b36f57ff45ab061d2b9bfa2346236cb13a01f"
SUBTREE = "a523d164ad0fd82dcba38b753e740ee261a90137"
REL = "research/minimal_core/evidence/integration/central-core-native-r66-r16-native-process-cpu-observation-48981133872-1/"
RECEIPT_BLOB = "e8f253461d6a464df0c58b49aac197aa4617bac5"
ZIP_SHA256 = "126e1dcbf3e2a93159baca068af8f766a450317777d0de748e54fdd1b88713e8"
ARTIFACT = 16620201689
OLD_BOOT = "920febc5-da37-4fa6-9531-5b22b8dc63bb"
OLD_RUNNER = "GitHub Actions 1000449222"
MODES = ("normal", "optimized")
FLAGS = dict(authority=False, execution_permission=False, production_activation=False,
             current_native_execution_eligibility="HOLD", candidate_certified=False,
             current_main_certified=False, independent_runner_certified=False,
             performance_certified=False, qualification_certified=False)
KW = dict(sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False)


def need(ok, why):
    if not ok:
        raise ValueError("r66r16r2:" + why)


def h(data):
    return hashlib.sha256(data).hexdigest()


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def read(path):
    return json.loads(path.read_bytes())


def put(path, document):
    with path.open("xb") as stream:
        stream.write((json.dumps(document, **KW) + "\n").encode())
        stream.flush()
        os.fsync(stream.fileno())


def load_prior(*, configured=False):
    path = HERE.parent / R16_SOURCE
    need(path.is_file() and not path.is_symlink() and path.resolve() == path
         and blob(path.read_bytes()) == R16_BLOB, "retained_R16_source")
    spec = importlib.util.spec_from_file_location("r66_r16_r2_retained", path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return r16_r2_interval_adapter(module, HERE) if configured else module

"""R16 R2: change only the frozen observer's sampling interval to 1000 ms.

Root supplies the freshly imported, blob-checked R16 module and the current
R2 source path. Call r16_r2_interval_adapter(base, HERE) in BOTH observe and
sample CLI invocations. A parent-only patch would be lost across sample exec.
Historical R16 audits must use an unconfigured import, retaining 100 ms.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
from pathlib import Path

_R16_R2_BASE_SOURCE = "r66_r16_native_process_cpu_observation.py"
_R16_R2_BASE_BLOB = "cdcb2b67ef2cd5aaf8bbefe839cb1d8fd0efd0b3"
_R16_R2_TARGET_SOURCE = "r66_r15_parse_slot_rebalance.py"
_R16_R2_TARGET_BLOB = "5fcbecba09bdc4c777ce155e0117c4acd2a4559a"
_R16_R2_INTERVAL_MS = 1000
_R16_R2_BOUNDS = dict(
    interval_ms=1000, max_samples=3000, max_pids=128, max_records=100000,
    byte_cap=16777216, observer_cpu_limit_ns=10000000000,
    observer_wall_limit_ns=300000000000, max_tasks_per_pid=64,
    command_line_read_byte_cap=65536, proc_field_limits_are_bounded=True,
)


def _r16_r2_adapter_need(value, reason):
    if not value:
        raise ValueError("r16r2_interval:" + reason)


def _r16_r2_adapter_blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def r16_r2_interval_configuration():
    return dict(
        schema="r66-r16-r2-observer-interval-adapter-v1",
        base_source=_R16_R2_BASE_SOURCE, base_blob=_R16_R2_BASE_BLOB,
        target_source=_R16_R2_TARGET_SOURCE, target_blob=_R16_R2_TARGET_BLOB,
        prior_interval_ms=100, interval_ms=_R16_R2_INTERVAL_MS,
        unchanged_other_bounds={k: v for k, v in _R16_R2_BOUNDS.items() if k != "interval_ms"},
        expected_stream_bounds=dict(_R16_R2_BOUNDS),
        target_native_source_modified=False, target_native_arguments_modified=False,
        cache_algorithm_modified=False, CPU_guarantee_from_interval=False,
        whole_cycle_cpu_limit_usec=180000000, whole_cycle_wall_limit_ns=240000000000,
        research_headroom_target_usec=135000000,
        required_role_coverage_gate_unchanged=True,
        short_lived_descendants_may_be_missing=True,
        authority=False, execution_permission=False, production_activation=False,
        performance_certified=False, qualification_certified=False,
    )


def r16_r2_interval_adapter(base, here):
    """Configure one fresh fixed R16 import for current R2 observe/sample/finish.

    Only interval_ms changes inside the sampler. HERE must point to the R2
    executable so its separate sample process re-applies this same adapter.
    Frozen R16 files and the unchanged R15 outer source are never rewritten.
    """
    source = Path(base.__file__).resolve()
    here = Path(here).resolve()
    _r16_r2_adapter_need(source.name == _R16_R2_BASE_SOURCE
        and not source.is_symlink() and source.is_file()
        and _r16_r2_adapter_blob(source.read_bytes()) == _R16_R2_BASE_BLOB,
        "frozen_R16_source")
    _r16_r2_adapter_need(here.parent == source.parent and here != source
        and base.HERE == source and base.R15_SOURCE == _R16_R2_TARGET_SOURCE
        and base.R15_BLOB == _R16_R2_TARGET_BLOB,
        "fresh_import_and_same_source_directory")
    original = base.run_r16_process_observer
    validate = base._r16_validate_stream
    _r16_r2_adapter_need(original.__globals__ is base.__dict__
        and validate.__globals__ is base.__dict__
        and original.__code__.co_filename == str(source)
        and validate.__code__.co_filename == str(source), "original_function_origin")

    def observer(**keywords):
        _r16_r2_adapter_need("interval_ms" not in keywords
            or type(keywords["interval_ms"]) is int
            and keywords["interval_ms"] == _R16_R2_INTERVAL_MS,
            "fixed_interval")
        for name in ("max_samples", "max_pids", "max_records", "byte_cap",
                     "observer_cpu_limit_ns", "observer_wall_limit_ns"):
            _r16_r2_adapter_need(name not in keywords
                or type(keywords[name]) is int and keywords[name] == _R16_R2_BOUNDS[name],
                "unchanged_bound:" + name)
        return original(**dict(keywords, interval_ms=_R16_R2_INTERVAL_MS))

    def validate_current(observation, ledger, cycle):
        result = validate(observation, ledger, cycle)
        _r16_r2_adapter_need(observation["header"]["bounds"] == _R16_R2_BOUNDS,
                            "exact_current_interval_and_bounds")
        return result

    base.run_r16_process_observer = observer
    base._r16_validate_stream = validate_current
    base.HERE = here
    return base

"""Pure saved-evidence audit of the failed R16 100-ms observation run.

audit_failed_r16(old_module, prior_path) receives the unconfigured, pinned R16
module. It uses explicit saved identity and saved clock order; it never calls
boot(), finish(), the current-role entry point, or the full Native oracle.
The caller separately checks the exact Git/ZIP archive and retained ancestry.
All required mismatches raise. Expected missing completion records remain
missing, and a successful failure audit does not promote the failed run.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import json
import os
from pathlib import Path

_R16R2_FAILED_BOOT = "920febc5-da37-4fa6-9531-5b22b8dc63bb"
_R16R2_FAILED_RUNNER = "GitHub Actions 1000449222"
_R16R2_FAILED_HEAD = "7eb7bf0547f09bda202f4f869741e61bc7f7bf35"
_R16R2_FAILED_SOURCE_BLOB = "cdcb2b67ef2cd5aaf8bbefe839cb1d8fd0efd0b3"
_R16R2_FAILED_SOURCE_SHA = "32aff7bb2bbd23f842593ff451bd31f85f3edfc6440b96605e93a68099e1570e"
_R16R2_FAILED_PLAN = "d4b11a173501bd3f0ac992392391786c343e0cff2126f9c69bc566247d7a22de"
_R16R2_FAILED_FROZEN = "3a2de8c6760d667b69b8ea578293e0b88cfb627a8280e4208e1d48faf264f16e"
_R16R2_FAILED_R15_BLOB = "5fcbecba09bdc4c777ce155e0117c4acd2a4559a"
_R16R2_FAILED_R15_SHA = "a3275a9985942bd71a2f65dea51b5d9c319a90fd281463ae113b10658693165a"
_R16R2_FAILED_ROOT = "78697db8eae1471c7291e5d3c8d204175c529a73"
_R16R2_FAILED_TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
_R16R2_FAILED_MAIN = "0f1bc92f4460aec84d1265eb9a298633069d36a9"
_R16R2_FAILED_MAIN_TREE = "d1f9303f564da69af3b3d9681952a47230fe4779"
_R16R2_FAILED_CPU = dict(normal=173360855, optimized=179797388)
_R16R2_FAILED_INCLUSIVE_CPU = dict(normal=175104459, optimized=181599459)
_R16R2_FAILED_NATIVE_WALL = dict(normal=173020276020, optimized=177331822748)
_R16R2_FAILED_LEDGER_WALL = dict(normal=173393009475, optimized=177654269141)
_R16R2_FAILED_SAMPLES = dict(normal=15149, optimized=15450)
_R16R2_FAILED_ROUNDS = dict(normal=1717, optimized=1759)
_R16R2_FAILED_BOUNDS = dict(interval_ms=100, max_samples=3000, max_pids=128,
    max_records=100000, byte_cap=16777216, observer_cpu_limit_ns=10000000000,
    observer_wall_limit_ns=300000000000, max_tasks_per_pid=64,
    command_line_read_byte_cap=65536, proc_field_limits_are_bounded=True)
_R16R2_FAILED_ABSENT = (
    "r66-r16-result.json", "r66-r16-role-cpu-audit.json", "r66-r15-cycle-audit.json",
    "r66-r15-result.json", "r66-r15-oracle-scope.json", "r66-r10-result.json",
    "r66-result.json", "r65-r6-result.json", "result.json",
)


def _r16r2_failed_need(value, reason):
    if not value:
        raise ValueError("r16r2_prior:" + reason)


def _r16r2_failed_sha(data):
    return hashlib.sha256(data).hexdigest()


def _r16r2_failed_blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def audit_failed_r16(old_module, prior_path):
    """Reconstruct this known failure; never issue a completed Native result."""
    prior = Path(prior_path).resolve()
    source = Path(old_module.__file__)
    _r16r2_failed_need(source.is_absolute() and source.resolve() == source
        and source.is_file() and not source.is_symlink()
        and source.name == "r66_r16_native_process_cpu_observation.py"
        and old_module.HERE == source
        and _r16r2_failed_blob(source.read_bytes()) == _R16R2_FAILED_SOURCE_BLOB
        and _r16r2_failed_sha(source.read_bytes()) == _R16R2_FAILED_SOURCE_SHA,
        "unconfigured_retained_R16_source")
    for name in ("r16_read_observation", "_r16_charge", "_r16_role_histories",
                 "_r16_role_invocation", "run_r16_process_observer", "_r16_validate_stream"):
        function = getattr(old_module, name)
        _r16r2_failed_need(function.__globals__ is old_module.__dict__
            and function.__code__.co_filename == str(source), "retained_function_origin:" + name)
    _r16r2_failed_need(old_module.MAIN == _R16R2_FAILED_ROOT and old_module.TREE == _R16R2_FAILED_TREE
        and old_module.OBSERVED_MAIN == _R16R2_FAILED_MAIN
        and old_module.OBSERVED_MAIN_TREE == _R16R2_FAILED_MAIN_TREE
        and old_module.R15_BLOB == _R16R2_FAILED_R15_BLOB
        and (old_module.CPU_LIMIT_USEC, old_module.WALL_LIMIT_NS, old_module.HEADROOM_TARGET)
        == (180000000, 240000000000, 135000000), "retained_policy_unchanged")
    for name in _R16R2_FAILED_ABSENT:
        _r16r2_failed_need(not (prior / name).exists() and not (prior / name).is_symlink(),
                           "expected_completion_record_absent:" + name)
    evidence = old_module._R16RoleEvidence(prior)
    plan = evidence.read("r66-r15-live-plan.json")
    frozen = evidence.read("r66-r15-frozen.json")
    _r16r2_failed_need(evidence.rows["r66-r15-live-plan.json"]["sha256"] == _R16R2_FAILED_PLAN
        and evidence.rows["r66-r15-frozen.json"]["sha256"] == _R16R2_FAILED_FROZEN
        and plan["frozen_sha256"] == _R16R2_FAILED_FROZEN
        and plan["boot"] == frozen["boot"] == _R16R2_FAILED_BOOT
        and plan["runner"] == frozen["runner"] == _R16R2_FAILED_RUNNER
        and plan["selected"] == frozen["selected"] == "capacity16_min4096"
        and plan["selected_config"] == frozen["selected_config"]
        == dict(max_entries=16, min_input_bytes=4096)
        and plan["status"] == "ADMITTED_FOR_BOUNDED_LIVE_TRIAL"
        and plan["rollback_performed"] is False
        and plan["budget"] == dict(parse_bytes=8388608, parse_entries=16,
            restore_bytes=8388608, restore_entries=16, shared_bytes=50331648, shared_entries=480)
        and plan["canonical_scoped_live_reexecution_certified"]
        is plan["independent_runner_certified"] is False, "saved_R16_R15_plan")
    binding = evidence.read("r65-formal-candidate-binding.json")
    _r16r2_failed_need(binding["candidate_commit"] == binding["wire_subject_head"] == _R16R2_FAILED_ROOT
        and binding["candidate_tree"] == _R16R2_FAILED_TREE
        and binding["verification_head"] == _R16R2_FAILED_HEAD, "saved_root_candidate_binding")

    modes, role_keys, extra_hashes = {}, set(), {}
    for mode in ("normal", "optimized"):
        stream_name = "r66-r16-process-" + mode + ".jsonl"
        ledger_name = "r66-r16-observer-budget-" + mode + ".json"
        cycle_name = "r65-cycle-" + mode + ".json"
        observation = old_module.r16_read_observation(prior / stream_name)
        _r16r2_failed_need(observation["status"] == "COMPLETE_STREAM"
            and observation["errors"] == [] and observation["stream_sha256_complete"] is True
            and observation["sample_records"] == _R16R2_FAILED_SAMPLES[mode]
            and observation["gap_records"] == 16 and len(observation["processes"]) == 17,
            "complete_saved_stream:" + mode)
        # This private API accepts historical boot explicitly. The public
        # current-run role audit and the time.monotonic_ns()-bound validator
        # are intentionally not used for saved evidence.
        header, index, stream_binding = old_module._r16_role_histories(
            observation, mode, _R16R2_FAILED_BOOT, prior)
        terminal = observation["terminal"]
        ledger, cycle = evidence.read(ledger_name), evidence.read(cycle_name)
        _r16r2_failed_need(header["bounds"] == _R16R2_FAILED_BOUNDS
            and header["clock_ticks_per_second"] == 100
            and header["source"]["git_blob"] == _R16R2_FAILED_R15_BLOB
            and header["source"]["sha256"] == _R16R2_FAILED_R15_SHA
            and header["source"] == terminal["source_after"]
            and terminal["source_pin_rechecked"] is terminal["target_exec_observed"] is True
            and terminal["source_after_error"] is terminal["stream_write_error"] is None
            and terminal["sampling_status"] == "COMPLETE" and terminal["sampling_stop_reason"] is None
            and terminal["sample_rounds"] == _R16R2_FAILED_ROUNDS[mode]
            and terminal["bound_process_identities"] == terminal["pid_discovery_attempts"] == 17,
            "saved_sampling_policy_and_source:" + mode)
        _r16r2_failed_need(ledger["schema"] == "r66-r16-inclusive-observer-budget-v1"
            and ledger["mode"] == cycle["mode"] == header["mode"] == mode
            and ledger["boot"] == cycle["boot"] == header["boot"] == terminal["boot"] == _R16R2_FAILED_BOOT
            and ledger["runner"] == _R16R2_FAILED_RUNNER
            and ledger["verification_head"] == _R16R2_FAILED_HEAD
            and ledger["fixed_execution_root"] == _R16R2_FAILED_ROOT
            and ledger["fixed_execution_tree"] == _R16R2_FAILED_TREE
            and ledger["observed_main"] == _R16R2_FAILED_MAIN
            and ledger["observed_main_tree"] == _R16R2_FAILED_MAIN_TREE
            and ledger["observer_source_blob"] == _R16R2_FAILED_SOURCE_BLOB
            and ledger["target_R15_source_blob"] == _R16R2_FAILED_R15_BLOB
            and ledger["plan_sha256"] == _R16R2_FAILED_PLAN
            and ledger["stream_sha256"] == stream_binding["sha256"] == observation["stream_sha256"]
            and ledger["native_cycle_sha256"] == evidence.rows[cycle_name]["sha256"],
            "saved_ledger_source_hashes_and_plan:" + mode)
        _r16r2_failed_need(header["collector_pid"] == terminal["collector_pid"] == ledger["collector_pid"]
            and header["collector_start_ticks"] == terminal["collector_start_ticks"] == ledger["collector_start_ticks"]
            and header["target_pid"] == terminal["target_pid"] == ledger["target_pid"] == cycle["observer_pid"]
            and header["target_start_ticks"] == terminal["target_start_ticks"] == ledger["target_start_ticks"]
            and 0 < header["collector_start_ticks"] <= header["target_start_ticks"]
            and len({ledger["launcher_pid"], header["collector_pid"], header["target_pid"]}) == 3
            and ledger["collector_exit_code"] == os.waitstatus_to_exitcode(ledger["collector_wait_status"]) == 0,
            "saved_launcher_collector_target_identity:" + mode)
        target_key = header["target_pid"], header["target_start_ticks"]
        _r16r2_failed_need(target_key in index
            and index[target_key]["discovery_parent"]
            == dict(pid=header["collector_pid"], start_ticks=header["collector_start_ticks"])
            and index[target_key]["first"]["ppid"] == header["collector_pid"],
            "saved_target_parent_binding:" + mode)
        wait = terminal["target_wait4"]
        _r16r2_failed_need(wait == ledger["target_wait4"] and wait["pid"] == header["target_pid"]
            and wait["exit_code"] == ledger["target_exit_code"] == terminal["target_exit_code"] == 0
            and os.waitstatus_to_exitcode(wait["wait_status"]) == 0
            and terminal["target_wait4_complete"] is True
            and ledger["start_ns"] <= header["collector_started_monotonic_ns"] <= cycle["start_ns"]
            <= cycle["end_ns"] <= wait["finished_monotonic_ns"]
            <= terminal["collector_finished_monotonic_ns"] <= ledger["end_ns"]
            and terminal["collector_elapsed_ns_through_prepublication"]
            == terminal["collector_finished_monotonic_ns"] - header["collector_started_monotonic_ns"]
            and ledger["end_ns"] - ledger["start_ns"] == ledger["elapsed_ns"] == _R16R2_FAILED_LEDGER_WALL[mode]
            and cycle["end_ns"] - cycle["start_ns"] == cycle["elapsed_ns"] == _R16R2_FAILED_NATIVE_WALL[mode],
            "saved_clock_order_only:" + mode)
        for item in index.values():
            _r16r2_failed_need(header["collector_started_monotonic_ns"] <= item["first"]["stat_before_ns"]
                <= item["last"]["monotonic_ns"] <= terminal["collector_finished_monotonic_ns"],
                "sample_within_saved_collector_clock:" + mode)
        _r16r2_failed_need(header["pre_exec_target_identity_bound"] is header["single_direct_child_required"] is True
            and terminal["target_killed_by_observer"] is terminal["observer_cpu_subtracted_from_native"]
            is terminal["native_cpu_counter_rewritten"] is terminal["native_limits_changed"] is False
            and header["current_native_code_modified"] is header["cache_algorithm_modified"] is False,
            "retained_unchanged_native_scope:" + mode)
        _r16r2_failed_need(cycle["limits"] == dict(cpu_usec=180000000, wall_ns=240000000000)
            and cycle["poll_interval_ms"] == 20 and cycle["exit_code"] == 0 and cycle["refusal"] is None
            and cycle["drained"] is True and cycle["kill_issued"] is False and cycle["remaining_child_groups"] == {}
            and cycle["total_cpu_usec"] == _R16R2_FAILED_CPU[mode]
            and 0 < cycle["total_cpu_usec"] <= 180000000
            and 0 < cycle["elapsed_ns"] <= 240000000000, "saved_original_cycle_record:" + mode)
        charge = old_module._r16_charge(cycle["total_cpu_usec"], ledger["collector_wait4_raw"],
                                       wait, ledger["charge"]["launcher_own_cpu_ns"])
        _r16r2_failed_need(charge == ledger["charge"]
            and charge["collector_wait4"] == ledger["collector_wait4_raw"]
            and charge["inclusive_cpu_upper_usec"] == _R16R2_FAILED_INCLUSIVE_CPU[mode]
            and ledger["cpu_limit_usec"] == 180000000 and ledger["wall_limit_ns"] == 240000000000
            and ledger["cpu_pass"] is (mode == "normal") and ledger["wall_pass"] is True
            and ledger["observer_budget_included"] is ledger["observer_completed"] is True
            and ledger["identity_error"] is None and ledger["headroom_target_usec"] == 135000000
            and ledger["inclusive_headroom_observed"] is False
            and all(ledger[key] is False for key in ("candidate_certified", "current_main_certified",
                "independent_runner_certified", "performance_certified", "qualification_certified",
                "authority", "execution_permission", "production_activation")),
            "exact_prior_inclusive_failure_preserved:" + mode)
        roles = {}
        for kind in ("old", "fresh"):
            role = old_module._r16_role_invocation(evidence, header, index, mode, kind)
            _r16r2_failed_need(role["status"] == "ROLE_BINDINGS_OBSERVED"
                and role["required_wrapper_and_native_coverage"] is True, "prior_required_role_pair:" + mode + ":" + kind)
            prefix = "reexecution/replay/" + ("crash" if kind == "old" else "fresh") + "/"
            parse = evidence.read(prefix + "r66-r15-parse-" + mode + ".json")
            _r16r2_failed_need(parse["plan_sha256"] == _R16R2_FAILED_PLAN
                and parse["selected_config"] == plan["selected_config"], "prior_role_plan_binding")
            for name in ("wrapper", "native_worker"):
                row = role[name]
                identity, cpu = row["identity"], row["cpu"]
                key = identity["boot"], identity["pid"], identity["start_ticks"]
                _r16r2_failed_need(key not in role_keys and identity["boot"] == _R16R2_FAILED_BOOT
                    and row["binding_status"] == "BOUND" and row["parent_identity_observed"] is True
                    and cpu["samples"] >= 2 and cpu["first_monotonic_ns"] < cpu["last_monotonic_ns"]
                    and cpu["own_cpu_is_lower_bound"] is True
                    and cpu["reaped_children_counters_added_to_own_cpu"] is False
                    and cpu["exact_function_phase_cpu_observed"] is False, "prior_role_lower_bound_scope")
                role_keys.add(key)
            roles[kind] = role
        extra_hashes[stream_name] = stream_binding
        modes[mode] = dict(boot=_R16R2_FAILED_BOOT, stream=stream_binding,
            sampling_interval_ms=100, process_identities=17, sample_records=observation["sample_records"],
            gap_records=observation["gap_records"], sample_rounds=terminal["sample_rounds"],
            target_identity=dict(pid=header["target_pid"], start_ticks=header["target_start_ticks"]),
            collector_identity=dict(pid=header["collector_pid"], start_ticks=header["collector_start_ticks"]),
            saved_clock_order_checked=True, current_clock_comparison_performed=False,
            original_cycle_cpu_usec=cycle["total_cpu_usec"], original_cycle_wall_ns=cycle["elapsed_ns"],
            original_cycle_exit_code=0, original_cycle_refusal=None, charge=charge,
            inclusive_cpu_pass=ledger["cpu_pass"], inclusive_wall_pass=True,
            inclusive_cpu_excess_usec=max(0, charge["inclusive_cpu_upper_usec"] - 180000000),
            observer_ledger_wall_ns=ledger["elapsed_ns"], invocations=roles)
    _r16r2_failed_need(len(role_keys) == 8
        and modes["normal"]["inclusive_cpu_pass"] is True
        and modes["optimized"]["inclusive_cpu_pass"] is False
        and modes["optimized"]["inclusive_cpu_excess_usec"] == 1599459,
        "failed_run_outcome_not_reclassified")
    return dict(schema="r66-r16-r2-prior-failed-run-audit-v1",
        status="SAVED_R16_FAILURE_REDERIVED", prior_R16_remains_failed=True,
        tested_R16_head=_R16R2_FAILED_HEAD, retained_R16_source_blob=_R16R2_FAILED_SOURCE_BLOB,
        historical_boot=_R16R2_FAILED_BOOT, historical_runner=_R16R2_FAILED_RUNNER,
        explicit_saved_identity=True, current_boot_substituted=False, current_clock_used=False,
        current_live_reexecution=False, original_full_native_oracle_called=False,
        tested_R16_full_native_oracle_completion_available=False,
        missing_completion_records=list(_R16R2_FAILED_ABSENT),
        successful_failure_audit_is_not_diagnostic_completion=True,
        required_wrapper_worker_pairs_bound=4, required_distinct_role_identities=8,
        lower_bound_cpu_scope_retained=True, all_descendant_cpu_complete=False,
        exact_function_phase_cpu_observed=False, modes=modes,
        evidence=evidence.rows, streams=extra_hashes,
        fixed_execution_root=_R16R2_FAILED_ROOT, fixed_execution_tree=_R16R2_FAILED_TREE,
        observed_main=_R16R2_FAILED_MAIN, observed_main_tree=_R16R2_FAILED_MAIN_TREE,
        native_cpu_limit_usec=180000000, native_wall_limit_ns=240000000000,
        retained_headroom_target_usec=135000000, retained_sampling_interval_ms=100,
        new_candidate_selected=None, performance_certified=False, qualification_certified=False,
        current_main_certified=False, canonical_scoped_live_reexecution_certified=False,
        independent_runner_certified=False, authority=False, execution_permission=False,
        production_activation=False, current_native_execution_eligibility="HOLD")

def parent(repo, root, out, archive):
    previous = load_prior()
    m = previous.r10_at()
    r = m.r9_at()
    need(r.rev(repo, "HEAD^") == PARENT and r.rev(repo, PARENT + "^{tree}") == PARENT_TREE
         and r.rev(repo, PARENT + "^") == TESTED
         and r.rev(repo, TESTED + "^{tree}") == TESTED_TREE
         and r.rev(repo, TESTED + "^") == previous.PARENT
         and all(r.rev(repo, ref + ":" + REL.rstrip("/")) == SUBTREE
                 for ref in (PARENT, "HEAD")), "R2_parent_lineage")
    for ref in ("HEAD", PARENT, TESTED):
        need(r.rev(repo, ref + ":" + previous.D + R16_SOURCE) == R16_BLOB,
             "unchanged_R16_source:" + ref)
    need(previous.boot() != OLD_BOOT and os.environ["RUNNER_NAME"] != OLD_RUNNER,
         "fresh_R2_runner_identity")
    r.candidate_check(root)
    r.fixture_check(root, out / "reexecution")
    loader = r.load(root / previous.D / r.R62, r.R62_BLOB, "r66_r16_r2_archive")
    receipt = loader.archive(repo, archive, REL, PARENT, RECEIPT_BLOB, ZIP_SHA256, 754)
    expected = {REL + name for name in receipt["files"]} | {REL + "receipt.json"}
    changes = r.git(repo, "diff", "--no-renames", "--name-status", TESTED, PARENT).decode().splitlines()
    need(len(changes) == 755 and all(row.startswith("A\t") for row in changes)
         and {row[2:] for row in changes} == expected, "R16_evidence_only_append")
    need(receipt["status"] == "R66_R16_HOLD" and receipt["tested_head"] == TESTED
         and receipt["run_id"] == "48981133872" and receipt["attempt"] == "1"
         and receipt["runner"] == OLD_RUNNER
         and receipt["fixed_execution_root"] == previous.MAIN
         and receipt["observed_main_at_publication"] == previous.OBSERVED_MAIN
         and receipt["observed_main_lease_matches"] is True
         and receipt["current_base_matches"] is receipt["current_main_certified"]
         is receipt["canonical_scoped_live_reexecution_certified"]
         is receipt["canonical_scoped_qualification_observed"]
         is receipt["independent_runner_certified"] is False,
         "R16_failed_receipt_scope")
    prior = repo / REL
    current_parent = read(out / "r66-r16-parent-audit.json")
    old_parent = read(prior / "r66-r16-parent-audit.json")
    need(current_parent["current_boot"] == previous.boot()
         and current_parent["current_runner"] == os.environ["RUNNER_NAME"]
         and old_parent["current_boot"] == OLD_BOOT and old_parent["current_runner"] == OLD_RUNNER
         and current_parent["exact_git_bytes"] is current_parent["prior_R15_HOLD_retained"]
         is current_parent["prior_R15_full_original_native_oracle_reconstructed"] is True
         and current_parent["prior_R15_headroom_observed"] is False,
         "retained_R16_parent_gate_current_identity")
    for name in ("r66-r16-r15-raw-oracle.json", "r66-r16-main-change-scope.json"):
        need((prior / name).read_bytes() == (out / name).read_bytes(),
             "R15_historical_reconstruction_unchanged:" + name)
    historical = audit_failed_r16(previous, prior)
    need(historical["status"] == "SAVED_R16_FAILURE_REDERIVED"
         and historical["prior_R16_remains_failed"] is True
         and historical["tested_R16_full_native_oracle_completion_available"] is False
         and historical["required_distinct_role_identities"] == 8,
         "historical_failure_scope_required")
    failed_path = out / "r66-r16-r2-prior-failure-audit.json"
    put(failed_path, historical)
    put(out / "r66-r16-r2-parent-audit.json", dict(
        schema="r66-r16-r2-parent-audit-v1", evidence_commit=PARENT, evidence_tree=PARENT_TREE,
        evidence_subtree=SUBTREE, tested_R16_head=TESTED, receipt_blob=RECEIPT_BLOB,
        archive_sha256=ZIP_SHA256, archive_members=754, artifact_id=ARTIFACT,
        exact_git_bytes=True, evidence_only_append=True, prior_failure_rederived=True,
        original_R16_failure_preserved=True, original_R16_result_absent=True,
        original_R16_full_native_oracle_finish_not_completed=True,
        historical_boot=OLD_BOOT, historical_runner=OLD_RUNNER,
        current_boot=previous.boot(), current_runner=os.environ["RUNNER_NAME"],
        verification_head=os.environ["GITHUB_SHA"], retained_R16_source_blob=R16_BLOB,
        prior_failure_audit_sha256=h(failed_path.read_bytes()),
        retained_R16_parent_audit_sha256=h((out / "r66-r16-parent-audit.json").read_bytes()),
        prior_R15_raw_oracle_revalidated=True, prior_R15_headroom_failure_preserved=True,
        fixed_execution_root=previous.MAIN, fixed_execution_tree=previous.TREE,
        observed_main=previous.OBSERVED_MAIN, observed_main_tree=previous.OBSERVED_MAIN_TREE,
        interval_configuration=r16_r2_interval_configuration(),
        next_interval_adopted_only_for_diagnostic_trial=True,
        prior_interval_cost_divided_by_ten_as_prediction=False,
        formal_compatibility_bridge_certified=False, current_live_reexecution=False,
        **FLAGS))


def summary(out):
    previous = load_prior(configured=True)
    previous.summary(out)
    put(out / "r66-r16-r2-summary.json", dict(
        schema="r66-r16-r2-summary-v1", interval_configuration=r16_r2_interval_configuration(),
        retained_R16_summary_sha256=h((out / "r66-r16-summary.json").read_bytes()),
        prior_failure_audit_present=(out / "r66-r16-r2-prior-failure-audit.json").is_file(),
        current_native_oracle_completion_inferred=False, **FLAGS))


def finish(repo, ref, hist, root, out):
    previous = load_prior(configured=True)
    parent_path = out / "r66-r16-r2-parent-audit.json"
    audit = read(parent_path)
    need(audit["exact_git_bytes"] is audit["prior_failure_rederived"]
         is audit["original_R16_failure_preserved"] is True
         and audit["current_boot"] == previous.boot()
         and audit["current_runner"] == os.environ["RUNNER_NAME"]
         and audit["verification_head"] == os.environ["GITHUB_SHA"]
         and audit["interval_configuration"] == r16_r2_interval_configuration()
         and audit["prior_failure_audit_sha256"] ==
             h((out / "r66-r16-r2-prior-failure-audit.json").read_bytes()),
         "R2_current_parent_gate")
    previous.finish(repo, ref, hist, root, out)
    result_path = out / "r66-r16-result.json"
    result = read(result_path)
    need(result["status"] == "R66_R16_DIAGNOSTIC_COMPLETE"
         and result["required_native_wrapper_worker_pairs_observed"] == 4
         and result["full_original_native_oracle_completed"] is True
         and all(result[key] == value for key, value in FLAGS.items()), "R2_diagnostic_scope")
    for mode in MODES:
        ledger = result["observer_budgets"][mode]["budget"]
        need(ledger["observer_source_blob"] == blob(HERE.read_bytes())
             and ledger["target_R15_source_blob"] == previous.R15_BLOB,
             "R2_observer_entry_binding")
        header = previous.r16_read_observation(out / ("r66-r16-process-" + mode + ".jsonl"))["header"]
        need(header["bounds"]["interval_ms"] == 1000, "R2_interval_required")
    result.update(status="R66_R16_R2_DIAGNOSTIC_COMPLETE",
        schema="r66-r16-r2-diagnostic-result-v1", original_R16_failure_preserved=True,
        original_R16_failure_run="48981133872", original_R16_failure_evidence_commit=PARENT,
        prior_failure_audit_sha256=audit["prior_failure_audit_sha256"],
        R2_parent_audit_sha256=h(parent_path.read_bytes()),
        current_R16_diagnostic_subresult_sha256=h(result_path.read_bytes()),
        retained_R16_source_blob=R16_BLOB, observer_entry_blob=blob(HERE.read_bytes()),
        interval_configuration=r16_r2_interval_configuration(),
        only_observation_interval_changed=True, original_native_source_or_limits_changed=False,
        prior_100ms_trace_resampled_as_current=False,
        per_function_cpu_attribution_complete=False,
        current_subresult_does_not_revise_original_R16_failure=True)
    put(out / "r66-r16-r2-result.json", result)


if __name__ == "__main__":
    command = sys.argv[1]
    if command == "parent":
        parent(*(Path(x).resolve() for x in sys.argv[2:]))
    elif command in ("observe", "sample"):
        need(len(sys.argv) == 10, "observer_argument_count")
        previous = load_prior(configured=True)
        getattr(previous, command)(*(Path(x).resolve() for x in sys.argv[2:5]),
            sys.argv[5], int(sys.argv[6]), int(sys.argv[7]), sys.argv[8], sys.argv[9])
    elif command == "summary":
        summary(Path(sys.argv[2]).resolve())
    elif command == "finish":
        finish(*(Path(x).resolve() for x in sys.argv[2:]))
    elif command == "selftest":
        result = load_prior(configured=True).selftest()
        result["interval_configuration"] = r16_r2_interval_configuration()
        result["prior_R16_failure_rewritten"] = False
        print(json.dumps(result, **KW))
    else:
        raise ValueError("command")

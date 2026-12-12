"""R66 R17 R2: rederive the saved R16 R2 diagnostic on its own boot clock.

The frozen R16 live entry correctly requires a current boot and clock. It is
not an archive validator. This additive entry instead binds the exact saved
R16 R2 runner, boot, source, plan, stream, ledger and Native role evidence.
No current clock or boot is substituted and no native action is replayed.
The caller separately checks all 774 archive bytes and the original oracle.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import shutil
import sys
import tempfile

HERE = Path(__file__).resolve()
ROOT = "78697db8eae1471c7291e5d3c8d204175c529a73"
TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
OBSERVED_MAIN = "0f1bc92f4460aec84d1265eb9a298633069d36a9"
OBSERVED_MAIN_TREE = "d1f9303f564da69af3b3d9681952a47230fe4779"
OLD_HEAD = "806578133165d53aa2d3699a8f5408d69efe481b"
OLD_BOOT = "5c2ca1e4-5c07-4867-aebb-c5ea8b111ee3"
OLD_RUNNER = "GitHub Actions 1000449227"
R16_SOURCE = "r66_r16_native_process_cpu_observation.py"
R16_BLOB = "cdcb2b67ef2cd5aaf8bbefe839cb1d8fd0efd0b3"
R16_SHA = "32aff7bb2bbd23f842593ff451bd31f85f3edfc6440b96605e93a68099e1570e"
R16R2_SOURCE = "r66_r16_r2_native_process_cpu_observation.py"
R16R2_BLOB = "f427c60c1906c2c1718831634131334b36ade56a"
R15_BLOB = "5fcbecba09bdc4c777ce155e0117c4acd2a4559a"
R15_SHA = "a3275a9985942bd71a2f65dea51b5d9c319a90fd281463ae113b10658693165a"
ROLE_SOURCE = "runtime/kuuos_minimal_core_reassembly_v9_r21_r8.py"
ROLE_SOURCE_BLOB = "a32c9ab9499f9bbbc27be0d8d4660684386f5af1"
PLAN_SHA = "e29ec6c5affa1566b71b3df1a180e5da16b565268ac56e4a2bd0eae64b3fa6bb"
FROZEN_SHA = "5d49b78a95d90924403ed0c6750907e59071973282966139c6285b158697009a"
RESULT_SHA = "8a468d4adabb7aacc7229f6260c89b80473bd7fdf3750936236fc9029ac44ecc"
ROLE_SHA = "a0c740caf571afb6d0f077d08e18d23faeaeaaa5eea386797356eeca1bd261b5"
MODES = ("normal", "optimized")
CPU = dict(normal=170989780, optimized=176758776)
INCLUSIVE_CPU = dict(normal=171280057, optimized=177052183)
NATIVE_WALL = dict(normal=170701382069, optimized=174657926041)
LEDGER_WALL = dict(normal=171256638892, optimized=175260340103)
SAMPLES = dict(normal=1521, optimized=1551)
PROCESSES = dict(normal=17, optimized=16)
ROUNDS = dict(normal=172, optimized=176)
BOUNDS = dict(interval_ms=1000, max_samples=3000, max_pids=128, max_records=100000,
    byte_cap=16777216, observer_cpu_limit_ns=10000000000,
    observer_wall_limit_ns=300000000000, max_tasks_per_pid=64,
    command_line_read_byte_cap=65536, proc_field_limits_are_bounded=True)
FALSE_FLAGS = ("candidate_certified", "current_main_certified", "independent_runner_certified",
    "performance_certified", "qualification_certified", "authority", "execution_permission",
    "production_activation")
KW = dict(sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False)


def need(value, reason):
    if not value:
        raise ValueError("r66r17r2_saved_parent:" + reason)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def raw(document):
    return (json.dumps(document, **KW) + "\n").encode()


def _module_scope(old):
    source = Path(old.__file__)
    need(source.is_absolute() and source.resolve() == source and source.is_file()
         and not source.is_symlink() and source.name == R16_SOURCE and old.HERE == source,
         "unconfigured_R16_source_path")
    data = source.read_bytes()
    need(blob(data) == R16_BLOB and sha(data) == R16_SHA, "retained_R16_source_bytes")
    r2 = source.parent / R16R2_SOURCE
    need(r2.is_file() and not r2.is_symlink() and r2.resolve() == r2
         and blob(r2.read_bytes()) == R16R2_BLOB, "retained_R16_R2_source_bytes")
    for name in ("r16_read_observation", "_r16_charge", "_r16_role_histories",
                 "_r16_role_invocation", "_r16_validate_stream", "r16_role_audit"):
        function = getattr(old, name)
        need(function.__globals__ is old.__dict__ and function.__code__.co_filename == str(source),
             "retained_function_origin:" + name)
    need(old.MAIN == old._R16_ROLE_ROOT == ROOT and old.TREE == old._R16_ROLE_TREE == TREE
         and old.OBSERVED_MAIN == OBSERVED_MAIN and old.OBSERVED_MAIN_TREE == OBSERVED_MAIN_TREE
         and old.R15_BLOB == old._R16_ROLE_R15_BLOB == R15_BLOB
         and old._R16_ROLE_SOURCE == ROLE_SOURCE and old._R16_ROLE_SOURCE_BLOB == ROLE_SOURCE_BLOB
         and (old.CPU_LIMIT_USEC, old.WALL_LIMIT_NS, old.HEADROOM_TARGET)
         == (180000000, 240000000000, 135000000), "retained_source_and_policy_scope")


def _saved_stream(old, mode, observation, ledger, cycle, cycle_sha, prior):
    """All temporal bounds are within OLD_BOOT's already saved ledger."""
    need(observation["status"] == "COMPLETE_STREAM" and observation["errors"] == []
         and observation["stream_sha256_complete"] is True
         and observation["sample_records"] == SAMPLES[mode]
         and observation["gap_records"] == PROCESSES[mode] - 1
         and len(observation["processes"]) == PROCESSES[mode], "complete_saved_stream:" + mode)
    header, index, stream = old._r16_role_histories(observation, mode, OLD_BOOT, prior)
    terminal = observation["terminal"]
    need(header["bounds"] == BOUNDS and header["clock_ticks_per_second"] == 100
         and header["source"]["git_blob"] == R15_BLOB and header["source"]["sha256"] == R15_SHA
         and header["source"] == terminal["source_after"]
         and terminal["source_pin_rechecked"] is terminal["target_exec_observed"] is True
         and terminal["source_after_error"] is terminal["stream_write_error"] is None
         and terminal["sampling_status"] == "COMPLETE" and terminal["sampling_stop_reason"] is None
         and terminal["sample_rounds"] == ROUNDS[mode]
         and terminal["bound_process_identities"] == terminal["pid_discovery_attempts"] == PROCESSES[mode],
         "saved_sampling_policy_and_source:" + mode)
    need(ledger["schema"] == "r66-r16-inclusive-observer-budget-v1"
         and ledger["mode"] == cycle["mode"] == header["mode"] == mode
         and ledger["boot"] == cycle["boot"] == header["boot"] == terminal["boot"] == OLD_BOOT
         and ledger["runner"] == OLD_RUNNER and ledger["verification_head"] == OLD_HEAD
         and ledger["fixed_execution_root"] == ROOT and ledger["fixed_execution_tree"] == TREE
         and ledger["observed_main"] == OBSERVED_MAIN and ledger["observed_main_tree"] == OBSERVED_MAIN_TREE
         and ledger["observer_source_blob"] == R16R2_BLOB and ledger["target_R15_source_blob"] == R15_BLOB
         and ledger["plan_sha256"] == PLAN_SHA
         and ledger["stream_sha256"] == stream["sha256"] == observation["stream_sha256"]
         and ledger["native_cycle_sha256"] == cycle_sha, "saved_ledger_source_hashes_and_plan:" + mode)
    need(header["collector_pid"] == terminal["collector_pid"] == ledger["collector_pid"]
         and header["collector_start_ticks"] == terminal["collector_start_ticks"] == ledger["collector_start_ticks"]
         and header["target_pid"] == terminal["target_pid"] == ledger["target_pid"] == cycle["observer_pid"]
         and header["target_start_ticks"] == terminal["target_start_ticks"] == ledger["target_start_ticks"]
         and 0 < header["collector_start_ticks"] <= header["target_start_ticks"]
         and len({ledger["launcher_pid"], header["collector_pid"], header["target_pid"]}) == 3
         and ledger["collector_exit_code"] == os.waitstatus_to_exitcode(ledger["collector_wait_status"]) == 0,
         "saved_launcher_collector_target_identity:" + mode)
    target = header["target_pid"], header["target_start_ticks"]
    need(target in index and index[target]["discovery_parent"]
         == dict(pid=header["collector_pid"], start_ticks=header["collector_start_ticks"])
         and index[target]["first"]["ppid"] == header["collector_pid"], "saved_target_parent_binding:" + mode)
    wait = terminal["target_wait4"]
    need(wait == ledger["target_wait4"] and wait["pid"] == header["target_pid"]
         and wait["exit_code"] == ledger["target_exit_code"] == terminal["target_exit_code"] == 0
         and os.waitstatus_to_exitcode(wait["wait_status"]) == 0 and terminal["target_wait4_complete"] is True,
         "saved_target_wait_binding:" + mode)
    need(ledger["start_ns"] <= header["collector_started_monotonic_ns"] <= cycle["start_ns"]
         <= cycle["end_ns"] <= wait["finished_monotonic_ns"]
         <= terminal["collector_finished_monotonic_ns"] <= ledger["end_ns"]
         and terminal["collector_elapsed_ns_through_prepublication"]
         == terminal["collector_finished_monotonic_ns"] - header["collector_started_monotonic_ns"]
         and ledger["end_ns"] - ledger["start_ns"] == ledger["elapsed_ns"] == LEDGER_WALL[mode]
         and cycle["end_ns"] - cycle["start_ns"] == cycle["elapsed_ns"] == NATIVE_WALL[mode],
         "saved_clock_order_and_durations:" + mode)
    for item in index.values():
        need(header["collector_started_monotonic_ns"] <= item["first"]["stat_before_ns"]
             <= item["last"]["monotonic_ns"] <= terminal["collector_finished_monotonic_ns"],
             "sample_within_saved_collector_clock:" + mode)
    need(header["pre_exec_target_identity_bound"] is header["single_direct_child_required"] is True
         and terminal["target_killed_by_observer"] is terminal["observer_cpu_subtracted_from_native"]
         is terminal["native_cpu_counter_rewritten"] is terminal["native_limits_changed"] is False
         and header["current_native_code_modified"] is header["cache_algorithm_modified"] is False,
         "unchanged_native_scope:" + mode)
    need(cycle["limits"] == dict(cpu_usec=180000000, wall_ns=240000000000)
         and cycle["poll_interval_ms"] == 20 and cycle["exit_code"] == 0 and cycle["refusal"] is None
         and cycle["drained"] is True and cycle["kill_issued"] is False and cycle["remaining_child_groups"] == {}
         and cycle["total_cpu_usec"] == CPU[mode] and 0 < cycle["total_cpu_usec"] <= 180000000
         and 0 < cycle["elapsed_ns"] <= 240000000000, "saved_original_cycle_record:" + mode)
    charge = old._r16_charge(cycle["total_cpu_usec"], ledger["collector_wait4_raw"], wait,
                             ledger["charge"]["launcher_own_cpu_ns"])
    need(charge == ledger["charge"] and charge["collector_wait4"] == ledger["collector_wait4_raw"]
         and charge["inclusive_cpu_upper_usec"] == INCLUSIVE_CPU[mode] <= 180000000
         and ledger["cpu_limit_usec"] == 180000000 and ledger["wall_limit_ns"] == 240000000000
         and ledger["cpu_pass"] is ledger["wall_pass"] is True
         and 0 < ledger["elapsed_ns"] <= ledger["wall_limit_ns"]
         and ledger["observer_budget_included"] is ledger["observer_completed"] is True
         and ledger["identity_error"] is None and ledger["headroom_target_usec"] == 135000000
         and ledger["inclusive_headroom_observed"] is False
         and all(ledger[key] is False for key in FALSE_FLAGS)
         and ledger["current_native_execution_eligibility"] == "HOLD", "saved_inclusive_budget:" + mode)
    return header, index, stream, dict(
        historical_boot=OLD_BOOT, sampling_interval_ms=1000, sample_records=SAMPLES[mode],
        process_identities=PROCESSES[mode], sample_rounds=ROUNDS[mode], stream=stream,
        saved_clock_order_checked=True, current_clock_comparison_performed=False,
        saved_ledger_start_ns=ledger["start_ns"], saved_ledger_end_ns=ledger["end_ns"],
        saved_collector_finished_ns=terminal["collector_finished_monotonic_ns"],
        native_cycle_cpu_usec=cycle["total_cpu_usec"], native_cycle_wall_ns=cycle["elapsed_ns"],
        inclusive_cpu_upper_usec=charge["inclusive_cpu_upper_usec"], observer_ledger_wall_ns=ledger["elapsed_ns"],
        cpu_limit_usec=180000000, wall_limit_ns=240000000000, cpu_pass=True, wall_pass=True,
        inclusive_headroom_observed=False, charge=charge)


def _roles(old, root, prior, bindings):
    """Same saved result shape as R16; no current-boot entry is invoked."""
    source = root / ROLE_SOURCE
    need(source.is_file() and not source.is_symlink() and source.resolve() == source
         and source.stat().st_size <= old._R16_ROLE_FILE_CAP, "native_role_source_path")
    data = source.read_bytes()
    need(blob(data) == ROLE_SOURCE_BLOB, "native_role_source_blob")
    result = dict(schema="r66-r16-native-process-role-audit-v1", current_boot=OLD_BOOT,
        fixed_execution_root=ROOT, fixed_execution_tree=TREE, modes={}, evidence={}, errors={},
        authority=False, execution_permission=False, production_activation=False,
        current_main_certified=False, independent_runner_certified=False, qualification_certified=False,
        performance_certified=False, native_oracle_reexecuted_here=False,
        exact_function_phase_cpu_observed=False, all_descendant_cpu_complete=False,
        same_window_as_legacy_wrapper_timer=False,
        source=dict(path=ROLE_SOURCE, git_blob=ROLE_SOURCE_BLOB, sha256=sha(data),
            role="Worker -> serve spawn boundary; interpretation only"))
    evidence = old._R16RoleEvidence(prior)
    identities = []
    for mode in MODES:
        header, index, stream = bindings[mode]
        cycle_name = "r65-cycle-" + mode + ".json"
        cycle = evidence.read(cycle_name)
        need(cycle["boot"] == OLD_BOOT and cycle["mode"] == mode, "saved_role_cycle_binding")
        invocations = {}
        for kind in ("old", "fresh"):
            role = old._r16_role_invocation(evidence, header, index, mode, kind)
            need(role["status"] == "ROLE_BINDINGS_OBSERVED"
                 and role["required_wrapper_and_native_coverage"] is True, "saved_required_role_pair")
            for name in ("wrapper", "native_worker"):
                row = role[name]
                identity, cpu = row["identity"], row["cpu"]
                key = identity["boot"], identity["pid"], identity["start_ticks"]
                need(identity["boot"] == OLD_BOOT and row["binding_status"] == "BOUND"
                     and row["parent_identity_observed"] is True and cpu["samples"] >= 2
                     and cpu["first_monotonic_ns"] < cpu["last_monotonic_ns"]
                     and cpu["own_cpu_is_lower_bound"] is True
                     and cpu["reaped_children_counters_added_to_own_cpu"] is False
                     and cpu["exact_function_phase_cpu_observed"] is False, "saved_role_lower_bound_scope")
                identities.append(key)
            invocations[kind] = role
        result["modes"][mode] = dict(invocations=invocations, observer_stream=stream,
            cycle_evidence_path=cycle_name, status="ROLE_BINDINGS_OBSERVED")
    need(len(identities) == len(set(identities)) == 8, "eight_distinct_saved_native_roles")
    result.update(evidence=evidence.rows, evidence_input_bytes=evidence.bytes,
        required_role_instances=8, observed_required_role_instances=8,
        required_identities_distinct=True, required_current_native_role_coverage=True,
        status="ROLE_BINDINGS_OBSERVED", limits=[
            "boot, PID, start ticks and observed parent identities are required",
            "cumulative own CPU is a lower bound unless the final sampled state is terminal",
            "terminal CPU remains quantized to kernel clock ticks",
            "cutime/cstime are not added to per-process own CPU",
            "short-lived or reparented descendants can be missing",
            "source structure does not establish an exact per-function CPU phase",
            "the original whole-cycle oracle remains separate"])
    return result


def audit_saved_r16_r2(old_module, root, prior):
    """Recompute the exact archived diagnostic; grant no current-run status."""
    root, prior = Path(root).resolve(), Path(prior).resolve()
    _module_scope(old_module)
    evidence = old_module._R16RoleEvidence(prior)
    plan = evidence.read("r66-r15-live-plan.json")
    frozen = evidence.read("r66-r15-frozen.json")
    need(evidence.rows["r66-r15-live-plan.json"]["sha256"] == PLAN_SHA
         and evidence.rows["r66-r15-frozen.json"]["sha256"] == FROZEN_SHA
         and plan["frozen_sha256"] == FROZEN_SHA
         and plan["boot"] == frozen["boot"] == OLD_BOOT
         and plan["runner"] == frozen["runner"] == OLD_RUNNER
         and plan["selected"] == frozen["selected"] == "capacity16_min4096"
         and plan["selected_config"] == frozen["selected_config"] == dict(max_entries=16, min_input_bytes=4096)
         and plan["status"] == "ADMITTED_FOR_BOUNDED_LIVE_TRIAL" and plan["rollback_performed"] is False
         and plan["budget"] == dict(parse_bytes=8388608, parse_entries=16, restore_bytes=8388608,
             restore_entries=16, shared_bytes=50331648, shared_entries=480)
         and plan["canonical_scoped_live_reexecution_certified"]
         is plan["independent_runner_certified"] is False, "saved_R15_selection")
    binding = evidence.read("r65-formal-candidate-binding.json")
    need(binding["candidate_commit"] == binding["wire_subject_head"] == ROOT
         and binding["candidate_tree"] == TREE and binding["verification_head"] == OLD_HEAD,
         "saved_root_candidate_binding")
    saved = evidence.read("r66-r16-r2-result.json")
    need(evidence.rows["r66-r16-r2-result.json"]["sha256"] == RESULT_SHA
         and saved["status"] == "R66_R16_R2_DIAGNOSTIC_COMPLETE"
         and saved["boot"] == OLD_BOOT and saved["runner"] == OLD_RUNNER
         and saved["verification_head"] == OLD_HEAD
         and saved["observer_entry_blob"] == R16R2_BLOB and saved["retained_R16_source_blob"] == R16_BLOB
         and saved["interval_configuration"]["expected_stream_bounds"] == BOUNDS
         and saved["full_original_native_oracle_completed"] is True
         and saved["original_R16_failure_preserved"] is True
         and saved["inclusive_headroom_observed"] is False
         and saved["original_native_cycle_cpu_usec"] == CPU
         and saved["inclusive_cycle_cpu_upper_usec"] == INCLUSIVE_CPU
         and all(saved[key] is False for key in FALSE_FLAGS), "saved_diagnostic_scope")
    bindings, modes = {}, {}
    for mode in MODES:
        stream_name = "r66-r16-process-" + mode + ".jsonl"
        ledger_name = "r66-r16-observer-budget-" + mode + ".json"
        cycle_name = "r65-cycle-" + mode + ".json"
        observation = old_module.r16_read_observation(prior / stream_name)
        ledger, cycle = evidence.read(ledger_name), evidence.read(cycle_name)
        header, index, stream, report = _saved_stream(old_module, mode, observation, ledger, cycle,
            evidence.rows[cycle_name]["sha256"], prior)
        need(saved["observer_budgets"][mode] == dict(budget=ledger, sha256=evidence.rows[ledger_name]["sha256"]),
             "saved_result_ledger_exact_binding:" + mode)
        bindings[mode], modes[mode] = (header, index, stream), report
        for kind in ("old", "fresh"):
            prefix = "reexecution/replay/" + ("crash" if kind == "old" else "fresh") + "/"
            parse = evidence.read(prefix + "r66-r15-parse-" + mode + ".json")
            need(parse["plan_sha256"] == PLAN_SHA and parse["selected_config"] == plan["selected_config"],
                 "saved_role_plan_binding:" + mode + ":" + kind)
    roles = _roles(old_module, root, prior, bindings)
    saved_roles = evidence.read("r66-r16-role-cpu-audit.json")
    need(evidence.rows["r66-r16-role-cpu-audit.json"]["sha256"] == saved["role_audit_sha256"] == ROLE_SHA
         and roles == saved_roles, "exact_saved_role_audit_rederived")
    return dict(schema="r66-r17-r2-saved-r16-r2-parent-audit-v1",
        status="SAVED_R16_R2_DIAGNOSTIC_REDERIVED", historical_boot=OLD_BOOT,
        historical_runner=OLD_RUNNER, historical_verification_head=OLD_HEAD,
        retained_R16_source_blob=R16_BLOB, retained_R16_R2_source_blob=R16R2_BLOB,
        fixed_execution_root=ROOT, fixed_execution_tree=TREE,
        observed_main=OBSERVED_MAIN, observed_main_tree=OBSERVED_MAIN_TREE,
        current_boot_substituted=False, current_clock_used=False,
        current_clock_comparison_performed=False, current_live_reexecution=False,
        historical_role_field_names_retained=True,
        historical_role_current_boot_means_saved_run_boot=True,
        all_774_archive_bytes_checked_here=False, original_full_native_oracle_called=False,
        separate_exact_archive_and_raw_native_oracle_required=True,
        prior_diagnostic_only=True, prior_R16_failure_preserved=True,
        required_distinct_role_identities=8, inclusive_cpu_usec=dict(INCLUSIVE_CPU),
        prior_headroom_observed=False, retained_headroom_target_usec=135000000,
        roles=roles, modes=modes, evidence=evidence.rows,
        authority=False, execution_permission=False, production_activation=False,
        candidate_certified=False, current_main_certified=False, independent_runner_certified=False,
        performance_certified=False, qualification_certified=False,
        current_native_execution_eligibility="HOLD")


def _load_old():
    path = HERE.parent / R16_SOURCE
    need(blob(path.read_bytes()) == R16_BLOB, "selftest_retained_source")
    spec = importlib.util.spec_from_file_location("r66_r17_r2_saved_R16", path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def selftest(root, prior):
    """Use actual retained evidence; mutate copies, never generate fixtures."""
    prior = Path(prior).resolve()
    old = _load_old()
    positive = audit_saved_r16_r2(old, root, prior)
    need(positive["roles"]["observed_required_role_instances"] == 8
         and positive["inclusive_cpu_usec"] == INCLUSIVE_CPU, "real_archive_positive")
    rejected = {}
    mutations = (
        ("wrong_boot", "r66-r16-observer-budget-normal.json", ("boot",), "0" * 36),
        ("wrong_runner", "r66-r16-observer-budget-normal.json", ("runner",), "different runner"),
        ("wrong_head", "r66-r16-observer-budget-normal.json", ("verification_head",), "0" * 40),
        ("wrong_root", "r66-r16-observer-budget-normal.json", ("fixed_execution_root",), "0" * 40),
        ("wrong_source", "r66-r16-observer-budget-normal.json", ("observer_source_blob",), R16_BLOB),
        ("wrong_pid", "r66-r16-observer-budget-normal.json", ("collector_pid",), 1),
        ("wrong_wait", "r66-r16-observer-budget-normal.json", ("target_wait4", "exit_code"), 1),
        ("end_before_collector", "r66-r16-observer-budget-normal.json", ("end_ns",), 525225723971),
        ("wrong_duration", "r66-r16-observer-budget-normal.json", ("elapsed_ns",), 171256638891),
        ("undercharged_cpu", "r66-r16-observer-budget-normal.json", ("charge", "inclusive_cpu_upper_usec"), 135000000),
        ("relaxed_cpu_limit", "r66-r16-observer-budget-normal.json", ("cpu_limit_usec",), 181000000),
        ("invented_qualification", "r66-r16-observer-budget-normal.json", ("qualification_certified",), True),
        ("wrong_role_identity", "reexecution/replay/crash/r62-old-service-normal/binding.json", ("scope", "worker_identity", "pid"), 1),
        ("changed_role_audit", "r66-r16-role-cpu-audit.json", ("observed_required_role_instances",), 7),
    )
    with tempfile.TemporaryDirectory(prefix="r66-r17-r2-historical-") as directory:
        copy = Path(directory) / "saved"
        shutil.copytree(prior, copy)
        for name, relative, keys, value in mutations:
            path = copy / relative
            original = path.read_bytes()
            document = json.loads(original)
            target = document
            for key in keys[:-1]:
                target = target[key]
            need(keys[-1] in target, "selftest_real_field:" + name)
            target[keys[-1]] = value
            path.write_bytes(raw(document))
            try:
                audit_saved_r16_r2(old, root, copy)
            except (ValueError, KeyError, TypeError) as exc:
                rejected[name] = str(exc)
            else:
                raise ValueError("r66r17r2_saved_parent:mutation_accepted:" + name)
            finally:
                path.write_bytes(original)
        stream = copy / "r66-r16-process-normal.jsonl"
        ledger = copy / "r66-r16-observer-budget-normal.json"
        original_stream, original_ledger = stream.read_bytes(), ledger.read_bytes()
        rows = [json.loads(line) for line in original_stream.splitlines()]
        rows[0]["bounds"]["interval_ms"] = 1001
        changed = b"".join(raw(row) for row in rows)
        # Same-length policy mutation retains stream byte accounting, and its
        # ledger hash is updated so the actual policy check must still reject.
        need(len(changed) == len(original_stream), "selftest_same_length_stream_mutation")
        stream.write_bytes(changed)
        document = json.loads(original_ledger)
        document["stream_sha256"] = sha(changed)
        ledger.write_bytes(raw(document))
        try:
            audit_saved_r16_r2(old, root, copy)
        except (ValueError, KeyError, TypeError) as exc:
            rejected["changed_interval_with_updated_stream_hash"] = str(exc)
        else:
            raise ValueError("r66r17r2_saved_parent:mutated_interval_accepted")
        finally:
            stream.write_bytes(original_stream)
            ledger.write_bytes(original_ledger)
        need(audit_saved_r16_r2(old, root, copy) == positive, "restored_real_archive_equality")
    return dict(schema="r66-r17-r2-historical-parent-selftest-v1", status="PASS",
        real_saved_artifact_used=True, generated_native_fixture_used=False,
        positive_roles=8, inclusive_cpu_usec=dict(INCLUSIVE_CPU),
        mutation_cases=len(rejected), rejected=rejected, exact_restoration_rechecked=True,
        current_clock_used=False, current_boot_substituted=False,
        native_execution_performed=False, authority=False, execution_permission=False,
        production_activation=False, current_main_certified=False, independent_runner_certified=False)


if __name__ == "__main__":
    need(len(sys.argv) == 4 and sys.argv[1] in ("audit", "selftest"),
         "usage:audit_or_selftest FIXED_ROOT SAVED_R16_R2_DIRECTORY")
    if sys.argv[1] == "selftest":
        result = selftest(Path(sys.argv[2]).resolve(), Path(sys.argv[3]).resolve())
    else:
        result = audit_saved_r16_r2(_load_old(), Path(sys.argv[2]).resolve(), Path(sys.argv[3]).resolve())
    print(json.dumps(result, **KW))

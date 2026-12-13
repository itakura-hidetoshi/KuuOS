"""R66 R17 R11: bind live rederivation across an explicitly sanitized environment.

The local experiment replays complete, original signed R23 R22 journals.  It
does not run a Native worker or certify a live cycle.  Training materializes
only the first-run journals.  The independent journals are materialized only
after the frozen training decision has been rederived.  Whole journal inputs
are disjoint; some acceptance arguments overlap.  The measured heldout
boundary explicitly excludes those overlapping arguments, without dropping
any row from the original signed replay.

Both arms use the same source-bound observer.  Its actual acceptance dispatch
CPU, including its guards, supplies the four finite-selection coordinates.
Full signed replay CPU must also be nonworsening.  NO_CHANGE is a valid result.
Any local admission applies only to a later, originally bounded Native trial.
R11 retains the R10 measurement, finite choice, thresholds and observer bytes.
Only live rederivation may receive an explicitly validated runner identity.
The caller must independently bind that identity to this boot, source and
trial before calling live; this module never obtains it from a saved plan.
No environment variable or clock is changed to make a historical record pass.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from __future__ import annotations

import hashlib
import importlib
import importlib.util
import json
import os
from pathlib import Path
import statistics
import sys
import threading
import time
import zipfile

HERE = Path(__file__).resolve()
ROOT = "78697db8eae1471c7291e5d3c8d204175c529a73"
TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
SOURCES = {
    "research/minimal_core/r3/typed_handoff_adapter.py": "2bb836f8c4970adc56c27d18b465452046af6093",
    "research/minimal_core/r22/lifecycle_common.py": "2724d61bf605936d6fed48715a5c9215791dc265",
    "research/minimal_core/r22/run_common.py": "35a6230a7609af6a41a752a23166ef67fa2016f9",
    "research/minimal_core/r23/memory_image.py": "558ea0c5707d87ec90b36b8e6944f6f909f1cfce",
    "runtime/kuuos_self_organization_cycle_v0_78.py": "143209ae860586c251a05681093d23886ae9a005",
    "runtime/kuuos_self_organization_types_v0_78.py": "2e1f28a6df730df1e30849ac8d6dd8c2ec3e1678",
    "runtime/kuuos_gauge_field_self_organization_types_v0_60.py": "8d9e200ca7bd646cb994178cf3c222e7e15c02e7",
}
R23_ZIP_SHA256 = "ab3925e4e1fcf1905b2eaae79b4ea0533ea0a66190676bb2cb75606a53510a05"
INPUTS = {
    "memory-image.json": "9f8287b34f42b3b8bbe21fed1efcd20d6eecb1d7f85048561d97e28542701e96",
    "provenance-image.json": "7f355b201c8f21baa22559d1ab893d0b1ac4bfd29c965e407919a745ae7ebc3e",
    "root-inventory.json": "f97b18a838c39b0f5f141060882c0a3ac2edc78b10babec7730027f60378d526",
}
OBS_FILE = "r66_r17_r10_native_cost_observer.py"
HELPER_FILE = "r66_r17_r10_acceptance_serialization.py"
FROZEN_FILE = "r66-r17-r11-serializer-frozen.json"
PLAN_FILE = "r66-r17-r11-serializer-plan.json"
NO_CHANGE = "NO_CHANGE"
CANDIDATE = "SCOPED_FLAT_CHECKED"
CHOICES = (NO_CHANGE, CANDIDATE)
MODES = ("normal", "optimized")
ORDERS = ("observed", "reversed")
LABELS = {
    "train": ("r22-first-g3", "r22-first-g4"),
    "heldout": ("r22-independent-g3", "r22-independent-g4"),
}
TRIALS = 5
REPEATS = 32
EXPECTED_BOUNDARY_KEYS = {"train": 24, "heldout": 17}
CONTRACT = dict(cpu_limit_usec=180000000, wall_limit_ns=240000000000,
                headroom_target_usec=135000000, combined_cache_bytes=64 * 1024 * 1024,
                combined_cache_entries=512, extra_result_cache_bytes=0,
                extra_result_cache_entries=0, resident_cache_only=True,
                transient_allocations_included=False)
FLAGS = dict(authority=False, execution_permission=False, production_activation=False,
             current_main_certified=False, independent_runner_certified=False,
             current_native_execution_eligibility="HOLD", full_native_oracle_required=True,
             native_cycle_executed=False, native_cycle_adoption=False,
             headroom_135_certified=False, performance_certified=False,
             qualification_results_cached=False, current_reads_skipped=False,
             active_now=False, future_only=True)
KW = dict(sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False)


def need(ok, reason):
    if not ok:
        raise ValueError("r66r17r11_selection:" + reason)


def sha(value):
    return hashlib.sha256(value).hexdigest()


def blob(value):
    return hashlib.sha1(b"blob " + str(len(value)).encode() + b"\0" + value).hexdigest()


def raw(value):
    return (json.dumps(value, **KW) + "\n").encode()


def read(path):
    path = Path(path)
    need(path.is_file() and not path.is_symlink(), "receipt_path:" + path.name)
    return json.loads(path.read_bytes())


def put(path, value):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("xb") as stream:
        stream.write(raw(value))
        stream.flush()
        os.fsync(stream.fileno())


def boot():
    return Path("/proc/sys/kernel/random/boot_id").read_text().strip()


def runner():
    return os.environ.get("RUNNER_NAME", "LOCAL_RUNNER")


def _resolve_live_runner(current_runner, expected_runner=None):
    """Validate explicit transport, never replace a conflicting observation.

    This pure resolver permits direct missing/conflicting-input tests without
    mutating the process environment.  Callers supply the actual current
    RUNNER_NAME observation and, for sanitized live callers, an independently
    validated execution-context identity.
    """
    need(current_runner is None or type(current_runner) is str and bool(current_runner),
         "live_current_runner_invalid")
    need(expected_runner is None or type(expected_runner) is str and bool(expected_runner),
         "live_expected_runner_invalid")
    resolved = current_runner if expected_runner is None else expected_runner
    need(type(resolved) is str and bool(resolved), "live_runner_required")
    need(current_runner is None or current_runner == resolved, "live_runner_conflict")
    return resolved


def _own_sources():
    result = {}
    for name in (HERE.name, OBS_FILE, HELPER_FILE):
        path = HERE.parent / name
        need(path.is_file() and not path.is_symlink() and path.resolve() == path,
             "experiment_source:" + name)
        data = path.read_bytes()
        result[name] = dict(git_blob=blob(data), sha256=sha(data))
    return result


def _source_check(root):
    root = Path(root).resolve()
    for name, pin in SOURCES.items():
        path = root / name
        need(path.is_file() and not path.is_symlink() and path.resolve() == path
             and blob(path.read_bytes()) == pin, "source_pin:" + name)
    return root


def _bound_import(root, name, relative):
    module = importlib.import_module(name)
    path = Path(module.__file__).resolve()
    need(path == root / relative and blob(path.read_bytes()) == SOURCES[relative],
         "module_binding:" + name)
    return module


def _modules(root):
    root = _source_check(root)
    for directory in (root, root / "research/minimal_core/r3",
                      root / "research/minimal_core/r22", root / "research/minimal_core/r23"):
        if str(directory) not in sys.path:
            sys.path.insert(0, str(directory))
    typed = _bound_import(root, "typed_handoff_adapter", "research/minimal_core/r3/typed_handoff_adapter.py")
    core = _bound_import(root, "lifecycle_common", "research/minimal_core/r22/lifecycle_common.py")
    run = _bound_import(root, "run_common", "research/minimal_core/r22/run_common.py")
    codec = _bound_import(root, "memory_image", "research/minimal_core/r23/memory_image.py")
    need(core.codec is typed and core.seal is typed.seal is run.seal and run.core is core,
         "original_seal_aliases")
    return core, typed, run, codec


def _canonical(root):
    root = _source_check(root)
    if str(root) not in sys.path:
        sys.path.insert(0, str(root))
    names = ("runtime.kuuos_gauge_field_self_organization_types_v0_60",
             "runtime.kuuos_self_organization_types_v0_78",
             "runtime.kuuos_self_organization_cycle_v0_78")
    modules = [_bound_import(root, name, name.replace(".", "/") + ".py") for name in names]
    return modules[2], modules[1]


def _observer():
    path = HERE.parent / OBS_FILE
    name = "r66_r17_r10_native_cost_observer"
    existing = sys.modules.get(name)
    if existing is not None:
        need(Path(existing.__file__).resolve() == path, "observer_import_identity")
        return existing
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[name] = module
    spec.loader.exec_module(module)
    return module


def workload():
    return dict(kind="original_signed_R23_R22_full_journal_replay",
        train_labels=list(LABELS["train"]), heldout_labels=list(LABELS["heldout"]),
        orders=list(ORDERS), order_unit="whole journals; signed row order is unchanged",
        rounds=TRIALS, repeats_per_round=REPEATS,
        repeated_schedule="fixed synthetic pilot, not an observed Native chronological trace",
        choices=list(CHOICES), boundary="exact original replay_rows acceptance serialization callsite",
        boundary_clock="observer thread_time_ns, including actual scoped dispatch and guards",
        replay_clock="process_time_ns, full signed replay with identical observer in both arms",
        setup_and_reporting="outside replay CPU; separately recorded in total_pilot_cpu_ns",
        shared_encoded_R23_pack_read=True, phase_roots_only_unpacked=True,
        heldout_boundary_excludes_training_acceptance_keys=True,
        all_original_journal_rows_replayed=True, extra_result_cache_bytes=0,
        extra_result_cache_entries=0)


def _materialize(root, archive, phase, training_hashes):
    """No heldout root is unpacked by the training branch."""
    need(phase in LABELS, "materialization_phase")
    core, typed, run, codec = _modules(root)
    data = Path(archive).read_bytes()
    need(sha(data) == R23_ZIP_SHA256, "R23_archive_sha256")
    with zipfile.ZipFile(archive) as bundle:
        need(bundle.testzip() is None and len(bundle.namelist()) == 12, "R23_archive_crc_inventory")
        inputs = {name: bundle.read(name) for name in INPUTS}
    need(all(sha(inputs[name]) == value for name, value in INPUTS.items()), "R23_input_sha256")
    image, inventory = json.loads(inputs["memory-image.json"]), json.loads(inputs["root-inventory.json"])
    need(len(inventory) == 25, "R23_root_inventory")
    sequence, root_hashes, all_arguments = [], {}, []
    for label in LABELS[phase]:
        restored = {}
        for kind in ("basis", "journal", "memorial"):
            key = label + "/" + kind
            payload = codec.unpack(image, key, inventory[key]["sha256"])
            need(type(payload) is bytes and sha(payload) == inventory[key]["sha256"], "root_bytes:" + key)
            restored[kind] = payload
            root_hashes[key] = sha(payload)
        basis = json.loads(restored["basis"])
        journal = [json.loads(line) for line in restored["journal"].splitlines()]
        need(len(journal) == 12, "fixed_R22_journal_rows")
        rows = [(entry["seq"], entry["ref"], core.seal(entry["body"]), entry["tag"],
                 entry["accepted_at"], entry["acceptance_tag"]) for entry in journal]
        policy = journal[0]["body"]["policy"]
        need(policy == core.policy_for(basis), "original_historical_policy")
        keys = run.keys("r22 fixture generation " + str(basis["generation"]) + " ")
        core.checked_keys(keys)
        arguments = (basis, core.profile_for(basis, "new"), policy, keys, rows, journal[-1]["ref"])
        expected = core.replay_rows(*arguments)
        need(expected[0]["phase"] == "GRAVE"
             and expected[0]["memorial"] == json.loads(restored["memorial"])
             and expected[1] == journal[-1]["ref"] and len(expected[3]) == len(journal),
             "original_signed_replay_oracle:" + label)
        atomic = [(entry["body"]["policy"], entry["seq"], entry["ref"], entry["accepted_at"])
                  for entry in journal]
        all_arguments.extend(atomic)
        sequence.append(dict(label=label, args=arguments, expected=expected,
                             journal_sha256=sha(restored["journal"]), acceptance_arguments=atomic))
    atomic_hashes = {sha(core.seal(list(value))): value for value in all_arguments}
    need(len(all_arguments) == len(atomic_hashes) == 24, "unique_full_journal_acceptance_keys")
    training_hashes = set(training_hashes)
    selected = {key: value for key, value in atomic_hashes.items() if key not in training_hashes}
    need(len(selected) == EXPECTED_BOUNDARY_KEYS[phase], "phase_boundary_key_count")
    need(not set(selected) & training_hashes, "atomic_heldout_disjoint")
    metadata = dict(unpacked_roots=root_hashes, labels=list(LABELS[phase]),
        journal_sha256={item["label"]: item["journal_sha256"] for item in sequence},
        full_journal_rows=24, full_acceptance_sha256=sorted(atomic_hashes),
        measured_acceptance_sha256=sorted(selected), measured_acceptance_count=len(selected),
        training_acceptance_sha256=sorted(training_hashes),
        full_journal_acceptance_overlap_count=len(set(atomic_hashes) & training_hashes),
        measured_acceptance_disjoint=True, original_signed_replay_exact=True,
        shared_encoded_pack_read=True, only_phase_roots_unpacked=True)
    return core, typed, sequence, tuple(selected[key] for key in sorted(selected)), metadata


def _boundary_stats(report):
    counters = report["heldout_boundary"]
    needed = ("target_calls", "fast_calls", "original_calls", "eligible_calls", "measured_calls",
              "dispatch_cpu_ns", "exceptions", "guard_bypass_calls")
    need(type(counters) is dict and all(type(counters[key]) is int and counters[key] >= 0 for key in needed),
         "boundary_counter_shape")
    need(counters["target_calls"] == counters["fast_calls"] + counters["original_calls"]
         == counters["measured_calls"] == counters["eligible_calls"]
         and counters["exceptions"] == counters["guard_bypass_calls"] == 0
         and counters["dispatch_cpu_ns"] > 0, "boundary_counter_accounting")
    return counters


def _measure(root, core, typed, sequence, measurement_keys, policies, context):
    observer_module = _observer()
    originals = (core.replay_rows, core.step, core.authenticate, core.seal, typed.seal, typed._json_type)
    outputs_expected = [item["expected"] for _ in range(REPEATS) for item in sequence]
    result = {choice: [] for choice in policies}
    for trial in range(TRIALS):
        order = policies[trial % len(policies):] + policies[:trial % len(policies)]
        if trial % 2:
            order = tuple(reversed(order))
        for choice in order:
            observer = None
            start = time.process_time_ns()
            try:
                observer = observer_module.NativeCostObserver(root, serializer_choice=choice,
                    context=dict(context, round=trial), measurement_keys=measurement_keys).install()
                replay_start = time.process_time_ns()
                outputs = [core.replay_rows(*item["args"]) for _ in range(REPEATS) for item in sequence]
                replay_cpu = time.process_time_ns() - replay_start
                report = observer.report()
                observer_module.validate_report(report, dict(pid=os.getpid(), thread_id=threading.get_ident()))
            finally:
                if observer is not None:
                    need(observer.uninstall() is True, "observer_uninstall")
            total_cpu = time.process_time_ns() - start
            need(outputs == outputs_expected and all(value is not expected for value, expected
                 in zip(outputs, outputs_expected)), "fresh_exact_signed_replay_outputs")
            need((core.replay_rows, core.step, core.authenticate, core.seal, typed.seal, typed._json_type)
                 == originals, "original_callable_restoration")
            counters = _boundary_stats(report)
            need(counters["target_calls"] == REPEATS * len(measurement_keys), "boundary_workload_count")
            need(counters["fast_calls"] == (counters["target_calls"] if choice == CANDIDATE else 0)
                 and counters["original_calls"] == (counters["target_calls"] if choice == NO_CHANGE else 0),
                 "actual_selected_path")
            need(0 < replay_cpu <= total_cpu, "pilot_cpu_scope")
            result[choice].append(dict(replay_cpu_ns=replay_cpu, total_pilot_cpu_ns=total_cpu,
                boundary_cpu_ns=counters["dispatch_cpu_ns"], exact_replays=len(outputs),
                measured_acceptance_calls=counters["target_calls"], observer_report=report))
    return {choice: dict(trials=rows,
                median_boundary_cpu_ns=int(statistics.median(row["boundary_cpu_ns"] for row in rows)),
                median_replay_cpu_ns=int(statistics.median(row["replay_cpu_ns"] for row in rows)),
                median_total_pilot_cpu_ns=int(statistics.median(row["total_pilot_cpu_ns"] for row in rows)))
            for choice, rows in result.items()}


def _report_path(out, phase, mode):
    return Path(out) / ("r66-r17-r11-" + phase + "-" + mode + ".json")


def observe(root, archive, out, mode, phase):
    root, out = Path(root).resolve(), Path(out).resolve()
    need(phase in LABELS and mode in MODES and bool(sys.flags.optimize) == (mode == "optimized"),
         "observation_mode_phase")
    need(threading.active_count() == 1, "single_owner_thread")
    own = _own_sources()
    frozen = None
    frozen_sha = None
    if phase == "heldout":
        frozen = _verified_frozen(root, out)
        frozen_sha = sha((out / FROZEN_FILE).read_bytes())
        training_hashes = frozen["training_acceptance_sha256"]
        policies = (NO_CHANGE,) + ((frozen["selected"],) if frozen["selected"] else ())
    else:
        need(not (out / FROZEN_FILE).exists() and not (out / PLAN_FILE).exists(), "training_before_freeze")
        training_hashes, policies = (), CHOICES
    started = time.monotonic_ns()
    core, typed, sequence, measurement_keys, inputs = _materialize(root, archive, phase, training_hashes)
    materialized = time.monotonic_ns()
    if frozen:
        need(started > frozen["frozen_at_monotonic_ns"], "heldout_after_freeze")
        need(not set(inputs["journal_sha256"].values()) & set(frozen["training_journal_sha256"].values()),
             "whole_journal_inputs_disjoint")
    observations = {}
    for order in ORDERS:
        seq = sequence if order == "observed" else list(reversed(sequence))
        observations[order] = _measure(root, core, typed, seq, measurement_keys, policies,
            dict(experiment="r66-r17-r11-serializer-selection", phase=phase, mode=mode,
                 order=order, frozen_sha256=frozen_sha, source_root=str(root)))
    need(_own_sources() == own, "experiment_source_unchanged")
    _source_check(root)
    result = dict(schema="r66-r17-r11-serializer-observation-v1", phase=phase, mode=mode,
        optimize=sys.flags.optimize, source_root=str(root), fixed_source_ref=ROOT, fixed_source_tree=TREE,
        source_subset_bound=True, source_pins=SOURCES, experiment_sources=own,
        R23_archive_sha256=R23_ZIP_SHA256, input_sha256=INPUTS, boot=boot(), runner=runner(),
        pid=os.getpid(), owner_thread=threading.get_ident(), python_version=sys.version,
        started_monotonic_ns=started, materialized_monotonic_ns=materialized,
        finished_monotonic_ns=time.monotonic_ns(),
        frozen_validated_before_materialization=phase == "heldout",
        frozen_sha256=frozen_sha, selected=frozen["selected"] if frozen else None,
        policies=list(policies), workload=workload(), inputs=inputs, observations=observations,
        resource_contract=CONTRACT, **FLAGS)
    put(_report_path(out, phase, mode), result)
    return result


def _reports(root, out, phase, policies, *, expected_runner=None):
    root, out = Path(root).resolve(), Path(out).resolve()
    bound_runner = runner() if expected_runner is None else _resolve_live_runner(
        os.environ.get("RUNNER_NAME"), expected_runner)
    reports = {}
    for mode in MODES:
        row = read(_report_path(out, phase, mode))
        need(row["schema"] == "r66-r17-r11-serializer-observation-v1" and row["phase"] == phase
             and row["mode"] == mode and bool(row["optimize"]) == (mode == "optimized")
             and row["source_root"] == str(root) and row["fixed_source_ref"] == ROOT
             and row["fixed_source_tree"] == TREE and row["source_subset_bound"] is True
             and row["source_pins"] == SOURCES and row["experiment_sources"] == _own_sources()
             and row["input_sha256"] == INPUTS and row["R23_archive_sha256"] == R23_ZIP_SHA256
             and row["policies"] == list(policies) and row["workload"] == workload()
             and row["resource_contract"] == CONTRACT
             and all(row[key] is value if type(value) is bool else row[key] == value for key, value in FLAGS.items()),
             "observation_binding:" + mode)
        need(row["boot"] == boot() and row["runner"] == bound_runner
             and 0 < row["started_monotonic_ns"] <= row["materialized_monotonic_ns"]
             <= row["finished_monotonic_ns"], "observation_runner_time")
        inputs = row["inputs"]
        expected_roots = {label + "/" + kind for label in LABELS[phase] for kind in ("basis", "journal", "memorial")}
        need(set(inputs["unpacked_roots"]) == expected_roots and inputs["labels"] == list(LABELS[phase])
             and set(inputs["journal_sha256"]) == set(LABELS[phase])
             and inputs["full_journal_rows"] == 24 and len(inputs["full_acceptance_sha256"]) == 24
             and len(set(inputs["full_acceptance_sha256"])) == 24
             and inputs["measured_acceptance_count"] == EXPECTED_BOUNDARY_KEYS[phase]
             and len(inputs["measured_acceptance_sha256"]) == len(set(inputs["measured_acceptance_sha256"]))
             == EXPECTED_BOUNDARY_KEYS[phase] and inputs["measured_acceptance_disjoint"] is True
             and inputs["original_signed_replay_exact"] is True and inputs["only_phase_roots_unpacked"] is True,
             "phase_materialization_scope")
        full, prior = set(inputs["full_acceptance_sha256"]), set(inputs["training_acceptance_sha256"])
        need(set(inputs["measured_acceptance_sha256"]) == full - prior
             and inputs["full_journal_acceptance_overlap_count"] == len(full & prior), "atomic_partition")
        need(set(row["observations"]) == set(ORDERS), "observation_orders")
        for order in ORDERS:
            observations = row["observations"][order]
            need(set(observations) == set(policies), "observed_finite_choices")
            for choice, result in observations.items():
                need(len(result["trials"]) == TRIALS, "round_count")
                for round_index, trial in enumerate(result["trials"]):
                    report = trial["observer_report"]
                    _observer().validate_report(report, dict(pid=row["pid"], thread_id=row["owner_thread"]))
                    need(report["serializer_choice"] == choice
                         and report["serializer_context"] == dict(
                             experiment="r66-r17-r11-serializer-selection", phase=phase, mode=mode,
                             order=order, round=round_index, frozen_sha256=row["frozen_sha256"],
                             source_root=str(root))
                         and report["diagnostic_measurement_filter"] is True
                         and report["diagnostic_measurement_key_count"] == EXPECTED_BOUNDARY_KEYS[phase]
                         and report["serializer"]["target_calls"] == REPEATS * 24,
                         "actual_dispatch_report_binding")
                    stats = _boundary_stats(report)
                    need(trial["exact_replays"] == REPEATS * len(LABELS[phase])
                         and trial["measured_acceptance_calls"] == stats["target_calls"]
                         == REPEATS * EXPECTED_BOUNDARY_KEYS[phase]
                         and trial["boundary_cpu_ns"] == stats["dispatch_cpu_ns"]
                         and 0 < trial["replay_cpu_ns"] <= trial["total_pilot_cpu_ns"], "trial_accounting")
                    need(stats["fast_calls"] == (stats["target_calls"] if choice == CANDIDATE else 0)
                         and stats["original_calls"] == (stats["target_calls"] if choice == NO_CHANGE else 0),
                         "choice_path_counts")
                for field in ("boundary", "replay", "total_pilot"):
                    values = [trial[field + "_cpu_ns"] for trial in result["trials"]]
                    need(all(type(value) is int and value > 0 for value in values)
                         and result["median_" + field + "_cpu_ns"] == int(statistics.median(values)),
                         "median_rederived:" + field)
        reports[mode] = row
    for field in ("inputs", "source_root", "boot", "runner", "selected", "frozen_sha256", "policies"):
        need(reports["normal"][field] == reports["optimized"][field], "mode_agreement:" + field)
    return reports


def _selection(cycle, types, reports):
    coordinates = tuple(mode + "-" + order for mode in MODES for order in ORDERS)
    protected = ("exact_original_replay", "source_contract", "scoped_dispatch", "fresh_values",
                 "whole_replay_nonworsening", "original_budgets", "process_thread_local")
    names = coordinates + protected
    state = types.StructureState(0, tuple(sorted((name, 1.0) for name in names)), tuple(sorted(protected)))
    contexts = tuple(types.ObservationContext(key,
        tuple(sorted((name, 0.0 if name in coordinates else 1.0) for name in names)),
        tuple(sorted((name, 1.0 if name == key or name in protected else 0.0) for name in names)))
        for key in coordinates)
    policy = types.SelfOrganizationPolicy(max_candidates=1, max_changed_coordinates=len(coordinates),
        require_shadow_nonworsening=True, require_strict_shadow_improvement=True,
        require_reobservation_nonworsening=True)
    diagnosis = cycle.diagnose_structure(state, cycle.observe_structure(state, contexts[0]), contexts[0])
    ratios, replay_ratios, comparisons = {}, {}, {}
    for mode in MODES:
        for order in ORDERS:
            key = mode + "-" + order
            row = reports[mode]["observations"][order]
            old, new = row[NO_CHANGE], row[CANDIDATE]
            ratios[key] = new["median_boundary_cpu_ns"] / old["median_boundary_cpu_ns"]
            replay_ratios[key] = new["median_replay_cpu_ns"] / old["median_replay_cpu_ns"]
            comparisons[key] = dict(boundary_five_percent=new["median_boundary_cpu_ns"] * 100
                <= old["median_boundary_cpu_ns"] * 95,
                whole_replay_nonworsening=new["median_replay_cpu_ns"] <= old["median_replay_cpu_ns"])
    eligible = all(all(value.values()) for value in comparisons.values())
    candidates = (types.FiniteStructureCandidate(CANDIDATE, state.digest,
        tuple(sorted((key, value - 1.0) for key, value in ratios.items())), diagnosis.digest),) if eligible else ()
    need(len(candidates) <= policy.max_candidates, "finite_candidate_limit")
    evaluated = cycle.evaluate_finite_candidates(state, candidates, contexts, policy)
    selected = cycle.select_internal_candidate(evaluated)
    return dict(selected=selected[1].candidate_id if selected else None,
        source_state=state.to_dict(), contexts=[context.to_dict() for context in contexts],
        policy=policy.to_dict(), diagnosis=diagnosis.to_dict(), boundary_ratios=ratios,
        whole_replay_ratios=replay_ratios, comparisons=comparisons,
        reasons=[] if eligible else ["NO_COMMON_FIVE_PERCENT_GUARDED_BOUNDARY_AND_REPLAY_NONWORSENING"],
        evaluated=[dict(state=s.to_dict(), candidate=c.to_dict(), assessment=a.to_dict()) for s, c, a in evaluated])


def _derive(root, out, *, expected_runner=None):
    cycle, types = _canonical(root)
    reports = _reports(root, out, "train", CHOICES, expected_runner=expected_runner)
    for row in reports.values():
        need(row["selected"] is row["frozen_sha256"] is None
             and row["frozen_validated_before_materialization"] is False
             and row["inputs"]["training_acceptance_sha256"] == [], "training_unfrozen")
    decision = _selection(cycle, types, reports)
    normal = reports["normal"]
    return dict(schema="r66-r17-r11-serializer-frozen-v1", source_root=str(Path(root).resolve()),
        boot=normal["boot"], runner=normal["runner"], fixed_source_ref=ROOT, fixed_source_tree=TREE,
        source_pins=SOURCES, experiment_sources=_own_sources(), input_sha256=INPUTS,
        R23_archive_sha256=R23_ZIP_SHA256, workload=workload(),
        training_receipts={mode: sha(_report_path(out, "train", mode).read_bytes()) for mode in MODES},
        training_acceptance_sha256=normal["inputs"]["measured_acceptance_sha256"],
        training_journal_sha256=normal["inputs"]["journal_sha256"],
        status="PROVISIONAL" if decision["selected"] else "NO_CHANGE", baseline_candidate=NO_CHANGE,
        no_change_permitted=True, local_margin_percent=5, resource_contract=CONTRACT,
        **decision, **FLAGS)


def freeze(root, out):
    root, out = Path(root).resolve(), Path(out).resolve()
    need(not any(_report_path(out, "heldout", mode).exists() for mode in MODES), "freeze_before_heldout")
    result = _derive(root, out)
    result["frozen_at_monotonic_ns"] = time.monotonic_ns()
    need(all(result["frozen_at_monotonic_ns"] > read(_report_path(out, "train", mode))["finished_monotonic_ns"]
             for mode in MODES), "freeze_after_training")
    put(out / FROZEN_FILE, result)
    return result


def _verified_frozen(root, out, *, expected_runner=None):
    result = read(Path(out) / FROZEN_FILE)
    derived = dict(result)
    frozen_at = derived.pop("frozen_at_monotonic_ns")
    need(type(frozen_at) is int and frozen_at > 0 and raw(derived) == raw(_derive(root, out, expected_runner=expected_runner)),
         "frozen_selection_rederived")
    need(all(frozen_at > read(_report_path(out, "train", mode))["finished_monotonic_ns"] for mode in MODES),
         "frozen_time_binding")
    return result


def _derive_plan(root, out, *, expected_runner=None):
    out = Path(out).resolve()
    frozen = _verified_frozen(root, out, expected_runner=expected_runner)
    chosen = frozen["selected"]
    policies = (NO_CHANGE,) + ((chosen,) if chosen else ())
    reports = _reports(root, out, "heldout", policies, expected_runner=expected_runner)
    frozen_sha = sha((out / FROZEN_FILE).read_bytes())
    comparisons = {}
    for mode, row in reports.items():
        need(row["frozen_sha256"] == frozen_sha and row["selected"] == chosen
             and row["frozen_validated_before_materialization"] is True
             and row["started_monotonic_ns"] > frozen["frozen_at_monotonic_ns"]
             and row["inputs"]["training_acceptance_sha256"] == frozen["training_acceptance_sha256"]
             and not set(row["inputs"]["journal_sha256"].values())
                 & set(frozen["training_journal_sha256"].values()), "heldout_frozen_binding")
        for order in ORDERS:
            old = row["observations"][order][NO_CHANGE]
            new = row["observations"][order][chosen] if chosen else None
            comparisons[mode + "-" + order] = dict(original_boundary_cpu_ns=old["median_boundary_cpu_ns"],
                candidate_boundary_cpu_ns=new["median_boundary_cpu_ns"] if new else None,
                original_replay_cpu_ns=old["median_replay_cpu_ns"],
                candidate_replay_cpu_ns=new["median_replay_cpu_ns"] if new else None,
                boundary_five_percent=new is not None and new["median_boundary_cpu_ns"] * 100
                    <= old["median_boundary_cpu_ns"] * 95,
                whole_replay_nonworsening=new is not None and new["median_replay_cpu_ns"] <= old["median_replay_cpu_ns"])
    admitted = chosen is not None and all(row["boundary_five_percent"] and row["whole_replay_nonworsening"]
                                         for row in comparisons.values())
    return dict(schema="r66-r17-r11-serializer-plan-v1", source_root=frozen["source_root"],
        fixed_source_ref=ROOT, fixed_source_tree=TREE, boot=frozen["boot"], runner=frozen["runner"],
        source_pins=SOURCES, experiment_sources=_own_sources(), input_sha256=INPUTS,
        R23_archive_sha256=R23_ZIP_SHA256, frozen_sha256=frozen_sha,
        heldout_receipts={mode: sha(_report_path(out, "heldout", mode).read_bytes()) for mode in MODES},
        training_acceptance_sha256=frozen["training_acceptance_sha256"],
        heldout_acceptance_sha256=reports["normal"]["inputs"]["measured_acceptance_sha256"],
        measured_atomic_inputs_disjoint=True, whole_journal_inputs_disjoint=True,
        full_journal_acceptance_overlap_count=reports["normal"]["inputs"]["full_journal_acceptance_overlap_count"],
        selected=chosen if admitted else None, provisional=chosen,
        status="ADMITTED_FOR_BOUNDED_NATIVE_TRIAL" if admitted else "NO_CHANGE" if chosen is None else "ROLLED_BACK",
        no_change_permitted=True, rollback_performed=chosen is not None and not admitted,
        comparisons=comparisons, baseline_candidate=NO_CHANGE, workload=workload(),
        local_boundary_only=True, whole_cycle_comparison_available=False,
        whole_cycle_margin_required_before_adoption=True, full_original_native_oracle_completed=False,
        resource_contract=CONTRACT, **FLAGS)


def qualify(root, out):
    result = _derive_plan(root, out)
    put(Path(out) / PLAN_FILE, result)
    return result


def live(out, *, expected_runner=None):
    """Rederive with current identity or a caller-validated live-only context.

    Main must validate independent runner observation, fresh boot, current
    source and exact trial/context binding before supplying expected_runner.
    Missing identity is rejected before reading any stored plan.
    """
    bound_runner = _resolve_live_runner(os.environ.get("RUNNER_NAME"), expected_runner)
    out = Path(out).resolve()
    path = out / PLAN_FILE
    result = read(path)
    need(raw(result) == raw(_derive_plan(Path(result["source_root"]), out,
         expected_runner=bound_runner)), "live_plan_rederived")
    return result, sha(path.read_bytes())


def identity_selftest():
    """Direct transport-contract tests; do not alter env, clocks or receipts."""
    environment_before = dict(os.environ)
    passing = ((None, "CURRENT_RUNNER"), ("CURRENT_RUNNER", None),
               ("CURRENT_RUNNER", "CURRENT_RUNNER"))
    for current, expected in passing:
        need(_resolve_live_runner(current, expected) == "CURRENT_RUNNER", "identity_positive_case")
    refusals = (
        ("missing_both", None, None, "live_runner_required"),
        ("conflicting_current", "OTHER_RUNNER", "CURRENT_RUNNER", "live_runner_conflict"),
        ("empty_expected", None, "", "live_expected_runner_invalid"),
        ("nonstring_expected", None, 17, "live_expected_runner_invalid"),
        ("empty_current", "", "CURRENT_RUNNER", "live_current_runner_invalid"),
        ("nonstring_current", 17, "CURRENT_RUNNER", "live_current_runner_invalid"),
    )
    rejected = []
    for label, current, expected, reason in refusals:
        try:
            _resolve_live_runner(current, expected)
        except ValueError as exc:
            need(str(exc) == "r66r17r11_selection:" + reason, "identity_rejection_reason:" + label)
            rejected.append(label)
        else:
            raise ValueError("r66r17r11_selection:identity_rejection_missing:" + label)
    need(dict(os.environ) == environment_before, "identity_environment_unchanged")
    return dict(positive_identity_cases=len(passing), rejected_identity_cases=rejected,
                environment_unchanged=True, clocks_not_substituted=True,
                saved_plan_identity_not_used=True, native_cycle_executed=False)


def selftest(root):
    cycle, types = _canonical(root)
    observations = {mode: {"observations": {order: {
        NO_CHANGE: {"median_boundary_cpu_ns": 100, "median_replay_cpu_ns": 1000},
        CANDIDATE: {"median_boundary_cpu_ns": 96, "median_replay_cpu_ns": 990}}
        for order in ORDERS}} for mode in MODES}
    rejected = _selection(cycle, types, observations)
    need(rejected["selected"] is None and rejected["evaluated"] == [], "insufficient_margin_NO_CHANGE")
    observations["normal"]["observations"]["observed"][CANDIDATE]["median_boundary_cpu_ns"] = 50
    need(_selection(cycle, types, observations)["selected"] is None, "one_coordinate_is_not_global_gain")
    for mode in MODES:
        for order in ORDERS:
            observations[mode]["observations"][order][CANDIDATE]["median_boundary_cpu_ns"] = 90
    need(_selection(cycle, types, observations)["selected"] == CANDIDATE, "canonical_finite_choice")
    observations["optimized"]["observations"]["reversed"][CANDIDATE]["median_replay_cpu_ns"] = 1001
    need(_selection(cycle, types, observations)["selected"] is None, "replay_regression_NO_CHANGE")
    return dict(canonical_evaluator_executed=True, finite_gate_cases=4, NO_CHANGE_preserved=True,
                runner_identity=identity_selftest(), fixtures_materialized=False, native_cycle_executed=False)


if __name__ == "__main__":
    command = sys.argv[1]
    if command in ("train", "heldout"):
        result = observe(Path(sys.argv[2]), Path(sys.argv[3]), Path(sys.argv[4]), sys.argv[5], command)
        print(json.dumps(dict(phase=result["phase"], mode=result["mode"],
            measured_acceptance_count=result["inputs"]["measured_acceptance_count"]), **KW))
    elif command in ("freeze", "qualify"):
        result = globals()[command](Path(sys.argv[2]), Path(sys.argv[3]))
        print(json.dumps(dict(status=result["status"], selected=result["selected"]), **KW))
    elif command == "selftest":
        print(json.dumps(selftest(Path(sys.argv[2])), **KW))
    elif command == "identity-selftest":
        print(json.dumps(identity_selftest(), **KW))
    else:
        raise ValueError("r66r17r11_selection:command")

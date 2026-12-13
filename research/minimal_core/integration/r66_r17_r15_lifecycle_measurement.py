"""R15 finite lifecycle observations for unchanged R10/R14 observers.

Four identical chunk boundaries separate work count from report frequency.
Reports are preserved verbatim and all prefix validators run after uninstall.
Exclusive process-CPU intervals include real checks, never estimated savings.
This is a fixed signed-journal experiment, not a Native trial or adoption gate.
No source, callable, clock, environment, journal, HMAC or observer is patched.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""

import copy
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import sys
import threading
import time


HERE = Path(__file__).resolve()
ROOT = "78697db8eae1471c7291e5d3c8d204175c529a73"
TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
SCHEMA = "r66-r17-r15-lifecycle-observation-v1"
BASELINE = "RETAINED_R10_NO_CHANGE"
COMPACT = "COMPACT_NO_CHANGE_OBSERVER"
ARMS = (BASELINE, COMPACT)
MODES = ("normal", "optimized")
ORDERS = ("observed", "reversed")
PHASES = ("constructor", "install", "replay", "report_build", "output_checks",
          "uninstall", "report_validation")
ROUNDS = 6
CHUNKS = 4
ACTIONS = {
    "ANCHOR": dict(id="ANCHOR", replay_count=64, report_positions=[0, 64]),
    "LONG_LIFETIME": dict(id="LONG_LIFETIME", replay_count=256, report_positions=[0, 256]),
    "MORE_REPORTS": dict(id="MORE_REPORTS", replay_count=64,
                         report_positions=[0, 16, 32, 48, 64]),
}
PINNED = {
    "r66_r17_r14_observer_selection.py": "afe52a0e251ca12fd4d4be2e4f96c98f3a7e515e",
    "r66_r17_r11_serializer_selection.py": "3640ea8a551f888c4424d648c6cf9145dce1355f",
    "r66_r17_r10_native_cost_observer.py": "1c43a976e4d85345ad413e2d5a51a74b2df28413",
    "r66_r17_r8_native_cost_observer.py": "cb5e1c96714b44ead615cd34a3f14cdc9de6a8e0",
    "r66_r17_r10_acceptance_serialization.py": "221528f7f25975945047eba0e6bf8cd0031310d8",
    "r66_r17_r14_native_cost_observer.py": "ef6edc70f2fcd93abbe4be69d73b65902ef7b283",
}
CONTRACT = dict(cpu_limit_usec=180000000, wall_limit_ns=240000000000,
    headroom_target_usec=135000000, combined_cache_bytes=67108864,
    combined_cache_entries=512, extra_result_cache_bytes=0, extra_result_cache_entries=0)
FLAGS = dict(authority=False, execution_permission=False, production_activation=False,
    current_main_certified=False, independent_runner_certified=False,
    performance_certified=False, headroom_135_certified=False,
    native_cycle_executed=False, native_cycle_adoption=False,
    original_function_results_reused=False, qualification_results_cached=False,
    current_reads_skipped=False, active_now=False, future_only=True,
    original_native_oracle_executed=False, full_original_native_oracle_completed=False,
    current_native_execution_eligibility="HOLD")
KW = dict(sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False)
_REFERENCE = None


def need(value, reason):
    if not value:
        raise ValueError("r66r17r15_lifecycle:" + reason)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def raw(value):
    return (json.dumps(value, **KW) + "\n").encode()


def file_bytes(path):
    path = Path(path)
    need(path.is_file() and not path.is_symlink() and path.resolve() == path,
         "source_path:" + path.name)
    return path.read_bytes()


def own_sources():
    result = {}
    for name, pin in PINNED.items():
        data = file_bytes(HERE.parent / name)
        need(blob(data) == pin, "source_blob:" + name)
        result[name] = dict(git_blob=pin, sha256=sha(data))
    data = file_bytes(HERE)
    result[HERE.name] = dict(git_blob=blob(data), sha256=sha(data))
    return result


def reference():
    global _REFERENCE
    path = HERE.parent / "r66_r17_r14_observer_selection.py"
    data = file_bytes(path)
    need(blob(data) == PINNED[path.name], "retained_selection_source")
    if _REFERENCE is None:
        spec = importlib.util.spec_from_file_location("r15_fixed_r14_selection", path)
        module = importlib.util.module_from_spec(spec)
        exec(compile(data, str(path), "exec", dont_inherit=True,
                     optimize=sys.flags.optimize), vars(module))
        _REFERENCE = module
    need(Path(_REFERENCE.__file__).resolve() == path, "retained_selection_path")
    return _REFERENCE


def boot():
    return Path("/proc/sys/kernel/random/boot_id").read_text().strip()


def runner():
    return os.environ.get("RUNNER_NAME", "LOCAL_RUNNER")


def action_checked(action):
    need(type(action) is dict and type(action.get("id")) is str
         and action["id"] in ACTIONS and set(action) == {"id", "replay_count", "report_positions"}
         and type(action["replay_count"]) is int and type(action["report_positions"]) is list
         and all(type(x) is int for x in action["report_positions"])
         and action == ACTIONS[action["id"]], "finite_action")
    return copy.deepcopy(action)


def _hashes(phase, training_hashes):
    need(phase in ("anchor", "prospective") and type(training_hashes) in (tuple, list),
         "phase_training_hashes")
    values = list(training_hashes)
    need(all(type(x) is str and len(x) == 64 and all(c in "0123456789abcdef" for c in x)
             for x in values)
         and len(values) == len(set(values)) == (0 if phase == "anchor" else 24),
         "phase_training_hash_domain")
    return sorted(values)


def arm_schedule():
    return tuple(ARMS if index % 2 == 0 else tuple(reversed(ARMS)) for index in range(ROUNDS))


def _serializer_context(context, phase, mode, action, order, round_index, arm):
    return dict(r15_context=copy.deepcopy(context),
        r15_trial=dict(phase=phase, mode=mode, action=copy.deepcopy(action),
                       order=order, round=round_index, arm=arm))


def workload(action):
    action = action_checked(action)
    return dict(kind="complete_original_signed_R23_R22_journals",
        arms=list(ARMS), rounds=ROUNDS, arm_schedule=[list(x) for x in arm_schedule()],
        chunk_count=CHUNKS, replays_per_chunk=action["replay_count"] // CHUNKS,
        reports_at_completed_replays=action["report_positions"],
        journal_orders=list(ORDERS), journal_internal_row_order_unchanged=True,
        all_original_journal_rows_replayed=True, original_serializer="NO_CHANGE",
        diagnostic_measurement_keys=None, source_or_result_cache_added=False,
        output_retention="all fresh outputs until the same post-replay result checks",
        report_validation_schedule="all stored prefixes after uninstall, in order with previous",
        phase_clock="process_time_ns; exclusive intervals; no per-original-call added timer",
        total_scope="before constructor through output/alias checks, uninstall and all prefix validation",
        outer_stage_includes_materialization_and_measurement_setup=True,
        original_R14_total_pilot_scope_identical=False,
        checkpoint_encoding_CPU_ns=None, checkpoint_encoding_status="NO_DATA_NOT_MEASURED",
        checkpoint_fsync_CPU_ns=None, checkpoint_fsync_status="NO_DATA_NOT_MEASURED",
        checkpoint_IPC_CPU_ns=None, checkpoint_IPC_status="NO_DATA_NOT_MEASURED",
        Native_report_frequency=None, Native_report_frequency_status="NO_DATA_NOT_EXECUTED",
        resource_contract=dict(CONTRACT))


def _nested(report, arm):
    return report if arm == BASELINE else report["retained_observer_report"]


def _validate_prefix(report, arm, identity, context, position, previous=None):
    ref = reference()
    filename = ("r66_r17_r10_native_cost_observer.py" if arm == BASELINE
                else "r66_r17_r14_native_cost_observer.py")
    ref.bound(filename).validate_report(report, identity, previous=previous)
    need(report["serializer_choice"] == "NO_CHANGE"
         and report["serializer_context"] == context
         and report["diagnostic_measurement_filter"] is False
         and report["input_or_output_retained"] is False, "prefix_original_serializer_and_context")
    if arm == BASELINE:
        need(report["serializer"]["fast_calls"] == 0, "baseline_original_only")
    else:
        need(report["serializer"] is None and report["heldout_boundary"] is None
             and report["dispatch_cpu_ns"] is None, "compact_omitted_not_zero")
    nested = _nested(report, arm)
    for target, expected in (("replay_rows", position), ("authenticate", 12 * position),
                             ("step", 12 * position)):
        row = nested["targets"][target]
        need(row["availability"] == "BOUND"
             and row["counters"]["calls"] == row["counters"]["original_calls"] == expected
             and row["counters"]["exception_calls"] == 0, "prefix_original_calls:" + target)
    need(nested["installed"] is True, "prefix_before_uninstall")
    return ref.common_counts(nested)


def _expected_phases(action):
    names = ["constructor", "install", "report_build"]
    chunk = action["replay_count"] // CHUNKS
    for index in range(1, CHUNKS + 1):
        names.append("replay")
        if index * chunk in action["report_positions"]:
            names.append("report_build")
    return names + ["output_checks", "uninstall", "output_checks"] + [
        "report_validation"] * len(action["report_positions"])


def _ledger(trial, action):
    totals, spans = trial["phase_cpu_ns"], trial["phase_spans"]
    need(type(totals) is dict and set(totals) == set(PHASES)
         and all(type(x) is int and x >= 0 for x in totals.values())
         and type(trial["total_process_cpu_ns"]) is int and trial["total_process_cpu_ns"] > 0
         and type(trial["unattributed_cpu_ns"]) is int and trial["unattributed_cpu_ns"] >= 0,
         "exclusive_CPU_shape")
    need(type(spans) is list and [x["phase"] for x in spans] == _expected_phases(action),
         "exact_phase_schedule")
    previous_end, reconstructed = 0, dict.fromkeys(PHASES, 0)
    for span in spans:
        need(type(span) is dict and set(span) == {"phase", "start_cpu_ns", "end_cpu_ns"}
             and type(span["start_cpu_ns"]) is type(span["end_cpu_ns"]) is int
             and previous_end <= span["start_cpu_ns"] <= span["end_cpu_ns"]
             <= trial["total_process_cpu_ns"], "nonoverlapping_CPU_intervals")
        reconstructed[span["phase"]] += span["end_cpu_ns"] - span["start_cpu_ns"]
        previous_end = span["end_cpu_ns"]
    need(reconstructed == totals and sum(totals.values()) + trial["unattributed_cpu_ns"]
         == trial["total_process_cpu_ns"], "exact_CPU_partition_without_clamping")


def _trial(root, core, typed, sequence, module, arm, arm_order, round_index,
           action, serializer_context):
    original = (core.replay_rows, core.step, core.authenticate, core.seal, typed.seal, typed._json_type)
    expected = [item["expected"] for _ in range(action["replay_count"] // 2) for item in sequence]
    observer, reports, outputs, spans = None, [], [], []
    totals = dict.fromkeys(PHASES, 0)
    counts = []
    start = time.process_time_ns()

    def timed(phase, operation):
        began = time.process_time_ns()
        value = operation()
        ended = time.process_time_ns()
        need(ended >= began, "CPU_clock_monotonic")
        totals[phase] += ended - began
        spans.append(dict(phase=phase, start_cpu_ns=began - start, end_cpu_ns=ended - start))
        return value

    def output_checks():
        need(outputs == expected and len(outputs) == action["replay_count"]
             and all(value is not oracle for value, oracle in zip(outputs, expected))
             and len({id(value) for value in outputs}) == len(outputs),
             "exact_fresh_original_outputs")

    try:
        observer = timed("constructor", lambda: module.NativeCostObserver(root,
            serializer_choice="NO_CHANGE", context=serializer_context, measurement_keys=None))
        timed("install", observer.install)
        reports.append(timed("report_build", observer.report))
        per_chunk = action["replay_count"] // CHUNKS
        for index in range(1, CHUNKS + 1):
            values = timed("replay", lambda: [core.replay_rows(*item["args"])
                for _ in range(per_chunk // 2) for item in sequence])
            outputs.extend(values)
            if index * per_chunk in action["report_positions"]:
                reports.append(timed("report_build", observer.report))
        timed("output_checks", output_checks)
    finally:
        if observer is not None:
            need(timed("uninstall", observer.uninstall) is True, "observer_uninstalled")

    def alias_checks():
        need((core.replay_rows, core.step, core.authenticate, core.seal,
              typed.seal, typed._json_type) == original, "original_aliases_restored")
    timed("output_checks", alias_checks)
    identity, previous = dict(pid=os.getpid(), thread_id=threading.get_ident()), None
    for report, position in zip(reports, action["report_positions"]):
        counts.append(timed("report_validation", lambda: _validate_prefix(
            report, arm, identity, serializer_context, position, previous)))
        previous = report
    total = time.process_time_ns() - start
    residual = total - sum(totals.values())
    need(residual >= 0, "negative_CPU_residual")
    result = dict(round=round_index, arm_order=list(arm_order), arm_position=arm_order.index(arm),
        phase_cpu_ns=totals, phase_spans=spans, total_process_cpu_ns=total,
        unattributed_cpu_ns=residual, exact_replays=len(outputs),
        report_positions=copy.deepcopy(action["report_positions"]), reports=reports,
        original_outputs_equal=True, fresh_output_objects=True, original_aliases_restored=True,
        report_validation_after_uninstall=True, all_prefixes_validated_with_previous=True,
        phase_intervals_overlap=False, negative_residual_clamped=False)
    _ledger(result, action)
    return result, counts


def observe(root, archive, out, mode, phase, action, context, training_hashes=()):
    """Return a document only; the root protocol owns exclusive artifact writes."""
    root, archive, out = Path(root).resolve(), Path(archive).resolve(), Path(out).resolve()
    action, hashes = action_checked(action), _hashes(phase, training_hashes)
    need(mode in MODES and bool(sys.flags.optimize) == (mode == "optimized")
         and threading.active_count() == 1 and type(context) is dict, "mode_owner_context")
    need(json.loads(raw(context)) == context, "JSON_context_roundtrip")
    context = copy.deepcopy(context)
    started, started_cpu = time.monotonic_ns(), time.process_time_ns()
    source_receipts = own_sources()
    ref = reference()
    materializer_phase = "train" if phase == "anchor" else "heldout"
    core, typed, sequence, unused_keys, inputs = ref.legacy()._materialize(
        root, archive, materializer_phase, hashes)
    materialized = time.monotonic_ns()
    ref.input_scope(inputs, materializer_phase)
    need(inputs["training_acceptance_sha256"] == hashes, "exact_training_hashes")
    baseline = ref.bound("r66_r17_r10_native_cost_observer.py")
    compact = ref.bound("r66_r17_r14_native_cost_observer.py")
    original = (core.replay_rows, core.step, core.authenticate, core.seal, typed.seal, typed._json_type)
    observations = {}
    for order in ORDERS:
        ordered = sequence if order == "observed" else tuple(reversed(sequence))
        table = {arm: dict(trials=[]) for arm in ARMS}
        for round_index, arm_order in enumerate(arm_schedule()):
            per_arm_counts = {}
            for arm in arm_order:
                need((core.replay_rows, core.step, core.authenticate, core.seal,
                      typed.seal, typed._json_type) == original, "originals_before_arm")
                serializer_context = _serializer_context(context, phase, mode, action,
                    order, round_index, arm)
                trial, counts = _trial(root, core, typed, ordered,
                    baseline if arm == BASELINE else compact, arm, arm_order, round_index,
                    action, serializer_context)
                table[arm]["trials"].append(trial)
                per_arm_counts[arm] = counts
            need(per_arm_counts[BASELINE] == per_arm_counts[COMPACT],
                 "same_original_prefix_counts_and_guard_coverage")
        observations[order] = table
    need(own_sources() == source_receipts, "experiment_sources_unchanged")
    ref.legacy()._source_check(root)
    finished = time.monotonic_ns()
    return dict(schema=SCHEMA, mode=mode, optimize=sys.flags.optimize, phase=phase,
        action=action, context=context, context_sha256=sha(raw(context)),
        pid=os.getpid(), thread_id=threading.get_ident(), boot=boot(), runner=runner(),
        source_root=str(root), fixed_source_ref=ROOT, fixed_source_tree=TREE,
        source_pins=copy.deepcopy(ref.legacy().SOURCES), experiment_sources=source_receipts,
        R23_archive_sha256=ref.legacy().R23_ZIP_SHA256,
        input_sha256=copy.deepcopy(ref.legacy().INPUTS), inputs=inputs,
        materializer_phase=materializer_phase, training_hashes=hashes,
        started_monotonic_ns=started, materialized_monotonic_ns=materialized,
        finished_monotonic_ns=finished, observation_total_CPU_ns=time.process_time_ns() - started_cpu,
        workload=workload(action), observations=observations,
        measured_atomic_inputs_disjoint=False, retained_materializer_atomic_filter_not_used=True,
        whole_journal_rows_preserved=True,
        observer_source_unchanged=True, local_experiment_only=True,
        scope="one action; two complete signed journals; finite lifetimes and report schedules",
        **FLAGS)


def validate_observation(doc, expected_context, *, root, mode, phase, action, training_hashes=()):
    """Audit saved intervals and every raw prefix using exact retained validators."""
    root, action = Path(root).resolve(), action_checked(action)
    hashes = _hashes(phase, training_hashes)
    ref = reference()
    ref.legacy()._source_check(root)
    need(type(doc) is dict and mode in MODES and type(expected_context) is dict
         and doc["schema"] == SCHEMA and doc["mode"] == mode and doc["phase"] == phase
         and type(doc["optimize"]) is int and doc["optimize"] == (1 if mode == "optimized" else 0)
         and doc["action"] == action and doc["context"] == expected_context
         and doc["context_sha256"] == sha(raw(expected_context))
         and doc["source_root"] == str(root) and doc["fixed_source_ref"] == ROOT
         and doc["fixed_source_tree"] == TREE and doc["source_pins"] == ref.legacy().SOURCES
         and doc["experiment_sources"] == own_sources()
         and doc["R23_archive_sha256"] == ref.legacy().R23_ZIP_SHA256
         and doc["input_sha256"] == ref.legacy().INPUTS, "saved_observation_binding")
    materializer_phase = "train" if phase == "anchor" else "heldout"
    need(doc["materializer_phase"] == materializer_phase and doc["training_hashes"] == hashes
         and doc["inputs"]["training_acceptance_sha256"] == hashes,
         "saved_phase_training_binding")
    ref.input_scope(doc["inputs"], materializer_phase)
    need(type(doc["pid"]) is int and doc["pid"] > 0
         and type(doc["thread_id"]) is int and doc["thread_id"] > 0
         and type(doc["boot"]) is str and doc["boot"] == boot()
         and type(doc["runner"]) is str and doc["runner"] == runner()
         and all(type(doc[k]) is int for k in
                 ("started_monotonic_ns", "materialized_monotonic_ns", "finished_monotonic_ns"))
         and 0 < doc["started_monotonic_ns"] <= doc["materialized_monotonic_ns"]
         < doc["finished_monotonic_ns"] <= time.monotonic_ns()
         and type(doc["observation_total_CPU_ns"]) is int and doc["observation_total_CPU_ns"] > 0,
         "saved_identity_clock_shape")
    need(doc["workload"] == workload(action) and set(doc["observations"]) == set(ORDERS)
         and doc["measured_atomic_inputs_disjoint"] is False
         and doc["retained_materializer_atomic_filter_not_used"] is True
         and doc["whole_journal_rows_preserved"] is doc["observer_source_unchanged"]
         is doc["local_experiment_only"] is True
         and all(type(doc[k]) is type(v) and doc[k] == v for k, v in FLAGS.items()),
         "saved_workload_and_nonadoption_scope")
    identity = dict(pid=doc["pid"], thread_id=doc["thread_id"])
    total_trials_cpu, validated_prefixes = 0, 0
    for order in ORDERS:
        table = doc["observations"][order]
        need(set(table) == set(ARMS), "two_fixed_arms")
        common = {}
        for arm in ARMS:
            trials = table[arm]["trials"]
            need(type(trials) is list and len(trials) == ROUNDS, "six_balanced_rounds")
            for index, trial in enumerate(trials):
                schedule = arm_schedule()[index]
                need(trial["round"] == index and trial["arm_order"] == list(schedule)
                     and trial["arm_position"] == schedule.index(arm)
                     and trial["exact_replays"] == action["replay_count"]
                     and trial["report_positions"] == action["report_positions"]
                     and trial["original_outputs_equal"] is trial["fresh_output_objects"]
                     is trial["original_aliases_restored"] is True
                     and trial["report_validation_after_uninstall"] is True
                     and trial["all_prefixes_validated_with_previous"] is True
                     and trial["phase_intervals_overlap"] is trial["negative_residual_clamped"] is False,
                     "saved_trial_scope")
                _ledger(trial, action)
                reports = trial["reports"]
                need(type(reports) is list and len(reports) == len(action["report_positions"]),
                     "all_raw_prefix_reports")
                context = _serializer_context(expected_context, phase, mode, action, order, index, arm)
                previous, rows = None, []
                for report, position in zip(reports, action["report_positions"]):
                    rows.append(_validate_prefix(report, arm, identity, context, position, previous))
                    previous = report
                    validated_prefixes += 1
                common[(index, arm)] = rows
                total_trials_cpu += trial["total_process_cpu_ns"]
        need(all(common[(index, BASELINE)] == common[(index, COMPACT)] for index in range(ROUNDS)),
             "saved_common_original_prefix_counts")
    need(total_trials_cpu <= doc["observation_total_CPU_ns"], "trials_inside_observation_CPU_scope")
    return dict(schema="r66-r17-r15-lifecycle-validation-v1", status="PASS",
        phase=phase, mode=mode, action=action["id"], trial_count=ROUNDS * len(ARMS) * len(ORDERS),
        prefix_reports_validated=validated_prefixes, summed_trial_CPU_ns=total_trials_cpu,
        source_and_context_bound=True, intervals_nonoverlapping=True,
        all_original_prefix_counts_equal=True, native_cycle_executed=False,
        performance_certified=False, authority=False)


def selftest(root):
    """Source/finite-domain/CPU-ledger checks only; no benchmark or Native entry."""
    own_sources()
    reference().legacy()._source_check(root)
    cases = []
    for name, action in ACTIONS.items():
        action_checked(action)
        need(action["replay_count"] % (CHUNKS * 2) == 0, "whole_journal_chunk_alignment")
        need(_expected_phases(action).count("report_build")
             == _expected_phases(action).count("report_validation") == len(action["report_positions"]),
             "report_validation_partition")
        cases.append("finite_action:" + name)
    need(all(sum(order[i] == arm for order in arm_schedule()) == 3
             for arm in ARMS for i in range(2)), "balanced_schedule")
    cases.append("balanced_AB_BA")
    invalid = [("replay_count", dict(ACTIONS["ANCHOR"], replay_count=65)),
               ("missing_start_report", dict(ACTIONS["ANCHOR"], report_positions=[64])),
               ("long_extra_report", dict(ACTIONS["LONG_LIFETIME"], report_positions=[0, 64, 256]))]
    for label, action in invalid:
        try:
            action_checked(action)
        except ValueError:
            cases.append("reject_" + label)
        else:
            raise ValueError("r66r17r15_lifecycle:nonfinite_action_accepted")
    action = ACTIONS["ANCHOR"]
    spans, totals, end = [], dict.fromkeys(PHASES, 0), 0
    for phase in _expected_phases(action):
        spans.append(dict(phase=phase, start_cpu_ns=end + 1, end_cpu_ns=end + 3))
        totals[phase] += 2
        end += 3
    trial = dict(phase_cpu_ns=totals, phase_spans=spans,
                 total_process_cpu_ns=end + 1, unattributed_cpu_ns=end + 1 - sum(totals.values()))
    _ledger(trial, action)
    for label in ("negative_residual", "overlap", "wrong_phase_total"):
        changed = copy.deepcopy(trial)
        if label == "negative_residual":
            changed["unattributed_cpu_ns"] = -1
        elif label == "overlap":
            changed["phase_spans"][1]["start_cpu_ns"] = 0
        else:
            changed["phase_cpu_ns"]["replay"] += 1
        try:
            _ledger(changed, action)
        except ValueError:
            cases.append("reject_" + label)
        else:
            raise ValueError("r66r17r15_lifecycle:invalid_ledger_accepted")
    return dict(schema="r66-r17-r15-lifecycle-selftest-v1", status="PASS", cases=cases, case_count=len(cases),
        benchmark_executed=False, native_cycle_executed=False, authority=False)

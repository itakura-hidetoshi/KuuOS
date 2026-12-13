"""R14: evidence-directed observation of the unchanged signed replay.

An existing Active Inference kernel supplies a research observation advisory.
It does not select a Native implementation or confer performance authority.
This finite experiment compares retained R10 instrumentation, a compact R14
adapter, and the original replay without the extra diagnostic observer.
The original reference is never an adoption candidate. All signed journal
rows and all original result, authentication and transition checks remain.

Six fixed arm permutations balance measurement order. Separate full journals
are unpacked only after the training choice is frozen. Seven acceptance
arguments overlap between those journals; no atomic independence is claimed.
Both whole-replay and total-pilot CPU require a common five-percent margin.
Even an admitted local observer candidate still requires a bounded Native
trial, the original oracle, headroom and separate-runner certification.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from __future__ import annotations

import copy
import hashlib
import importlib.util
import itertools
import json
import os
from pathlib import Path
import statistics
import sys
import threading
import time

HERE = Path(__file__).resolve()
REPO = HERE.parents[3]
ROOT = "78697db8eae1471c7291e5d3c8d204175c529a73"
TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
PINNED = {
    "r66_r17_r11_serializer_selection.py": "3640ea8a551f888c4424d648c6cf9145dce1355f",
    "r66_r17_r10_native_cost_observer.py": "1c43a976e4d85345ad413e2d5a51a74b2df28413",
    "r66_r17_r8_native_cost_observer.py": "cb5e1c96714b44ead615cd34a3f14cdc9de6a8e0",
    "r66_r17_r10_acceptance_serialization.py": "221528f7f25975945047eba0e6bf8cd0031310d8",
    "r66_r17_r14_native_cost_observer.py": "ef6edc70f2fcd93abbe4be69d73b65902ef7b283",
    "r66_r17_r14_active_observation.py": "082d0eda5ede898073d32ee7fdd1f127260b1af4",
}
BASELINE = "RETAINED_R10_NO_CHANGE"
COMPACT = "COMPACT_NO_CHANGE_OBSERVER"
REFERENCE = "ORIGINAL_REFERENCE_ONLY"
ARMS = (BASELINE, COMPACT, REFERENCE)
MODES = ("normal", "optimized")
ORDERS = ("observed", "reversed")
FIELDS = ("replay", "total_pilot")
ROUNDS = 6
REPEATS = 32
FROZEN_FILE = "r66-r17-r14-observer-frozen.json"
PLAN_FILE = "r66-r17-r14-observer-plan.json"
ADVICE_FILE = "r66-r17-r14-active-observation.json"
KW = dict(sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False)
CONTRACT = dict(cpu_limit_usec=180000000, wall_limit_ns=240000000000,
    headroom_target_usec=135000000, combined_cache_bytes=67108864,
    combined_cache_entries=512, extra_result_cache_bytes=0, extra_result_cache_entries=0)
FLAGS = dict(authority=False, execution_permission=False, production_activation=False,
    current_main_certified=False, independent_runner_certified=False,
    current_native_execution_eligibility="HOLD", performance_certified=False,
    headroom_135_certified=False, full_original_native_oracle_completed=False,
    native_cycle_executed=False, native_cycle_adoption=False,
    original_function_results_reused=False, qualification_results_cached=False,
    current_reads_skipped=False, active_now=False, future_only=True)
_MODULES = {}


def need(value, reason):
    if not value:
        raise ValueError("r66r17r14_selection:" + reason)


def sha(value):
    return hashlib.sha256(value).hexdigest()


def blob(value):
    return hashlib.sha1(b"blob " + str(len(value)).encode() + b"\0" + value).hexdigest()


def raw(value):
    return (json.dumps(value, **KW) + "\n").encode()


def file_bytes(path):
    path = Path(path)
    need(path.is_file() and not path.is_symlink() and path.resolve() == path,
         "regular_source_or_record:" + str(path))
    need(path.stat().st_size <= 64 * 1024 * 1024, "record_size_bound")
    return path.read_bytes()


def read(path):
    result = json.loads(file_bytes(path))
    need(type(result) is dict, "object_record")
    return result


def put(path, value):
    with Path(path).open("xb") as stream:
        stream.write(raw(value))
        stream.flush()
        os.fsync(stream.fileno())


def boot():
    return Path("/proc/sys/kernel/random/boot_id").read_text().strip()


def runner():
    return os.environ.get("RUNNER_NAME", "LOCAL_RUNNER")


def bound(name):
    need(name in PINNED, "registered_source")
    path = HERE.parent / name
    data = file_bytes(path)
    need(blob(data) == PINNED[name], "pinned_source:" + name)
    if name not in _MODULES:
        spec = importlib.util.spec_from_file_location("r14_fixed_" + name[:-3], path)
        module = importlib.util.module_from_spec(spec)
        sys.modules[spec.name] = module
        exec(compile(data, str(path), "exec", dont_inherit=True), module.__dict__)
        _MODULES[name] = module
    module = _MODULES[name]
    need(Path(module.__file__).resolve() == path, "module_path:" + name)
    return module


def legacy():
    return bound("r66_r17_r11_serializer_selection.py")


def own_sources():
    result = {}
    for name, expected in PINNED.items():
        data = file_bytes(HERE.parent / name)
        need(blob(data) == expected, "own_source:" + name)
        result[name] = dict(git_blob=expected, sha256=sha(data))
    data = file_bytes(HERE)
    result[HERE.name] = dict(git_blob=blob(data), sha256=sha(data))
    return result


def advice(out):
    result = bound("r66_r17_r14_active_observation.py").verify(REPO, out)
    need(result["status"] == "ADVISORY_MEASUREMENT_CANDIDATE"
         and result["candidate"]["candidate_id"] == "MEASURE_NO_CHANGE_OBSERVER_OVERHEAD"
         and result["primary_advisory"]["selected_policy"] == "SLOW_DOWN_AND_REOBSERVE"
         and result["endpoint_agreement"] is True
         and result["automatic_adoption_permitted"] is False
         and result["authority"] is False, "actual_AIF_measurement_advice")
    return sha(file_bytes(Path(out) / ADVICE_FILE))


def arm_schedule(arms):
    arms = tuple(arms)
    need(arms in (ARMS, (BASELINE, REFERENCE)), "finite_arms")
    permutations = tuple(itertools.permutations(arms))
    result = permutations * (ROUNDS // len(permutations))
    need(len(result) == ROUNDS, "six_balanced_rounds")
    for arm in arms:
        need(all(sum(row[index] == arm for row in result) == ROUNDS // len(arms)
                 for index in range(len(arms))), "balanced_arm_positions")
    return result


def workload(arms):
    return dict(kind="complete_original_signed_R23_R22_journals",
        source="exact retained R11 materializer and original R22 replay",
        arms=list(arms), arm_schedule=[list(row) for row in arm_schedule(arms)],
        rounds=ROUNDS, repeats_per_round=REPEATS, journal_orders=list(ORDERS),
        order_unit="whole journals; each signed journal's row order is unchanged",
        schedule_kind="fixed synthetic pilot; not an observed Native chronological trace",
        training_labels=list(legacy().LABELS["train"]),
        heldout_labels=list(legacy().LABELS["heldout"]),
        reference_is_adoption_candidate=False,
        extra_observer_absent_only_in_reference=True,
        original_replay_authentication_and_transition_checks_unchanged=True,
        measured_atomic_input_independence_claimed=False,
        all_original_journal_rows_replayed=True,
        whole_replay_clock="process_time_ns around all complete replays",
        total_pilot_clock="process_time_ns before constructor through report validation and uninstall",
        setup_materialization_and_qualification_outside_trial=True,
        outer_observation_CPU_includes_materialization_and_all_trials=True,
        omitted_acceptance_boundary_CPU=None,
        omitted_acceptance_boundary_status="NO_DATA_OMITTED_IN_COMPACT",
        resource_contract=CONTRACT)


def common_counts(report):
    return dict(
        targets={name: dict(availability=row["availability"],
            counts=None if row["counters"] is None else
                {key: row["counters"][key] for key in
                 ("calls", "original_calls", "completed_calls", "exception_calls",
                  "measured_calls", "foreign_thread_calls", "guard_bypass_calls",
                  "depth_overflow_calls", "clock_bypass_calls")})
            for name, row in report["targets"].items()},
        seal_contexts=None if report["seal_contexts"] is None else
            {name: {key: row[key] for key in
                    ("calls", "completed_calls", "exception_calls", "measured_calls")}
             for name, row in report["seal_contexts"].items()},
        module_aliases=report["module_aliases"])


def validate_observer(report, arm, pid, thread):
    identity = dict(pid=pid, thread_id=thread)
    if arm == BASELINE:
        bound("r66_r17_r10_native_cost_observer.py").validate_report(report, identity)
        need(report["serializer_choice"] == "NO_CHANGE"
             and report["diagnostic_measurement_filter"] is False
             and report["serializer"]["fast_calls"] == 0, "baseline_original_serializer")
        return report
    if arm == COMPACT:
        bound("r66_r17_r14_native_cost_observer.py").validate_report(report, identity)
        need(report["serializer"] is None and report["heldout_boundary"] is None,
             "omitted_acceptance_is_not_zero")
        return report["retained_observer_report"]
    need(arm == REFERENCE and report is None, "reference_no_observer_claim")
    return None


def measured_sequence(root, core, typed, sequence, arms, context):
    baseline = bound("r66_r17_r10_native_cost_observer.py")
    compact = bound("r66_r17_r14_native_cost_observer.py")
    originals = (core.replay_rows, core.step, core.authenticate, core.seal,
                 typed.seal, typed._json_type)
    expected = [item["expected"] for _ in range(REPEATS) for item in sequence]
    results = {arm: [] for arm in arms}
    for round_index, arm_order in enumerate(arm_schedule(arms)):
        round_counts = {}
        for arm in arm_order:
            need((core.replay_rows, core.step, core.authenticate, core.seal,
                  typed.seal, typed._json_type) == originals, "originals_before_arm")
            observer = None
            report = None
            start = time.process_time_ns()
            try:
                if arm != REFERENCE:
                    module = baseline if arm == BASELINE else compact
                    observer = module.NativeCostObserver(root, serializer_choice="NO_CHANGE",
                        context=dict(context, round=round_index, arm=arm),
                        measurement_keys=None).install()
                replay_start = time.process_time_ns()
                outputs = [core.replay_rows(*item["args"])
                           for _ in range(REPEATS) for item in sequence]
                replay_cpu = time.process_time_ns() - replay_start
                need(outputs == expected and all(value is not original for value, original
                     in zip(outputs, expected)) and len({id(value) for value in outputs}) == len(outputs),
                     "exact_fresh_original_replay_results")
                if observer is not None:
                    report = observer.report()
                    retained = validate_observer(report, arm, os.getpid(), threading.get_ident())
                    counts = common_counts(retained)
                    need(counts["targets"]["replay_rows"]["counts"]["calls"] == len(outputs),
                         "all_original_replays_counted")
                    round_counts[arm] = counts
            finally:
                if observer is not None:
                    need(observer.uninstall() is True, "observer_uninstalled")
            total_cpu = time.process_time_ns() - start
            need((core.replay_rows, core.step, core.authenticate, core.seal,
                  typed.seal, typed._json_type) == originals, "originals_restored_after_arm")
            need(0 < replay_cpu <= total_cpu, "measured_CPU_scope")
            results[arm].append(dict(round=round_index, arm_position=arm_order.index(arm),
                arm_order=list(arm_order), replay_cpu_ns=replay_cpu,
                total_pilot_cpu_ns=total_cpu, exact_replays=len(outputs),
                original_outputs_equal=True, fresh_output_objects=True,
                observer_report=report, extra_observer_installed=arm != REFERENCE))
        if COMPACT in arms:
            need(round_counts[BASELINE] == round_counts[COMPACT],
                 "same_original_calls_contexts_and_guard_coverage")
    return {arm: dict(trials=trials,
        median_replay_cpu_ns=int(statistics.median(x["replay_cpu_ns"] for x in trials)),
        median_total_pilot_cpu_ns=int(statistics.median(x["total_pilot_cpu_ns"] for x in trials)))
        for arm, trials in results.items()}


def report_path(out, phase, mode):
    return Path(out) / ("r66-r17-r14-observer-" + phase + "-" + mode + ".json")


def recorded_context(row, order, round_index, arm):
    return dict(boot=row["boot"], runner=row["runner"], phase=row["phase"],
        mode=row["mode"], source_root=row["source_root"], source_ref=ROOT,
        advice_sha256=row["advice_sha256"], frozen_sha256=row["frozen_sha256"],
        order=order, round=round_index, arm=arm)


def context_binding(report, row, order, round_index, arm):
    need(report["serializer_context"] == recorded_context(row, order, round_index, arm),
         "observer_report_exact_trial_context")


def input_scope(inputs, phase):
    labels = list(legacy().LABELS[phase])
    roots = {label + "/" + kind for label in labels for kind in ("basis", "journal", "memorial")}
    def digest(value):
        return type(value) is str and len(value) == 64 and all(c in "0123456789abcdef" for c in value)
    need(inputs["labels"] == labels and set(inputs["journal_sha256"]) == set(labels)
         and len(set(inputs["journal_sha256"].values())) == 2
         and all(digest(x) for x in inputs["journal_sha256"].values())
         and set(inputs["unpacked_roots"]) == roots
         and all(digest(x) for x in inputs["unpacked_roots"].values())
         and all(inputs["journal_sha256"][label] == inputs["unpacked_roots"][label + "/journal"]
                 for label in labels)
         and inputs["original_signed_replay_exact"] is True
         and type(inputs["full_journal_rows"]) is int and inputs["full_journal_rows"] == 24
         and len(inputs["full_acceptance_sha256"]) == len(set(inputs["full_acceptance_sha256"])) == 24
         and inputs["only_phase_roots_unpacked"] is True, "materialized_input_scope")
    full, prior = set(inputs["full_acceptance_sha256"]), set(inputs["training_acceptance_sha256"])
    measured = set(inputs["measured_acceptance_sha256"])
    need(all(digest(x) for x in full | prior | measured)
         and len(inputs["training_acceptance_sha256"]) == len(prior) == (0 if phase == "train" else 24)
         and len(inputs["measured_acceptance_sha256"]) == len(measured)
         == inputs["measured_acceptance_count"] == legacy().EXPECTED_BOUNDARY_KEYS[phase]
         and measured == full - prior
         and inputs["measured_acceptance_disjoint"] is True
         and type(inputs["full_journal_acceptance_overlap_count"]) is int
         and inputs["full_journal_acceptance_overlap_count"] == len(full & prior)
         == (0 if phase == "train" else 7), "retained_atomic_partition_metadata")


def observe(root, archive, out, mode, phase):
    root, archive, out = Path(root).resolve(), Path(archive).resolve(), Path(out).resolve()
    need(mode in MODES and phase in ("train", "heldout")
         and bool(sys.flags.optimize) == (mode == "optimized")
         and threading.active_count() == 1, "observation_mode_phase_owner")
    started_cpu, started = time.process_time_ns(), time.monotonic_ns()
    source_pins = own_sources()
    advice_sha = advice(out)
    if phase == "train":
        need(not (out / FROZEN_FILE).exists() and not (out / PLAN_FILE).exists()
             and not any(report_path(out, "heldout", m).exists() for m in MODES),
             "training_precedes_freeze_and_heldout")
        frozen, frozen_sha, training_hashes, arms = None, None, (), ARMS
    else:
        frozen = verified_frozen(root, out)
        frozen_sha = sha(file_bytes(out / FROZEN_FILE))
        training_hashes = frozen["training_acceptance_sha256"]
        arms = ARMS if frozen["selected"] == COMPACT else (BASELINE, REFERENCE)
    core, typed, sequence, unused_measurement_keys, inputs = legacy()._materialize(
        root, archive, phase, training_hashes)
    materialized = time.monotonic_ns()
    context = dict(boot=boot(), runner=runner(), phase=phase, mode=mode,
        source_root=str(root), source_ref=ROOT, advice_sha256=advice_sha, frozen_sha256=frozen_sha)
    observations = {}
    for order in ORDERS:
        ordered = sequence if order == "observed" else tuple(reversed(sequence))
        observations[order] = measured_sequence(root, core, typed, ordered, arms,
                                                dict(context, order=order))
    need(own_sources() == source_pins and advice(out) == advice_sha,
         "source_and_advice_unchanged")
    legacy()._source_check(root)
    result = dict(schema="r66-r17-r14-observer-observation-v1", phase=phase, mode=mode,
        optimize=sys.flags.optimize, pid=os.getpid(), thread_id=threading.get_ident(),
        source_root=str(root), fixed_source_ref=ROOT, fixed_source_tree=TREE,
        source_pins=legacy().SOURCES, experiment_sources=source_pins,
        R23_archive_sha256=legacy().R23_ZIP_SHA256, input_sha256=legacy().INPUTS,
        inputs=inputs, boot=context["boot"], runner=context["runner"],
        advice_sha256=advice_sha, selected=None if frozen is None else frozen["selected"],
        frozen_sha256=frozen_sha, frozen_validated_before_materialization=frozen is not None,
        arms=list(arms), workload=workload(arms), observations=observations,
        started_monotonic_ns=started, materialized_monotonic_ns=materialized,
        finished_monotonic_ns=time.monotonic_ns(),
        observation_total_CPU_ns=time.process_time_ns() - started_cpu,
        measured_atomic_inputs_disjoint=False,
        retained_materializer_atomic_filter_not_used=True,
        complete_journal_performance_includes_overlapping_atomic_arguments=True,
        local_experiment_only=True, **FLAGS)
    put(report_path(out, phase, mode), result)
    return result


def validate_trial_set(row, arms):
    need(set(row["observations"]) == set(ORDERS), "journal_order_domain")
    for order in ORDERS:
        table = row["observations"][order]
        need(set(table) == set(arms), "arm_domain")
        common = {}
        for arm in arms:
            entry = table[arm]
            trials = entry["trials"]
            need(len(trials) == ROUNDS, "six_recorded_rounds")
            for index, trial in enumerate(trials):
                permutation = arm_schedule(arms)[index]
                need(trial["round"] == index and trial["arm_order"] == list(permutation)
                     and trial["arm_position"] == permutation.index(arm)
                     and trial["exact_replays"] == REPEATS * 2
                     and trial["original_outputs_equal"] is trial["fresh_output_objects"] is True
                     and trial["extra_observer_installed"] is (arm != REFERENCE)
                     and type(trial["replay_cpu_ns"]) is int
                     and type(trial["total_pilot_cpu_ns"]) is int
                     and 0 < trial["replay_cpu_ns"] <= trial["total_pilot_cpu_ns"],
                     "recorded_trial_scope_and_order")
                retained = validate_observer(trial["observer_report"], arm, row["pid"], row["thread_id"])
                if retained is not None:
                    context_binding(trial["observer_report"], row, order, index, arm)
                    counts = common_counts(retained)
                    need(counts["targets"]["replay_rows"]["counts"]["calls"] == trial["exact_replays"],
                         "recorded_original_replay_count")
                    common[(index, arm)] = counts
            for metric in FIELDS:
                need(entry["median_" + metric + "_cpu_ns"] ==
                     int(statistics.median(x[metric + "_cpu_ns"] for x in trials)),
                     "raw_median_rederived:" + metric)
        if COMPACT in arms:
            need(all(common[(i, BASELINE)] == common[(i, COMPACT)] for i in range(ROUNDS)),
                 "recorded_common_original_counts")


def reports(root, out, phase, arms):
    root, out = Path(root).resolve(), Path(out).resolve()
    current_sources, current_advice = own_sources(), advice(out)
    result = {}
    for mode in MODES:
        row = read(report_path(out, phase, mode))
        need(row["schema"] == "r66-r17-r14-observer-observation-v1"
             and row["phase"] == phase and row["mode"] == mode
             and row["optimize"] == (1 if mode == "optimized" else 0)
             and row["source_root"] == str(root) and row["fixed_source_ref"] == ROOT
             and row["fixed_source_tree"] == TREE and row["source_pins"] == legacy().SOURCES
             and row["experiment_sources"] == current_sources
             and row["input_sha256"] == legacy().INPUTS
             and row["R23_archive_sha256"] == legacy().R23_ZIP_SHA256
             and row["advice_sha256"] == current_advice
             and row["boot"] == boot() and row["runner"] == runner()
             and row["arms"] == list(arms) and row["workload"] == workload(arms)
             and all(type(row[k]) is type(v) and row[k] == v for k, v in FLAGS.items()),
             "current_observation_binding")
        need(row["started_monotonic_ns"] <= row["materialized_monotonic_ns"]
             < row["finished_monotonic_ns"] <= time.monotonic_ns()
             and row["observation_total_CPU_ns"] > 0
             and row["measured_atomic_inputs_disjoint"] is False
             and row["retained_materializer_atomic_filter_not_used"] is True,
             "time_order_and_atomic_scope")
        input_scope(row["inputs"], phase)
        validate_trial_set(row, arms)
        result[mode] = row
    for field in ("inputs", "source_root", "boot", "runner", "selected",
                  "frozen_sha256", "arms", "advice_sha256"):
        need(result["normal"][field] == result["optimized"][field],
             "cross_mode_agreement:" + field)
    return result


def measurements(rows):
    comparisons, ratios, estimates = {}, {}, {}
    eligible = True
    for mode in MODES:
        for order in ORDERS:
            table = rows[mode]["observations"][order]
            for metric in FIELDS:
                key = mode + "-" + order + "-" + metric
                field = "median_" + metric + "_cpu_ns"
                old, reference = table[BASELINE][field], table[REFERENCE][field]
                new = table[COMPACT][field] if COMPACT in table else None
                need(type(old) is int and old > 0 and type(reference) is int and reference > 0
                     and (new is None or type(new) is int and new > 0), "positive_medians")
                qualifies = new is not None and new * 100 <= old * 95
                comparisons[key] = dict(baseline_cpu_ns=old, compact_cpu_ns=new,
                    original_reference_cpu_ns=reference, five_percent_lower=qualifies)
                ratios[key] = None if new is None else new / old
                estimates[key] = dict(retained_minus_reference_cpu_ns=old - reference,
                    compact_minus_reference_cpu_ns=None if new is None else new - reference,
                    compact_minus_retained_cpu_ns=None if new is None else new - old,
                    subtraction_kind="difference of balanced finite-pilot medians",
                    exact_per_call_overhead_claimed=False, Native_overhead_claimed=False,
                    negative_differences_clamped=False)
                eligible = eligible and qualifies
    return comparisons, ratios, estimates, eligible


def finite_decision(cycle, types, rows):
    comparisons, ratios, estimates, eligible = measurements(rows)
    coordinates = tuple(ratios)
    protected = ("original_signed_replay", "original_function_results", "source_binding",
                 "guard_coverage", "original_resource_contract", "no_result_cache")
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
    candidates = (types.FiniteStructureCandidate(COMPACT, state.digest,
        tuple(sorted((key, value - 1.0) for key, value in ratios.items())), diagnosis.digest),) if eligible else ()
    evaluated = cycle.evaluate_finite_candidates(state, candidates, contexts, policy)
    selected = cycle.select_internal_candidate(evaluated)
    return dict(selected=selected[1].candidate_id if selected else None,
        source_state=state.to_dict(), contexts=[x.to_dict() for x in contexts], policy=policy.to_dict(),
        diagnosis=diagnosis.to_dict(), ratios=ratios, comparisons=comparisons,
        extra_diagnostic_cost_estimates=estimates,
        evaluated=[dict(state=s.to_dict(), candidate=c.to_dict(), assessment=a.to_dict())
                   for s, c, a in evaluated],
        reasons=[] if eligible else ["NO_COMMON_FIVE_PERCENT_WHOLE_REPLAY_AND_TOTAL_PILOT_GAIN"])


def derive_frozen(root, out):
    root, out = Path(root).resolve(), Path(out).resolve()
    rows = reports(root, out, "train", ARMS)
    need(all(row["selected"] is row["frozen_sha256"] is None
             and row["frozen_validated_before_materialization"] is False
             and row["inputs"]["training_acceptance_sha256"] == [] for row in rows.values()),
         "training_unfrozen")
    cycle, types = legacy()._canonical(root)
    decision = finite_decision(cycle, types, rows)
    return dict(schema="r66-r17-r14-observer-frozen-v1",
        status="PROVISIONAL" if decision["selected"] else "NO_CHANGE",
        source_root=str(root), fixed_source_ref=ROOT, fixed_source_tree=TREE,
        experiment_sources=own_sources(), advice_sha256=advice(out),
        boot=rows["normal"]["boot"], runner=rows["normal"]["runner"],
        training_receipts={mode: sha(file_bytes(report_path(out, "train", mode))) for mode in MODES},
        training_acceptance_sha256=rows["normal"]["inputs"]["full_acceptance_sha256"],
        training_journal_sha256=rows["normal"]["inputs"]["journal_sha256"],
        baseline_candidate=BASELINE, reference_is_adoption_candidate=False,
        finite_internal_evaluator_reused=True, kernel_EFE_did_not_set_performance_threshold=True,
        local_margin_percent=5, resource_contract=CONTRACT, **decision, **FLAGS)


def freeze(root, out):
    out = Path(out).resolve()
    need(not any(report_path(out, "heldout", mode).exists() for mode in MODES), "freeze_before_heldout")
    result = derive_frozen(root, out)
    result["frozen_at_monotonic_ns"] = time.monotonic_ns()
    need(all(result["frozen_at_monotonic_ns"] > read(report_path(out, "train", mode))["finished_monotonic_ns"]
             for mode in MODES), "freeze_after_training")
    put(out / FROZEN_FILE, result)
    return result


def verified_frozen(root, out):
    result = read(Path(out) / FROZEN_FILE)
    derived = dict(result)
    frozen_time = derived.pop("frozen_at_monotonic_ns")
    need(type(frozen_time) is int and frozen_time > 0 and raw(derived) == raw(derive_frozen(root, out)),
         "exact_training_choice_rederived")
    need(all(frozen_time > read(report_path(out, "train", mode))["finished_monotonic_ns"]
             for mode in MODES), "frozen_clock_order")
    return result


def qualify(root, out):
    out = Path(out).resolve()
    frozen = verified_frozen(root, out)
    chosen = frozen["selected"]
    arms = ARMS if chosen == COMPACT else (BASELINE, REFERENCE)
    rows = reports(root, out, "heldout", arms)
    frozen_sha = sha(file_bytes(out / FROZEN_FILE))
    for row in rows.values():
        need(row["selected"] == chosen and row["frozen_sha256"] == frozen_sha
             and row["frozen_validated_before_materialization"] is True
             and row["started_monotonic_ns"] > frozen["frozen_at_monotonic_ns"]
             and row["inputs"]["training_acceptance_sha256"] == frozen["training_acceptance_sha256"]
             and not set(row["inputs"]["journal_sha256"].values()) &
                 set(frozen["training_journal_sha256"].values())
             and row["inputs"]["full_journal_acceptance_overlap_count"] == 7,
             "heldout_journal_and_freeze_binding")
    comparisons, ratios, estimates, eligible = measurements(rows)
    selected = chosen if chosen == COMPACT and eligible else None
    result = dict(schema="r66-r17-r14-observer-plan-v1",
        status="PROVISIONAL_OBSERVER_CANDIDATE_FOR_BOUNDED_NATIVE_TRIAL" if selected else
               "NO_CHANGE" if chosen is None else "ROLLED_BACK",
        selected=selected, provisional=chosen, baseline_candidate=BASELINE,
        reference_is_adoption_candidate=False, rollback_performed=chosen is not None and selected is None,
        fixed_source_ref=ROOT, fixed_source_tree=TREE, source_root=frozen["source_root"],
        boot=frozen["boot"], runner=frozen["runner"], experiment_sources=own_sources(),
        advice_sha256=advice(out), frozen_sha256=frozen_sha,
        heldout_receipts={mode: sha(file_bytes(report_path(out, "heldout", mode))) for mode in MODES},
        whole_journal_inputs_disjoint=True, measured_atomic_inputs_disjoint=False,
        full_journal_acceptance_overlap_count=7,
        comparisons=comparisons, ratios=ratios, extra_diagnostic_cost_estimates=estimates,
        original_serializer_unchanged=True, reference_not_available_to_Native=True,
        local_finite_pilot_only=True, whole_cycle_improvement_observed=False,
        full_native_oracle_required=True, original_headroom_gate_required=True,
        resource_contract=CONTRACT, **FLAGS)
    put(out / PLAN_FILE, result)
    return result


def selftest(root):
    cycle, types = legacy()._canonical(Path(root).resolve())
    def fabricated(value):
        return {mode: dict(observations={order: {
            BASELINE: dict(median_replay_cpu_ns=100, median_total_pilot_cpu_ns=200),
            COMPACT: dict(median_replay_cpu_ns=value, median_total_pilot_cpu_ns=value*2),
            REFERENCE: dict(median_replay_cpu_ns=80, median_total_pilot_cpu_ns=100)}
            for order in ORDERS}) for mode in MODES}
    need(finite_decision(cycle, types, fabricated(95))["selected"] == COMPACT, "inclusive_margin")
    rejected = []
    for value in (96, 100, 101):
        need(finite_decision(cycle, types, fabricated(value))["selected"] is None, "margin_or_nonworsening")
        rejected.append("ratio_" + str(value))
    mixed = fabricated(90)
    mixed["optimized"]["observations"]["reversed"][COMPACT]["median_total_pilot_cpu_ns"] = 191
    need(finite_decision(cycle, types, mixed)["selected"] is None, "one_total_coordinate_blocks")
    rejected.append("single_total_pilot_coordinate")
    mixed = fabricated(90)
    mixed["normal"]["observations"]["observed"][COMPACT]["median_replay_cpu_ns"] = 96
    need(finite_decision(cycle, types, mixed)["selected"] is None, "one_replay_coordinate_blocks")
    rejected.append("single_replay_coordinate")
    for arms in (ARMS, (BASELINE, REFERENCE)):
        need(len(arm_schedule(arms)) == 6, "balanced_schedule")
    binding_row = dict(boot="test-boot", runner="test-runner", phase="train", mode="normal",
        source_root="/test-root", advice_sha256="a" * 64, frozen_sha256=None)
    expected_context = recorded_context(binding_row, "observed", 0, BASELINE)
    context_binding(dict(serializer_context=expected_context), binding_row, "observed", 0, BASELINE)
    binding_refusals = []
    for field, bad_value in (("order", "reversed"), ("round", 1), ("arm", COMPACT),
                             ("frozen_sha256", "b" * 64), ("boot", "other-boot")):
        changed = dict(expected_context, **{field: bad_value})
        try:
            context_binding(dict(serializer_context=changed), binding_row, "observed", 0, BASELINE)
        except ValueError:
            binding_refusals.append(field)
        else:
            raise ValueError("r66r17r14_selection:context_fault_not_refused:" + field)
    labels = list(legacy().LABELS["train"])
    keys = [sha(str(i).encode()) for i in range(24)]
    fixture = dict(labels=labels, journal_sha256={label: sha(label.encode()) for label in labels},
        unpacked_roots={label + "/" + kind: sha((label if kind == "journal" else label + kind).encode())
                        for label in labels for kind in ("basis", "journal", "memorial")},
        original_signed_replay_exact=True, full_journal_rows=24,
        full_acceptance_sha256=keys, training_acceptance_sha256=[],
        measured_acceptance_sha256=keys, measured_acceptance_count=24,
        measured_acceptance_disjoint=True, full_journal_acceptance_overlap_count=0,
        only_phase_roots_unpacked=True)
    input_scope(fixture, "train")
    input_refusals = []
    for field, bad_value in (("journal_sha256", {}), ("unpacked_roots", {}),
                             ("journal_sha256", {label: "a" * 64 for label in labels}),
                             ("full_journal_acceptance_overlap_count", 7),
                             ("full_acceptance_sha256", keys[:-1]),
                             ("training_acceptance_sha256", keys[:1]),
                             ("measured_acceptance_sha256", keys[:-1])):
        try:
            input_scope(dict(fixture, **{field: bad_value}), "train")
        except ValueError:
            input_refusals.append(field)
        else:
            raise ValueError("r66r17r14_selection:input_fault_not_refused:" + field)
    return dict(schema="r66-r17-r14-selection-selftest-v1", status="PASS",
        finite_canonical_evaluator_reused=True, source_pins=legacy().SOURCES,
        rejected_admissions=rejected, exact_five_percent_boundary_accepted=True,
        all_three_arm_permutations_used=True, reference_is_adoption_candidate=False,
        context_binding_refusals=binding_refusals, input_scope_refusals=input_refusals,
        fixtures_are_synthetic_policy_tests=True, measured_performance=False, **FLAGS)


def stage_measurement(name, out, result_file, started_cpu, started_wall):
    finished_cpu, finished_wall = time.process_time_ns(), time.monotonic_ns()
    result_file = Path(result_file).resolve()
    record = dict(schema="r66-r17-r14-stage-cpu-v1", stage=name, pid=os.getpid(),
        thread_id=threading.get_ident(), boot=boot(), runner=runner(),
        optimize=sys.flags.optimize, process_CPU_ns=finished_cpu-started_cpu,
        started_monotonic_ns=started_wall, finished_monotonic_ns=finished_wall,
        elapsed_wall_ns=finished_wall-started_wall,
        measured_scope="command dispatch through result-file write; one process",
        interpreter_startup_and_initial_imports_included=False,
        sidecar_write_and_stdout_included=False,
        overlaps_nested_trial_CPU=True, additive_to_trial_CPU=False,
        not_a_complete_pipeline_CPU_bound=True,
        result_file=result_file.name, result_sha256=sha(file_bytes(result_file)),
        script_git_blob=blob(file_bytes(HERE)), script_sha256=sha(file_bytes(HERE)),
        stage_cost_not_used_as_Native_qualification=True, **FLAGS)
    need(record["process_CPU_ns"] > 0 and record["elapsed_wall_ns"] > 0, "stage_clock_positive")
    put(Path(out).resolve() / ("r66-r17-r14-stage-" + name + ".json"), record)


if __name__ == "__main__":
    command_started_cpu, command_started_wall = time.process_time_ns(), time.monotonic_ns()
    command = sys.argv[1]
    measured_stage = None
    if command == "observe":
        need(len(sys.argv) == 7, "observe ROOT ARCHIVE OUT MODE PHASE")
        value = observe(*sys.argv[2:])
        brief = dict(phase=value["phase"], mode=value["mode"], arms=value["arms"])
        measured_stage = ("observe-" + value["phase"] + "-" + value["mode"], sys.argv[4],
                          report_path(sys.argv[4], value["phase"], value["mode"]))
    elif command in ("freeze", "qualify"):
        need(len(sys.argv) == 4, "decision ROOT OUT")
        value = (freeze if command == "freeze" else qualify)(*sys.argv[2:])
        brief = dict(status=value["status"], selected=value["selected"])
        measured_stage = (command, sys.argv[3], Path(sys.argv[3]) / (FROZEN_FILE if command == "freeze" else PLAN_FILE))
    elif command == "advise":
        need(len(sys.argv) == 4 and Path(sys.argv[2]).resolve() == REPO, "advise REPO OUT")
        value = bound("r66_r17_r14_active_observation.py").prepare(REPO, sys.argv[3])
        brief = dict(status=value["status"], selected_policy=value["primary_advisory"]["selected_policy"])
        measured_stage = (command, sys.argv[3], Path(sys.argv[3]) / ADVICE_FILE)
    elif command == "selftest":
        need(len(sys.argv) == 3, "selftest ROOT")
        brief = selftest(sys.argv[2])
    else:
        raise ValueError("r66r17r14_selection:unknown_command")
    if measured_stage is not None:
        stage_measurement(*measured_stage, command_started_cpu, command_started_wall)
    print(json.dumps(brief, **KW))

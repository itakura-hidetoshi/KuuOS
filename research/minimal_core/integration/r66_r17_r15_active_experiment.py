"""R15: evidence-bound, prospective Bayesian observation selection.

Retains the immutable R14 decision and measured partial improvement. Current
anchor trials determine a sealed, finite observation plan, then separate signed
journals are measured under that plan. This is not a Native completion gate.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from __future__ import annotations

import hashlib
import importlib.util
import io
import json
import math
import os
from pathlib import Path
import statistics
import sys
import threading
import time
import zipfile

HERE = Path(__file__).resolve()
REPO = HERE.parents[3]
ROOT = "78697db8eae1471c7291e5d3c8d204175c529a73"
TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
R14_EVIDENCE = "research/minimal_core/evidence/integration/central-core-native-r66-r17-r14-active-observation-49056817328-1"
R14_POST = "research/minimal_core/analysis/r66_r17_r14_completed_observation_post_audit_20261213.json"
R14_POST_BLOB = "cc4e106800e681b9ac6db759d5827028ca47268d"
R14_ARCHIVE_SHA = "f05c6658e48fee0c4cde5273a14f2c25a6a68be2c28d9f04074f927734798bc6"
R14_RECEIPT_BLOB = "39220cb2cf1447bac4b1052fd7b081375609eb89"
MODEL_NAME = "r66_r17_r15_active_experiment_model.py"
MEASUREMENT_NAME = "r66_r17_r15_lifecycle_measurement.py"
PINS = {MODEL_NAME: "180d848f60aa26ac81f1ffda6cd7d06e597a856f",
        MEASUREMENT_NAME: "51771532821f94577669eb64cba258389cf28d97"}
PRIOR_NAME = "r66-r17-r15-prior-r14-audit.json"
PLAN_NAME = "r66-r17-r15-active-plan.json"
RESULT_NAME = "r66-r17-r15-active-result.json"
MODES = ("normal", "optimized")
ORDERS = ("observed", "reversed")
BASELINE = "RETAINED_R10_NO_CHANGE"
COMPACT = "COMPACT_NO_CHANGE_OBSERVER"
FLAGS = dict(authority=False, execution_permission=False, production_activation=False,
    new_Native_cycles_executed=False, performance_certified=False,
    headroom_135_certified=False, current_main_certified=False,
    independent_runner_certified=False, observer_adopted_for_Native=False,
    original_optimization_adoption_gate_unchanged=True,
    old_R14_NO_CHANGE_preserved=True, historical_environment_substituted=False,
    historical_clock_substituted=False, future_only=True,
    current_native_execution_eligibility="HOLD")
_MODULES = {}


def need(value, reason):
    if not value:
        raise ValueError("r66r17r15_protocol:" + reason)


def raw(value):
    return (json.dumps(value, sort_keys=True, separators=(",", ":"),
                       ensure_ascii=False, allow_nan=False) + "\n").encode()


def sha(data):
    return hashlib.sha256(data).hexdigest()


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def file_bytes(path):
    path = Path(path)
    need(path.is_file() and not path.is_symlink() and path.resolve() == path,
         "regular_absolute_file:" + path.name)
    return path.read_bytes()


def identity(data):
    return dict(bytes=len(data), git_blob=blob(data), sha256=sha(data))


def read(path):
    value = json.loads(file_bytes(path))
    need(type(value) is dict, "JSON_object:" + Path(path).name)
    raw(value)
    return value


def write_new(path, value):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    need(path.parent.resolve() == path.parent and not path.is_symlink(), "output_path")
    with path.open("xb") as stream:
        stream.write(raw(value))
        stream.flush()
        os.fsync(stream.fileno())


def bound(name):
    data = file_bytes(HERE.parent / name)
    need(blob(data) == PINS[name], "helper_source:" + name)
    if name not in _MODULES:
        spec = importlib.util.spec_from_file_location("r15_" + name[:-3], HERE.parent / name)
        module = importlib.util.module_from_spec(spec)
        exec(compile(data, str(HERE.parent / name), "exec", dont_inherit=True,
                     optimize=sys.flags.optimize), vars(module))
        _MODULES[name] = module
    return _MODULES[name]


def sources():
    result = bound(MEASUREMENT_NAME).own_sources()
    for name, pin in PINS.items():
        data = file_bytes(HERE.parent / name)
        need(blob(data) == pin, "source_pin:" + name)
        result[name] = dict(git_blob=pin, sha256=sha(data))
    data = file_bytes(HERE)
    result[HERE.name] = dict(git_blob=blob(data), sha256=sha(data))
    return result


def boot():
    return Path("/proc/sys/kernel/random/boot_id").read_text().strip()


def runner():
    return os.environ.get("RUNNER_NAME", "LOCAL_RUNNER")


def prior_derive(repo, archive):
    repo, archive = Path(repo).resolve(), Path(archive).resolve()
    need(repo == REPO, "historical_source_repository")
    post_data = file_bytes(repo / R14_POST)
    need(blob(post_data) == R14_POST_BLOB, "immutable_R14_post_audit")
    post = json.loads(post_data)
    need(post["status"] == "PASS" and post["run_id"] == 49056817328,
         "historical_post_status")
    archive_data = file_bytes(archive)
    need(len(archive_data) == 81377 and sha(archive_data) == R14_ARCHIVE_SHA,
         "R14_archive_exact_bytes")
    folder = repo / R14_EVIDENCE
    inventory = post["full_Git_inventory"]
    need(len(inventory) == 24 and set(p.name for p in folder.iterdir()) == set(inventory),
         "R14_full_Git_inventory")
    stored = {}
    for name, expected in inventory.items():
        need(Path(name).name == name, "flat_historical_inventory")
        data = file_bytes(folder / name)
        need(identity(data) == expected, "R14_Git_bytes:" + name)
        stored[name] = data
    receipt = json.loads(stored["receipt.json"])
    need(blob(stored["receipt.json"]) == R14_RECEIPT_BLOB
         and receipt["status"] == "R66_R17_R14_DIAGNOSTIC_OBSERVATION_COMPLETE"
         and receipt["observer_selection_status"] == "NO_CHANGE"
         and receipt["performance_certified"] is False
         and receipt["new_Native_cycles_executed"] is False, "R14_receipt_scope")
    with zipfile.ZipFile(io.BytesIO(archive_data)) as zipped:
        names = zipped.namelist()
        need(len(names) == len(set(names)) == 23 and zipped.testzip() is None
             and set(names) == set(inventory) - {"receipt.json"}
             and set(receipt["files"]) == set(names), "R14_CRC_members_receipt")
        for name in names:
            data = zipped.read(name)
            need(data == stored[name] and sha(data) == receipt["files"][name],
                 "R14_archive_receipt_Git:" + name)
    old_plan = json.loads(stored["r66-r17-r14-observer-plan.json"])
    old_frozen = json.loads(stored["r66-r17-r14-observer-frozen.json"])
    need(old_plan["status"] == "NO_CHANGE" and old_plan["selected"] is None
         and old_frozen["status"] == "NO_CHANGE" and old_frozen["selected"] is None,
         "original_NO_CHANGE_not_rewritten")
    comparisons, improving_pairs = {}, 0
    for mode in MODES:
        train = json.loads(stored["r66-r17-r14-observer-train-" + mode + ".json"])
        for order in ORDERS:
            tables = train["observations"][order]
            baseline, compact = tables[BASELINE], tables[COMPACT]
            need(len(baseline["trials"]) == len(compact["trials"]) == 6, "R14_six_rounds")
            for arm in (BASELINE, COMPACT):
                for phase in ("replay", "total_pilot"):
                    key = phase + "_cpu_ns"
                    need(int(statistics.median(row[key] for row in tables[arm]["trials"]))
                         == tables[arm]["median_" + key], "R14_raw_median")
            improving_pairs += sum(c["replay_cpu_ns"] < b["replay_cpu_ns"]
                for b, c in zip(baseline["trials"], compact["trials"]))
            comparisons[mode + "-" + order] = dict(
                baseline_replay_cpu_ns=baseline["median_replay_cpu_ns"],
                compact_replay_cpu_ns=compact["median_replay_cpu_ns"],
                baseline_total_cpu_ns=baseline["median_total_pilot_cpu_ns"],
                compact_total_cpu_ns=compact["median_total_pilot_cpu_ns"],
                replay_change_fraction=compact["median_replay_cpu_ns"] / baseline["median_replay_cpu_ns"] - 1,
                total_change_fraction=compact["median_total_pilot_cpu_ns"] / baseline["median_total_pilot_cpu_ns"] - 1)
    need(improving_pairs == 24, "historical_scoped_partial_gain")
    return dict(schema="r66-r17-r15-prior-r14-audit-v1", status="PASS",
        source_repository=str(repo), archive_path=str(archive), artifact_sha256=R14_ARCHIVE_SHA,
        artifact_id=16652186365, artifact_bytes=len(archive_data), artifact_members=23,
        Git_blob_count=24, ZIP_CRC="PASS", receipt=identity(stored["receipt.json"]),
        post_audit=identity(post_data), full_Git_inventory=inventory,
        all_artifact_receipt_and_Git_bytes_match=True,
        historical_replay_improving_pairs=improving_pairs, historical_paired_rounds=24,
        historical_comparisons=comparisons, historical_compact_heldout_measured=False,
        research_candidate_retained=True, partial_gain_erased_by_admission_gate=False,
        scope="historical actual bytes and raw median consistency; not a fresh R14 execution",
        Native_execution_performed_here=False, **FLAGS)


def prior(out):
    recorded = read(out / PRIOR_NAME)
    derived = prior_derive(recorded["source_repository"], recorded["archive_path"])
    need(raw(recorded) == raw(derived), "prior_exact_byte_rederivation")
    return derived, sha(file_bytes(out / PRIOR_NAME))


def context(root, prior_sha, phase, mode, action, plan_sha=None):
    return dict(schema="r66-r17-r15-observation-context-v1", root=ROOT, tree=TREE,
        source_root=str(root), boot=boot(), runner=runner(), sources=sources(),
        prior_R14_audit_sha256=prior_sha, phase=phase, mode=mode, action=action,
        sealed_plan_sha256=plan_sha,
        purpose="research observation; separately authorized by the user",
        observation_selection_grants_authority=False)


def observation_name(phase, mode):
    return "r66-r17-r15-lifecycle-" + phase + "-" + mode + ".json"


def load_anchors(root, out, prior_sha):
    measurement = bound(MEASUREMENT_NAME)
    docs, hashes, audits = {}, {}, {}
    for mode in MODES:
        name = observation_name("anchor", mode)
        doc = read(out / name)
        expected = context(root, prior_sha, "anchor", mode, "ANCHOR")
        audits[mode] = measurement.validate_observation(doc, expected, root=root, mode=mode,
            phase="anchor", action=measurement.ACTIONS["ANCHOR"])
        docs[mode], hashes[mode] = doc, sha(file_bytes(out / name))
    need(docs["normal"]["inputs"] == docs["optimized"]["inputs"], "same_anchor_whole_journals")
    need(docs["normal"]["finished_monotonic_ns"] < docs["optimized"]["started_monotonic_ns"],
         "anchor_modes_sequential")
    return docs, hashes, audits


def cohorts(docs):
    result = {}
    for mode in MODES:
        for order in ORDERS:
            tables = docs[mode]["observations"][order]
            a, b = tables[BASELINE]["trials"], tables[COMPACT]["trials"]
            need(len(a) == len(b) == 6 and all(x["round"] == y["round"] == i
                 for i, (x, y) in enumerate(zip(a, b))), "paired_round_alignment")
            result[mode + "-" + order] = dict(
                baseline_median_total_ns=int(statistics.median(x["total_process_cpu_ns"] for x in a)),
                paired_total_differences_ns=[y["total_process_cpu_ns"] - x["total_process_cpu_ns"]
                                             for x, y in zip(a, b)],
                actual_cpu_ns=sum(x["total_process_cpu_ns"] for x in a + b),
                cost_scope="two arms times six complete lifecycle trials; outer stage excluded")
    return result


def cost_predictions(docs):
    measurement = bound(MEASUREMENT_NAME)
    anchor_cpu = sum(row["actual_cpu_ns"] for row in cohorts(docs).values())
    actions = {}
    for action, spec in measurement.ACTIONS.items():
        replay_scale, report_scale = spec["replay_count"] / 64, len(spec["report_positions"]) / 2
        predicted, components = 0., {}
        for mode in MODES:
            for order in ORDERS:
                for arm in (BASELINE, COMPACT):
                    parts = dict(fixed=0, replay_and_output_checks=0, report_build_and_validation=0, residual=0)
                    for trial in docs[mode]["observations"][order][arm]["trials"]:
                        p = trial["phase_cpu_ns"]
                        parts["fixed"] += p["constructor"] + p["install"] + p["uninstall"]
                        parts["replay_and_output_checks"] += p["replay"] + p["output_checks"]
                        parts["report_build_and_validation"] += p["report_build"] + p["report_validation"]
                        parts["residual"] += trial["unattributed_cpu_ns"]
                    value = (parts["fixed"] + replay_scale * parts["replay_and_output_checks"]
                             + report_scale * parts["report_build_and_validation"] + parts["residual"])
                    components[mode + "-" + order + "-" + arm] = dict(
                        observed_anchor_phase_sums=parts, predicted_cpu_ns=math.ceil(value))
                    predicted += value
        actions[action] = dict(predicted_cpu_ns=math.ceil(predicted), components=components,
            replay_scale=replay_scale, report_scale=report_scale)
    need(actions["ANCHOR"]["predicted_cpu_ns"] == anchor_cpu, "anchor_CPU_partition_prediction")
    return dict(anchor_cpu_ns=anchor_cpu, actions=actions,
        scope="sum of both arms, six rounds, two journal orders, two Python modes",
        assumptions=["constructor/install/uninstall and residual held constant",
            "replay and output checks scale with complete replay count",
            "report construction and validator costs scale with stored report count",
            "per-report costs and throughput may change; predictions are checked prospectively"],
        checkpoint_IO_and_IPC_CPU_ns=None, checkpoint_IO_and_IPC_status="NO_DATA",
        model_decision_CPU_included=False, outer_setup_or_audit_CPU_included=False,
        empirical_cost_model_calibrated=False)


def model_plan(root, out, prior_sha, docs, hashes):
    model_context = dict(schema="r66-r17-r15-model-context-v1", root=ROOT, tree=TREE,
        source_root=str(root), boot=boot(), runner=runner(), sources=sources(),
        prior_R14_audit_sha256=prior_sha, anchor_file_sha256=hashes,
        anchor_journal_sha256=docs["normal"]["inputs"]["journal_sha256"],
        atomic_acceptance_sha256=docs["normal"]["inputs"]["full_acceptance_sha256"],
        model_assumptions_are_not_certified_facts=True)
    return bound(MODEL_NAME).build_plan(cohorts(docs), cost_predictions(docs), model_context)


def verify_frozen(root, out):
    unused, prior_sha = prior(out)
    docs, hashes, audits = load_anchors(root, out, prior_sha)
    recorded = read(out / PLAN_NAME)
    derived = model_plan(root, out, prior_sha, docs, hashes)
    need(recorded["schema"] == "r66-r17-r15-sealed-plan-v1"
         and recorded["status"] == "SEALED_BEFORE_PROSPECTIVE_MEASUREMENT"
         and raw(recorded["model_plan"]) == raw(derived)
         and recorded["model_plan_sha256"] == sha(raw(derived))
         and recorded["selected_action"] == derived["selected_action"]
         and recorded["anchor_file_sha256"] == hashes
         and recorded["anchor_validation"] == audits
         and recorded["prior_R14_audit_sha256"] == prior_sha
         and recorded["sources"] == sources()
         and recorded["source_root"] == str(root)
         and recorded["boot"] == boot() and recorded["runner"] == runner()
         and all(type(recorded[k]) is type(v) and recorded[k] == v for k, v in FLAGS.items()),
         "sealed_plan_exact_rederivation")
    freeze = recorded["frozen_monotonic_ns"]
    need(type(freeze) is int and max(d["finished_monotonic_ns"] for d in docs.values())
         < freeze <= time.monotonic_ns(), "anchor_before_plan_freeze")
    return recorded, sha(file_bytes(out / PLAN_NAME)), docs, prior_sha


def do_observe(root, archive, out, mode, phase):
    need(mode in MODES and phase in ("anchor", "prospective")
         and sys.flags.optimize == (1 if mode == "optimized" else 0), "requested_process_mode")
    measurement = bound(MEASUREMENT_NAME)
    unused, prior_sha = prior(out)
    plan_sha, training = None, []
    if phase == "anchor":
        need(not (out / PLAN_NAME).exists() and not any(out.glob("*prospective*")),
             "anchor_cannot_follow_freeze_or_future")
        action_id = "ANCHOR"
        if mode == "optimized":
            need((out / observation_name("anchor", "normal")).is_file(), "normal_anchor_first")
    else:
        plan, plan_sha, anchors, prior_sha = verify_frozen(root, out)
        training = anchors["normal"]["inputs"]["full_acceptance_sha256"]
        action_id = plan["selected_action"]
        need(len(training) == len(set(training)) == 24, "exact_anchor_hash_domain")
        if mode == "optimized":
            need((out / observation_name("prospective", "normal")).is_file(), "normal_prospective_first")
    expected = context(root, prior_sha, phase, mode, action_id, plan_sha)
    name = observation_name(phase, mode)
    need(not (out / name).exists(), "no_observation_overwrite")
    if action_id == "STOP":
        doc = dict(schema="r66-r17-r15-stopped-observation-v1", status="NO_MEASUREMENT_SELECTED",
            context=expected, phase=phase, mode=mode, selected_action="STOP", measurement=None,
            recorded_monotonic_ns=time.monotonic_ns(), **FLAGS)
    else:
        action = measurement.ACTIONS[action_id]
        doc = measurement.observe(root, archive, out, mode, phase, action, expected, training)
        measurement.validate_observation(doc, expected, root=root, mode=mode,
            phase=phase, action=action, training_hashes=training)
        if phase == "prospective":
            need(plan["frozen_monotonic_ns"] < doc["started_monotonic_ns"],
                 "plan_sealed_before_prospective_materialization")
        need(context(root, prior_sha, phase, mode, action_id, plan_sha) == expected,
             "observation_identity_and_sources_unchanged")
    write_new(out / name, doc)
    return dict(status="OBSERVATION_SAVED" if action_id != "STOP" else "NO_MEASUREMENT_SELECTED",
        phase=phase, mode=mode, action=action_id, record_sha256=sha(file_bytes(out / name)))


def comparison(docs):
    result = {}
    for mode in MODES:
        for order in ORDERS:
            table = docs[mode]["observations"][order]
            arms = {}
            for arm in (BASELINE, COMPACT):
                trials = table[arm]["trials"]
                arms[arm] = dict(total_cpu_ns=statistics.median(x["total_process_cpu_ns"] for x in trials),
                    phase_cpu_ns={phase: statistics.median(x["phase_cpu_ns"][phase] for x in trials)
                                  for phase in bound(MEASUREMENT_NAME).PHASES},
                    residual_cpu_ns=statistics.median(x["unattributed_cpu_ns"] for x in trials))
            a, b = arms[BASELINE], arms[COMPACT]
            result[mode + "-" + order] = dict(arms=arms,
                total_change_fraction=b["total_cpu_ns"] / a["total_cpu_ns"] - 1,
                replay_change_fraction=b["phase_cpu_ns"]["replay"] / a["phase_cpu_ns"]["replay"] - 1,
                medians_of_components_do_not_sum_to_median_total=True,
                paired_total_differences_ns=[c["total_process_cpu_ns"] - r["total_process_cpu_ns"]
                    for r, c in zip(table[BASELINE]["trials"], table[COMPACT]["trials"])])
    return result


def do_finish(root, out):
    need(not (out / RESULT_NAME).exists(), "no_result_overwrite")
    plan, plan_sha, anchors, prior_sha = verify_frozen(root, out)
    selected, measurement = plan["selected_action"], bound(MEASUREMENT_NAME)
    docs, hashes, audits = {}, {}, {}
    for mode in MODES:
        name = observation_name("prospective", mode)
        doc, expected = read(out / name), context(root, prior_sha, "prospective", mode, selected, plan_sha)
        hashes[mode] = sha(file_bytes(out / name))
        if selected == "STOP":
            need(doc["schema"] == "r66-r17-r15-stopped-observation-v1"
                 and doc["status"] == "NO_MEASUREMENT_SELECTED" and doc["context"] == expected
                 and doc["measurement"] is None and doc["phase"] == "prospective"
                 and doc["mode"] == mode and doc["selected_action"] == "STOP"
                 and all(type(doc[k]) is type(v) and doc[k] == v for k, v in FLAGS.items())
                 and type(doc["recorded_monotonic_ns"]) is int
                 and plan["frozen_monotonic_ns"] < doc["recorded_monotonic_ns"] <= time.monotonic_ns(),
                 "exact_STOP_record")
            audits[mode] = dict(status="PASS", measurement_performed=False)
        else:
            audits[mode] = measurement.validate_observation(doc, expected, root=root, mode=mode,
                phase="prospective", action=measurement.ACTIONS[selected],
                training_hashes=anchors["normal"]["inputs"]["full_acceptance_sha256"])
            need(plan["frozen_monotonic_ns"] < doc["started_monotonic_ns"], "frozen_before_new_trial")
        docs[mode] = doc
    update, future_comparisons, journal_audit = None, None, None
    if selected == "STOP":
        outcome = "NO_OBSERVATION_SELECTED"
        need(docs["normal"]["recorded_monotonic_ns"] < docs["optimized"]["recorded_monotonic_ns"],
             "STOP_mode_order")
    else:
        need(docs["normal"]["finished_monotonic_ns"] < docs["optimized"]["started_monotonic_ns"]
             and docs["normal"]["inputs"] == docs["optimized"]["inputs"],
             "sequential_prospective_modes_and_same_journals")
        a, b = anchors["normal"]["inputs"], docs["normal"]["inputs"]
        journal_disjoint = set(a["journal_sha256"].values()).isdisjoint(b["journal_sha256"].values())
        overlap = len(set(a["full_acceptance_sha256"]) & set(b["full_acceptance_sha256"]))
        need(journal_disjoint and overlap == b["full_journal_acceptance_overlap_count"] == 7,
             "whole_journal_disjoint_and_atomic_overlap_retained")
        journal_audit = dict(whole_journals_disjoint=True, atomic_acceptance_overlap=overlap,
            atomic_inputs_independent=False, previously_unseen_journal_structures=False,
            fresh_prospective_measurement=True, no_rows_filtered=True)
        update_context = dict(sealed_plan_sha256=plan_sha, prospective_file_sha256=hashes,
            prior_R14_audit_sha256=prior_sha, sources=sources(), source_root=str(root),
            boot=boot(), runner=runner(), journal_audit=journal_audit)
        update = bound(MODEL_NAME).update_with_observation(plan["model_plan"], cohorts(docs),
                                                         selected, update_context)
        future_comparisons = comparison(docs)
        outcome = ("SCOPED_TOTAL_GAIN_OBSERVED" if all(r["total_change_fraction"] < 0
                    for r in future_comparisons.values()) else
                   "PARTIAL_REPLAY_GAIN_RETAINED" if all(r["replay_change_fraction"] < 0
                    for r in future_comparisons.values()) else "MIXED_SCOPED_COSTS")
    result = dict(schema="r66-r17-r15-active-result-v1", status="R15_ACTIVE_EXPERIMENT_COMPLETE",
        cost_outcome=outcome, selected_action=selected, plan_sha256=plan_sha,
        prior_R14_audit_sha256=prior_sha, sources=sources(), source_root=str(root),
        boot=boot(), runner=runner(), completed_monotonic_ns=time.monotonic_ns(),
        anchor_comparisons=comparison(anchors), prospective_comparisons=future_comparisons,
        prospective_file_sha256=hashes, prospective_validation=audits,
        prospective_journal_audit=journal_audit, model_update=update,
        model_mismatch_observed=None if update is None else update["model_mismatch_observed"],
        sensitivity_consensus=plan["model_plan"]["sensitivity_consensus"],
        stage_CPU_not_added_to_nested_trial_CPU=True,
        actual_Native_CPU_improvement=None, actual_Native_CPU_status="NO_DATA_NOT_EXECUTED",
        checkpoint_IO_and_IPC_CPU_ns=None, checkpoint_IO_and_IPC_status="NO_DATA_NOT_MEASURED",
        R14_compact_replay_partial_gain_remains_research_evidence=True,
        five_percent_historical_admission_result_is_not_a_scientific_discard_rule=True,
        resource_contract=dict(measurement.CONTRACT),
        limitations=["finite signed-journal lifecycle experiment, not a full Native cycle",
            "same runner; no independent-runner certification",
            "four-cohort independence, finite prior, bins, noise and linearity are modeling assumptions",
            "cost predictions exclude model decision, setup, validation audits and checkpoint IO",
            "old source implementations and all original guards are retained"], **FLAGS)
    write_new(out / RESULT_NAME, result)
    return dict(status=result["status"], cost_outcome=outcome, selected_action=selected,
        model_mismatch_observed=result["model_mismatch_observed"], result_sha256=sha(file_bytes(out / RESULT_NAME)))


def do_plan(root, out):
    need(not (out / PLAN_NAME).exists() and not any(out.glob("*prospective*")), "plan_before_future_only")
    unused, prior_sha = prior(out)
    docs, hashes, audits = load_anchors(root, out, prior_sha)
    model = model_plan(root, out, prior_sha, docs, hashes)
    recorded = dict(schema="r66-r17-r15-sealed-plan-v1", status="SEALED_BEFORE_PROSPECTIVE_MEASUREMENT",
        selected_action=model["selected_action"], model_plan=model, model_plan_sha256=sha(raw(model)),
        anchor_file_sha256=hashes, anchor_validation=audits, prior_R14_audit_sha256=prior_sha,
        sources=sources(), source_root=str(root), boot=boot(), runner=runner(),
        frozen_monotonic_ns=time.monotonic_ns(), **FLAGS)
    write_new(out / PLAN_NAME, recorded)
    return dict(status=recorded["status"], selected_action=model["selected_action"],
        action_scores=model["action_scores"], sensitivity_consensus=model["sensitivity_consensus"],
        sealed_plan_sha256=sha(file_bytes(out / PLAN_NAME)))


def selftest(repo, root):
    need(repo == REPO, "selftest_repository")
    source_receipts = sources()
    model_result = bound(MODEL_NAME).selftest()
    measurement_result = bound(MEASUREMENT_NAME).selftest(root)
    need(sources() == source_receipts, "selftest_sources_stable")
    return dict(schema="r66-r17-r15-selftest-v1", status="PASS", model=model_result,
        measurement=measurement_result, sources=source_receipts,
        source_receipts_verified=True, no_historical_clock_or_runner_substitution=True,
        actual_signed_trials_in_later_stages=True, benchmark_performed_here=False,
        new_Native_cycles_executed=False)


def main(argv):
    need(len(argv) >= 2 and threading.active_count() == 1, "CLI_single_owner")
    command = argv[1]
    if command == "selftest":
        need(len(argv) == 4, "selftest_arguments")
        print(raw(selftest(Path(argv[2]).resolve(), Path(argv[3]).resolve())).decode(), end="")
        return
    if command == "audit":
        need(len(argv) == 5, "audit_arguments")
        out = Path(argv[4]).resolve()
    elif command == "observe":
        need(len(argv) == 7, "observe_arguments")
        out = Path(argv[4]).resolve()
    else:
        need(command in ("plan", "finish") and len(argv) == 4, "plan_finish_arguments")
        out = Path(argv[3]).resolve()
    label = command if command != "observe" else "observe-" + argv[6] + "-" + argv[5]
    start, cpu, succeeded = time.monotonic_ns(), time.process_time_ns(), False
    try:
        if command == "audit":
            result = prior_derive(argv[2], argv[3])
            write_new(out / PRIOR_NAME, result)
        elif command == "observe":
            result = do_observe(Path(argv[2]).resolve(), Path(argv[3]).resolve(), out, argv[5], argv[6])
        elif command == "plan":
            result = do_plan(Path(argv[2]).resolve(), out)
        else:
            result = do_finish(Path(argv[2]).resolve(), out)
        succeeded = True
    finally:
        stage = dict(schema="r66-r17-r15-stage-cost-v1", stage=label,
            status="PASS" if succeeded else "FAILURE", process_CPU_ns=time.process_time_ns() - cpu,
            elapsed_wall_ns=time.monotonic_ns() - start, pid=os.getpid(), thread_id=threading.get_ident(),
            boot=boot(), runner=runner(), sources=sources(),
            scope="CLI stage including checks/model/serialization before this sidecar; trial CPU nested",
            includes_prior_reaudit_and_source_checks=True, standalone_model_kernel_CPU_ns=None,
            standalone_model_kernel_CPU_status="NO_DATA_NOT_SEPARATELY_MEASURED",
            stage_and_trial_CPU_values_summed=False, **FLAGS)
        write_new(out / ("r66-r17-r15-stage-" + label + ".json"), stage)
    print(raw(result).decode(), end="")


if __name__ == "__main__":
    main(sys.argv)

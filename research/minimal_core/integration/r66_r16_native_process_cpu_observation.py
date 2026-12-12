"""R66 R16: bounded, role-bound CPU observation of unchanged R15 Native work.

This is a diagnostic stage. Observation completion, the original Native
resource oracle, and the retained 135-second headroom goal are separate.
No historical boot is substituted for the current execution identity.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import importlib.util
import json
import math
import os
import subprocess
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve()
D = "research/minimal_core/integration/"
MAIN = "78697db8eae1471c7291e5d3c8d204175c529a73"
TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
OBSERVED_MAIN = "0f1bc92f4460aec84d1265eb9a298633069d36a9"
OBSERVED_MAIN_TREE = "d1f9303f564da69af3b3d9681952a47230fe4779"
MAIN_ADDITION = "formal/KUOS/Architecture/QiC60StrictKuuHigherBifunctorObstructionV6_76.lean"
MAIN_ADDITION_BLOB = "972d8fb9dce5e53b85ab293ad2bfef8a5e0318cc"
PARENT = "e5f9088d372f38af2e5f83ee0aa78c05557f726c"
PARENT_TREE = "bb3a6642573308388d235304e7bdec7064a6242a"
R15_SOURCE = "r66_r15_parse_slot_rebalance.py"
R15_BLOB = "5fcbecba09bdc4c777ce155e0117c4acd2a4559a"
R10_SOURCE = "r66_r10_exact_memory_restoration.py"
R10_BLOB = "70f8937d069d157c716ca61b987e2ba46099f273"
I_SOURCE = "r66_r10_exact_memory_restoration_independent.py"
I_BLOB = "8817bcef0e29eaa54227319ee943b61d009f30d9"
MODES = ("normal", "optimized")
CPU_LIMIT_USEC = 180000000
WALL_LIMIT_NS = 240000000000
HEADROOM_TARGET = 135000000
FLAGS = dict(authority=False, execution_permission=False,
             production_activation=False, current_native_execution_eligibility="HOLD")
KW = dict(sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False)


def need(ok, why):
    if not ok:
        raise ValueError("r66r16:" + why)


def h(data):
    return hashlib.sha256(data).hexdigest()


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def raw(value):
    return (json.dumps(value, **KW) + "\n").encode()


def read(path):
    return json.loads(path.read_bytes())


def put(path, value):
    with path.open("xb") as stream:
        stream.write(raw(value))
        stream.flush()
        os.fsync(stream.fileno())


def boot():
    return Path("/proc/sys/kernel/random/boot_id").read_text().strip()


def fixed(name, oid):
    path = HERE.parent / name
    need(path.is_file() and not path.is_symlink() and blob(path.read_bytes()) == oid,
         "source:" + name)
    spec = importlib.util.spec_from_file_location("r66r16_fixed_" + name[:-3], path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def r10_at():
    return fixed(R10_SOURCE, R10_BLOB)


def r15_at():
    return fixed(R15_SOURCE, R15_BLOB)

"""R16 parent gate: exact R15 archive, historical raw oracle and headroom HOLD.

The current run never adopts the historical boot or runner identity. The
pinned R10 independent oracle receives those identities as explicit expected
arguments, and reconstructs the saved raw IPC/resource evidence. Only new
R16 audit/scope records are written; no historical result is promoted.
The intervening post-audit record is pinned as derived analysis, separately
from the execution evidence and without granting it authority.

Required host globals: Path, os, D, MAIN, TREE, OBSERVED_MAIN,
OBSERVED_MAIN_TREE, MAIN_ADDITION, MAIN_ADDITION_BLOB, PARENT, PARENT_TREE,
R15_SOURCE, R15_BLOB, I_SOURCE, I_BLOB, FLAGS, need, h, raw, read, put,
boot, fixed, r10_at and r15_at. The workflow must first run the retained
R15 parent command at the detached R15 candidate, preserving the earlier
R10/R11/R12/R13/R14 audit stages and their output names.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""

_R16_R15_TESTED = "dd525c09c8f3dc654d001d97532951aa632e0dac"
_R16_R15_PARENT = "3dc0c1ec43f3f22ed76ab520597038978e529743"
_R16_R15_EVIDENCE = "e1d9827c3416090f5c0d46ef30809f53fbb02303"
_R16_R15_EVIDENCE_TREE = "03f4c03cb64815982f972aac706ce3493d4ee8d9"
_R16_R15_SUBTREE = "7d54d5c4f6819b92a61052146e28610d4bf6a52f"
_R16_R15_REL = ("research/minimal_core/evidence/integration/"
                "central-core-native-r66-r15-parse-slot-rebalance-48976839826-1/")
_R16_R15_RECEIPT = "72e14bb6616a1e70fd1a904d630184767798e7f3"
_R16_R15_ZIP = "f421d924da97b903838671a08da533bfe474e1b68ab7c74bb5875acfb06b5a23"
_R16_R15_ARTIFACT = 16617838059
_R16_R15_SOURCE = "r66_r15_parse_slot_rebalance.py"
_R16_R15_BLOB = "5fcbecba09bdc4c777ce155e0117c4acd2a4559a"
_R16_R15_BOOT = "8793e1d2-4c17-48ee-974e-5c384c081f2b"
_R16_R15_RUNNER = "GitHub Actions 1000449219"
_R16_R15_CPUS = {"normal": 168655737, "optimized": 172416965}
_R16_R15_WALLS = {"normal": 168495290189, "optimized": 170934040502}
_R16_R15_SELECTED = "capacity16_min4096"
_R16_R15_CONFIG = {"max_entries": 16, "min_input_bytes": 4096}
_R16_R15_MODES = ("normal", "optimized")
_R16_R15_ORDERS = ("observed", "reversed")
_R16_R15_SITES = {"research/minimal_core/r22/run_common.py": 99,
                  "research/minimal_core/r33_r3/bound_archive.py": 1176,
                  "research/minimal_core/r34/terminal_read.py": 126}
_R16_R15_HEADROOM = 135000000
_R16_RESEARCH_PARENT = "e5f9088d372f38af2e5f83ee0aa78c05557f726c"
_R16_RESEARCH_PARENT_TREE = "bb3a6642573308388d235304e7bdec7064a6242a"
_R16_POST_PATH = "research/minimal_core/analysis/r66_r14_r15_post_audit_20261212.json"
_R16_POST_BLOB = "6480b4ab00ae40e353e5fd20e8363bc93c01e197"
_R16_POST_SHA256 = "414bf272cb74c976f777acb811430165148a019977ff8dd791f13e954d56e359"


def _r16_r15_selection(previous, repo, root, out, prior):
    """Recompute medians and the canonical choice without current-boot shims."""
    frozen_path = prior / "r66-r15-frozen.json"
    live_path = prior / "r66-r15-live-plan.json"
    frozen, live = read(frozen_path), read(live_path)
    need(frozen["selected"] == live["selected"] == live["provisional"]
         == _R16_R15_SELECTED
         and frozen["selected_config"] == live["selected_config"]
         == live["provisional_config"] == _R16_R15_CONFIG
         and frozen["status"] == "PROVISIONAL"
         and live["status"] == "ADMITTED_FOR_BOUNDED_LIVE_TRIAL"
         and live["frozen_sha256"] == h(frozen_path.read_bytes())
         and frozen["accepted_sites"] == live["accepted_sites"] == sorted(_R16_R15_SITES)
         and frozen["finite_executable_candidates"] == list(previous._R15_SELECTABLE)
         and frozen["controls"] == list(previous._R15_CONTROLS)
         and live["budget"] == previous._r15_budget(_R16_R15_CONFIG)
         and live["canonical_scoped_live_reexecution_certified"]
         is live["independent_runner_certified"] is False,
         "R15_saved_admission")
    for document in (frozen, live):
        need(document["boot"] == _R16_R15_BOOT and document["runner"] == _R16_R15_RUNNER
             and document["parse_sources"] == previous.PARSE_SOURCES
             and document["capture_source"] == previous._r15_capture_source()
             and document["configuration_matrix"] == previous._r15_matrix()
             and document["resource_contract"] == previous._R15_RESOURCE_CONTRACT
             and document["rollback_performed"] is document["active_now"] is False
             and document["future_only"] is document["heldout_event_split_only"] is True
             and document["heldout_input_disjoint"] is document["full_live_workload_observed"] is False
             and all(document[key] == value for key, value in previous._R15_EXPERIMENT_SCOPE.items())
             and all(document[key] == value for key, value in FLAGS.items()), "R15_plan_scope")
    reports, medians = {}, {}
    exact = {"train": 0, "heldout": 0}
    for phase, events in (("train", 700), ("heldout", 701)):
        policies = (previous._R15_POLICIES if phase == "train"
                    else previous._R15_CONTROLS + (_R16_R15_SELECTED,))
        for mode in _R16_R15_MODES:
            path = prior / ("r66-r15-" + phase + "-" + mode + ".json")
            report = read(path)
            receipt = frozen["training_receipts"] if phase == "train" else live["heldout_receipts"]
            need(receipt[mode] == h(path.read_bytes())
                 and report["mode"] == mode and report["phase"] == phase
                 and report["boot"] == _R16_R15_BOOT and report["runner"] == _R16_R15_RUNNER
                 and report["root"] == MAIN and report["tree"] == TREE
                 and report["parse_sources"] == previous.PARSE_SOURCES
                 and report["capture_source"] == previous._r15_capture_source()
                 and report["configuration_matrix"] == previous._r15_matrix()
                 and report["resource_contract"] == previous._R15_RESOURCE_CONTRACT
                 and report["measured_policies"] == list(policies)
                 and report["controls"] == list(previous._R15_CONTROLS)
                 and report["site_counts"] == _R16_R15_SITES
                 and report["selected_sites"] == report["observed_sites"]
                 == report["captured_sites"] == frozen["accepted_sites"]
                 and report["observed_events"] == report["candidate_observed_events"] == events
                 and report["heldout_events"] == 701
                 and report["frozen_plan_sha256"] == (None if phase == "train" else h(frozen_path.read_bytes()))
                 and report["heldout_event_split_only"] is True
                 and report["heldout_input_disjoint"] is report["active_now"]
                 is report["full_live_workload_observed"] is False
                 and all(report[key] == value for key, value in previous._R15_EXPERIMENT_SCOPE.items())
                 and all(report[key] == value for key, value in FLAGS.items()),
                 "R15_saved_report:" + phase + ":" + mode)
            trace = report["trace"]
            need(trace["actual_constructor_observation"] is True
                 and trace["full_live_workload_observed"] is trace["raw_inputs_persisted"] is False
                 and trace["captured_events"] == sum(_R16_R15_SITES.values()) == 1401
                 and trace["observed_sites"] == _R16_R15_SITES
                 and trace["unique_site_inputs"] == 120
                 and trace["skipped"] == trace["original_failures"] == {}, "R15_saved_trace_scope")
            need(set(report["observations"]) == set(_R16_R15_ORDERS), "R15_saved_orders")
            for order, observations in report["observations"].items():
                need(set(observations) == set(policies), "R15_saved_policy_domain")
                key = phase + ":" + mode + "-" + order
                medians[key] = {}
                for name, measured in observations.items():
                    config, trials = previous._r15_config(name), measured["trials"]
                    need(measured["configuration"] == config
                         and measured["selectable"] is (name in previous._R15_SELECTABLE)
                         and len(trials) == 5
                         and all(type(trial["cpu_ns"]) is int and trial["cpu_ns"] > 0
                                 and trial["exact_results"] == events and trial["timing_batches"] > 0
                                 for trial in trials), "R15_saved_trials")
                    median = sorted(trial["cpu_ns"] for trial in trials)[2]
                    need(measured["median_cpu_ns"] == median, "R15_median_rederived")
                    medians[key][name] = median
                    exact[phase] += sum(trial["exact_results"] for trial in trials)
                    if config is None:
                        need(all(trial["stats"] is None for trial in trials), "R15_original_control")
                        continue
                    for trial in trials:
                        stats = trial["stats"]
                        need(stats["calls"] == events == stats["hits"] + stats["misses"] + stats["bypasses"]
                             and trial["untrained_site_bypasses"] == stats["guard_bypasses"]
                             == stats["failures"] == stats["unknown_site_calls"] == 0
                             and stats["entries"] <= config["max_entries"] == stats["max_entries"]
                             and stats["min_input_bytes"] == config["min_input_bytes"]
                             and stats["cap_bytes"] == 8 * 1024 * 1024
                             and stats["peak_accounted_cache_bytes"] <= stats["cap_bytes"]
                             and stats["exact_immutable_input"] is stats["fresh_mutable_output"]
                             is stats["type_distinct_keys"] is stats["default_json_only"] is True
                             and stats["external_pickle_loaded"] is stats["failed_parse_results_cached"]
                             is stats["qualification_results_cached"] is False, "R15_saved_cache_semantics")
            reports[phase + ":" + mode] = report
    need(exact == dict(train=42000, heldout=42060), "R15_saved_exact_result_counts")
    normal, optimized = (reports["train:" + mode] for mode in _R16_R15_MODES)
    need(all(normal[key] == optimized[key] for key in
             ("training_pin", "site_counts", "selected_sites", "train_diagnostics"))
         and normal["trace"]["trace_sha256"] == optimized["trace"]["trace_sha256"],
         "R15_training_modes_bound")
    for mode in _R16_R15_MODES:
        train, held = reports["train:" + mode], reports["heldout:" + mode]
        need(train["training_pin"] == held["training_pin"]
             and train["trace"]["trace_sha256"] == held["trace"]["trace_sha256"]
             and held["train_diagnostics"] is None, "R15_heldout_event_binding")
    diagnostic = normal["train_diagnostics"]
    need(diagnostic["train_only"] is True and diagnostic["used_for_selection"]
         is diagnostic["raw_inputs_persisted"] is False
         and diagnostic["events"] == 700 and diagnostic["full_typed_unique"] == 101,
         "R15_diagnostic_scope")
    need(diagnostic["shared_pressure_observed"] is diagnostic["constructor_can_assess_shared_pressure"]
         is diagnostic["joint_native_speedup_certified"] is False, "R15_no_joint_constructor_claim")

    # Load the retained canonical v0.78 evaluator through its normal pinned
    # setup. No historical clock or runner identity is substituted.
    _, _, _, modules = previous.r15_setup(repo, root, out)
    cycle, types = modules[-2:]
    coordinates = tuple(mode + "-" + order for mode in _R16_R15_MODES for order in _R16_R15_ORDERS)
    protected = ("cpu_limit", "wall_limit", "exact_checks", "combined_cache_bytes",
                 "combined_cache_entries", "current_observation", "restoration_checks")
    names = coordinates + protected
    state = types.StructureState(0, tuple(sorted((name, 1.0) for name in names)), tuple(sorted(protected)))
    contexts = tuple(types.ObservationContext(
        coordinate, tuple(sorted((name, 0.0 if name in coordinates else 1.0) for name in names)),
        tuple(sorted((name, 1.0 if name == coordinate or name in protected else 0.0) for name in names)),
    ) for coordinate in coordinates)
    policy = types.SelfOrganizationPolicy(max_candidates=1, max_changed_coordinates=4,
        require_shadow_nonworsening=True, require_strict_shadow_improvement=True,
        require_reobservation_nonworsening=True)
    diagnosis = cycle.diagnose_structure(state, cycle.observe_structure(state, contexts[0]), contexts[0])
    ratios = {name: {coordinate: medians["train:" + coordinate][name]
                     / medians["train:" + coordinate]["original"] for coordinate in coordinates}
              for name in previous._R15_POLICIES if name != "original"}
    candidates, reasons = [], {}
    for name in previous._R15_SELECTABLE:
        if all(medians["train:" + coordinate][name] * 100
               <= medians["train:" + coordinate]["original"] * 95 for coordinate in coordinates):
            candidates.append(types.FiniteStructureCandidate(name, state.digest,
                tuple(sorted((coordinate, ratio - 1.0) for coordinate, ratio in ratios[name].items())),
                diagnosis.digest))
        else:
            reasons[name] = "NO_COMMON_FIVE_PERCENT_MARGIN"
    evaluated = cycle.evaluate_finite_candidates(state, tuple(candidates), contexts, policy)
    chosen = cycle.select_internal_candidate(evaluated)
    need(chosen is not None and chosen[1].candidate_id == _R16_R15_SELECTED
         and [candidate.candidate_id for candidate in candidates]
         == ["capacity16_min4096"]
         and frozen["ratios"] == {name: ratios[name] for name in previous._R15_SELECTABLE}
         and frozen["control_ratios"] == {name: ratios[name] for name in previous._R15_CONTROLS if name != "original"}
         and frozen["reasons"] == reasons
         and raw(frozen["source_state"]) == raw(state.to_dict())
         and raw(frozen["policy"]) == raw(policy.to_dict())
         and raw(frozen["diagnosis"]) == raw(diagnosis.to_dict())
         and raw(frozen["evaluated"]) == raw([dict(candidate=c.to_dict(), assessment=a.to_dict(), state=s.to_dict())
                                             for s, c, a in evaluated]), "R15_canonical_selection_rederived")
    comparisons, controls = {}, {}
    for coordinate in coordinates:
        row = medians["heldout:" + coordinate]
        comparisons[coordinate] = dict(original_cpu_ns=row["original"], candidate_cpu_ns=row[_R16_R15_SELECTED],
            retained_with_margin=row[_R16_R15_SELECTED] * 100 <= row["original"] * 95)
        controls[coordinate] = dict(original_cpu_ns=row["original"], capacity64_min4096_cpu_ns=row["capacity64_min4096"])
    need(live["comparisons"] == comparisons and live["control_comparisons"] == controls
         and all(row["retained_with_margin"] is True for row in comparisons.values()),
         "R15_heldout_admission_rederived")
    return dict(selected=_R16_R15_SELECTED, configuration=_R16_R15_CONFIG,
                frozen_sha256=h(frozen_path.read_bytes()), live_plan_sha256=h(live_path.read_bytes()),
                exact_results=exact, medians_cpu_ns=medians, ratios=ratios, comparisons=comparisons,
                accepted_sites=frozen["accepted_sites"], event_split_only=True, input_disjoint=False)


def _r16_r15_workers(previous, m, prior, selection, cycle_audit):
    rows = {}
    for mode in _R16_R15_MODES:
        cycle = read(prior / ("r65-cycle-" + mode + ".json"))
        need(cycle["boot"] == _R16_R15_BOOT and cycle["mode"] == mode
             and cycle["limits"] == dict(cpu_usec=180000000, wall_ns=240000000000)
             and cycle["poll_interval_ms"] == 20 and cycle["total_cpu_usec"] == _R16_R15_CPUS[mode]
             and cycle["elapsed_ns"] == _R16_R15_WALLS[mode]
             and cycle["exit_code"] == 0 and cycle["refusal"] is None and cycle["drained"] is True
             and cycle["kill_issued"] is False and not cycle["remaining_child_groups"]
             and _R16_R15_HEADROOM < cycle["total_cpu_usec"] <= 180000000
             and 0 < cycle["elapsed_ns"] <= 240000000000, "R15_hard_contract_pass_headroom_failure")
        for kind, sub in (("old", "crash"), ("fresh", "fresh")):
            directory = prior / "reexecution/replay" / sub
            path = directory / ("r66-r15-parse-" + mode + ".json")
            result = read(path)
            shared = read(directory / ("r66-r9-shared-" + mode + ".json"))
            restored = read(directory / ("r66-r10-restore-" + mode + ".json"))
            need(result["kind"] == kind and result["mode"] == mode
                 and result["boot"] == shared["boot"] == restored["boot"] == _R16_R15_BOOT
                 and result["pid"] == shared["pid"] == restored["pid"]
                 and result["root_head"] == MAIN and result["root_tree"] == TREE
                 and result["plan"] == selection["selected"]
                 and result["plan_sha256"] == selection["live_plan_sha256"]
                 and result["selected_config"] == _R16_R15_CONFIG
                 and result["selected_sites"] == selection["accepted_sites"]
                 and result["source_pins"] == previous.PARSE_SOURCES
                 and result["worker_exception"] == shared["worker_exception"] == restored["worker_exception"]
                 and result["audit_error"] is None
                 and result["current_read_checks_skipped"] is result["canonical_checks_skipped"]
                 is result["qualification_results_cached"] is False
                 and all(result[key] == value for key, value in FLAGS.items()), "R15_worker_identity")
            stats, sh, re = result["stats"], shared["stats"], restored["stats"]
            expected = (75197, 30537, 16, 44644) if kind == "old" else (75201, 30538, 16, 44647)
            need((stats["calls"], stats["hits"], stats["misses"], stats["bypasses"]) == expected
                 and stats["calls"] == stats["hits"] + stats["misses"] + stats["bypasses"]
                 and stats["entries"] == 16 and stats["original_rechecks"] == 241
                 and stats["peak_accounted_cache_bytes"] == 1019036
                 and stats["max_entries"] == 16 and stats["min_input_bytes"] == 4096
                 and stats["cross_site_hits"] == sum(row[2] for row in stats["source_pairs"])
                 and stats["checked_source_pairs"] == [row[:2] for row in stats["source_pairs"]]
                 and stats["exact_immutable_input"] is stats["fresh_mutable_output"]
                 is stats["type_distinct_keys"] is stats["default_json_only"] is True
                 and stats["external_pickle_loaded"] is stats["failed_parse_results_cached"]
                 is stats["source_input_recorded"] is False, "R15_actual_parse_reuse")
            need((result["parse_bytes"], result["parse_entries"], result["restore_bytes"],
                  result["restore_entries"], result["shared_bytes"], result["shared_entries"])
                 == (8388608, 16, m.RESTORE_CAP, m.RESTORE_ENTRIES, m.SHARED_CAP - 8388608, m.SHARED_ENTRIES - 16)
                 and result["combined_cache_bytes"] == m.TOTAL == 67108864
                 and result["combined_cache_entries"] == 512
                 and stats["peak_accounted_cache_bytes"] <= 8388608
                 and sh["peak_accounted_cache_bytes"] <= 50331648
                 and re["peak_accounted_cache_bytes"] <= 8388608
                 and stats["entries"] <= 16 and sh["entries"] <= 480 and re["entries"] <= 16
                 and sum(item["peak_accounted_cache_bytes"] for item in (stats, sh, re)) <= m.TOTAL
                 and sum(item["entries"] for item in (stats, sh, re)) <= 512, "R15_combined_resident_budget")
            rows[kind + "-" + mode] = dict(report_sha256=h(path.read_bytes()), stats=stats,
                shared_peak=sh["peak_accounted_cache_bytes"], restored_peak=re["peak_accounted_cache_bytes"])
    need(cycle_audit["parse_reports"] == rows, "R15_saved_parse_audit_rederived")
    return rows


def parent(repo, root, out, archive):
    previous, m = r15_at(), r10_at()
    r = m.r9_at()
    need(PARENT == _R16_RESEARCH_PARENT and PARENT_TREE == _R16_RESEARCH_PARENT_TREE
         and r.rev(repo, "HEAD^") == PARENT and r.rev(repo, PARENT + "^{tree}") == PARENT_TREE
         and r.rev(repo, PARENT + "^") == _R16_R15_EVIDENCE
         and r.rev(repo, _R16_R15_EVIDENCE + "^{tree}") == _R16_R15_EVIDENCE_TREE
         and r.rev(repo, _R16_R15_EVIDENCE + "^") == _R16_R15_TESTED
         and r.rev(repo, _R16_R15_TESTED + "^") == _R16_R15_PARENT
         and all(r.rev(repo, ref + ":" + _R16_R15_REL.rstrip("/")) == _R16_R15_SUBTREE
                 for ref in (_R16_R15_EVIDENCE, PARENT, "HEAD")),
         "R16_parent_lineage")
    need(r.git(repo, "diff", "--no-renames", "--name-status", _R16_R15_EVIDENCE, PARENT).decode().splitlines()
         == ["A\t" + _R16_POST_PATH]
         and r.git(repo, "ls-tree", PARENT, "--", _R16_POST_PATH).decode().strip()
         == "100644 blob " + _R16_POST_BLOB + "\t" + _R16_POST_PATH
         and r.rev(repo, "HEAD:" + _R16_POST_PATH) == _R16_POST_BLOB,
         "R16_only_derived_analysis_between_evidence_and_parent")
    post_path = repo / _R16_POST_PATH
    need(post_path.is_file() and not post_path.is_symlink() and post_path.resolve() == post_path
         and post_path.read_bytes() == r.git(repo, "show", PARENT + ":" + _R16_POST_PATH)
         and h(post_path.read_bytes()) == _R16_POST_SHA256, "R16_exact_derived_analysis_bytes")
    post = read(post_path)
    need(post["schema"] == "central-core-native-r66-r14-r15-post-audit-v1"
         and post["record_kind"] == "derived_saved_evidence_analysis"
         and post["fixed_execution_root"] == MAIN and post["fixed_execution_tree"] == TREE
         and post["observed_main"] == OBSERVED_MAIN and post["observed_main_tree"] == OBSERVED_MAIN_TREE
         and post["authority"] is post["execution_permission"] is post["production_activation"]
         is post["current_main_certified"] is post["formal_compatibility_bridge_certified"]
         is post["independent_runner_certified"] is post["current_live_reexecution_performed_by_post_audit"] is False
         and post["comparison_limits"]["causal_cpu_regression_certified"]
         is post["comparison_limits"]["incremental_cpu_speedup_certified"]
         is post["comparison_limits"]["same_runner_native_counterfactual_executed"] is False,
         "R16_derived_analysis_scope_only")
    need(R15_SOURCE == _R16_R15_SOURCE and R15_BLOB == _R16_R15_BLOB
         and previous.MAIN == MAIN and previous.TREE == TREE
         and previous.OBSERVED_MAIN == OBSERVED_MAIN
         and previous.OBSERVED_MAIN_TREE == OBSERVED_MAIN_TREE, "R15_pinned_loader_scope")
    for ref in ("HEAD", PARENT, _R16_R15_EVIDENCE, _R16_R15_TESTED):
        need(r.rev(repo, ref + ":" + D + R15_SOURCE) == R15_BLOB, "R15_retained_source:" + ref)
    need(boot() != _R16_R15_BOOT and os.environ["RUNNER_NAME"] != _R16_R15_RUNNER,
         "R16_distinct_observer_identity")
    r.candidate_check(root)
    r.fixture_check(root, out / "reexecution")
    previous.parse_sites(root)
    arc = r.load(root / D / r.R62, r.R62_BLOB, "r66r16_R15_archive")
    receipt = arc.archive(repo, archive, _R16_R15_REL, _R16_R15_EVIDENCE,
                          _R16_R15_RECEIPT, _R16_R15_ZIP, 758)
    prior = repo / _R16_R15_REL
    expected_paths = {_R16_R15_REL + name for name in receipt["files"]} | {_R16_R15_REL + "receipt.json"}
    changes = r.git(repo, "diff", "--no-renames", "--name-status",
                    _R16_R15_TESTED, _R16_R15_EVIDENCE).decode().splitlines()
    need(len(changes) == 759 and all(row.startswith("A\t") for row in changes)
         and {row[2:] for row in changes} == expected_paths, "R15_evidence_only_append")
    need(receipt["status"] == "R66_R15_HOLD" and receipt["tested_head"] == _R16_R15_TESTED
         and receipt["run_id"] == "48976839826" and receipt["attempt"] == "1"
         and receipt["runner"] == _R16_R15_RUNNER and receipt["fixed_execution_root"] == MAIN
         and receipt["observed_main_at_publication"] == OBSERVED_MAIN
         and receipt["observed_main_lease_matches"] is True
         and receipt["current_base_matches"] is receipt["current_main_certified"]
         is receipt["canonical_scoped_live_reexecution_certified"]
         is receipt["canonical_scoped_qualification_observed"] is receipt["independent_runner_certified"] is False
         and all(receipt[key] == value for key, value in FLAGS.items()), "R15_HOLD_receipt_scope")
    need("r66-r15-result.json" not in receipt["files"] and not (prior / "r66-r15-result.json").exists()
         and "r66-r15-cycle-audit.json" in receipt["files"], "R15_result_absent_cycle_audit_present")
    selection = _r16_r15_selection(previous, repo, root, out, prior)
    cycle_path = prior / "r66-r15-cycle-audit.json"
    cycle_audit = read(cycle_path)
    need(cycle_audit["cpus_usec"] == _R16_R15_CPUS
         and cycle_audit["headroom_target_usec"] == _R16_R15_HEADROOM
         and cycle_audit["headroom_observed"] is False
         and cycle_audit["native_oracle_completed"] is cycle_audit["exact_R10_semantic_projection"]
         is cycle_audit["exact_R10_restore_observations"] is True
         and all(cycle_audit[key] == value for key, value in FLAGS.items()), "R15_additional_headroom_HOLD")

    # audit() takes expected historical identity explicitly. It reads the
    # original saved journals and cgroup samples, including negative fixtures.
    # Calling finish() here or replacing boot() would conflate two executions.
    oracle = fixed(I_SOURCE, I_BLOB)
    historical = oracle.audit(m, r, root, prior, _R16_R15_BOOT, _R16_R15_RUNNER)
    need(raw(historical) == raw(cycle_audit["raw_oracle"]), "R15_full_raw_oracle_reconstructed")
    baseline_path = prior / "r66-r10-independent-prior-audit.json"
    baseline = read(baseline_path)
    need(baseline_path.read_bytes() == (out / "r66-r10-independent-prior-audit.json").read_bytes()
         and baseline["exact_git_bytes"] is baseline["independent_raw_reconstruction"] is True,
         "R10_historical_baseline_revalidated")
    old = baseline["prior"]
    need(historical["oracle"]["raw"]["projection"] == old["oracle"]["raw"]["projection"]
         and historical["oracle"]["history"] == old["oracle"]["history"]
         and historical["restored"] == old["restored"], "R15_full_semantic_projection")
    fresh_fields = ("old_request_sha256", "fresh_request_sha256", "old_intent_sha256",
                    "new_intent_sha256", "new_completion_sha256", "old_read_sha256",
                    "new_read_sha256", "raw_wire_sha256")
    for mode in _R16_R15_MODES:
        need(all(historical["fresh_raw"][mode][key] != old["fresh_raw"][mode][key]
                 for key in fresh_fields), "R15_distinct_saved_wire:" + mode)
    rows = _r16_r15_workers(previous, m, prior, selection, cycle_audit)

    legacy_scope_path = prior / "r66-r15-oracle-scope.json"
    legacy_scope = read(legacy_scope_path)
    need(legacy_scope["fixed_execution_root"] == MAIN and legacy_scope["fixed_execution_tree"] == TREE
         and legacy_scope["observed_main"] == OBSERVED_MAIN
         and legacy_scope["observed_main_tree"] == OBSERVED_MAIN_TREE
         and legacy_scope["legacy_bytes_unchanged"] is True
         and legacy_scope["current_base_matches"] is legacy_scope["current_main_certified"]
         is legacy_scope["canonical_scoped_live_reexecution_certified"]
         is legacy_scope["canonical_scoped_qualification_observed"] is False,
         "R15_legacy_oracle_scope")
    need(set(legacy_scope["legacy_verifier_outputs"]) == {"r66-result.json", "r66-r10-result.json"},
         "R15_legacy_oracle_domain")
    for name, entry in legacy_scope["legacy_verifier_outputs"].items():
        path = prior / name
        need(entry["sha256"] == h(path.read_bytes()) and entry["status"] == read(path)["status"]
             and entry["fixed_execution_root"] == MAIN and entry["fixed_execution_tree"] == TREE
             and entry["legacy_certification_labels_apply_to_fixed_root_only"] is True,
             "R15_legacy_result_binding:" + name)

    retained_path, current_path = prior / "r66-r15-parent-audit.json", out / "r66-r15-parent-audit.json"
    retained, current = read(retained_path), read(current_path)
    changing_identity = {"current_boot", "current_runner", "prior_audit_sha256"}
    need({key: value for key, value in retained.items() if key not in changing_identity}
         == {key: value for key, value in current.items() if key not in changing_identity}
         and retained["current_boot"] == _R16_R15_BOOT and retained["current_runner"] == _R16_R15_RUNNER
         and current["current_boot"] == boot() and current["current_runner"] == os.environ["RUNNER_NAME"]
         and retained["prior_audit_sha256"] == h((prior / "r66-r14-parent-audit.json").read_bytes())
         and current["prior_audit_sha256"] == h((out / "r66-r14-parent-audit.json").read_bytes())
         and current["raw_oracle_audit_sha256"] == h((out / "r66-r15-r14-raw-oracle.json").read_bytes())
         and retained["raw_oracle_audit_sha256"] == h((prior / "r66-r15-r14-raw-oracle.json").read_bytes())
         and current["exact_git_bytes"] is current["canonical_selection_rederived"]
         is current["heldout_admission_rederived"] is current["prior_R14_HOLD_retained"]
         is current["prior_R14_result_absent"] is current["prior_R14_both_native_cycles_completed"]
         is current["prior_R14_full_original_native_oracle_reconstructed"]
         is current["prior_R14_hard_resource_contract_pass"] is True
         and current["prior_R14_headroom_observed"] is False
         and current["prior_R14_headroom_target_usec"] == _R16_R15_HEADROOM
         and current["prior_R14_whole_cycle_cpu_usec"] == dict(normal=145434127, optimized=145196882)
         and current["new_candidate_selected"] is None
         and current["rollback_performed"] is False
         and current["prior_R13_NO_CHANGE_retained"] is current["prior_R10_independent_failure_preserved"]
         is current["prior_R12_native_failure_preserved"] is True,
         "R15_prior_obstruction_chain_revalidated")
    retained_r14_raw_path = prior / "r66-r15-r14-raw-oracle.json"
    current_r14_raw_path = out / "r66-r15-r14-raw-oracle.json"
    need(retained_r14_raw_path.read_bytes() == current_r14_raw_path.read_bytes(),
         "R14_historical_oracle_bytes_revalidated")
    r14_raw = read(current_r14_raw_path)
    need(r14_raw["explicit_expected_identity"] is r14_raw["historical_raw_oracle_reconstructed"] is True
         and r14_raw["current_live_reexecution"] is r14_raw["current_main_certified"]
         is r14_raw["independent_runner_certified"] is False
         and r14_raw["historical_boot"] == current["historical_boot"]
         and r14_raw["historical_runner"] == current["historical_runner"]
         and historical["oracle"]["raw"]["projection"] == r14_raw["historical"]["oracle"]["raw"]["projection"]
         and historical["oracle"]["history"] == r14_raw["historical"]["oracle"]["history"]
         and historical["restored"] == r14_raw["historical"]["restored"], "R15_R14_saved_semantics_equal")
    for mode in _R16_R15_MODES:
        need(all(historical["fresh_raw"][mode][key] != r14_raw["historical"]["fresh_raw"][mode][key]
                 for key in fresh_fields), "R15_distinct_from_R14_wire:" + mode)
    scope_path = prior / "r66-r15-main-change-scope.json"
    scope = read(scope_path)
    need(scope_path.read_bytes() == (out / "r66-r15-main-change-scope.json").read_bytes()
         and scope["fixed_execution_root"] == MAIN and scope["fixed_execution_tree"] == TREE
         and scope["observed_main"] == OBSERVED_MAIN and scope["observed_main_tree"] == OBSERVED_MAIN_TREE
         and scope["only_added_path"] == MAIN_ADDITION and scope["added_git_blob"] == MAIN_ADDITION_BLOB
         and scope["added_mode"] == "100644"
         and scope["change_scope_checked"] is scope["old_root_is_first_parent"]
         is scope["tracked_native_and_self_organization_sources_unchanged"] is True
         and scope["formal_compatibility_bridge_certified"] is scope["current_base_matches"]
         is scope["current_main_certified"] is False
         and r.rev(repo, OBSERVED_MAIN + "^{tree}") == OBSERVED_MAIN_TREE
         and r.rev(repo, OBSERVED_MAIN + "^") == MAIN
         and r.git(repo, "diff", "--no-renames", "--name-status", MAIN, OBSERVED_MAIN).decode().splitlines()
         == ["A\t" + MAIN_ADDITION]
         and r.git(repo, "ls-tree", OBSERVED_MAIN, "--", MAIN_ADDITION).decode().strip()
         == "100644 blob " + MAIN_ADDITION_BLOB + "\t" + MAIN_ADDITION,
         "R16_fixed_root_observed_main_separation")

    raw_path = out / "r66-r16-r15-raw-oracle.json"
    put(raw_path, dict(historical_boot=_R16_R15_BOOT, historical_runner=_R16_R15_RUNNER,
        explicit_expected_identity=True, historical_raw_oracle_reconstructed=True,
        current_live_reexecution=False, current_main_certified=False,
        independent_runner_certified=False, historical=historical, **FLAGS))
    new_scope_path = out / "r66-r16-main-change-scope.json"
    put(new_scope_path, dict(scope, retained_R15_change_scope_sha256=h(scope_path.read_bytes()), revalidated_for_R16=True))
    put(out / "r66-r16-parent-audit.json", dict(
        archive_members=758, archive_sha256=_R16_R15_ZIP, artifact_id=_R16_R15_ARTIFACT,
        receipt_blob=_R16_R15_RECEIPT, evidence_commit=_R16_R15_EVIDENCE,
        evidence_tree=_R16_R15_EVIDENCE_TREE, evidence_subtree=_R16_R15_SUBTREE,
        research_parent=PARENT, research_parent_tree=PARENT_TREE,
        post_analysis_path=_R16_POST_PATH, post_analysis_blob=_R16_POST_BLOB,
        post_analysis_sha256=h(post_path.read_bytes()), post_analysis_only_append_checked=True,
        post_analysis_is_derived_history=True, post_analysis_grants_authority=False,
        tested_R15_head=_R16_R15_TESTED, retained_R15_source_blob=R15_BLOB,
        exact_git_bytes=True, historical_boot=_R16_R15_BOOT, historical_runner=_R16_R15_RUNNER,
        current_boot=boot(), current_runner=os.environ["RUNNER_NAME"],
        prior_R15_HOLD_retained=True, prior_R15_result_absent=True,
        prior_R15_cycle_audit_present=True, prior_R15_both_native_cycles_completed=True,
        prior_R15_full_original_native_oracle_reconstructed=True,
        prior_R15_hard_resource_contract_pass=True, prior_R15_headroom_observed=False,
        prior_R15_headroom_target_usec=_R16_R15_HEADROOM, prior_R15_whole_cycle_cpu_usec=_R16_R15_CPUS,
        prior_R15_whole_cycle_wall_ns=_R16_R15_WALLS,
        prior_R15_headroom_excess_usec={mode: cpu - _R16_R15_HEADROOM for mode, cpu in _R16_R15_CPUS.items()},
        prior_R15_selection=selection, canonical_selection_rederived=True,
        heldout_admission_rederived=True, rollback_performed=False,
        prior_R15_parse_reports=rows, combined_cache_bytes=67108864, combined_cache_entries=512,
        raw_oracle_audit_sha256=h(raw_path.read_bytes()), cycle_audit_sha256=h(cycle_path.read_bytes()),
        legacy_oracle_scope_sha256=h(legacy_scope_path.read_bytes()),
        prior_audit_sha256=h(current_path.read_bytes()), historical_prior_audit_sha256=h(retained_path.read_bytes()),
        main_change_scope_sha256=h(new_scope_path.read_bytes()),
        prior_R14_HOLD_retained=True, prior_R14_headroom_failure_preserved=True,
        prior_R14_whole_cycle_cpu_usec=current["prior_R14_whole_cycle_cpu_usec"],
        prior_R14_semantic_projection_equal=True, prior_R14_wire_identity_distinct=True,
        prior_R13_NO_CHANGE_retained=True, prior_R12_native_failure_preserved=True,
        prior_R10_independent_failure_preserved=True, new_candidate_selected=None,
        saved_timings_recomputed=False, saved_raw_wire_and_resource_records_recomputed=True,
        heldout_event_split_only=True, heldout_input_disjoint=False,
        constructor_shadow_is_not_native_qualification=True, fixed_execution_root=MAIN, fixed_execution_tree=TREE,
        observed_main=OBSERVED_MAIN, observed_main_tree=OBSERVED_MAIN_TREE,
        current_base_matches=False, current_main_certified=False, formal_compatibility_bridge_certified=False,
        canonical_scoped_live_reexecution_certified=False, canonical_scoped_qualification_observed=False,
        independent_runner_certified=False, current_live_reexecution=False, **FLAGS))

"""R16 external, bounded /proc observation of an unchanged R15 outer process.

The collector has one direct child. It never patches Native code, changes a
Native limit, or interprets a sampled PID total as complete descendant CPU.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import json
import math
import os
import resource
import stat
import time
from pathlib import Path

_R16_SCHEMA = "r66-r16-process-cpu-observer-v1"
_R16_R15_BLOB = "5fcbecba09bdc4c777ce155e0117c4acd2a4559a"
_R16_EXECUTION_HEAD = "78697db8eae1471c7291e5d3c8d204175c529a73"
_R16_SOURCE_SUFFIX = "research/minimal_core/integration/r66_r15_parse_slot_rebalance.py"
_R16_FIELDS = ("utime", "stime", "cutime", "cstime")
_R16_MAX_ROW = 16384
_R16_FOOTER_RESERVE = 8192
_R16_FALSE_FLAGS = dict(authority=False, execution_permission=False,
    production_activation=False, current_main_certified=False,
    canonical_scoped_live_reexecution_certified=False,
    independent_runner_certified=False, performance_certified=False,
    qualification_certified=False, global_135_second_headroom_certified=False,
    observer_inclusive_resource_contract_certified=False)


def _r16_need(value, reason):
    if not value:
        raise ValueError("r16_observer:" + reason)


def _r16_raw(value):
    return (json.dumps(value, sort_keys=True, separators=(",", ":"),
                       ensure_ascii=True, allow_nan=False) + "\n").encode()


def _r16_sha(data):
    return hashlib.sha256(data).hexdigest()


def _r16_blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


class _R16Gap(Exception):
    pass


class _R16Stop(Exception):
    pass


def _r16_read_at(directory, name, limit):
    fd = os.open(name, os.O_RDONLY | os.O_CLOEXEC | os.O_NOFOLLOW, dir_fd=directory)
    try:
        parts, amount = [], 0
        while amount <= limit:
            data = os.read(fd, min(4096, limit + 1 - amount))
            if not data:
                return b"".join(parts)
            parts.append(data)
            amount += len(data)
        raise _R16Stop("PROC_FIELD_BYTE_CAP")
    finally:
        os.close(fd)


def _r16_stat(data):
    # comm may contain whitespace and ')' characters. The final ')' separates it.
    try:
        opening, closing = data.index(b"("), data.rindex(b")")
        pid = int(data[:opening].strip())
        words = data[closing + 1:].split()
        fields = dict(zip(_R16_FIELDS, (int(words[k]) for k in (11, 12, 13, 14)), strict=True))
        result = dict(pid=pid, ppid=int(words[1]), start_ticks=int(words[19]),
                      state=words[0].decode("ascii"), cpu_ticks=fields)
        if pid <= 0 or result["ppid"] < 0 or result["start_ticks"] <= 0 or any(v < 0 for v in fields.values()):
            raise ValueError("domain")
        return result
    except (ValueError, IndexError, UnicodeError) as exc:
        raise _R16Gap("STAT_PARSE_NO_DATA") from exc


def _r16_identity(first, second, expected_start):
    if first["pid"] != second["pid"] or first["start_ticks"] != second["start_ticks"]:
        raise _R16Gap("IDENTITY_CHANGED_DURING_READ")
    if expected_start is not None and first["start_ticks"] != expected_start:
        raise _R16Gap("PID_REUSED")
    if first["ppid"] != second["ppid"]:
        raise _R16Gap("PARENT_CHANGED_DURING_READ")
    if any(second["cpu_ticks"][k] < first["cpu_ticks"][k] for k in _R16_FIELDS):
        raise _R16Gap("CPU_COUNTER_REGRESSION")


def _r16_children(directory, max_tasks=64, max_children=128):
    # Enumerate only tasks of an already identity-bound process, never /proc.
    task_fd = os.open("task", os.O_RDONLY | os.O_DIRECTORY | os.O_CLOEXEC, dir_fd=directory)
    try:
        tasks = []
        with os.scandir(task_fd) as entries:
            for entry in entries:
                if not entry.name.isdecimal():
                    continue
                tasks.append(entry.name)
                if len(tasks) > max_tasks:
                    raise _R16Stop("TASK_COUNT_CAP")
        children = set()
        for task in sorted(tasks, key=int):
            try:
                data = _r16_read_at(task_fd, task + "/children", 8192)
            except (FileNotFoundError, ProcessLookupError):
                raise _R16Gap("TASK_DISAPPEARED_DURING_DISCOVERY")
            try:
                values = [int(v) for v in data.split()]
            except ValueError as exc:
                raise _R16Gap("CHILD_LIST_PARSE_NO_DATA") from exc
            if any(v <= 0 for v in values):
                raise _R16Gap("CHILD_LIST_DOMAIN_NO_DATA")
            children.update(values)
            if len(children) > max_children:
                raise _R16Stop("CHILD_LIST_COUNT_CAP")
        return sorted(children)
    finally:
        os.close(task_fd)


def _r16_snapshot(pid, *, expected_start=None, parent=None, discover=True, proc=Path("/proc")):
    """Read one pinned proc directory; unverified/reused candidates yield no CPU row."""
    directory = None
    try:
        directory = os.open(str(proc / str(pid)), os.O_RDONLY | os.O_DIRECTORY | os.O_CLOEXEC | os.O_NOFOLLOW)
        before_ns = time.monotonic_ns()
        first = _r16_stat(_r16_read_at(directory, "stat", 8192))
        if first["pid"] != pid:
            raise _R16Gap("PID_FIELD_MISMATCH")
        if expected_start is not None and first["start_ticks"] != expected_start:
            # Do not read the new process's command line, cgroup, or children.
            raise _R16Gap("PID_REUSED")
        if parent is not None and (first["ppid"] != parent["pid"] or first["start_ticks"] < parent["start_ticks"]):
            raise _R16Gap("UNBOUND_PARENT")
        argv = _r16_read_at(directory, "cmdline", 65536)
        group = _r16_read_at(directory, "cgroup", 4096).decode("utf-8", "strict")
        children = _r16_children(directory) if discover else []
        second = _r16_stat(_r16_read_at(directory, "stat", 8192))
        _r16_identity(first, second, expected_start)
        after_ns = time.monotonic_ns()
        return dict(**second, argv_sha256=_r16_sha(argv), argv_empty=not argv,
                    cgroup=group, stat_before_ns=before_ns, stat_after_ns=after_ns,
                    identity_double_checked=True), children
    except (FileNotFoundError, ProcessLookupError) as exc:
        raise _R16Gap("PROCESS_DISAPPEARED") from exc
    except PermissionError as exc:
        raise _R16Gap("PROC_PERMISSION_NO_DATA") from exc
    except UnicodeError as exc:
        raise _R16Gap("CGROUP_ENCODING_NO_DATA") from exc
    finally:
        if directory is not None:
            os.close(directory)


class _R16Writer:
    def __init__(self, path, byte_cap, record_cap):
        self.fd = os.open(str(path), os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_CLOEXEC | os.O_NOFOLLOW, 0o600)
        self.byte_cap, self.record_cap = byte_cap, record_cap
        self.bytes = self.records = 0
        self.terminal_written = False
        self.error = None

    def append(self, document, *, terminal=False):
        if self.error is not None or self.terminal_written:
            raise _R16Stop("STREAM_UNAVAILABLE")
        value = dict(document, seq=self.records)
        data = _r16_raw(value)
        limit = self.byte_cap if terminal else self.byte_cap - _R16_FOOTER_RESERVE
        if len(data) > _R16_MAX_ROW or (terminal and len(data) > _R16_FOOTER_RESERVE):
            raise _R16Stop("ROW_BYTE_CAP")
        if self.bytes + len(data) > limit:
            raise _R16Stop("STREAM_BYTE_CAP")
        if self.records >= self.record_cap - (0 if terminal else 1):
            raise _R16Stop("STREAM_RECORD_CAP")
        try:
            view = memoryview(data)
            while view:
                count = os.write(self.fd, view)
                if count <= 0:
                    raise OSError("short write")
                self.bytes += count
                view = view[count:]
            self.records += 1
            self.terminal_written = terminal
            if terminal or document["type"] == "header":
                os.fsync(self.fd)
        except OSError as exc:
            self.error = type(exc).__name__
            raise _R16Stop("STREAM_WRITE_NO_DATA") from exc

    def close(self):
        if self.fd is not None:
            os.close(self.fd)
            self.fd = None


class _R16Tree:
    def __init__(self, target, collector, writer, max_pids, budget):
        self.writer, self.max_pids, self.budget = writer, max_pids, budget
        self.target = dict(target)
        self.known = {target["pid"]: dict(start=target["start_ticks"], parent=dict(collector),
                                         retired=False, last=None)}
        self.attempts = {(target["pid"], collector["pid"], collector["start_ticks"])}
        self.gap_records = self.sample_records = self.rounds = 0
        self.target_exec_observed = False

    def _gap(self, pid, info, reason):
        self.writer.append(dict(type="gap", round=self.rounds, monotonic_ns=time.monotonic_ns(),
            pid=pid, expected_start_ticks=info["start"], discovery_parent=info["parent"],
            reason=reason, status="NO_DATA"))
        self.gap_records += 1
        if reason in ("PROCESS_DISAPPEARED", "PID_REUSED"):
            info["retired"] = True

    def sample(self, command_hash):
        self.rounds += 1
        queue = list(self.known)
        visited = set()
        while queue:
            self.budget()
            pid = queue.pop(0)
            if pid in visited:
                continue
            visited.add(pid)
            info = self.known[pid]
            if info["retired"]:
                continue
            try:
                row, children = _r16_snapshot(pid, expected_start=info["start"])
                prior = info["last"]
                if prior is not None and any(row["cpu_ticks"][k] < prior[k] for k in _R16_FIELDS):
                    raise _R16Gap("CPU_COUNTER_REGRESSION")
            except _R16Gap as exc:
                self._gap(pid, info, str(exc))
                continue
            self.writer.append(dict(type="sample", round=self.rounds, monotonic_ns=time.monotonic_ns(),
                discovery_parent=info["parent"], **row))
            info["last"] = dict(row["cpu_ticks"])
            self.sample_records += 1
            if pid == self.target["pid"] and row["argv_sha256"] == command_hash:
                self.target_exec_observed = True
            parent = dict(pid=pid, start_ticks=info["start"])
            for child in children:
                self.budget()
                if child in self.known:
                    # Reused numeric PIDs stay retired; never attach a new lifetime.
                    continue
                attempt = (child, pid, info["start"])
                if attempt in self.attempts:
                    continue
                if len(self.attempts) >= self.max_pids:
                    raise _R16Stop("PID_COUNT_CAP")
                self.attempts.add(attempt)
                try:
                    candidate, _ = _r16_snapshot(child, parent=parent, discover=False)
                    # Recheck the parent lifetime after reading the child. A recycled
                    # parent PID must not turn an old child-list entry into ancestry.
                    try:
                        _r16_snapshot(pid, expected_start=parent["start_ticks"], discover=False)
                    except _R16Gap as exc:
                        raise _R16Gap("DISCOVERY_PARENT_" + str(exc)) from exc
                except _R16Gap as exc:
                    temporary = dict(start=None, parent=parent, retired=True)
                    self._gap(child, temporary, str(exc))
                    continue
                child_info = dict(start=candidate["start_ticks"], parent=parent, retired=False,
                                  last=dict(candidate["cpu_ticks"]))
                self.known[child] = child_info
                self.writer.append(dict(type="sample", round=self.rounds, monotonic_ns=time.monotonic_ns(),
                    discovery_parent=parent, **candidate))
                self.sample_records += 1
                queue.append(child)


def _r16_wait_usage(pid, status, usage, finished):
    user, system = float(usage.ru_utime), float(usage.ru_stime)
    _r16_need(math.isfinite(user) and math.isfinite(system) and user >= 0 and system >= 0, "wait4_cpu_domain")
    un, sn = math.ceil(user * 1_000_000_000), math.ceil(system * 1_000_000_000)
    return dict(pid=pid, wait_status=status, exit_code=os.waitstatus_to_exitcode(status),
        user_seconds_repr=repr(user), system_seconds_repr=repr(system),
        user_ns_ceiling=un, system_ns_ceiling=sn, total_ns_ceiling=un + sn,
        finished_monotonic_ns=finished,
        scope="kernel wait4 usage returned for directly launched target; may include reaped descendants",
        individual_descendant_cpu_attribution_complete=False)


def _r16_source(path):
    path = Path(path)
    _r16_need(path.is_absolute() and path.as_posix().endswith("/" + _R16_SOURCE_SUFFIX)
              and path.resolve() == path and not path.is_symlink(), "source_path")
    info = path.stat()
    _r16_need(stat.S_ISREG(info.st_mode) and info.st_size <= 4 * 1024 * 1024, "source_size")
    data = path.read_bytes()
    _r16_need(_r16_blob(data) == _R16_R15_BLOB, "source_blob")
    return dict(path=str(path), git_blob=_R16_R15_BLOB, sha256=_r16_sha(data),
                device=info.st_dev, inode=info.st_ino)


def run_r16_process_observer(*, python, source, fixed, root, out, mode, uid, gid,
        home, head, report_path, interval_ms=100, max_samples=3000, max_pids=128,
        max_records=100000, byte_cap=16 * 1024 * 1024,
        observer_cpu_limit_ns=10_000_000_000, observer_wall_limit_ns=300_000_000_000):
    """Collector A: launches only unchanged R15 outer B, returns its wait4 record.

    Sampling caps stop observation, not the target. Publication is not a Native
    result. A separate launcher may account A using wait4; this function does
    not certify a combined CPU/wall bound.
    """
    _r16_need(os.geteuid() == 0 and mode in ("normal", "optimized")
              and type(uid) is int and uid > 0 and type(gid) is int and gid > 0
              and head == _R16_EXECUTION_HEAD, "invocation_scope")
    for value in (python, source, fixed, root, out, home, report_path):
        _r16_need(type(value) in (str, Path, type(Path())) and len(str(value).encode()) <= 4096
                  and Path(value).is_absolute() and "\0" not in str(value), "absolute_path_domain")
    _r16_need(Path(fixed).resolve() == Path(root).resolve(), "fixed_root_arguments")
    _r16_need(os.access(str(python), os.X_OK), "python_executable")
    for value, low, high in ((interval_ms, 20, 1000), (max_samples, 1, 5000),
        (max_pids, 1, 256), (max_records, 3, 100000), (byte_cap, 32768, 67108864),
        (observer_cpu_limit_ns, 1, 10_000_000_000), (observer_wall_limit_ns, 1, 300_000_000_000)):
        _r16_need(type(value) is int and low <= value <= high, "bound_domain")
    source_info = _r16_source(source)
    # Exactly the R15 workflow's outer command; -O is selected by the unchanged
    # R15/R65 inner launcher from mode, not added to this outer command.
    command = [str(python), "-I", "-B", str(source), "outer", str(fixed), str(root), str(out),
               mode, str(uid), str(gid), str(home), head]
    command_hash = _r16_sha(b"\0".join(x.encode() for x in command) + b"\0")
    environment = {"PATH": "/usr/bin:/bin", "LANG": "C.UTF-8"}
    boot_id = Path("/proc/sys/kernel/random/boot_id").read_text().strip()
    ticks = os.sysconf("SC_CLK_TCK")
    _r16_need(type(ticks) is int and ticks > 0, "clock_tick_domain")
    collector, children = _r16_snapshot(os.getpid())
    _r16_need(children == [], "collector_already_has_children")
    child_usage_before = resource.getrusage(resource.RUSAGE_CHILDREN)
    _r16_need(child_usage_before.ru_utime == child_usage_before.ru_stime == 0.0,
              "collector_prior_reaped_children")
    collector_identity = dict(pid=collector["pid"], start_ticks=collector["start_ticks"])
    bounds = dict(interval_ms=interval_ms, max_samples=max_samples, max_pids=max_pids,
        max_records=max_records, byte_cap=byte_cap, observer_cpu_limit_ns=observer_cpu_limit_ns,
        observer_wall_limit_ns=observer_wall_limit_ns, max_tasks_per_pid=64,
        command_line_read_byte_cap=65536, proc_field_limits_are_bounded=True)
    writer = _R16Writer(report_path, byte_cap, max_records)
    gate_read, gate_write = os.pipe2(os.O_CLOEXEC)
    start_wall, start_cpu = time.monotonic_ns(), time.process_time_ns()
    target_pid = None
    waited = None
    tree = None
    stop_reason = None
    header_written = False
    target = None
    source_after = None
    source_after_error = None
    terminal = None
    try:
        target_pid = os.fork()
        if target_pid == 0:
            try:
                os.close(gate_write)
                token = os.read(gate_read, 1)
                os.close(gate_read)
                if token != b"G":
                    os._exit(126)
                os.execve(command[0], command, environment)
            except BaseException:
                os.write(2, b"R16 target exec failed\n")
                os._exit(127)
        os.close(gate_read)
        gate_read = None
        target, _ = _r16_snapshot(target_pid, parent=collector_identity, discover=False)
        writer.append(dict(type="header", schema=_R16_SCHEMA, boot=boot_id,
            collector_pid=collector_identity["pid"], collector_start_ticks=collector_identity["start_ticks"],
            target_pid=target_pid, target_start_ticks=target["start_ticks"],
            clock_ticks_per_second=ticks, source=source_info, target_argv_sha256=command_hash,
            mode=mode, fixed_execution_root=head, bounds=bounds,
            collector_started_monotonic_ns=start_wall, collector_started_process_cpu_ns=start_cpu,
            target_command="unchanged pinned R15 outer", target_argument_count=len(command),
            target_environment_keys=sorted(environment), raw_argv_recorded=False,
            pre_exec_target_identity_bound=True, single_direct_child_required=True,
            current_native_code_modified=False, cache_algorithm_modified=False,
            descendants_discovered_from_bound_parent_tasks_only=True,
            cgroup_paths_in_collector_namespace=True, sampled_pid_set_exhaustive=False,
            sampled_process_cpu_lower_bounds_only=True, sampling_limits_do_not_kill_target=True,
            hard_zero_sampling_overshoot_guarantee=False, **_R16_FALSE_FLAGS))
        header_written = True

        def budget():
            if time.process_time_ns() - start_cpu >= observer_cpu_limit_ns:
                raise _R16Stop("OBSERVER_SAMPLING_CPU_CAP")
            if time.monotonic_ns() - start_wall >= observer_wall_limit_ns:
                raise _R16Stop("OBSERVER_SAMPLING_WALL_CAP")

        tree = _R16Tree(target, collector_identity, writer, max_pids, budget)
        os.write(gate_write, b"G")
        os.close(gate_write)
        gate_write = None
        next_sample = time.monotonic_ns()
        while waited is None:
            if stop_reason is None and time.monotonic_ns() >= next_sample:
                try:
                    budget()
                    if tree.rounds >= max_samples:
                        raise _R16Stop("SAMPLE_COUNT_CAP")
                    tree.sample(command_hash)
                    next_sample = time.monotonic_ns() + interval_ms * 1_000_000
                except (_R16Stop, _R16Gap) as exc:
                    stop_reason = str(exc)
                except Exception as exc:
                    stop_reason = "OBSERVER_EXCEPTION:" + type(exc).__name__
                if stop_reason is not None:
                    try:
                        writer.append(dict(type="sampling_stopped", reason=stop_reason,
                            status="NO_DATA", monotonic_ns=time.monotonic_ns(), target_killed=False))
                    except _R16Stop:
                        pass
            flags = os.WNOHANG if stop_reason is None else 0
            try:
                pid, status, usage = os.wait4(target_pid, flags)
            except InterruptedError:
                continue
            if pid:
                _r16_need(pid == target_pid, "wait4_target_identity")
                waited = _r16_wait_usage(pid, status, usage, time.monotonic_ns())
                break
            time.sleep(max(0.001, min(interval_ms / 1000,
                max(0, next_sample - time.monotonic_ns()) / 1_000_000_000)))
    except Exception as exc:
        if stop_reason is None:
            stop_reason = "COLLECTOR_EXCEPTION:" + type(exc).__name__
    finally:
        if gate_read is not None:
            os.close(gate_read)
        if gate_write is not None:
            # Never strand a successfully spawned unchanged target behind our gate.
            try:
                os.write(gate_write, b"G" if header_written else b"X")
            except (BrokenPipeError, OSError):
                pass
            os.close(gate_write)
        if target_pid is not None and waited is None:
            try:
                while True:
                    try:
                        pid, status, usage = os.wait4(target_pid, 0)
                        break
                    except InterruptedError:
                        continue
                _r16_need(pid == target_pid, "final_wait4_target_identity")
                waited = _r16_wait_usage(pid, status, usage, time.monotonic_ns())
            except Exception as exc:
                stop_reason = "TARGET_WAIT_NO_DATA:" + type(exc).__name__
        try:
            source_after = _r16_source(source)
            _r16_need(source_after == source_info, "source_changed")
        except Exception as exc:
            source_after_error = type(exc).__name__
            stop_reason = stop_reason or "SOURCE_RECHECK_NO_DATA"
        finished_wall, finished_cpu = time.monotonic_ns(), time.process_time_ns()
        terminal = dict(type="terminal", schema=_R16_SCHEMA, boot=boot_id,
            collector_pid=collector_identity["pid"], collector_start_ticks=collector_identity["start_ticks"],
            target_pid=target_pid, target_start_ticks=target["start_ticks"] if target is not None else None,
            target_exit_code=waited["exit_code"] if waited is not None else None,
            target_wait4=waited, target_wait4_complete=waited is not None,
            sampling_status="COMPLETE" if stop_reason is None else "PARTIAL_NO_DATA",
            sampling_stop_reason=stop_reason, source_after=source_after,
            source_after_error=source_after_error, source_pin_rechecked=source_after == source_info,
            sample_rounds=tree.rounds if tree is not None else 0,
            sample_records=tree.sample_records if tree is not None else 0,
            gap_records=tree.gap_records if tree is not None else 0,
            bound_process_identities=len(tree.known) if tree is not None else 0,
            pid_discovery_attempts=len(tree.attempts) if tree is not None else 0,
            target_exec_observed=tree.target_exec_observed if tree is not None else False,
            collector_finished_monotonic_ns=finished_wall,
            collector_process_cpu_ns_through_prepublication=finished_cpu - start_cpu,
            collector_elapsed_ns_through_prepublication=finished_wall - start_wall,
            bytes_before_terminal=writer.bytes, records_before_terminal=writer.records,
            stream_write_error=writer.error, target_killed_by_observer=False,
            observer_cpu_subtracted_from_native=False,
            native_cpu_counter_rewritten=False, native_limits_changed=False,
            native_original_cpu_separately_recorded_by="r65-cycle-<mode>.json",
            observation_and_wait_scope="collector start through target wait and source recheck; terminal publication excluded",
            sampling_caps_do_not_bound_passive_wait=True,
            complete_descendant_cpu_attribution=False, sampled_pid_set_exhaustive=False,
            sampled_process_cpu_lower_bounds_only=True, **_R16_FALSE_FLAGS)
        try:
            if header_written:
                writer.append(terminal, terminal=True)
        except _R16Stop:
            terminal["terminal_publication_failed"] = True
        finally:
            writer.close()
    return terminal


def r16_read_observation(path):
    """Bounded structural reader; incomplete streams remain NO_DATA.

    Returns header/terminal plus first/last/max per identity. It does not join
    Native receipts, infer missing CPU, or certify the enclosing resource bound.
    """
    path = Path(path)
    _r16_need(path.stat().st_size <= 67108864, "read_stream_byte_cap")
    digest = hashlib.sha256()
    header = terminal = None
    processes = {}
    records = samples = gaps = 0
    errors = []
    with path.open("rb") as stream:
        while True:
            data = stream.readline(_R16_MAX_ROW + 1)
            if not data:
                break
            digest.update(data)
            if records >= 100000 or len(data) > _R16_MAX_ROW:
                errors.append("READ_BOUND_EXCEEDED")
                break
            if not data.endswith(b"\n"):
                errors.append("TRUNCATED_FINAL_LINE")
                break
            try:
                row = json.loads(data)
                _r16_need(type(row) is dict and row["seq"] == records, "read_sequence")
                _r16_need(terminal is None, "data_after_terminal")
                kind = row["type"]
                if records == 0:
                    _r16_need(kind == "header" and row["schema"] == _R16_SCHEMA, "read_header")
                    header = row
                elif kind == "sample":
                    _r16_need(header is not None and row["identity_double_checked"] is True, "read_sample")
                    key = (row["pid"], row["start_ticks"])
                    _r16_need(all(type(row["cpu_ticks"][k]) is int and row["cpu_ticks"][k] >= 0 for k in _R16_FIELDS), "read_cpu_ticks")
                    if key not in processes:
                        _r16_need(len(processes) < 256, "read_pid_cap")
                        processes[key] = dict(pid=key[0], start_ticks=key[1], boot=header["boot"],
                            discovery_parent=row["discovery_parent"], first=row, last=row,
                            max_cpu_ticks=dict(row["cpu_ticks"]), samples=0, zombie_observed=False)
                    item = processes[key]
                    _r16_need(item["discovery_parent"] == row["discovery_parent"]
                              and all(row["cpu_ticks"][k] >= item["max_cpu_ticks"][k] for k in _R16_FIELDS), "read_identity_monotonicity")
                    item["last"] = row
                    item["max_cpu_ticks"] = dict(row["cpu_ticks"])
                    item["samples"] += 1
                    item["zombie_observed"] |= row["state"] in ("Z", "X", "x")
                    samples += 1
                elif kind == "gap":
                    _r16_need(row["status"] == "NO_DATA", "read_gap")
                    gaps += 1
                elif kind == "sampling_stopped":
                    _r16_need(row["status"] == "NO_DATA", "read_stop")
                elif kind == "terminal":
                    _r16_need(row["schema"] == _R16_SCHEMA and row["boot"] == header["boot"]
                        and row["target_pid"] == header["target_pid"]
                        and row["target_start_ticks"] == header["target_start_ticks"]
                        and row["collector_pid"] == header["collector_pid"]
                        and row["collector_start_ticks"] == header["collector_start_ticks"]
                        and type(row["sample_records"]) is int and type(row["gap_records"]) is int
                        and type(row["target_wait4_complete"]) is bool, "read_terminal_binding")
                    terminal = row
                else:
                    raise ValueError("unknown_record")
            except (KeyError, ValueError, TypeError, UnicodeError) as exc:
                errors.append("INVALID_RECORD:" + type(exc).__name__)
                break
            records += 1
    if header is None:
        errors.append("MISSING_HEADER")
    if terminal is None:
        errors.append("MISSING_TERMINAL")
    else:
        if terminal["sample_records"] != samples or terminal["gap_records"] != gaps:
            errors.append("COUNTER_MISMATCH")
        if not terminal["target_wait4_complete"]:
            errors.append("TARGET_WAIT_NO_DATA")
        if terminal["target_wait4_complete"]:
            try:
                wait = terminal["target_wait4"]
                _r16_need(wait["pid"] == header["target_pid"]
                    and wait["exit_code"] == terminal["target_exit_code"]
                    and os.waitstatus_to_exitcode(wait["wait_status"]) == wait["exit_code"], "read_wait4_binding")
                user, system = float(wait["user_seconds_repr"]), float(wait["system_seconds_repr"])
                _r16_need(math.isfinite(user) and math.isfinite(system) and user >= 0 and system >= 0,
                          "read_wait4_domain")
                _r16_need(wait["user_ns_ceiling"] == math.ceil(user * 1_000_000_000)
                    and wait["system_ns_ceiling"] == math.ceil(system * 1_000_000_000)
                    and wait["total_ns_ceiling"] == wait["user_ns_ceiling"] + wait["system_ns_ceiling"],
                    "read_wait4_conversion")
            except (KeyError, ValueError, TypeError, OverflowError):
                errors.append("INVALID_TARGET_WAIT4")
    return dict(header=header, terminal=terminal, stream_path=str(path.resolve()), stream_sha256=digest.hexdigest(),
        stream_sha256_complete=not any(e in errors for e in ("READ_BOUND_EXCEEDED",))
            and not any(e.startswith("INVALID_RECORD") for e in errors),
        records=records, sample_records=samples, gap_records=gaps,
        processes=[processes[k] for k in sorted(processes)], errors=errors,
        status="COMPLETE_STREAM" if not errors else "NO_DATA",
        complete_descendant_cpu_attribution=False, sampled_pid_set_exhaustive=False)


def r16_process_observer_selftest():
    """Narrow local tests. Never launches R15, cgroups, or a qualification service."""
    import tempfile
    import types

    cases = []

    def stat_bytes(pid=20, parent=10, start=200, user=7, system=3):
        words = ["S", str(parent)] + ["0"] * 50
        for index, value in ((11, user), (12, system), (13, 2), (14, 1), (19, start)):
            words[index] = str(value)
        return str(pid).encode() + b" (name with ) embedded) " + " ".join(words).encode()

    first = _r16_stat(stat_bytes())
    _r16_need(first["cpu_ticks"] == dict(utime=7, stime=3, cutime=2, cstime=1)
              and first["start_ticks"] == 200, "selftest_stat_fields")
    cases.append("stat_comm_parenthesis_and_tick_fields")
    for other, expected, label in ((dict(first, start_ticks=201), 200, "IDENTITY_CHANGED_DURING_READ"),
        (first, 199, "PID_REUSED"), (dict(first, ppid=11), 200, "PARENT_CHANGED_DURING_READ"),
        (dict(first, cpu_ticks=dict(first["cpu_ticks"], utime=6)), 200, "CPU_COUNTER_REGRESSION")):
        try:
            _r16_identity(first, other, expected)
        except _R16Gap as exc:
            _r16_need(str(exc) == label, "selftest_gap_reason")
        else:
            raise ValueError("r16_observer:selftest_identity_open")
        cases.append(label)

    with tempfile.TemporaryDirectory(prefix="r16-observer-selftest-") as temporary:
        directory = Path(temporary)
        proc = directory / "proc"
        process = proc / "20"
        process.mkdir(parents=True)
        (process / "stat").write_bytes(stat_bytes())
        (process / "cmdline").write_bytes(b"fixture\0no-export\0")
        (process / "cgroup").write_bytes(b"0::/fixture\n")
        value, children = _r16_snapshot(20, expected_start=200, parent=dict(pid=10, start_ticks=100),
                                        discover=False, proc=proc)
        _r16_need(value["argv_sha256"] == _r16_sha(b"fixture\0no-export\0")
                  and "argv" not in value and children == [], "selftest_snapshot")
        cases.append("stable_snapshot_hash_without_raw_argv")
        (process / "cmdline").unlink()
        # An unbound or reused PID must be rejected before command/cgroup reads.
        for expected_start, parent, reason in ((199, None, "PID_REUSED"),
            (200, dict(pid=11, start_ticks=100), "UNBOUND_PARENT")):
            try:
                _r16_snapshot(20, expected_start=expected_start, parent=parent, discover=False, proc=proc)
            except _R16Gap as exc:
                _r16_need(str(exc) == reason, "selftest_unrelated_metadata_not_read")
            else:
                raise ValueError("r16_observer:selftest_unbound_open")
            cases.append(reason + "_before_metadata")
        (process / "stat").unlink()
        try:
            _r16_snapshot(20, expected_start=200, discover=False, proc=proc)
        except _R16Gap as exc:
            _r16_need(str(exc) == "PROCESS_DISAPPEARED", "selftest_exit_gap")
        else:
            raise ValueError("r16_observer:selftest_exit_zero")
        cases.append("disappeared_process_is_NO_DATA")

        saved_snapshot = globals()["_r16_snapshot"]
        rows, calls = [], []
        root_row = dict(value, pid=10, ppid=1, start_ticks=100)
        try:
            def race_snapshot(pid, **keywords):
                calls.append(pid)
                if pid == 10 and len(calls) > 1:
                    raise _R16Gap("PID_REUSED")
                return (root_row, [20]) if pid == 10 else (value, [])
            globals()["_r16_snapshot"] = race_snapshot
            memory_writer = types.SimpleNamespace(append=lambda row, **kw: rows.append(row))
            tree = _R16Tree(root_row, dict(pid=1, start_ticks=1), memory_writer, 8, lambda: None)
            tree.sample("not-a-command-hash")
            _r16_need(20 not in tree.known and rows[-1]["reason"] == "DISCOVERY_PARENT_PID_REUSED"
                      and not any(row["type"] == "sample" and row["pid"] == 20 for row in rows),
                      "selftest_parent_reuse_binding")
            cases.append("reused_parent_cannot_bind_child")
            rows.clear()
            calls.clear()
            tree = _R16Tree(root_row, dict(pid=1, start_ticks=1), memory_writer, 1, lambda: None)
            try:
                tree.sample("not-a-command-hash")
            except _R16Stop as exc:
                _r16_need(str(exc) == "PID_COUNT_CAP" and calls == [10], "selftest_pid_bound")
            else:
                raise ValueError("r16_observer:selftest_pid_bound_open")
            cases.append("PID_cap_stops_before_extra_probe")
        finally:
            globals()["_r16_snapshot"] = saved_snapshot

        path = directory / "bounded.jsonl"
        writer = _R16Writer(path, 32768, 4)
        header = dict(type="header", schema=_R16_SCHEMA, boot="synthetic", collector_pid=10,
                      collector_start_ticks=100, target_pid=20, target_start_ticks=200)
        sample = dict(type="sample", discovery_parent=dict(pid=10, start_ticks=100), **value)
        writer.append(header)
        writer.append(sample)
        writer.append(dict(type="gap", status="NO_DATA"))
        try:
            writer.append(dict(type="sampling_stopped", status="NO_DATA"))
        except _R16Stop as exc:
            _r16_need(str(exc) == "STREAM_RECORD_CAP", "selftest_record_cap")
        else:
            raise ValueError("r16_observer:selftest_record_cap_open")
        wait = _r16_wait_usage(20, 7 << 8, types.SimpleNamespace(ru_utime=.02, ru_stime=.01), 1234)
        footer = dict(header, type="terminal", sample_records=1, gap_records=1,
                      target_exit_code=7, target_wait4_complete=True, target_wait4=wait,
                      sampling_status="PARTIAL_NO_DATA")
        writer.append(footer, terminal=True)
        writer.close()
        result = r16_read_observation(path)
        _r16_need(result["status"] == "COMPLETE_STREAM" and result["terminal"]["sampling_status"] == "PARTIAL_NO_DATA"
                  and result["processes"][0]["max_cpu_ticks"] == value["cpu_ticks"]
                  and result["stream_sha256"] == _r16_sha(path.read_bytes()), "selftest_reserved_terminal")
        cases.append("record_cap_preserves_wait4_terminal")
        truncated = directory / "truncated.jsonl"
        truncated.write_bytes(path.read_bytes()[:-11])
        result = r16_read_observation(truncated)
        _r16_need(result["status"] == "NO_DATA" and "MISSING_TERMINAL" in result["errors"], "selftest_partial_stream")
        cases.append("truncated_terminal_is_NO_DATA")
        forged = directory / "wrong-wait.jsonl"
        records = [json.loads(line) for line in path.read_bytes().splitlines()]
        records[-1]["target_wait4"]["pid"] += 1
        forged.write_bytes(b"".join(_r16_raw(row) for row in records))
        _r16_need("INVALID_TARGET_WAIT4" in r16_read_observation(forged)["errors"], "selftest_wait_pid")
        cases.append("wait4_wrong_PID_rejected")

    # Exercise an actual short-lived direct child without invoking any Native path.
    read_gate, write_gate = os.pipe2(os.O_CLOEXEC)
    child = os.fork()
    if child == 0:
        os.close(write_gate)
        os.read(read_gate, 1)
        os.close(read_gate)
        until = time.process_time_ns() + 25_000_000
        while time.process_time_ns() < until:
            pass
        os._exit(7)
    os.close(read_gate)
    status = usage = None
    try:
        current, _ = _r16_snapshot(os.getpid(), discover=False)
        started, _ = _r16_snapshot(child, parent=dict(pid=os.getpid(), start_ticks=current["start_ticks"]), discover=False)
        os.write(write_gate, b"G")
        os.close(write_gate)
        write_gate = None
        pid, status, usage = os.wait4(child, 0)
        result = _r16_wait_usage(pid, status, usage, time.monotonic_ns())
        _r16_need(result["pid"] == child and result["exit_code"] == 7
                  and result["total_ns_ceiling"] >= 20_000_000 and started["start_ticks"] > 0,
                  "selftest_actual_wait4")
        try:
            _r16_snapshot(child, expected_start=started["start_ticks"], discover=False)
        except _R16Gap as exc:
            _r16_need(str(exc) in ("PROCESS_DISAPPEARED", "PID_REUSED"), "selftest_after_reap")
        else:
            raise ValueError("r16_observer:selftest_reaped_identity_survived")
        cases.append("actual_child_exit7_wait4_usage_and_reap")
    finally:
        if write_gate is not None:
            os.close(write_gate)
        if status is None:
            os.wait4(child, 0)
    return dict(status="R16_PROCESS_OBSERVER_SELFTEST_PASS", cases=cases,
                cases_count=len(cases), actual_native_invocations=0,
                actual_short_lived_fixture_children=1, **_R16_FALSE_FLAGS)

"""Bind bounded R16 process observations to current Native saved identities.

API: r16_role_audit(root, out, observations), with normal/optimized mapped to
the result of r16_read_observation(). The reader's stream_path and SHA-256
bind the normalized histories to unchanged JSONL bytes. No files are written.
This correlates identities and sampled cumulative counters; it neither
reexecutes the Native oracle nor infers function-phase CPU from sampling.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import json
from pathlib import Path

_R16_ROLE_ROOT = "78697db8eae1471c7291e5d3c8d204175c529a73"
_R16_ROLE_TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
_R16_ROLE_R15_BLOB = "5fcbecba09bdc4c777ce155e0117c4acd2a4559a"
_R16_ROLE_SOURCE = "runtime/kuuos_minimal_core_reassembly_v9_r21_r8.py"
_R16_ROLE_SOURCE_BLOB = "a32c9ab9499f9bbbc27be0d8d4660684386f5af1"
_R16_ROLE_FIELDS = ("utime", "stime", "cutime", "cstime")
_R16_ROLE_MODES = ("normal", "optimized")
_R16_ROLE_MAX_PROCESSES = 256
_R16_ROLE_MAX_FILES = 40
_R16_ROLE_FILE_CAP = 4 * 1024 * 1024
_R16_ROLE_TOTAL_BYTES = 32 * 1024 * 1024


class _R16RoleNoData(ValueError):
    pass


def _r16_role_need(value, why):
    if not value:
        raise _R16RoleNoData(why)


def _r16_role_sha(data):
    return hashlib.sha256(data).hexdigest()


def _r16_role_blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def _r16_role_key(identity):
    _r16_role_need(type(identity) is dict and type(identity["pid"]) is int
                   and identity["pid"] > 0 and type(identity["start_ticks"]) is int
                   and identity["start_ticks"] > 0, "identity_domain")
    return identity["pid"], identity["start_ticks"]


class _R16RoleEvidence:
    def __init__(self, out):
        self.out = Path(out).resolve()
        self.rows, self.cache, self.bytes = {}, {}, 0

    def read(self, relative):
        _r16_role_need(type(relative) is str and not Path(relative).is_absolute()
                       and ".." not in Path(relative).parts, "evidence_path_domain")
        if relative in self.cache:
            return self.cache[relative]
        path = self.out / relative
        _r16_role_need(path.is_file() and not path.is_symlink()
                       and path.resolve() == path, "missing_or_aliased_evidence:" + relative)
        _r16_role_need(len(self.rows) < _R16_ROLE_MAX_FILES
                       and path.stat().st_size <= _R16_ROLE_FILE_CAP, "evidence_file_cap")
        data = path.read_bytes()
        self.bytes += len(data)
        _r16_role_need(self.bytes <= _R16_ROLE_TOTAL_BYTES, "evidence_total_byte_cap")
        document = json.loads(data)
        _r16_role_need(type(document) is dict, "evidence_object:" + relative)
        self.rows[relative] = dict(path=relative, sha256=_r16_role_sha(data), bytes=len(data))
        self.cache[relative] = document
        return document


def _r16_role_histories(observation, mode, expected_boot, out):
    header = observation["header"]
    _r16_role_need(type(header) is dict
                   and header["schema"] == "r66-r16-process-cpu-observer-v1"
                   and header["boot"] == expected_boot and header["mode"] == mode
                   and header["fixed_execution_root"] == _R16_ROLE_ROOT
                   and header["source"]["git_blob"] == _R16_ROLE_R15_BLOB
                   and type(header["clock_ticks_per_second"]) is int
                   and header["clock_ticks_per_second"] > 0,
                   "observer_current_identity_or_source")
    _r16_role_need(observation["stream_sha256_complete"] is True, "observer_hash_incomplete")
    path = Path(observation["stream_path"])
    _r16_role_need(path.is_absolute() and path.resolve() == path
                   and path.is_file() and not path.is_symlink()
                   and path.is_relative_to(Path(out).resolve())
                   and path.stat().st_size <= 64 * 1024 * 1024, "observer_stream_path")
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        while data := stream.read(1024 * 1024):
            digest.update(data)
    _r16_role_need(digest.hexdigest() == observation["stream_sha256"], "observer_stream_changed")
    processes = observation["processes"]
    _r16_role_need(type(processes) is list and len(processes) <= _R16_ROLE_MAX_PROCESSES,
                   "process_count_cap")
    index, sample_count = {}, 0
    for item in processes:
        key = _r16_role_key(item)
        _r16_role_need(key not in index and item["boot"] == expected_boot
                       and type(item["samples"]) is int and 0 < item["samples"] <= 100000,
                       "normalized_process_identity")
        first, last = item["first"], item["last"]
        parent = _r16_role_key(item["discovery_parent"])
        _r16_role_need(parent != key and parent[1] <= key[1], "discovery_parent_domain")
        for sample in (first, last):
            _r16_role_need(_r16_role_key(sample) == key
                           and _r16_role_key(sample["discovery_parent"]) == parent
                           and sample["identity_double_checked"] is True
                           and type(sample["ppid"]) is int and sample["ppid"] >= 0
                           and sample["stat_before_ns"] <= sample["stat_after_ns"] <= sample["monotonic_ns"]
                           and all(type(sample["cpu_ticks"][k]) is int and sample["cpu_ticks"][k] >= 0
                                   for k in _R16_ROLE_FIELDS), "normalized_process_sample")
        _r16_role_need(first["monotonic_ns"] <= last["monotonic_ns"]
                       and all(first["cpu_ticks"][k] <= last["cpu_ticks"][k] for k in _R16_ROLE_FIELDS)
                       and item["max_cpu_ticks"] == last["cpu_ticks"], "normalized_counter_bounds")
        index[key] = item
        sample_count += item["samples"]
    _r16_role_need(sample_count == observation["sample_records"] <= 100000,
                   "normalized_sample_count")
    return header, index, dict(path=str(path.relative_to(Path(out).resolve())),
        sha256=digest.hexdigest(), bytes=path.stat().st_size,
        reader_status=observation["status"], reader_errors=list(observation["errors"]),
        sampling_status=(observation["terminal"] or {}).get("sampling_status", "NO_DATA"))


def _r16_role_ancestry(key, index, target):
    path, seen = [], set()
    while key != target:
        _r16_role_need(key not in seen and key in index and len(seen) < _R16_ROLE_MAX_PROCESSES,
                       "ancestry_missing_or_cyclic")
        seen.add(key)
        parent = _r16_role_key(index[key]["discovery_parent"])
        _r16_role_need(index[key]["first"]["ppid"] == parent[0], "discovery_parent_ppid_unbound")
        path.append(dict(pid=parent[0], start_ticks=parent[1]))
        key = parent
    _r16_role_need(target in index, "target_observation_missing")
    return path


def _r16_role_cpu(item, ticks):
    first, last = item["first"], item["last"]
    own = last["cpu_ticks"]["utime"] + last["cpu_ticks"]["stime"]
    first_own = first["cpu_ticks"]["utime"] + first["cpu_ticks"]["stime"]
    final = last["state"] in ("Z", "X", "x")
    return dict(samples=item["samples"], first_monotonic_ns=first["monotonic_ns"],
        last_monotonic_ns=last["monotonic_ns"], first_state=first["state"], last_state=last["state"],
        own_cpu_ticks_observed=own, own_cpu_ns_floor=own * 1000000000 // ticks,
        sampled_interval_own_cpu_ticks=own - first_own,
        clock_ticks_per_second=ticks, terminal_state_observed=final,
        lifetime_own_cpu_final_ticks_observed=final,
        own_cpu_is_lower_bound=not final,
        cpu_scope="cumulative own process CPU since start; quantized kernel clock ticks",
        reaped_children_cpu_ticks_recorded_separately={k: last["cpu_ticks"][k] for k in ("cutime", "cstime")},
        reaped_children_counters_added_to_own_cpu=False,
        legacy_wrapper_timer_same_window=False, exact_function_phase_cpu_observed=False,
        all_descendant_cpu_complete=False)


def _r16_role_match(identity, index, header, *, expected_parent=None):
    key = _r16_role_key(identity)
    _r16_role_need(key in index, "identity_not_observed")
    item = index[key]
    parent = _r16_role_key(item["discovery_parent"])
    if expected_parent is not None:
        _r16_role_need(parent == expected_parent, "qualified_worker_parent_identity_mismatch")
    if "ppid" in identity:
        _r16_role_need(identity["ppid"] == parent[0], "saved_parent_pid_mismatch")
    target = header["target_pid"], header["target_start_ticks"]
    ancestry = _r16_role_ancestry(key, index, target)
    return dict(identity=dict(boot=header["boot"], pid=key[0], start_ticks=key[1]),
        discovery_parent=dict(boot=header["boot"], pid=parent[0], start_ticks=parent[1]),
        binding_status="BOUND", parent_identity_observed=True, ancestry_to_outer=ancestry,
        saved_parent_pid_bound="ppid" in identity,
        cpu=_r16_role_cpu(item, header["clock_ticks_per_second"]))


def _r16_role_invocation(evidence, header, index, mode, kind):
    sub = "crash" if kind == "old" else "fresh"
    prefix = "reexecution/replay/" + sub + "/"
    meter_path = prefix + ("r62-" + mode + ".json" if kind == "old" else "cgroup-" + mode + ".json")
    meter_document = evidence.read(meter_path)
    meter = meter_document["cgroup"] if kind == "old" else meter_document
    binding_path = prefix + ("r62-old-service-" if kind == "old" else "r57-service-") + mode + "/binding.json"
    binding = evidence.read(binding_path)
    scope = binding["scope"]
    _r16_role_need(binding["schema"] == "r57-live-store-v1" and binding["head"] == _R16_ROLE_ROOT
                   and binding["mode"] == mode and scope["boot_id"] == meter["boot_id"] == header["boot"],
                   "native_saved_scope")
    wrapper, worker = meter["root_identity"], scope["worker_identity"]
    wrapper_key, worker_key = _r16_role_key(wrapper), _r16_role_key(worker)
    _r16_role_need(wrapper_key == _r16_role_key(scope["root_identity"]) and worker_key != wrapper_key
                   and wrapper["cgroup"] == scope["root_identity"]["cgroup"] == worker["cgroup"],
                   "native_wrapper_worker_distinction")
    members = meter["members_sampled"]
    _r16_role_need(type(members) is list and len(members) <= _R16_ROLE_MAX_PROCESSES, "native_member_cap")
    member_index = {}
    for member in members:
        key = _r16_role_key(member)
        _r16_role_need(key not in member_index and member["cgroup"] == wrapper["cgroup"],
                       "native_member_identity")
        member_index[key] = member
    _r16_role_need(wrapper_key in member_index and worker_key in member_index
                   and member_index[worker_key]["ppid"] == wrapper_key[0], "native_worker_parent_saved")
    paths = [meter_path, binding_path]
    def matched(identity, parent=None):
        try:
            return _r16_role_match(identity, index, header, expected_parent=parent)
        except _R16RoleNoData as exc:
            key = _r16_role_key(identity)
            return dict(binding_status="NO_DATA", reason=str(exc),
                        identity=dict(boot=header["boot"], pid=key[0], start_ticks=key[1]))

    wrapper_result = matched(wrapper)
    wrapper_result.update(role="Native invocation wrapper", role_basis="meter root identity and wrapper reports",
        wrapper_reports_bound=False, reported_wrapper_cpu_ns=None, report_timer_is_own_process=True,
        reported_wrapper_timer_not_used_as_child_cpu=True)
    try:
        parse_path = prefix + "r66-r15-parse-" + mode + ".json"
        parse = evidence.read(parse_path)
        paths.append(parse_path)
        _r16_role_need(parse["kind"] == kind and parse["mode"] == mode
                       and parse["boot"] == header["boot"] and parse["pid"] == wrapper_key[0]
                       and parse["root_head"] == _R16_ROLE_ROOT and parse["root_tree"] == _R16_ROLE_TREE
                       and parse["source_pins"][_R16_ROLE_SOURCE] == _R16_ROLE_SOURCE_BLOB
                       and type(parse["worker_cpu_ns"]) is int and parse["worker_cpu_ns"] >= 0
                       and parse["audit_error"] is None, "wrapper_report_binding")
        for name in ("r66-r9-shared-", "r66-r10-restore-", "r65-r6-history-"):
            path = prefix + name + mode + ".json"
            report = evidence.read(path)
            paths.append(path)
            _r16_role_need(report["kind"] == kind and report["mode"] == mode
                           and report["boot"] == header["boot"] and report["pid"] == wrapper_key[0],
                           "wrapper_supporting_report_binding")
        wrapper_result.update(wrapper_reports_bound=True, reported_wrapper_cpu_ns=parse["worker_cpu_ns"])
    except (OSError, ValueError, KeyError, TypeError) as exc:
        wrapper_result.update(binding_status="NO_DATA", report_reason=str(exc))
    worker_result = matched(member_index[worker_key], wrapper_key)
    worker_result.update(role="Native worker identity in saved live scope",
        role_basis="saved scope.worker_identity joined to meter member and observed parent identity",
        source_interpretation="pinned Worker starts serve with multiprocessing spawn",
        function_binding_is_source_inference=True, function_stack_not_sampled=True,
        wrapper_local_memo_inheritance_claimed=False)
    descendants, unresolved = [], []
    for key in sorted(index):
        if key in (wrapper_key, worker_key):
            continue
        try:
            ancestry = _r16_role_ancestry(key, index, worker_key)
        except _R16RoleNoData:
            continue
        member = member_index.get(key, {})
        parent = _r16_role_key(index[key]["discovery_parent"])
        row = dict(identity=dict(boot=header["boot"], pid=key[0], start_ticks=key[1]),
            discovery_parent=dict(boot=header["boot"], pid=parent[0], start_ticks=parent[1]),
            ancestry_to_native_worker=ancestry, saved_parent_pid=member.get("ppid"),
            also_present_in_native_meter_members=bool(member),
            saved_parent_pid_matches_discovery=member.get("ppid") == parent[0],
            role="observed descendant of the Native worker", role_basis="identity-bound discovery ancestry",
            exact_service_or_witness_role="NO_DATA", function_role_qualification_present=False,
            cpu=_r16_role_cpu(index[key], header["clock_ticks_per_second"]))
        if member and member.get("ppid") != parent[0]:
            row["saved_parent_difference"] = "NO_DATA: reparenting time is not recorded in member summary"
        descendants.append(row)
    for key in sorted(member_index):
        if key not in index:
            unresolved.append(dict(pid=key[0], start_ticks=key[1], status="NO_DATA", reason="member_not_sampled"))
    coverage = all(row.get("binding_status") == "BOUND"
                   and row["cpu"]["samples"] >= 2
                   and row["cpu"]["first_monotonic_ns"] < row["cpu"]["last_monotonic_ns"]
                   for row in (wrapper_result, worker_result))
    return dict(status="ROLE_BINDINGS_OBSERVED" if coverage else "PARTIAL_NO_DATA",
        required_wrapper_and_native_coverage=coverage, kind=kind, mode=mode, boot=header["boot"],
        wrapper=wrapper_result, native_worker=worker_result, observed_native_descendants=descendants,
        unobserved_saved_members=unresolved, evidence_paths=paths,
        cgroup_paths_compared_across_namespaces=False, per_function_phase_cpu="NO_DATA",
        all_native_descendants_observed=False, summed_descendant_cpu_complete=False)


def r16_role_audit(root, out, observations):
    """Read current evidence and return role correlations, preserving NO_DATA."""
    root, out = Path(root).resolve(), Path(out).resolve()
    expected_boot = Path("/proc/sys/kernel/random/boot_id").read_text().strip()
    result = dict(schema="r66-r16-native-process-role-audit-v1", current_boot=expected_boot,
        fixed_execution_root=_R16_ROLE_ROOT, fixed_execution_tree=_R16_ROLE_TREE,
        modes={}, evidence={}, errors={}, authority=False, execution_permission=False,
        production_activation=False, current_main_certified=False, independent_runner_certified=False,
        qualification_certified=False, performance_certified=False,
        native_oracle_reexecuted_here=False, exact_function_phase_cpu_observed=False,
        all_descendant_cpu_complete=False, same_window_as_legacy_wrapper_timer=False)
    evidence = _R16RoleEvidence(out)
    try:
        source = root / _R16_ROLE_SOURCE
        _r16_role_need(source.is_file() and not source.is_symlink() and source.resolve() == source
                       and source.stat().st_size <= _R16_ROLE_FILE_CAP, "role_source_path")
        source_bytes = source.read_bytes()
        _r16_role_need(_r16_role_blob(source_bytes) == _R16_ROLE_SOURCE_BLOB, "role_source_blob")
        result["source"] = dict(path=_R16_ROLE_SOURCE, git_blob=_R16_ROLE_SOURCE_BLOB,
            sha256=_r16_role_sha(source_bytes), role="Worker -> serve spawn boundary; interpretation only")
    except (OSError, ValueError) as exc:
        result.update(status="NO_DATA", errors=dict(source=str(exc)))
        return result
    for mode in _R16_ROLE_MODES:
        mode_result = dict(invocations={})
        result["modes"][mode] = mode_result
        try:
            observation = observations[mode]
            header, index, stream = _r16_role_histories(observation, mode, expected_boot, out)
            mode_result["observer_stream"] = stream
            cycle_path = "r65-cycle-" + mode + ".json"
            cycle = evidence.read(cycle_path)
            _r16_role_need(cycle["boot"] == expected_boot and cycle["mode"] == mode,
                           "current_cycle_binding")
            mode_result["cycle_evidence_path"] = cycle_path
        except (OSError, ValueError, KeyError, TypeError) as exc:
            mode_result.update(status="NO_DATA", reason=str(exc))
            continue
        for kind in ("old", "fresh"):
            try:
                mode_result["invocations"][kind] = _r16_role_invocation(evidence, header, index, mode, kind)
            except (OSError, ValueError, KeyError, TypeError) as exc:
                mode_result["invocations"][kind] = dict(status="NO_DATA", reason=str(exc), kind=kind, mode=mode)
        complete_roles = all(row["status"] == "ROLE_BINDINGS_OBSERVED" for row in mode_result["invocations"].values())
        complete_stream = stream["reader_status"] == "COMPLETE_STREAM" and stream["sampling_status"] == "COMPLETE"
        mode_result["status"] = "ROLE_BINDINGS_OBSERVED" if complete_roles and complete_stream else "PARTIAL_NO_DATA"
    result["evidence"] = evidence.rows
    result["evidence_input_bytes"] = evidence.bytes
    identities = []
    for mode_result in result["modes"].values():
        for invocation in mode_result["invocations"].values():
            for name in ("wrapper", "native_worker"):
                row = invocation.get(name, {})
                if row.get("binding_status") == "BOUND" and row.get("cpu", {}).get("samples", 0) >= 2:
                    if row["cpu"]["first_monotonic_ns"] < row["cpu"]["last_monotonic_ns"]:
                        identities.append((row["identity"]["boot"], * _r16_role_key(row["identity"])))
    result["required_role_instances"] = 8
    result["observed_required_role_instances"] = len(identities)
    result["required_identities_distinct"] = len(identities) == len(set(identities))
    result["required_current_native_role_coverage"] = (len(identities) == 8
        and result["required_identities_distinct"])
    result["status"] = ("ROLE_BINDINGS_OBSERVED"
                        if result["required_current_native_role_coverage"]
                        and all(result["modes"][mode]["status"] == "ROLE_BINDINGS_OBSERVED" for mode in _R16_ROLE_MODES)
                        else "PARTIAL_NO_DATA")
    result["limits"] = ["boot, PID, start ticks and observed parent identities are required",
        "cumulative own CPU is a lower bound unless the final sampled state is terminal",
        "terminal CPU remains quantized to kernel clock ticks",
        "cutime/cstime are not added to per-process own CPU",
        "short-lived or reparented descendants can be missing",
        "source structure does not establish an exact per-function CPU phase",
        "the original whole-cycle oracle remains separate"]
    return result

def _r16_usage_bracket(user_repr, system_repr):
    values = (float(user_repr), float(system_repr))
    need(all(math.isfinite(x) and 0 <= x <= 3600 for x in values), "wait4_usage_domain")
    ratios = [x.as_integer_ratio() for x in values]
    return dict(user_seconds_repr=repr(values[0]), system_seconds_repr=repr(values[1]),
                total_ns_floor=sum(n * 1000000000 // d for n, d in ratios),
                total_ns_ceiling=sum(-(-n * 1000000000 // d) for n, d in ratios))


def _r16_child_start_ticks(pid):
    data = Path("/proc") / str(pid) / "stat"
    content = data.read_bytes()
    need(len(content) <= 4096 and int(content.split(b" ", 1)[0]) == pid,
         "collector_stat_domain")
    fields = content.rsplit(b")", 1)[1].split()
    need(len(fields) >= 20, "collector_stat_fields")
    return int(fields[19])


def _r16_wait_child(process):
    while True:
        try:
            pid, status, usage = os.wait4(process.pid, 0)
            break
        except InterruptedError:
            continue
    need(pid == process.pid, "wait4_collector_identity")
    process.returncode = os.waitstatus_to_exitcode(status)
    return status, usage


def _r16_charge(native_usec, collector_usage, target_usage, launcher_cpu_ns):
    need(type(native_usec) is int and 0 < native_usec <= CPU_LIMIT_USEC
         and type(launcher_cpu_ns) is int and launcher_cpu_ns > 0,
         "inclusive_cpu_domain")
    a = _r16_usage_bracket(collector_usage["user_seconds_repr"], collector_usage["system_seconds_repr"])
    b = _r16_usage_bracket(target_usage["user_seconds_repr"], target_usage["system_seconds_repr"])
    need(a["total_ns_ceiling"] >= b["total_ns_floor"], "impossible_wait4_containment")
    collector_own_upper = a["total_ns_ceiling"] - b["total_ns_floor"]
    extra_upper = collector_own_upper + launcher_cpu_ns
    total_upper = native_usec + (extra_upper + 999) // 1000
    return dict(collector_wait4=a, target_wait4=b,
                collector_own_cpu_upper_ns=collector_own_upper,
                launcher_own_cpu_ns=launcher_cpu_ns,
                observer_cpu_upper_ns=extra_upper,
                native_cpu_usec=native_usec, inclusive_cpu_upper_usec=total_upper)


def _r16_validate_stream(observation, ledger, cycle):
    need(observation["status"] == "COMPLETE_STREAM" and observation["errors"] == []
         and observation["stream_sha256_complete"] is True
         and observation["sample_records"] > 0, "complete_observation_stream_required")
    header, terminal = observation["header"], observation["terminal"]
    need(header["boot"] == terminal["boot"] == ledger["boot"]
         and header["mode"] == ledger["mode"] == cycle["mode"]
         and header["fixed_execution_root"] == MAIN
         and header["source"]["git_blob"] == R15_BLOB
         and header["source"] == terminal["source_after"]
         and terminal["source_pin_rechecked"] is terminal["target_exec_observed"] is True
         and terminal["source_after_error"] is terminal["stream_write_error"] is None
         and terminal["sampling_status"] == "COMPLETE"
         and terminal["sampling_stop_reason"] is None,
         "observation_source_and_completion")
    need(header["collector_pid"] == terminal["collector_pid"] == ledger["collector_pid"]
         and header["collector_start_ticks"] == terminal["collector_start_ticks"]
         == ledger["collector_start_ticks"]
         and header["target_pid"] == terminal["target_pid"] == cycle["observer_pid"]
         and header["target_start_ticks"] == terminal["target_start_ticks"]
         and len({ledger["launcher_pid"], ledger["collector_pid"], header["target_pid"]}) == 3
         and ledger["collector_exit_code"] == os.waitstatus_to_exitcode(ledger["collector_wait_status"]) == 0,
         "observed_native_process_identity")
    wait = terminal["target_wait4"]
    need(wait["pid"] == header["target_pid"]
         and wait["exit_code"] == terminal["target_exit_code"] == 0
         and os.waitstatus_to_exitcode(wait["wait_status"]) == 0
         and terminal["target_wait4_complete"] is True
         and ledger["start_ns"] <= header["collector_started_monotonic_ns"] <= cycle["start_ns"]
         <= cycle["end_ns"] <= wait["finished_monotonic_ns"]
         <= terminal["collector_finished_monotonic_ns"] <= time.monotonic_ns(),
         "target_wait_and_native_cycle_binding")
    need(header["pre_exec_target_identity_bound"] is header["single_direct_child_required"] is True
         and terminal["target_killed_by_observer"] is terminal["observer_cpu_subtracted_from_native"]
         is terminal["native_cpu_counter_rewritten"] is terminal["native_limits_changed"] is False,
         "unchanged_native_observation_scope")
    return header, terminal


def sample(fixed_root, root, out, mode, uid, gid, home, head):
    need(os.geteuid() == 0 and fixed_root == root and mode in MODES
         and uid > 0 and gid > 0 and head == MAIN, "sample_scope")
    source = HERE.parent / R15_SOURCE
    need(blob(source.read_bytes()) == R15_BLOB, "sample_R15_source")
    terminal = run_r16_process_observer(
        python=sys.executable, source=source, fixed=fixed_root, root=root,
        out=out, mode=mode, uid=uid, gid=gid, home=home, head=head,
        report_path=out / ("r66-r16-process-" + mode + ".jsonl"))
    need(terminal["target_exit_code"] == 0, "original_R15_target_failed")


def observe(fixed_root, root, out, mode, uid, gid, home, head):
    start_ns = time.monotonic_ns()
    need(os.geteuid() == 0 and fixed_root == root and mode in MODES
         and uid > 0 and gid > 0 and head == MAIN, "observation_scope")
    previous = r15_at()
    plan, plan_sha = previous.r15_live(out)
    need(plan["selected"] == "capacity16_min4096"
         and plan["selected_config"] == dict(max_entries=16, min_input_bytes=4096)
         and plan["boot"] == boot(), "unchanged_R15_plan")
    binding = read(out / "r65-formal-candidate-binding.json")
    need(binding["root"] == str(root) and binding["candidate_commit"] == MAIN
         and binding["candidate_tree"] == TREE, "candidate_binding")
    ledger_path = out / ("r66-r16-observer-budget-" + mode + ".json")
    stream_path = out / ("r66-r16-process-" + mode + ".jsonl")
    need(not ledger_path.exists() and not stream_path.exists(), "append_only_observation")
    command = [sys.executable, "-I", "-B", str(HERE), "sample", str(fixed_root),
               str(root), str(out), mode, str(uid), str(gid), home, head]
    ledger = dict(schema="r66-r16-inclusive-observer-budget-v1", mode=mode, boot=boot(),
                  runner=plan["runner"], launcher_pid=os.getpid(),
                  fixed_execution_root=MAIN, fixed_execution_tree=TREE,
                  observed_main=OBSERVED_MAIN, observed_main_tree=OBSERVED_MAIN_TREE,
                  verification_head=binding["verification_head"],
                  observer_source_blob=blob(HERE.read_bytes()), target_R15_source_blob=R15_BLOB,
                  plan_sha256=plan_sha, start_ns=start_ns,
                  sampler_argv_sha256=h(b"\0".join(os.fsencode(x) for x in command) + b"\0"),
                  cpu_limit_usec=CPU_LIMIT_USEC, wall_limit_ns=WALL_LIMIT_NS,
                  candidate_certified=False, current_main_certified=False,
                  independent_runner_certified=False, performance_certified=False,
                  qualification_certified=False, **FLAGS)
    process = None
    wait_result = None
    identity_error = None
    try:
        process = subprocess.Popen(command, env={"PATH": "/usr/bin:/bin", "LANG": "C.UTF-8"},
                                   close_fds=True)
        ledger["collector_pid"] = process.pid
        try:
            ledger["collector_start_ticks"] = _r16_child_start_ticks(process.pid)
        except (OSError, ValueError) as exc:
            identity_error = repr(exc)
        wait_status, usage = _r16_wait_child(process)
        wait_result = (wait_status, usage)
        ledger.update(collector_wait_status=wait_status,
                      collector_exit_code=process.returncode,
                      collector_wait4_raw=_r16_usage_bracket(repr(usage.ru_utime), repr(usage.ru_stime)))
        need(identity_error is None, "collector_start_identity_unobserved")
        observation = r16_read_observation(stream_path)
        header, terminal = observation["header"], observation["terminal"]
        need(terminal is not None and header["boot"] == ledger["boot"]
             and header["collector_pid"] == terminal["collector_pid"] == process.pid
             and header["collector_start_ticks"] == ledger["collector_start_ticks"],
             "collector_stream_identity")
        target_wait = terminal["target_wait4"]
        need(target_wait["pid"] == terminal["target_pid"]
             and target_wait["exit_code"] == terminal["target_exit_code"]
             and target_wait["finished_monotonic_ns"] <= time.monotonic_ns(),
             "target_wait_identity")
        cycle_path = out / ("r65-cycle-" + mode + ".json")
        cycle = read(cycle_path)
        _r16_validate_stream(observation, ledger, cycle)
        need(cycle["boot"] == boot() and cycle["mode"] == mode
             and cycle["limits"] == dict(cpu_usec=CPU_LIMIT_USEC, wall_ns=WALL_LIMIT_NS)
             and cycle["poll_interval_ms"] == 20 and cycle["exit_code"] == 0
             and cycle["refusal"] is None and cycle["drained"] is True
             and cycle["start_ns"] >= start_ns
             and cycle["end_ns"] <= target_wait["finished_monotonic_ns"],
             "retained_native_cycle")
        end_ns = time.monotonic_ns()
        launcher_cpu_ns = time.process_time_ns()
        charge = _r16_charge(cycle["total_cpu_usec"], ledger["collector_wait4_raw"],
                             target_wait, launcher_cpu_ns)
        ledger.update(charge=charge, end_ns=end_ns, elapsed_ns=end_ns - start_ns,
                      stream_sha256=h(stream_path.read_bytes()),
                      native_cycle_sha256=h(cycle_path.read_bytes()),
                      target_pid=terminal["target_pid"], target_start_ticks=terminal["target_start_ticks"],
                      target_exit_code=terminal["target_exit_code"], target_wait4=target_wait,
                      observer_budget_included=True,
                      cpu_pass=charge["inclusive_cpu_upper_usec"] <= CPU_LIMIT_USEC,
                      wall_pass=end_ns - start_ns <= WALL_LIMIT_NS,
                      measured_scope="original Native cycle plus sampler own lifetime and launcher CPU through stream validation; ledger publication excluded",
                      headroom_target_usec=HEADROOM_TARGET,
                      inclusive_headroom_observed=charge["inclusive_cpu_upper_usec"] <= HEADROOM_TARGET,
                      observer_completed=process.returncode == 0,
                      identity_error=None)
        put(ledger_path, ledger)
        need(process.returncode == 0 and terminal["target_exit_code"] == 0,
             "sampler_or_native_failure")
        need(ledger["cpu_pass"] and ledger["wall_pass"], "inclusive_observer_resource_contract")
    except BaseException as exc:
        if process is not None and wait_result is None:
            status, usage = _r16_wait_child(process)
            ledger.update(collector_wait_status=status, collector_exit_code=process.returncode,
                          collector_wait4_raw=_r16_usage_bracket(repr(usage.ru_utime), repr(usage.ru_stime)))
        if not ledger_path.exists():
            ledger.update(observation_error=repr(exc), identity_error=identity_error,
                          observer_completed=False, observer_budget_included=False,
                          cpu_pass=False, wall_pass=False, partial=True,
                          end_ns=time.monotonic_ns(), launcher_own_cpu_ns=time.process_time_ns())
            put(ledger_path, ledger)
        raise


def summary(out):
    r15_at().summary(out)
    rows = {}
    for mode in MODES:
        stream = out / ("r66-r16-process-" + mode + ".jsonl")
        ledger = out / ("r66-r16-observer-budget-" + mode + ".json")
        row = dict(stream_present=stream.is_file(), budget_present=ledger.is_file())
        if stream.is_file():
            row.update(stream_sha256=h(stream.read_bytes()), stream_bytes=stream.stat().st_size)
            try:
                observation = r16_read_observation(stream)
                row.update(header=observation["header"], terminal=observation["terminal"])
            except (OSError, ValueError, KeyError, TypeError) as exc:
                row["observation_error"] = repr(exc)
        if ledger.is_file():
            row.update(budget_sha256=h(ledger.read_bytes()), budget=read(ledger))
        rows[mode] = row
    put(out / "r66-r16-summary.json", dict(modes=rows, missing_observations_retained=True,
        performance_certified=False, qualification_certified=False,
        candidate_certified=False, current_main_certified=False,
        independent_runner_certified=False, **FLAGS))


def finish(repo, ref, hist, root, out):
    previous = r15_at()
    headroom_error = None
    try:
        previous.finish(repo, ref, hist, root, out)
    except ValueError as exc:
        if str(exc) != "r66r15:insufficient_cycle_headroom":
            raise
        headroom_error = str(exc)
    cycle_path = out / "r66-r15-cycle-audit.json"
    cycle_audit = read(cycle_path)
    need(cycle_audit["native_oracle_completed"] is True
         and cycle_audit["exact_R10_semantic_projection"] is True
         and cycle_audit["exact_R10_restore_observations"] is True
         and cycle_audit["headroom_target_usec"] == HEADROOM_TARGET
         and cycle_audit["headroom_observed"] == (headroom_error is None),
         "R15_original_oracle_required")
    need((out / "r66-r15-result.json").is_file() == (headroom_error is None),
         "R15_result_not_fabricated")
    plan, plan_sha = previous.r15_live(out)
    m = r10_at()
    native = fixed(I_SOURCE, I_BLOB).audit(m, m.r9_at(), root, out, boot(), os.environ["RUNNER_NAME"])
    need(native == cycle_audit["raw_oracle"], "saved_raw_oracle_rederived")
    parent_audit = read(out / "r66-r16-parent-audit.json")
    need(parent_audit["exact_git_bytes"] is parent_audit["prior_R15_HOLD_retained"]
         is parent_audit["prior_R15_full_original_native_oracle_reconstructed"] is True
         and parent_audit["prior_R15_headroom_observed"] is False,
         "retained_R15_obstruction")
    observations, ledgers = {}, {}
    for mode in MODES:
        path = out / ("r66-r16-process-" + mode + ".jsonl")
        ledger_path = out / ("r66-r16-observer-budget-" + mode + ".json")
        observation = r16_read_observation(path)
        ledger = read(ledger_path)
        need(ledger["boot"] == plan["boot"] == boot()
             and ledger["runner"] == os.environ["RUNNER_NAME"]
             and ledger["plan_sha256"] == plan_sha
             and ledger["verification_head"] == os.environ["GITHUB_SHA"]
             and ledger["stream_sha256"] == h(path.read_bytes())
             and ledger["native_cycle_sha256"] == h((out / ("r65-cycle-" + mode + ".json")).read_bytes())
             and ledger["target_R15_source_blob"] == R15_BLOB
             and ledger["observer_source_blob"] == blob(HERE.read_bytes())
             and ledger["observer_budget_included"] is ledger["cpu_pass"]
             is ledger["wall_pass"] is ledger["observer_completed"] is True,
             "observer_current_binding")
        native_cycle = read(out / ("r65-cycle-" + mode + ".json"))
        header, terminal = _r16_validate_stream(observation, ledger, native_cycle)
        need(ledger["target_pid"] == header["target_pid"]
             and ledger["target_start_ticks"] == header["target_start_ticks"]
             and ledger["target_exit_code"] == terminal["target_exit_code"]
             and ledger["target_wait4"] == terminal["target_wait4"]
             and observation["stream_sha256"] == ledger["stream_sha256"],
             "budget_binds_exact_observed_target")
        recomputed = _r16_charge(cycle_audit["cpus_usec"][mode], ledger["collector_wait4_raw"],
                                 ledger["target_wait4"], ledger["charge"]["launcher_own_cpu_ns"])
        need(recomputed == ledger["charge"]
             and recomputed["collector_wait4"] == ledger["collector_wait4_raw"]
             and recomputed["inclusive_cpu_upper_usec"] <= CPU_LIMIT_USEC
             and ledger["end_ns"] - ledger["start_ns"] == ledger["elapsed_ns"]
             and 0 < ledger["elapsed_ns"] <= WALL_LIMIT_NS
             and terminal["collector_finished_monotonic_ns"] <= ledger["end_ns"] <= time.monotonic_ns()
             and ledger["headroom_target_usec"] == HEADROOM_TARGET
             and ledger["inclusive_headroom_observed"] is
                 (recomputed["inclusive_cpu_upper_usec"] <= HEADROOM_TARGET),
             "observer_resource_recomputed")
        observations[mode] = observation
        ledgers[mode] = dict(sha256=h(ledger_path.read_bytes()), budget=ledger)
    roles = r16_role_audit(root, out, observations)
    role_path = out / "r66-r16-role-cpu-audit.json"
    put(role_path, roles)
    need(roles["status"] == "ROLE_BINDINGS_OBSERVED" and set(roles["modes"]) == set(MODES),
         "required_native_role_coverage")
    role_identities = set()
    for mode in MODES:
        mode_roles = roles["modes"][mode]
        need(mode_roles["status"] == "ROLE_BINDINGS_OBSERVED"
             and set(mode_roles["invocations"]) == {"old", "fresh"}, "both_native_invocations_observed")
        for kind in ("old", "fresh"):
            invocation = mode_roles["invocations"][kind]
            need(invocation["status"] == "ROLE_BINDINGS_OBSERVED", "native_role_binding_required")
            for name in ("wrapper", "native_worker"):
                role = invocation[name]
                identity, cpu = role["identity"], role["cpu"]
                key = (identity["boot"], identity["pid"], identity["start_ticks"])
                need(key not in role_identities and identity["boot"] == boot()
                     and role["parent_identity_observed"] is True and cpu["samples"] >= 2
                     and cpu["first_monotonic_ns"] < cpu["last_monotonic_ns"],
                     "distinct_current_native_role_samples")
                role_identities.add(key)
    need(len(role_identities) == 8, "all_four_native_role_pairs")
    put(out / "r66-r16-result.json", dict(
        status="R66_R16_DIAGNOSTIC_COMPLETE", diagnostic_record_validation_complete=True,
        diagnostic_completeness_does_not_certify_performance=True,
        fixed_execution_root=MAIN, fixed_execution_tree=TREE,
        observed_main=OBSERVED_MAIN, observed_main_tree=OBSERVED_MAIN_TREE,
        boot=boot(), runner=os.environ["RUNNER_NAME"],
        verification_head=os.environ["GITHUB_SHA"], unchanged_R15_source_blob=R15_BLOB,
        unchanged_R15_plan_sha256=plan_sha, selected_R15_config=plan["selected_config"],
        full_original_native_oracle_completed=True,
        required_native_wrapper_worker_pairs_observed=4,
        original_native_cycle_cpu_usec=cycle_audit["cpus_usec"],
        inclusive_cycle_cpu_upper_usec={mode: row["budget"]["charge"]["inclusive_cpu_upper_usec"]
                                        for mode, row in ledgers.items()},
        original_R15_headroom_observed=cycle_audit["headroom_observed"],
        retained_headroom_error=headroom_error, headroom_target_usec=HEADROOM_TARGET,
        inclusive_headroom_observed=all(row["budget"]["inclusive_headroom_observed"] for row in ledgers.values()),
        observer_budgets=ledgers, role_audit_sha256=h(role_path.read_bytes()),
        R15_cycle_audit_sha256=h(cycle_path.read_bytes()),
        original_R15_candidate_result_present=(out / "r66-r15-result.json").is_file(),
        prior_R15_headroom_failure_preserved=True, candidate_certified=False,
        current_base_matches=False, current_main_certified=False,
        formal_compatibility_bridge_certified=False,
        canonical_scoped_live_reexecution_certified=False,
        canonical_scoped_qualification_observed=False,
        performance_certified=False, qualification_certified=False,
        independent_runner_certified=False, **FLAGS))


def selftest():
    observer = r16_process_observer_selftest()
    a = dict(user_seconds_repr="10.5", system_seconds_repr="0.25")
    b = dict(user_seconds_repr="8.0", system_seconds_repr="0.125")
    charge = _r16_charge(100000000, a, b, 25000000)
    need(charge["collector_own_cpu_upper_ns"] == 2625000000
         and charge["inclusive_cpu_upper_usec"] == 102650000, "selftest_inclusive_cpu")
    try:
        _r16_charge(100000000, b, a, 25000000)
    except ValueError as exc:
        need(str(exc) == "r66r16:impossible_wait4_containment", "selftest_containment_reason")
    else:
        raise ValueError("r66r16:selftest_impossible_cpu_accepted")
    small = _r16_usage_bracket("0.000001", "0.000002")
    need(small["total_ns_floor"] <= 3000 <= small["total_ns_ceiling"], "selftest_cpu_rounding")
    observer["budget_cases"] = ["inclusive_native_plus_observer", "impossible_containment_rejected",
                                "exact_binary_float_outward_rounding"]
    return observer


if __name__ == "__main__":
    command = sys.argv[1]
    if command == "selftest":
        print(json.dumps(selftest(), **KW))
    elif command == "parent":
        parent(*(Path(x).resolve() for x in sys.argv[2:]))
    elif command in ("observe", "sample"):
        need(len(sys.argv) == 10, "observer_argument_count")
        (observe if command == "observe" else sample)(
            *(Path(x).resolve() for x in sys.argv[2:5]), sys.argv[5],
            int(sys.argv[6]), int(sys.argv[7]), sys.argv[8], sys.argv[9])
    elif command == "summary":
        summary(Path(sys.argv[2]).resolve())
    elif command == "finish":
        finish(*(Path(x).resolve() for x in sys.argv[2:]))
    else:
        raise ValueError("command")

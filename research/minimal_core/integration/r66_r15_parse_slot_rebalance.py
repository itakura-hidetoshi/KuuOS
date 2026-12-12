"""R66 R15: return observed-unused parse slots to the shared serializer.

Reuses the existing canonical self-organization evaluator and the R10 Native
worker. Only a successful default parse of identical immutable bytes or str
may be reused. All current reads, canonical checks, hashes, lineages and
qualification decisions still execute. A constructor shadow is only a
selection experiment; the complete Native oracle is a separate gate.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import importlib.util
import json
import os
import statistics
import sys
import time
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve()
D = "research/minimal_core/integration/"
E = "research/minimal_core/evidence/integration/"
MAIN = "78697db8eae1471c7291e5d3c8d204175c529a73"
TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
OBSERVED_MAIN = "0f1bc92f4460aec84d1265eb9a298633069d36a9"
OBSERVED_MAIN_TREE = "d1f9303f564da69af3b3d9681952a47230fe4779"
MAIN_ADDITION = "formal/KUOS/Architecture/QiC60StrictKuuHigherBifunctorObstructionV6_76.lean"
MAIN_ADDITION_BLOB = "972d8fb9dce5e53b85ab293ad2bfef8a5e0318cc"
PARENT = "3dc0c1ec43f3f22ed76ab520597038978e529743"
PARENT_TREE = "a51d06eefbfdaf8420f69448edda88b749f432f8"
R12_TESTED = "b3eff22b852d828752e20dd24a44916e2a1bd1ec"
R12_SOURCE = "r66_r12_native_cost_observation.py"
R12_BLOB = "3d72e94be2b5222a65122998c99d5b436ac21f08"
R12_REL = E + "central-core-native-r66-r12-native-cost-observation-48967929590-1/"
R12_RECEIPT = "2eef77732018b4d84a774aa342c9aa3f0195c78b"
R12_RESULT = "065d6e7f72d992a284e82ddc2f0058c36052b524"
R12_ZIP = "a96fdd683f740de87e1ecf750258797daa54f265cb2461fbe8612c159e940bfc"
R12_BOOT = "55603951-2eac-439a-a538-0229b3a97b1d"
R12_RUNNER = "GitHub Actions 1000449179"
R10_SOURCE = "r66_r10_exact_memory_restoration.py"
R10_BLOB = "70f8937d069d157c716ca61b987e2ba46099f273"
I_SOURCE = "r66_r10_exact_memory_restoration_independent.py"
I_BLOB = "8817bcef0e29eaa54227319ee943b61d009f30d9"
R3_SOURCE = "r66_canonical_root_bound_native_qualification_r3.py"
R3_BLOB = "65352ccc69a8326c9bfb7294064e9cd7aa00e2b7"
MODES = ("normal", "optimized")
PARSE_CAP = 8 * 1024 * 1024
HEADROOM_TARGET = 135000000
FLAGS = dict(authority=False, execution_permission=False,
             production_activation=False, current_native_execution_eligibility="HOLD")
KW = dict(sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False)
PARSE_SOURCES = {
    "runtime/kuuos_minimal_core_reassembly_v9_r16.py": "6b303bd11fc80d44c106da664204677c442d54d4",
    "runtime/kuuos_minimal_core_reassembly_v9_r21_r9.py": "f408431172fb1a479fe1a533442d57fc65ac8db8",
    "runtime/kuuos_minimal_core_reassembly_v9_r21_r5.py": "ba3506b644f1a5b7d805d5a6d5fd2d301649b1ca",
    "runtime/kuuos_minimal_core_reassembly_v9_r21_r19_r2.py": "eb94134d45a1403461e99b516174ee0657941646",
    "runtime/kuuos_minimal_core_reassembly_v9_r21_r11.py": "211c09e35a1d7aba4e291ae03a673cef8fc86ca7",
    "runtime/kuuos_minimal_core_reassembly_v9_r21_r16.py": "a7dde00384758269927166724dc8602bea1c3c93",
    "runtime/kuuos_minimal_core_reassembly_v9_r21_r8.py": "a32c9ab9499f9bbbc27be0d8d4660684386f5af1",
    "runtime/kuuos_minimal_core_reassembly_v9_r21_r28.py": "bd096a9d9d852edbe662a0bff2dce80e0b9bf2a2",
    "runtime/kuuos_minimal_core_reassembly_v9_r21_r12.py": "557b640368dd8449191c50ba9f50492822442e48",
    "research/minimal_core/r33_r3/bound_archive.py": "d7d6f9d57e137c7df95295cef59a5a909a850bc2",
    "research/minimal_core/r34/terminal_read.py": "a98d3a45974c503e73422b000c701b77ae1f207c",
    "research/minimal_core/r22/run_common.py": "35a6230a7609af6a41a752a23166ef67fa2016f9",
    "research/minimal_core/r35/monotone_read.py": "c54738ecbd8490dd2c77a9e8419da982fe65f20c",
    "research/minimal_core/r45/restart_service.py": "31f6cb977b2730a1392fe4340975ea18f4976ad6",
    "research/minimal_core/r3/typed_handoff_adapter.py": "2bb836f8c4970adc56c27d18b465452046af6093",
    "research/minimal_core/r23/memory_image.py": "558ea0c5707d87ec90b36b8e6944f6f909f1cfce",
}


def need(ok, why):
    if not ok:
        raise ValueError("r66r15:" + why)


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
    spec = importlib.util.spec_from_file_location("r66r15_fixed_" + name[:-3], path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def r10_at():
    return fixed(R10_SOURCE, R10_BLOB)


def parse_sites(root):
    sites = {}
    for name, oid in PARSE_SOURCES.items():
        path = root / name
        need(path.is_file() and not path.is_symlink()
             and path.resolve() == path and blob(path.read_bytes()) == oid,
             "parse_source:" + name)
        sites[str(path)] = name
    return sites


R13_SOURCE = "r66_r13_exact_json_parse.py"
R13_BLOB = "925db55ddc18d71f71c744cc90217e76b0a6f7ea"

def r13_at():
    return fixed(R13_SOURCE, R13_BLOB)

R14_SOURCE = "r66_r14_cost_conditioned_json_parse.py"
R14_BLOB = "5a22f4fcf0595bf19e5d7885abba4fc9e84ffe9d"

def r14_at():
    return fixed(R14_SOURCE, R14_BLOB)

"""R15 parent gate: exact R14 archive, historical raw oracle and headroom HOLD.

The current run never adopts the historical boot or runner identity. The
pinned R10 independent oracle receives those identities as explicit expected
arguments, and reconstructs the saved raw IPC/resource evidence. Only new
R15 audit/scope records are written; no historical result is promoted.

Required host globals: Path, os, D, MAIN, TREE, OBSERVED_MAIN,
OBSERVED_MAIN_TREE, MAIN_ADDITION, MAIN_ADDITION_BLOB, PARENT, PARENT_TREE,
R14_SOURCE, R14_BLOB, I_SOURCE, I_BLOB, FLAGS, need, h, raw, read, put,
boot, fixed, r10_at and r14_at. The workflow must first run the retained
R14 parent command at the detached R14 candidate, preserving the earlier
R10/R11/R12/R13 audit stages and their output names.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""

_R15_R14_TESTED = "b081c96dd572c4e3193270020a65bf89dc268fb1"
_R15_R14_PARENT = "47fea5d6dc5a08e47d02902857041c76578935b9"
_R15_R14_EVIDENCE = "3dc0c1ec43f3f22ed76ab520597038978e529743"
_R15_R14_EVIDENCE_TREE = "a51d06eefbfdaf8420f69448edda88b749f432f8"
_R15_R14_SUBTREE = "46f1ef3c18b69dd5820f4c83b7e90b70401876b1"
_R15_R14_REL = ("research/minimal_core/evidence/integration/"
                "central-core-native-r66-r14-cost-conditioned-json-parse-48974933953-1/")
_R15_R14_RECEIPT = "9158af9551b526d64d95a9ead6067d55060e9573"
_R15_R14_ZIP = "b0cb7dc3070ab9a83f1ed6f1a0a810545769a1b6f579d6bbb9095500fc6cdee0"
_R15_R14_SOURCE = "r66_r14_cost_conditioned_json_parse.py"
_R15_R14_BLOB = "5a22f4fcf0595bf19e5d7885abba4fc9e84ffe9d"
_R15_R14_BOOT = "8c67a70a-d972-45b0-9039-685123468c98"
_R15_R14_RUNNER = "GitHub Actions 1000449216"
_R15_R14_CPUS = {"normal": 145434127, "optimized": 145196882}
_R15_R14_WALLS = {"normal": 143529611473, "optimized": 143201277261}
_R15_R14_SELECTED = "capacity64_min4096"
_R15_R14_CONFIG = {"max_entries": 64, "min_input_bytes": 4096}
_R15_R14_MODES = ("normal", "optimized")
_R15_R14_ORDERS = ("observed", "reversed")
_R15_R14_SITES = {"research/minimal_core/r22/run_common.py": 99,
                  "research/minimal_core/r33_r3/bound_archive.py": 1176,
                  "research/minimal_core/r34/terminal_read.py": 126}
_R15_R14_HEADROOM = 135000000


def _r15_r14_selection(previous, repo, root, out, prior):
    """Recompute medians and the canonical choice without current-boot shims."""
    frozen_path = prior / "r66-r14-frozen.json"
    live_path = prior / "r66-r14-live-plan.json"
    frozen, live = read(frozen_path), read(live_path)
    need(frozen["selected"] == live["selected"] == live["provisional"]
         == _R15_R14_SELECTED
         and frozen["selected_config"] == live["selected_config"]
         == live["provisional_config"] == _R15_R14_CONFIG
         and frozen["status"] == "PROVISIONAL"
         and live["status"] == "ADMITTED_FOR_BOUNDED_LIVE_TRIAL"
         and live["frozen_sha256"] == h(frozen_path.read_bytes())
         and frozen["accepted_sites"] == live["accepted_sites"] == sorted(_R15_R14_SITES)
         and frozen["finite_executable_candidates"] == list(previous._R14_SELECTABLE)
         and live["budget"] == previous._r14_budget(_R15_R14_CONFIG)
         and live["canonical_scoped_live_reexecution_certified"]
         is live["independent_runner_certified"] is False,
         "R14_saved_admission")
    for document in (frozen, live):
        need(document["boot"] == _R15_R14_BOOT and document["runner"] == _R15_R14_RUNNER
             and document["parse_sources"] == previous.PARSE_SOURCES
             and document["capture_source"] == previous._r14_capture_source()
             and document["configuration_matrix"] == previous._r14_matrix()
             and document["resource_contract"] == previous._R14_RESOURCE_CONTRACT
             and document["rollback_performed"] is document["active_now"] is False
             and document["future_only"] is document["heldout_event_split_only"] is True
             and document["heldout_input_disjoint"] is document["full_live_workload_observed"] is False
             and all(document[key] == value for key, value in FLAGS.items()), "R14_plan_scope")
    reports, medians = {}, {}
    exact = {"train": 0, "heldout": 0}
    for phase, events in (("train", 700), ("heldout", 701)):
        policies = (previous._R14_POLICIES if phase == "train"
                    else previous._R14_CONTROLS + (_R15_R14_SELECTED,))
        for mode in _R15_R14_MODES:
            path = prior / ("r66-r14-" + phase + "-" + mode + ".json")
            report = read(path)
            receipt = frozen["training_receipts"] if phase == "train" else live["heldout_receipts"]
            need(receipt[mode] == h(path.read_bytes())
                 and report["mode"] == mode and report["phase"] == phase
                 and report["boot"] == _R15_R14_BOOT and report["runner"] == _R15_R14_RUNNER
                 and report["root"] == MAIN and report["tree"] == TREE
                 and report["parse_sources"] == previous.PARSE_SOURCES
                 and report["capture_source"] == previous._r14_capture_source()
                 and report["configuration_matrix"] == previous._r14_matrix()
                 and report["resource_contract"] == previous._R14_RESOURCE_CONTRACT
                 and report["measured_policies"] == list(policies)
                 and report["controls"] == list(previous._R14_CONTROLS)
                 and report["site_counts"] == _R15_R14_SITES
                 and report["selected_sites"] == report["observed_sites"]
                 == report["captured_sites"] == frozen["accepted_sites"]
                 and report["observed_events"] == report["candidate_observed_events"] == events
                 and report["heldout_events"] == 701
                 and report["frozen_plan_sha256"] == (None if phase == "train" else h(frozen_path.read_bytes()))
                 and report["heldout_event_split_only"] is True
                 and report["heldout_input_disjoint"] is report["active_now"]
                 is report["full_live_workload_observed"] is False
                 and all(report[key] == value for key, value in FLAGS.items()),
                 "R14_saved_report:" + phase + ":" + mode)
            trace = report["trace"]
            need(trace["actual_constructor_observation"] is True
                 and trace["full_live_workload_observed"] is trace["raw_inputs_persisted"] is False
                 and trace["captured_events"] == sum(_R15_R14_SITES.values()) == 1401
                 and trace["observed_sites"] == _R15_R14_SITES
                 and trace["unique_site_inputs"] == 120
                 and trace["skipped"] == trace["original_failures"] == {}, "R14_saved_trace_scope")
            need(set(report["observations"]) == set(_R15_R14_ORDERS), "R14_saved_orders")
            for order, observations in report["observations"].items():
                need(set(observations) == set(policies), "R14_saved_policy_domain")
                key = phase + ":" + mode + "-" + order
                medians[key] = {}
                for name, measured in observations.items():
                    config, trials = previous._r14_config(name), measured["trials"]
                    need(measured["configuration"] == config
                         and measured["selectable"] is (name in previous._R14_SELECTABLE)
                         and len(trials) == 5
                         and all(type(trial["cpu_ns"]) is int and trial["cpu_ns"] > 0
                                 and trial["exact_results"] == events and trial["timing_batches"] > 0
                                 for trial in trials), "R14_saved_trials")
                    median = sorted(trial["cpu_ns"] for trial in trials)[2]
                    need(measured["median_cpu_ns"] == median, "R14_median_rederived")
                    medians[key][name] = median
                    exact[phase] += sum(trial["exact_results"] for trial in trials)
                    if config is None:
                        need(all(trial["stats"] is None for trial in trials), "R14_original_control")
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
                             is stats["qualification_results_cached"] is False, "R14_saved_cache_semantics")
            reports[phase + ":" + mode] = report
    need(exact == dict(train=70000, heldout=42060), "R14_saved_exact_result_counts")
    normal, optimized = (reports["train:" + mode] for mode in _R15_R14_MODES)
    need(all(normal[key] == optimized[key] for key in
             ("training_pin", "site_counts", "selected_sites", "train_diagnostics"))
         and normal["trace"]["trace_sha256"] == optimized["trace"]["trace_sha256"],
         "R14_training_modes_bound")
    for mode in _R15_R14_MODES:
        train, held = reports["train:" + mode], reports["heldout:" + mode]
        need(train["training_pin"] == held["training_pin"]
             and train["trace"]["trace_sha256"] == held["trace"]["trace_sha256"]
             and held["train_diagnostics"] is None, "R14_heldout_event_binding")
    diagnostic = normal["train_diagnostics"]
    need(diagnostic["train_only"] is True and diagnostic["used_for_selection"]
         is diagnostic["raw_inputs_persisted"] is False
         and diagnostic["events"] == 700 and diagnostic["full_typed_unique"] == 101,
         "R14_diagnostic_scope")

    # Load the retained canonical v0.78 evaluator through its normal pinned
    # setup. No historical clock or runner identity is substituted.
    _, _, _, modules = previous.r14_setup(repo, root, out)
    cycle, types = modules[-2:]
    coordinates = tuple(mode + "-" + order for mode in _R15_R14_MODES for order in _R15_R14_ORDERS)
    protected = ("cpu_limit", "wall_limit", "exact_checks", "combined_cache_bytes",
                 "combined_cache_entries", "current_observation", "restoration_checks")
    names = coordinates + protected
    state = types.StructureState(0, tuple(sorted((name, 1.0) for name in names)), tuple(sorted(protected)))
    contexts = tuple(types.ObservationContext(
        coordinate, tuple(sorted((name, 0.0 if name in coordinates else 1.0) for name in names)),
        tuple(sorted((name, 1.0 if name == coordinate or name in protected else 0.0) for name in names)),
    ) for coordinate in coordinates)
    policy = types.SelfOrganizationPolicy(max_candidates=3, max_changed_coordinates=4,
        require_shadow_nonworsening=True, require_strict_shadow_improvement=True,
        require_reobservation_nonworsening=True)
    diagnosis = cycle.diagnose_structure(state, cycle.observe_structure(state, contexts[0]), contexts[0])
    ratios = {name: {coordinate: medians["train:" + coordinate][name]
                     / medians["train:" + coordinate]["original"] for coordinate in coordinates}
              for name in previous._R14_POLICIES if name != "original"}
    candidates, reasons = [], {}
    for name in previous._R14_SELECTABLE:
        if all(medians["train:" + coordinate][name] * 100
               <= medians["train:" + coordinate]["original"] * 95 for coordinate in coordinates):
            candidates.append(types.FiniteStructureCandidate(name, state.digest,
                tuple(sorted((coordinate, ratio - 1.0) for coordinate, ratio in ratios[name].items())),
                diagnosis.digest))
        else:
            reasons[name] = "NO_COMMON_FIVE_PERCENT_MARGIN"
    evaluated = cycle.evaluate_finite_candidates(state, tuple(candidates), contexts, policy)
    chosen = cycle.select_internal_candidate(evaluated)
    need(chosen is not None and chosen[1].candidate_id == _R15_R14_SELECTED
         and [candidate.candidate_id for candidate in candidates]
         == ["capacity64_min4096", "capacity128_min4096"]
         and frozen["ratios"] == {name: ratios[name] for name in previous._R14_SELECTABLE}
         and frozen["control_ratios"] == {name: ratios[name] for name in previous._R14_CONTROLS if name != "original"}
         and frozen["reasons"] == reasons
         and raw(frozen["source_state"]) == raw(state.to_dict())
         and raw(frozen["policy"]) == raw(policy.to_dict())
         and raw(frozen["diagnosis"]) == raw(diagnosis.to_dict())
         and raw(frozen["evaluated"]) == raw([dict(candidate=c.to_dict(), assessment=a.to_dict(), state=s.to_dict())
                                             for s, c, a in evaluated]), "R14_canonical_selection_rederived")
    comparisons, controls = {}, {}
    for coordinate in coordinates:
        row = medians["heldout:" + coordinate]
        comparisons[coordinate] = dict(original_cpu_ns=row["original"], candidate_cpu_ns=row[_R15_R14_SELECTED],
            retained_with_margin=row[_R15_R14_SELECTED] * 100 <= row["original"] * 95)
        controls[coordinate] = dict(original_cpu_ns=row["original"], capacity64_min256_cpu_ns=row["capacity64_min256"])
    need(live["comparisons"] == comparisons and live["control_comparisons"] == controls
         and all(row["retained_with_margin"] is True for row in comparisons.values()),
         "R14_heldout_admission_rederived")
    return dict(selected=_R15_R14_SELECTED, configuration=_R15_R14_CONFIG,
                frozen_sha256=h(frozen_path.read_bytes()), live_plan_sha256=h(live_path.read_bytes()),
                exact_results=exact, medians_cpu_ns=medians, ratios=ratios, comparisons=comparisons,
                accepted_sites=frozen["accepted_sites"], event_split_only=True, input_disjoint=False)


def _r15_r14_workers(previous, m, prior, selection, cycle_audit):
    rows = {}
    for mode in _R15_R14_MODES:
        cycle = read(prior / ("r65-cycle-" + mode + ".json"))
        need(cycle["boot"] == _R15_R14_BOOT and cycle["mode"] == mode
             and cycle["limits"] == dict(cpu_usec=180000000, wall_ns=240000000000)
             and cycle["poll_interval_ms"] == 20 and cycle["total_cpu_usec"] == _R15_R14_CPUS[mode]
             and cycle["elapsed_ns"] == _R15_R14_WALLS[mode]
             and cycle["exit_code"] == 0 and cycle["refusal"] is None and cycle["drained"] is True
             and cycle["kill_issued"] is False and not cycle["remaining_child_groups"]
             and _R15_R14_HEADROOM < cycle["total_cpu_usec"] <= 180000000
             and 0 < cycle["elapsed_ns"] <= 240000000000, "R14_hard_contract_pass_headroom_failure")
        for kind, sub in (("old", "crash"), ("fresh", "fresh")):
            directory = prior / "reexecution/replay" / sub
            path = directory / ("r66-r14-parse-" + mode + ".json")
            result = read(path)
            shared = read(directory / ("r66-r9-shared-" + mode + ".json"))
            restored = read(directory / ("r66-r10-restore-" + mode + ".json"))
            need(result["kind"] == kind and result["mode"] == mode
                 and result["boot"] == shared["boot"] == restored["boot"] == _R15_R14_BOOT
                 and result["pid"] == shared["pid"] == restored["pid"]
                 and result["root_head"] == MAIN and result["root_tree"] == TREE
                 and result["plan"] == selection["selected"]
                 and result["plan_sha256"] == selection["live_plan_sha256"]
                 and result["selected_config"] == _R15_R14_CONFIG
                 and result["selected_sites"] == selection["accepted_sites"]
                 and result["source_pins"] == previous.PARSE_SOURCES
                 and result["worker_exception"] == shared["worker_exception"] == restored["worker_exception"]
                 and result["audit_error"] is None
                 and result["current_read_checks_skipped"] is result["canonical_checks_skipped"]
                 is result["qualification_results_cached"] is False
                 and all(result[key] == value for key, value in FLAGS.items()), "R14_worker_identity")
            stats, sh, re = result["stats"], shared["stats"], restored["stats"]
            expected = (75197, 30537, 16, 44644) if kind == "old" else (75201, 30538, 16, 44647)
            need((stats["calls"], stats["hits"], stats["misses"], stats["bypasses"]) == expected
                 and stats["calls"] == stats["hits"] + stats["misses"] + stats["bypasses"]
                 and stats["entries"] == 16 and stats["original_rechecks"] == 241
                 and stats["peak_accounted_cache_bytes"] == 1019036
                 and stats["max_entries"] == 64 and stats["min_input_bytes"] == 4096
                 and stats["cross_site_hits"] == sum(row[2] for row in stats["source_pairs"])
                 and stats["checked_source_pairs"] == [row[:2] for row in stats["source_pairs"]]
                 and stats["exact_immutable_input"] is stats["fresh_mutable_output"]
                 is stats["type_distinct_keys"] is stats["default_json_only"] is True
                 and stats["external_pickle_loaded"] is stats["failed_parse_results_cached"]
                 is stats["source_input_recorded"] is False, "R14_actual_parse_reuse")
            need((result["parse_bytes"], result["parse_entries"], result["restore_bytes"],
                  result["restore_entries"], result["shared_bytes"], result["shared_entries"])
                 == (8388608, 64, m.RESTORE_CAP, m.RESTORE_ENTRIES, m.SHARED_CAP - 8388608, m.SHARED_ENTRIES - 64)
                 and result["combined_cache_bytes"] == m.TOTAL == 67108864
                 and result["combined_cache_entries"] == 512
                 and stats["peak_accounted_cache_bytes"] <= 8388608
                 and sh["peak_accounted_cache_bytes"] <= 50331648
                 and re["peak_accounted_cache_bytes"] <= 8388608
                 and stats["entries"] <= 64 and sh["entries"] <= 432 and re["entries"] <= 16
                 and sum(item["peak_accounted_cache_bytes"] for item in (stats, sh, re)) <= m.TOTAL
                 and sum(item["entries"] for item in (stats, sh, re)) <= 512, "R14_combined_resident_budget")
            rows[kind + "-" + mode] = dict(report_sha256=h(path.read_bytes()), stats=stats,
                shared_peak=sh["peak_accounted_cache_bytes"], restored_peak=re["peak_accounted_cache_bytes"])
    need(cycle_audit["parse_reports"] == rows, "R14_saved_parse_audit_rederived")
    return rows


def parent(repo, root, out, archive):
    previous, m = r14_at(), r10_at()
    r = m.r9_at()
    need(PARENT == _R15_R14_EVIDENCE and PARENT_TREE == _R15_R14_EVIDENCE_TREE
         and r.rev(repo, "HEAD^") == PARENT and r.rev(repo, PARENT + "^{tree}") == PARENT_TREE
         and r.rev(repo, PARENT + "^") == _R15_R14_TESTED
         and r.rev(repo, _R15_R14_TESTED + "^") == _R15_R14_PARENT
         and r.rev(repo, PARENT + ":" + _R15_R14_REL.rstrip("/")) == _R15_R14_SUBTREE,
         "R15_parent_lineage")
    need(R14_SOURCE == _R15_R14_SOURCE and R14_BLOB == _R15_R14_BLOB
         and previous.MAIN == MAIN and previous.TREE == TREE
         and previous.OBSERVED_MAIN == OBSERVED_MAIN
         and previous.OBSERVED_MAIN_TREE == OBSERVED_MAIN_TREE, "R14_pinned_loader_scope")
    for ref in ("HEAD", PARENT, _R15_R14_TESTED):
        need(r.rev(repo, ref + ":" + D + R14_SOURCE) == R14_BLOB, "R14_retained_source:" + ref)
    need(boot() != _R15_R14_BOOT and os.environ["RUNNER_NAME"] != _R15_R14_RUNNER,
         "R15_distinct_observer_identity")
    r.candidate_check(root)
    r.fixture_check(root, out / "reexecution")
    previous.parse_sites(root)
    arc = r.load(root / D / r.R62, r.R62_BLOB, "r66r15_R14_archive")
    receipt = arc.archive(repo, archive, _R15_R14_REL, PARENT, _R15_R14_RECEIPT, _R15_R14_ZIP, 755)
    prior = repo / _R15_R14_REL
    expected_paths = {_R15_R14_REL + name for name in receipt["files"]} | {_R15_R14_REL + "receipt.json"}
    changes = r.git(repo, "diff", "--no-renames", "--name-status", _R15_R14_TESTED, PARENT).decode().splitlines()
    need(len(changes) == 756 and all(row.startswith("A\t") for row in changes)
         and {row[2:] for row in changes} == expected_paths, "R14_evidence_only_append")
    need(receipt["status"] == "R66_R14_HOLD" and receipt["tested_head"] == _R15_R14_TESTED
         and receipt["run_id"] == "48974933953" and receipt["attempt"] == "1"
         and receipt["runner"] == _R15_R14_RUNNER and receipt["fixed_execution_root"] == MAIN
         and receipt["observed_main_at_publication"] == OBSERVED_MAIN
         and receipt["observed_main_lease_matches"] is True
         and receipt["current_base_matches"] is receipt["current_main_certified"]
         is receipt["canonical_scoped_live_reexecution_certified"]
         is receipt["canonical_scoped_qualification_observed"] is receipt["independent_runner_certified"] is False
         and all(receipt[key] == value for key, value in FLAGS.items()), "R14_HOLD_receipt_scope")
    need("r66-r14-result.json" not in receipt["files"] and not (prior / "r66-r14-result.json").exists()
         and "r66-r14-cycle-audit.json" in receipt["files"], "R14_result_absent_cycle_audit_present")
    selection = _r15_r14_selection(previous, repo, root, out, prior)
    cycle_path = prior / "r66-r14-cycle-audit.json"
    cycle_audit = read(cycle_path)
    need(cycle_audit["cpus_usec"] == _R15_R14_CPUS
         and cycle_audit["headroom_target_usec"] == _R15_R14_HEADROOM
         and cycle_audit["headroom_observed"] is False
         and cycle_audit["native_oracle_completed"] is cycle_audit["exact_R10_semantic_projection"]
         is cycle_audit["exact_R10_restore_observations"] is True
         and all(cycle_audit[key] == value for key, value in FLAGS.items()), "R14_additional_headroom_HOLD")

    # audit() takes expected historical identity explicitly. It reads the
    # original saved journals and cgroup samples, including negative fixtures.
    # Calling finish() here or replacing boot() would conflate two executions.
    oracle = fixed(I_SOURCE, I_BLOB)
    historical = oracle.audit(m, r, root, prior, _R15_R14_BOOT, _R15_R14_RUNNER)
    need(raw(historical) == raw(cycle_audit["raw_oracle"]), "R14_full_raw_oracle_reconstructed")
    baseline_path = prior / "r66-r10-independent-prior-audit.json"
    baseline = read(baseline_path)
    need(baseline_path.read_bytes() == (out / "r66-r10-independent-prior-audit.json").read_bytes()
         and baseline["exact_git_bytes"] is baseline["independent_raw_reconstruction"] is True,
         "R10_historical_baseline_revalidated")
    old = baseline["prior"]
    need(historical["oracle"]["raw"]["projection"] == old["oracle"]["raw"]["projection"]
         and historical["oracle"]["history"] == old["oracle"]["history"]
         and historical["restored"] == old["restored"], "R14_full_semantic_projection")
    fresh_fields = ("old_request_sha256", "fresh_request_sha256", "old_intent_sha256",
                    "new_intent_sha256", "new_completion_sha256", "old_read_sha256",
                    "new_read_sha256", "raw_wire_sha256")
    for mode in _R15_R14_MODES:
        need(all(historical["fresh_raw"][mode][key] != old["fresh_raw"][mode][key]
                 for key in fresh_fields), "R14_distinct_saved_wire:" + mode)
    rows = _r15_r14_workers(previous, m, prior, selection, cycle_audit)

    legacy_scope_path = prior / "r66-r14-oracle-scope.json"
    legacy_scope = read(legacy_scope_path)
    need(legacy_scope["fixed_execution_root"] == MAIN and legacy_scope["fixed_execution_tree"] == TREE
         and legacy_scope["observed_main"] == OBSERVED_MAIN
         and legacy_scope["observed_main_tree"] == OBSERVED_MAIN_TREE
         and legacy_scope["legacy_bytes_unchanged"] is True
         and legacy_scope["current_base_matches"] is legacy_scope["current_main_certified"]
         is legacy_scope["canonical_scoped_live_reexecution_certified"]
         is legacy_scope["canonical_scoped_qualification_observed"] is False,
         "R14_legacy_oracle_scope")
    need(set(legacy_scope["legacy_verifier_outputs"]) == {"r66-result.json", "r66-r10-result.json"},
         "R14_legacy_oracle_domain")
    for name, entry in legacy_scope["legacy_verifier_outputs"].items():
        path = prior / name
        need(entry["sha256"] == h(path.read_bytes()) and entry["status"] == read(path)["status"]
             and entry["fixed_execution_root"] == MAIN and entry["fixed_execution_tree"] == TREE
             and entry["legacy_certification_labels_apply_to_fixed_root_only"] is True,
             "R14_legacy_result_binding:" + name)

    retained_path, current_path = prior / "r66-r14-parent-audit.json", out / "r66-r14-parent-audit.json"
    retained, current = read(retained_path), read(current_path)
    changing_identity = {"current_boot", "current_runner", "prior_audit_sha256"}
    need({key: value for key, value in retained.items() if key not in changing_identity}
         == {key: value for key, value in current.items() if key not in changing_identity}
         and retained["current_boot"] == _R15_R14_BOOT and retained["current_runner"] == _R15_R14_RUNNER
         and current["current_boot"] == boot() and current["current_runner"] == os.environ["RUNNER_NAME"]
         and retained["prior_audit_sha256"] == h((prior / "r66-r13-parent-audit.json").read_bytes())
         and current["prior_audit_sha256"] == h((out / "r66-r13-parent-audit.json").read_bytes())
         and current["exact_git_bytes"] is current["canonical_empty_selection_rederived"]
         is current["prior_R13_remains_failed"] is True
         and current["prior_R13_outcome"] == "NO_CHANGE"
         and current["prior_R13_provisional_candidate"] is None
         and current["rollback_performed"] is False
         and current["prior_R10_independent_failure_preserved"]
         is current["prior_R12_native_failure_preserved"] is True,
         "R14_prior_obstruction_chain_revalidated")
    scope_path = prior / "r66-r14-main-change-scope.json"
    scope = read(scope_path)
    need(scope_path.read_bytes() == (out / "r66-r14-main-change-scope.json").read_bytes()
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
         "R15_fixed_root_observed_main_separation")

    raw_path = out / "r66-r15-r14-raw-oracle.json"
    put(raw_path, dict(historical_boot=_R15_R14_BOOT, historical_runner=_R15_R14_RUNNER,
        explicit_expected_identity=True, historical_raw_oracle_reconstructed=True,
        current_live_reexecution=False, current_main_certified=False,
        independent_runner_certified=False, historical=historical, **FLAGS))
    new_scope_path = out / "r66-r15-main-change-scope.json"
    put(new_scope_path, dict(scope, retained_R14_change_scope_sha256=h(scope_path.read_bytes()), revalidated_for_R15=True))
    put(out / "r66-r15-parent-audit.json", dict(
        archive_members=755, archive_sha256=_R15_R14_ZIP, receipt_blob=_R15_R14_RECEIPT,
        evidence_commit=PARENT, evidence_tree=PARENT_TREE, evidence_subtree=_R15_R14_SUBTREE,
        tested_R14_head=_R15_R14_TESTED, retained_R14_source_blob=R14_BLOB,
        exact_git_bytes=True, historical_boot=_R15_R14_BOOT, historical_runner=_R15_R14_RUNNER,
        current_boot=boot(), current_runner=os.environ["RUNNER_NAME"],
        prior_R14_HOLD_retained=True, prior_R14_result_absent=True,
        prior_R14_cycle_audit_present=True, prior_R14_both_native_cycles_completed=True,
        prior_R14_full_original_native_oracle_reconstructed=True,
        prior_R14_hard_resource_contract_pass=True, prior_R14_headroom_observed=False,
        prior_R14_headroom_target_usec=_R15_R14_HEADROOM, prior_R14_whole_cycle_cpu_usec=_R15_R14_CPUS,
        prior_R14_whole_cycle_wall_ns=_R15_R14_WALLS,
        prior_R14_headroom_excess_usec={mode: cpu - _R15_R14_HEADROOM for mode, cpu in _R15_R14_CPUS.items()},
        prior_R14_selection=selection, canonical_selection_rederived=True,
        heldout_admission_rederived=True, rollback_performed=False,
        prior_R14_parse_reports=rows, combined_cache_bytes=67108864, combined_cache_entries=512,
        raw_oracle_audit_sha256=h(raw_path.read_bytes()), cycle_audit_sha256=h(cycle_path.read_bytes()),
        legacy_oracle_scope_sha256=h(legacy_scope_path.read_bytes()),
        prior_audit_sha256=h(current_path.read_bytes()), historical_prior_audit_sha256=h(retained_path.read_bytes()),
        main_change_scope_sha256=h(new_scope_path.read_bytes()),
        prior_R13_NO_CHANGE_retained=True, prior_R12_native_failure_preserved=True,
        prior_R10_independent_failure_preserved=True, new_candidate_selected=None,
        saved_timings_recomputed=False, saved_raw_wire_and_resource_records_recomputed=True,
        heldout_event_split_only=True, heldout_input_disjoint=False,
        constructor_shadow_is_not_native_qualification=True, fixed_execution_root=MAIN, fixed_execution_tree=TREE,
        observed_main=OBSERVED_MAIN, observed_main_tree=OBSERVED_MAIN_TREE,
        current_base_matches=False, current_main_certified=False, formal_compatibility_bridge_certified=False,
        canonical_scoped_live_reexecution_certified=False, canonical_scoped_qualification_observed=False,
        independent_runner_certified=False, current_live_reexecution=False, **FLAGS))

"""R15 pure JSON parse reuse for explicitly pinned caller sites.

Only successful default json.loads results are retained, under complete
immutable input equality. Mutable outputs are reconstructed privately on
every hit. No file, checkpoint, qualification, or permission is cached.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import io
import json
import os
import pickle
import sys
import threading
from collections import OrderedDict

_STDLIB_LOADS = json.loads
_PICKLE_LOADS = pickle.loads
_PICKLER = pickle.Pickler
_CAP = 8 * 1024 * 1024
# R15 expands only the finite per-cache slot domain; the live total remains 512.
_ENTRY_OPTIONS = (16, 32, 64, 128)
_SCANNER_FIELDS = ("object_hook", "object_pairs_hook", "parse_int",
                   "parse_float", "parse_constant", "strict")


def _parse_need(ok, why):
    if not ok:
        raise ValueError("r66r15_parse:" + why)


class _JsonResultPickler(_PICKLER):
    # Exact builtin containers/scalars take the C path. Reject custom objects
    # before any user reducer is invoked. Only an internal result is pickled.
    def reducer_override(self, obj):
        raise TypeError("r66r15_parse:non_builtin_result:" + type(obj).__name__)


def _result_payload(value):
    stream = io.BytesIO()
    writer = _JsonResultPickler(stream, protocol=4)
    # Preserve the original decoder's internal alias structure, including
    # repeated object-key strings. R10 audits pickle bytes of restored images.
    writer.dump(value)
    return stream.getvalue()


def _site_counts():
    return dict(calls=0, hits=0, misses=0, bypasses=0, failures=0,
                original_rechecks=0, cross_site_hits=0)


def _parse_function_stamp(function):
    code = getattr(function, "__code__", None)
    defaults = getattr(function, "__defaults__", None)
    keywords = getattr(function, "__kwdefaults__", None)
    if code is None:
        return None
    if keywords is None:
        items = None
    elif (type(keywords) is dict and len(keywords) <= 16
          and all(type(key) is str and len(key) <= 128 for key in keywords)):
        items = tuple(keywords.items())
    else:
        return None
    return code, defaults, items


def _parse_function_unchanged(function, stamp):
    if stamp is None:
        return False
    code, defaults, items = stamp
    if function.__code__ is not code or function.__defaults__ is not defaults:
        return False
    keywords = function.__kwdefaults__
    if items is None:
        return keywords is None
    return (type(keywords) is dict and len(keywords) == len(items)
            and all(key in keywords and keywords[key] is value for key, value in items))


class PureJsonParseMemo:
    def __init__(self, original_loads, *, sites, cap_bytes=_CAP,
                 max_entries=32, min_input_bytes=256, recheck_every=128):
        _parse_need(original_loads is _STDLIB_LOADS, "original_loads")
        _parse_need(cap_bytes == _CAP and max_entries in _ENTRY_OPTIONS, "budget")
        _parse_need(type(min_input_bytes) is int and 0 <= min_input_bytes <= _CAP,
                    "minimum_input")
        _parse_need(recheck_every == 128, "recheck_interval")
        sites = tuple(sites)
        _parse_need(0 < len(sites) <= 16 and len(set(sites)) == len(sites)
                    and all(type(s) is str and s and len(s.encode("utf-8")) <= 1024
                            for s in sites), "site_domain")
        self.original = original_loads
        self.expected_dispatch = original_loads
        self.sites = frozenset(sites)
        self.by_site = {s: _site_counts() for s in sorted(sites)}
        self.cap_bytes = cap_bytes
        self.max_entries = max_entries
        self.minimum = min_input_bytes
        self.recheck_every = recheck_every
        self.owner = (os.getpid(), threading.get_ident())
        self.decoder = json._default_decoder
        self.decoder_type = json.JSONDecoder
        self.decoder_state = dict(vars(self.decoder))
        self.decoder_keys = frozenset(self.decoder_state)
        self.scanner = getattr(self.decoder, "scan_once", None)
        self.scanner_state = {n: getattr(self.scanner, n, object()) for n in _SCANNER_FIELDS}
        self.decode_method = self.decoder_type.decode
        self.raw_decode_method = self.decoder_type.raw_decode
        self.detect_encoding = json.detect_encoding
        # Four bounded snapshots cover in-place function changes after this
        # memo is constructed. This is not a claim to guard arbitrary globals.
        self.function_stamps = tuple((function, _parse_function_stamp(function))
                                     for function in (self.original, self.decode_method,
                                                      self.raw_decode_method, self.detect_encoding))
        self.json_error = json.JSONDecodeError
        self.constants = json.decoder._CONSTANTS
        self.constant_values = dict(self.constants)
        self.int_limit = sys.get_int_max_str_digits()
        self.recursion_limit = sys.getrecursionlimit()
        self.primitive_parse_int = int
        self.primitive_parse_float = float
        self.cache = OrderedDict()
        # Include bounded metadata and possible source-pair observations.
        self.metadata_bytes = (4096 + 1024 * len(sites) + 512 * len(sites) ** 2
                               + sum(sys.getsizeof(site) for site in sites)
                               + 512 * len(self.function_stamps)
                               + sum(sys.getsizeof(key) + 64
                                     for _, stamp in self.function_stamps if stamp is not None
                                     for key, _ in (stamp[2] or ())))
        self.bytes = self.metadata_bytes
        self.peak = self.bytes
        self.calls = self.hits = self.misses = self.bypasses = 0
        self.failures = self.evictions = self.rechecks = self.invalidations = 0
        self.guard_bypasses = self.unsupported_bypasses = 0
        self.small_or_large_bypasses = self.uncacheable_results = 0
        self.unknown_site_calls = self.cross_hits = 0
        self.checked_pairs = set()
        self.source_pairs = {}
        d = self.decoder
        constant_parser = getattr(d, "parse_constant", None)
        # A preexisting custom decoder is not adopted as a trusted baseline.
        self.default_contract = (
            type(d) is self.decoder_type
            and self.decoder_type is json.decoder.JSONDecoder
            and d.object_hook is None and d.object_pairs_hook is None
            and d.parse_int is int and d.parse_float is float and d.strict is True
            and getattr(constant_parser, "__self__", None) is self.constants
            and getattr(constant_parser, "__name__", None) == "__getitem__"
            and set(self.constants) == {"NaN", "Infinity", "-Infinity"}
            and all(type(v) is float for v in self.constants.values())
            and type(d.scan_once).__module__ == "_json"
            and type(d.scan_once).__name__ == "Scanner"
            and all(self.scanner_state[n] is getattr(d, n) for n in _SCANNER_FIELDS)
            and "decode" not in self.decoder_state
            and "raw_decode" not in self.decoder_state
            and type(d.memo) is dict and not d.memo
            and all(stamp is not None for _, stamp in self.function_stamps)
        )

    def bind_dispatch(self, dispatch):
        _parse_need(callable(dispatch) and self.calls == 0, "dispatch_binding")
        self.expected_dispatch = dispatch

    def active(self):
        if (not self.default_contract
                or (os.getpid(), threading.get_ident()) != self.owner
                or threading.active_count() != 1
                or json.loads is not self.expected_dispatch
                or json._default_decoder is not self.decoder
                or json.JSONDecoder is not self.decoder_type
                or json.decoder.JSONDecoder is not self.decoder_type
                or self.decoder_type.decode is not self.decode_method
                or self.decoder_type.raw_decode is not self.raw_decode_method
                or json.detect_encoding is not self.detect_encoding
                or json.JSONDecodeError is not self.json_error
                or json.decoder.JSONDecodeError is not self.json_error
                or pickle.loads is not _PICKLE_LOADS
                or pickle.Pickler is not _PICKLER
                or sys.get_int_max_str_digits() != self.int_limit
                or sys.getrecursionlimit() != self.recursion_limit
                or json.decoder._CONSTANTS is not self.constants
                or not all(_parse_function_unchanged(function, stamp)
                           for function, stamp in self.function_stamps)):
            return False
        state = vars(self.decoder)
        return (state.keys() == self.decoder_keys
                and all(state[k] is v for k, v in self.decoder_state.items())
                and all(getattr(self.scanner, n, None) is v
                        for n, v in self.scanner_state.items())
                and not self.decoder.memo
                and self.constants.keys() == self.constant_values.keys()
                and all(self.constants[k] is v for k, v in self.constant_values.items()))

    def _original(self, site_row, value):
        try:
            return self.original(value)
        except BaseException:
            self.failures += 1
            if site_row is not None:
                site_row["failures"] += 1
            raise

    def _bypass(self, row, value):
        self.bypasses += 1
        if row is not None:
            row["bypasses"] += 1
        return self._original(row, value)

    def _remove(self, key):
        entry = self.cache.pop(key, None)
        if entry is not None:
            self.bytes -= entry[1]
            self.invalidations += 1

    def parse(self, site, value):
        self.calls += 1
        if type(site) is not str or site not in self.sites:
            self.unknown_site_calls += 1
            return self._bypass(None, value)
        row = self.by_site[site]
        row["calls"] += 1
        if type(value) not in (bytes, str):
            self.unsupported_bypasses += 1
            return self._bypass(row, value)
        if len(value) < self.minimum or len(value) > self.cap_bytes:
            self.small_or_large_bypasses += 1
            return self._bypass(row, value)
        if not self.active():
            self.guard_bypasses += 1
            return self._bypass(row, value)
        # Full equality of the actual immutable input; the type tag prevents
        # bytes and str representations from being identified.
        key = (0 if type(value) is bytes else 1, value)
        entry = self.cache.get(key)
        if entry is not None:
            self.hits += 1
            row["hits"] += 1
            self.cache.move_to_end(key)
            payload, cost, origin = entry
            cross = origin != site
            pair = (origin, site)
            if cross:
                self.cross_hits += 1
                row["cross_site_hits"] += 1
                self.source_pairs[pair] = self.source_pairs.get(pair, 0) + 1
            recheck = (self.hits == 1 or self.hits % self.recheck_every == 0
                       or (cross and pair not in self.checked_pairs))
            if recheck:
                try:
                    expected = self._original(row, value)
                    _parse_need(_result_payload(expected) == payload, "original_parse_mismatch")
                except BaseException:
                    self._remove(key)
                    raise
                self.rechecks += 1
                row["original_rechecks"] += 1
                if cross:
                    self.checked_pairs.add(pair)
            return _PICKLE_LOADS(payload)
        self.misses += 1
        row["misses"] += 1
        result = self._original(row, value)
        # The raw input is immutable. A default parse returns only builtin
        # JSON values; the strict pickler additionally refuses custom reducers.
        try:
            payload = _result_payload(result)
        except (TypeError, ValueError, pickle.PicklingError, RecursionError, OverflowError):
            self.uncacheable_results += 1
            return result
        cost = sys.getsizeof(value) + sys.getsizeof(payload) + sys.getsizeof(site) + 256
        if cost <= self.cap_bytes - self.metadata_bytes:
            while self.cache and (len(self.cache) >= self.max_entries
                                  or self.bytes + cost > self.cap_bytes):
                _, (_, old_cost, _) = self.cache.popitem(last=False)
                self.bytes -= old_cost
                self.evictions += 1
            self.cache[key] = (payload, cost, site)
            self.bytes += cost
            self.peak = max(self.peak, self.bytes)
        else:
            self.uncacheable_results += 1
        return result

    def report(self):
        _parse_need(self.calls == self.hits + self.misses + self.bypasses, "call_accounting")
        _parse_need(self.bytes == self.metadata_bytes + sum(v[1] for v in self.cache.values())
                    and self.bytes <= self.peak <= self.cap_bytes
                    and len(self.cache) <= self.max_entries, "cache_accounting")
        return dict(
            calls=self.calls, hits=self.hits, misses=self.misses, bypasses=self.bypasses,
            failures=self.failures, evictions=self.evictions, original_rechecks=self.rechecks,
            invalidations=self.invalidations, guard_bypasses=self.guard_bypasses,
            unsupported_bypasses=self.unsupported_bypasses,
            small_or_large_bypasses=self.small_or_large_bypasses,
            uncacheable_results=self.uncacheable_results,
            unknown_site_calls=self.unknown_site_calls, cross_site_hits=self.cross_hits,
            source_pairs=[[a, b, n] for (a, b), n in sorted(self.source_pairs.items())],
            checked_source_pairs=[list(p) for p in sorted(self.checked_pairs)],
            by_site={s: dict(v) for s, v in self.by_site.items()},
            entries=len(self.cache), max_entries=self.max_entries,
            accounted_cache_bytes=self.bytes, peak_accounted_cache_bytes=self.peak,
            metadata_reserved_bytes=self.metadata_bytes, cap_bytes=self.cap_bytes,
            resident_cache_only=True, transient_allocations_included=False,
            min_input_bytes=self.minimum, exact_immutable_input=True,
            type_distinct_keys=True, fresh_mutable_output=True,
            default_json_only=True, external_pickle_loaded=False,
            failed_parse_results_cached=False, source_input_recorded=False,
            qualification_results_cached=False,
        )

    def clear(self):
        self.cache.clear()
        self.bytes = self.metadata_bytes

def _retained_parse_memo_selftest():
    """Adversarial default-parser and return-isolation checks; no I/O.

    Run before installing a live dispatcher. Temporary stdlib decoder and
    process-limit changes are restored even when a check fails.
    """
    _parse_need(json.loads is _STDLIB_LOADS, "selftest_before_dispatch")
    original_decoder = json._default_decoder
    original_int_limit = sys.get_int_max_str_digits()
    original_recursion_limit = sys.getrecursionlimit()
    constants = json.decoder._CONSTANTS
    original_nan = constants["NaN"]
    # Preserve the function objects and the contents of mutable keyword
    # defaults, not just their identities, across adversarial checks.
    function_state = [
        (fn, fn.__code__, fn.__defaults__, fn.__kwdefaults__,
         dict(fn.__kwdefaults__) if fn.__kwdefaults__ is not None else None)
        for fn in (_STDLIB_LOADS, json.JSONDecoder.decode)
    ]
    sites = ("fixture/A", "fixture/B")

    def make():
        return PureJsonParseMemo(_STDLIB_LOADS, sites=sites,
                                 max_entries=32, min_input_bytes=0)

    def captured(fn, value):
        try:
            return ("ok", _result_payload(fn(value)))
        except (ValueError, TypeError, UnicodeError, RecursionError,
                OverflowError) as exc:
            return ("error", type(exc).__name__, str(exc))

    valid = (
        b'{"a":true,"b":1,"c":1.0,"d":-0.0,"e":null}',
        b'{"duplicate":1,"between":2,"duplicate":3}',
        '[NaN,Infinity,-Infinity,1e400,-1e400,-0.0]',
        '"\\ud800"',
        '{"unicode":"日本語😀","escape":"\\u0000"}',
        b'\xef\xbb\xbf{"bom":1}',
        '{"utf16":"値"}'.encode("utf-16"),
        '{"utf32":"値"}'.encode("utf-32"),
        '[[],{},[{},[]],{"x":[1,2,{"y":3}]}]',
        '1234567890123456789012345678901234567890',
        '"immutable_scalar"',
        ' true \n',
    )
    invalid = (
        b'{', b'{"a":1,}', b'[1] trailing', b'"\x01"',
        b'\xff', '\ufeff{}', b'{"n":01}', b'{"n":+1}',
        b'\xff\xfe{', [], memoryview(b'{}'), None,
    )
    try:
        memo = make()
        _parse_need(memo.default_contract and memo.active(), "default_guard_active")
        for value in valid:
            expected = captured(_STDLIB_LOADS, value)
            _parse_need(expected[0] == "ok", "valid_fixture")
            for site in sites:
                _parse_need(captured(lambda raw: memo.parse(site, raw), value)
                            == expected, "default_value_bits_order_or_refusal")
        for value in invalid:
            expected = captured(_STDLIB_LOADS, value)
            _parse_need(expected[0] == "error", "invalid_fixture")
            before = len(memo.cache)
            for _ in range(2):
                _parse_need(captured(lambda raw: memo.parse(sites[0], raw), value)
                            == expected and len(memo.cache) == before,
                            "failure_not_cached")
        measured = memo.report()
        _parse_need(measured["cross_site_hits"] > 0
                    and measured["checked_source_pairs"] == [[sites[0], sites[1]]],
                    "cross_site_original_recheck")

        raw = b'{"root":[{"x":[1,2,3]}],"other":{"v":true}}'
        isolated = make()
        first = isolated.parse(sites[0], raw)
        second = isolated.parse(sites[0], raw)
        _parse_need(first is not second and first["root"] is not second["root"]
                    and first["root"][0] is not second["root"][0]
                    and first["root"][0]["x"] is not second["root"][0]["x"],
                    "fresh_nested_containers")
        first["root"][0]["x"].append(99)
        second["other"].clear()
        _parse_need(_result_payload(isolated.parse(sites[0], raw))
                    == _result_payload(_STDLIB_LOADS(raw)), "return_mutation_isolated")

        # Default JSON scanners share repeated dictionary-key strings inside
        # a result graph. Preserve that topology for original consumers that
        # serialize the parsed value again with protocol 5 (R10 restoration).
        alias_raw = (b'[{"repeated_long_key":1},{"repeated_long_key":2},'
                     b'{"nested":{"repeated_long_key":3}}]')
        aliased = make()
        alias_original = _STDLIB_LOADS(alias_raw)
        aliased.parse(sites[0], alias_raw)
        alias_hit = aliased.parse(sites[0], alias_raw)
        _parse_need(next(iter(alias_original[0])) is next(iter(alias_original[1]))
                    and next(iter(alias_hit[0])) is next(iter(alias_hit[1]))
                    and pickle.dumps(alias_original, protocol=5)
                    == pickle.dumps(alias_hit, protocol=5),
                    "internal_key_alias_and_R10_pickle_preserved")

        tagged = make()
        tagged.parse(sites[0], b'{"v":1}')
        tagged.parse(sites[0], '{"v":1}')
        _parse_need(tagged.misses == 2 and len(tagged.cache) == 2,
                    "bytes_str_not_identified")
        mutable = bytearray(b'{"v":1}')
        bypass = make()
        _parse_need(bypass.parse(sites[0], mutable) == {"v": 1}, "bytearray_first")
        mutable[-2] = ord("2")
        _parse_need(bypass.parse(sites[0], mutable) == {"v": 2}
                    and not bypass.cache and bypass.unsupported_bypasses == 2,
                    "mutable_input_bypassed")

        changed_limit = make()
        changed_limit.parse(sites[0], raw)
        sys.set_int_max_str_digits(640 if original_int_limit != 640 else 641)
        _parse_need(not changed_limit.active()
                    and captured(lambda value: changed_limit.parse(sites[0], value), raw)
                    == captured(_STDLIB_LOADS, raw), "integer_limit_bypass")
        digits = "1" * (sys.get_int_max_str_digits() + 1)
        _parse_need(captured(lambda value: changed_limit.parse(sites[0], value), digits)
                    == captured(_STDLIB_LOADS, digits), "integer_limit_refusal")
        sys.set_int_max_str_digits(original_int_limit)

        changed_depth = make()
        changed_depth.parse(sites[0], raw)
        sys.setrecursionlimit(original_recursion_limit + 1)
        _parse_need(not changed_depth.active()
                    and captured(lambda value: changed_depth.parse(sites[0], value), raw)
                    == captured(_STDLIB_LOADS, raw), "recursion_limit_bypass")
        sys.setrecursionlimit(original_recursion_limit)

        changed_constant = make()
        changed_constant.parse(sites[0], '[NaN]')
        constants["NaN"] = 0.0
        _parse_need(not changed_constant.active()
                    and changed_constant.parse(sites[0], '[NaN]') == [0.0],
                    "constant_mutation_bypass")
        constants["NaN"] = original_nan

        changed_code = make()
        changed_code.parse(sites[0], raw)
        decode_function = json.JSONDecoder.decode
        original_code = decode_function.__code__
        def altered_decode(self, value, _w=None):
            return {"changed_function_code": True}
        try:
            decode_function.__code__ = altered_decode.__code__
            _parse_need(not changed_code.active()
                        and changed_code.parse(sites[0], raw)
                        == _STDLIB_LOADS(raw) == {"changed_function_code": True}
                        and changed_code.hits == 0 and changed_code.guard_bypasses == 1,
                        "function_code_mutation_bypass")
        finally:
            decode_function.__code__ = original_code

        changed_defaults = make()
        changed_defaults.parse(sites[0], raw)
        original_defaults = decode_function.__defaults__
        def altered_whitespace(value, offset=0):
            raise ValueError("selftest_changed_decode_default")
        try:
            decode_function.__defaults__ = (altered_whitespace,)
            expected = captured(_STDLIB_LOADS, raw)
            _parse_need(not changed_defaults.active() and expected[0] == "error"
                        and captured(lambda value: changed_defaults.parse(sites[0], value), raw)
                        == expected and changed_defaults.hits == 0
                        and changed_defaults.guard_bypasses == 1,
                        "function_defaults_mutation_bypass")
        finally:
            decode_function.__defaults__ = original_defaults

        changed_kwdefaults = make()
        changed_kwdefaults.parse(sites[0], raw)
        keyword_defaults = _STDLIB_LOADS.__kwdefaults__
        original_hook = keyword_defaults["object_hook"]
        def altered_keyword_hook(value):
            return dict(value, changed_keyword_default=True)
        try:
            # In-place mutation retains the keyword-default dict identity.
            keyword_defaults["object_hook"] = altered_keyword_hook
            _parse_need(not changed_kwdefaults.active()
                        and captured(lambda value: changed_kwdefaults.parse(sites[0], value), raw)
                        == captured(_STDLIB_LOADS, raw)
                        and changed_kwdefaults.hits == 0
                        and changed_kwdefaults.guard_bypasses == 1,
                        "function_kwdefaults_mutation_bypass")
        finally:
            keyword_defaults["object_hook"] = original_hook

        # C scanners retain their construction-time callbacks even if the
        # public decoder attributes are later reset to apparent defaults.
        callback_count = [0]
        def hidden_hook(value):
            callback_count[0] += 1
            return dict(value, callback_count=callback_count[0])
        decoder = json.JSONDecoder(object_hook=hidden_hook)
        decoder.object_hook = None
        json._default_decoder = decoder
        hidden = make()
        _parse_need(not hidden.default_contract and not hidden.active(),
                    "hidden_scanner_hook_rejected")
        _parse_need(hidden.parse(sites[0], '{"v":1}') == {"v": 1, "callback_count": 1}
                    and hidden.parse(sites[0], '{"v":1}') == {"v": 1, "callback_count": 2}
                    and not hidden.cache and hidden.hits == 0 and callback_count[0] == 2,
                    "hidden_hook_original_behavior")
        json._default_decoder = original_decoder

        callback_count[0] = 0
        def hidden_integer(value):
            callback_count[0] += 1
            return int(value) + callback_count[0]
        decoder = json.JSONDecoder(parse_int=hidden_integer)
        decoder.parse_int = int
        json._default_decoder = decoder
        hidden_int = make()
        _parse_need(not hidden_int.default_contract and not hidden_int.active(),
                    "hidden_scanner_integer_rejected")
        _parse_need(hidden_int.parse(sites[0], '{"v":1}') == {"v": 2}
                    and hidden_int.parse(sites[0], '{"v":1}') == {"v": 3}
                    and not hidden_int.cache and hidden_int.hits == 0
                    and callback_count[0] == 2, "hidden_integer_original_behavior")
        json._default_decoder = original_decoder

        reducer_calls = []
        class CustomResult:
            def __reduce__(self):
                reducer_calls.append(True)
                raise RuntimeError("must_not_call_user_reducer")
        class DictSubclass(dict):
            def __reduce__(self):
                reducer_calls.append(True)
                raise RuntimeError("must_not_call_user_reducer")
        for value in (CustomResult(), DictSubclass(a=1)):
            try:
                _result_payload(value)
            except TypeError:
                pass
            else:
                raise ValueError("r66r15_parse:selftest_custom_result_pickled")
        _parse_need(not reducer_calls, "custom_reducer_not_called")
        _parse_need(make().active(), "default_guard_restored")
        return dict(default_value_fixtures=len(valid), exact_refusal_fixtures=len(invalid),
                    default_value_order_float_bits=True, fresh_nested_containers=True,
                    returned_mutation_isolated=True, mutable_input_bypassed=True,
                    nested_key_alias_preserved=True, original_protocol5_bytes_preserved=True,
                    bytes_str_distinct=True, cross_site_original_recheck=True,
                    changed_integer_limit_bypassed=True,
                    changed_recursion_limit_bypassed=True, changed_constant_bypassed=True,
                    changed_function_code_bypassed=True,
                    changed_function_defaults_bypassed=True,
                    changed_function_kwdefaults_bypassed=True,
                    hidden_scanner_hook_bypassed=True, hidden_scanner_integer_bypassed=True,
                    custom_reducers_refused=2, no_live_state_or_authority_cached=True)
    finally:
        for fn, code, defaults, kwdefaults, kwvalues in function_state:
            fn.__code__ = code
            fn.__defaults__ = defaults
            fn.__kwdefaults__ = kwdefaults
            if kwdefaults is not None:
                kwdefaults.clear()
                kwdefaults.update(kwvalues)
        json._default_decoder = original_decoder
        constants["NaN"] = original_nan
        sys.set_int_max_str_digits(original_int_limit)
        sys.setrecursionlimit(original_recursion_limit)

def parse_memo_selftest():
    result = _retained_parse_memo_selftest()
    # A complete 120-input working set fits the new 128-slot candidate. Each
    # result remains private and the unchanged original-parser rechecks run.
    memo = PureJsonParseMemo(_STDLIB_LOADS, sites=("capacity-fixture",),
                             max_entries=128, min_input_bytes=256)
    inputs = [json.dumps({"number": number, "payload": "x" * 300}, **KW).encode()
              for number in range(120)]
    expected = [_result_payload(_STDLIB_LOADS(value)) for value in inputs]
    for value, payload in zip(inputs, expected, strict=True):
        need(_result_payload(memo.parse("capacity-fixture", value)) == payload,
             "capacity_first_parse")
    first = memo.report()
    need(first["misses"] == first["entries"] == 120 and first["evictions"] == 0,
         "capacity_complete_working_set")
    outputs = [memo.parse("capacity-fixture", value) for value in inputs]
    need(all(_result_payload(value) == payload
             for value, payload in zip(outputs, expected, strict=True)),
         "capacity_hit_result")
    second = memo.report()
    need(second["hits"] == second["misses"] == second["entries"] == 120
         and second["evictions"] == 0 and second["original_rechecks"] > 0
         and second["peak_accounted_cache_bytes"] <= PARSE_CAP,
         "capacity_rechecks_and_budget")
    outputs[0]["payload"] = "changed"
    need(_result_payload(memo.parse("capacity-fixture", inputs[0])) == expected[0],
         "capacity_output_isolation")
    memo.clear()

    # The size filter precedes active() and returns the original result. This
    # avoids the full cache guard for excluded inputs without weakening it
    # on eligible inputs. Record str length as characters, bytes as bytes.
    for entries in (16, 64, 128):
        filtered = PureJsonParseMemo(_STDLIB_LOADS, sites=("size-fixture",),
                                     max_entries=entries, min_input_bytes=4096)
        guard = filtered.active
        guard_calls = [0]
        def observed_guard():
            guard_calls[0] += 1
            return guard()
        filtered.active = observed_guard
        small = b'{"payload":"small"}'
        for value in (small, small.decode()):
            need(_result_payload(filtered.parse("size-fixture", value))
                 == _result_payload(_STDLIB_LOADS(value)), "small_original_result")
        need(guard_calls[0] == 0 and filtered.report()["small_or_large_bypasses"] == 2,
             "size_filter_before_guard")
        large = json.dumps({"payload": "x" * 5000}, **KW).encode()
        a = filtered.parse("size-fixture", large)
        b = filtered.parse("size-fixture", large)
        need(a is not b and _result_payload(a) == _result_payload(b)
             == _result_payload(_STDLIB_LOADS(large)) and guard_calls[0] == 2,
             "large_original_guard_and_copy")
        need(filtered.report()["hits"] == filtered.report()["misses"] == 1,
             "size_filter_actual_reuse")
        filtered.clear()
    result.update(capacity_128_working_set=120, capacity_evictions=0,
                  capacity_original_rechecks=True, capacity_mutation_isolated=True,
                  excluded_size_bypasses_before_guard=True,
                  eligible_size_guards_unchanged=True,
                  size_filtered_entry_counts=[16, 64, 128],
                  size_threshold_units={"bytes": "bytes", "str": "characters"})
    return result

"""R15 finite parse-slot reallocation experiment on pinned R13 constructor capture.

Root supplies r13_at(), r10_at(), R13_SOURCE, R13_BLOB, parse_sites,
PARSE_SOURCES, MAIN, TREE, FLAGS, need/h/read/raw/put/boot, and the isolated
R15 PureJsonParseMemo with the unchanged R14 cache algorithm. No raw inputs are persisted.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import json
import os
import statistics
import sys
import time
from collections import Counter

_R15_MODES = ("normal", "optimized")
_R15_ORDERS = ("observed", "reversed")
_R15_CONTROLS = ("original", "capacity64_min4096")
_R15_SELECTABLE = ("capacity16_min4096",)
_R15_POLICIES = _R15_CONTROLS + _R15_SELECTABLE
_R15_CONFIGS = {
    "original": None,
    "capacity64_min4096": {"max_entries": 64, "min_input_bytes": 4096},
    "capacity16_min4096": {"max_entries": 16, "min_input_bytes": 4096},
}
_R15_TRIALS = 5
_R15_PARSE_CAP = 8 * 1024 * 1024
_R15_MAX_EVENTS = 100000
_R15_TRACE_BYTES = 64 * 1024 * 1024
_R15_BATCH_BYTES = 4 * 1024 * 1024
_R15_BATCH_EVENTS = 64
_R15_LENGTH_BINS = ("lt256", "256_to4095", "4096_to16383", "16384_to65535",
                    "65536_to1048575", "1048576_to8388608", "gt8388608")
_R15_REUSE_BINS = ("0", "1_to15", "16_to31", "32_to63", "64_to127", "ge128")
_R15_RESOURCE_CONTRACT = dict(
    cpu_limit_seconds=180, wall_limit_seconds=240,
    combined_cache_bytes=64 * 1024 * 1024, combined_cache_entries=512,
    parse_bytes=_R15_PARSE_CAP, restore_bytes=8 * 1024 * 1024, restore_entries=16,
    shared_bytes=48 * 1024 * 1024,
    resident_cache_only=True, transient_allocations_included=False,
)
_R15_EXPERIMENT_SCOPE = dict(
    measurement_domain="pinned constructor default JSON parse events",
    retained_R14_control="capacity64_min4096",
    retained_R14_config=dict(max_entries=64, min_input_bytes=4096),
    original_margin_percent=5, retained_R14_margin_required=False,
    shared_pressure_observed=False, constructor_can_assess_shared_pressure=False,
    joint_native_speedup_certified=False, full_native_oracle_required=True,
    whole_cycle_headroom_target_usec=135000000,
    prior_R14_headroom_failure_context=dict(
        normal_cpu_usec=145434127, optimized_cpu_usec=145196882,
        target_cpu_usec=135000000, used_as_current_measurement=False,
        changes_admission_gate=False,
    ),
)


def _r15_config(name):
    need(name in _R15_CONFIGS, "r15_configuration_name")
    value = _R15_CONFIGS[name]
    return None if value is None else dict(value)


def _r15_matrix():
    return {name: dict(configuration=_r15_config(name),
                       selectable=name in _R15_SELECTABLE)
            for name in _R15_POLICIES}


def _r15_capture_source():
    return dict(path=R13_SOURCE, blob=R13_BLOB)


def r15_setup(repo, root, out):
    base = r13_at()
    need(base.MAIN == MAIN and base.TREE == TREE and base.PARSE_SOURCES == PARSE_SOURCES,
         "r15_parent_capture_scope")
    parse_sites(root)
    m, r8, modules = base.r13_setup(repo, root, out)
    return base, m, r8, modules


def _r15_length_bin(length):
    for upper, label in zip((256, 4096, 16384, 65536, 1048576, 8388609),
                            _R15_LENGTH_BINS, strict=False):
        if length < upper:
            return label
    return _R15_LENGTH_BINS[-1]


def _r15_reuse_bin(distance):
    for upper, label in zip((1, 16, 32, 64, 128), _R15_REUSE_BINS, strict=False):
        if distance < upper:
            return label
    return _R15_REUSE_BINS[-1]


def _r15_reuse_diagnostic(keys):
    """Exact distinct-key stack distances; bounded O(n log n), no parser calls."""
    size = len(keys)
    need(size <= _R15_MAX_EVENTS, "r15_diagnostic_event_cap")
    tree, latest = [0] * (size + 1), {}
    histogram = {name: 0 for name in _R15_REUSE_BINS}
    cold = maximum = 0
    modeled_misses = {16: 0, 64: 0}

    def update(position, amount):
        while position <= size:
            tree[position] += amount
            position += position & -position

    def prefix(position):
        total = 0
        while position:
            total += tree[position]
            position -= position & -position
        return total

    for position, key in enumerate(keys, 1):
        previous = latest.get(key)
        if previous is None:
            cold += 1
            for capacity in modeled_misses:
                modeled_misses[capacity] += 1
        else:
            distance = len(latest) - prefix(previous)
            maximum = max(maximum, distance)
            histogram[_r15_reuse_bin(distance)] += 1
            for capacity in modeled_misses:
                modeled_misses[capacity] += distance >= capacity
            update(previous, -1)
        latest[key] = position
        update(position, 1)
    need(cold + sum(histogram.values()) == size, "r15_reuse_accounting")
    return dict(events=size, full_typed_unique=len(latest), cold_events=cold,
                reused_events=size - cold, distinct_key_distance_bins=histogram,
                max_distinct_key_distance=maximum if size > cold else None,
                entry_only_lru_model={str(capacity): dict(misses=misses, hits=size - misses)
                                      for capacity, misses in modeled_misses.items()},
                entry_model_excludes_byte_cap=True, entry_model_excludes_guard_failures=True,
                entry_model_is_not_measured_cache_performance=True)


def r15_train_diagnostics(events, values, sites):
    """Train-only counts; input identities stay in memory and never enter reports."""
    need(0 < len(events) <= _R15_MAX_EVENTS and 0 < len(sites) <= 16,
         "r15_diagnostic_domain")
    identities, sequence, lengths = {}, [], []
    site_unique = {site: set() for site in sites}
    site_counts = Counter()
    type_counts = Counter()
    length_counts = {name: 0 for name in _R15_LENGTH_BINS}
    unique_lengths = {name: 0 for name in _R15_LENGTH_BINS}
    by_site_lengths = {site: {name: 0 for name in _R15_LENGTH_BINS} for site in sites}
    for event in events:
        site = event[0]
        value = values[event][0]
        need(site in site_unique and type(value) in (bytes, str), "r15_diagnostic_input")
        typed = (0 if type(value) is bytes else 1, value)
        index = identities.get(typed)
        label = _r15_length_bin(len(value))
        if index is None:
            index = len(identities)
            identities[typed] = index
            unique_lengths[label] += 1
        sequence.append(index)
        lengths.append(len(value))
        site_unique[site].add(index)
        site_counts[site] += 1
        type_counts["bytes" if type(value) is bytes else "str"] += 1
        length_counts[label] += 1
        by_site_lengths[site][label] += 1
    input_site_counts = Counter(index for indices in site_unique.values() for index in indices)
    thresholds = {}
    for minimum in (256, 4096):
        eligible = [index for index, length in zip(sequence, lengths, strict=True)
                    if minimum <= length <= _R15_PARSE_CAP]
        eligible_sites = Counter(event[0] for event, length in zip(events, lengths, strict=True)
                                 if minimum <= length <= _R15_PARSE_CAP)
        thresholds[str(minimum)] = dict(
            eligible_events=len(eligible), bypass_events=len(events) - len(eligible),
            full_typed_unique=len(set(eligible)), by_site_eligible_events=dict(eligible_sites),
            reuse_by_order={"observed": _r15_reuse_diagnostic(eligible),
                            "reversed": _r15_reuse_diagnostic(list(reversed(eligible)))},
        )
    return dict(
        train_only=True, used_for_selection=False, raw_inputs_persisted=False,
        per_call_cost_measurements_collected=False, parser_calls_performed=0,
        max_events=_R15_MAX_EVENTS, max_unique_keys=_R15_MAX_EVENTS, max_sites=16,
        events=len(events), full_typed_unique=len(identities),
        unique_site_inputs=sum(len(indices) for indices in site_unique.values()),
        input_type_events=dict(type_counts), input_length_events=length_counts,
        input_length_unique_keys=unique_lengths,
        length_units="len(bytes) in bytes; len(str) in Unicode code points",
        by_site={site: dict(events=site_counts[site], full_typed_unique=len(site_unique[site]),
                            input_length_events=by_site_lengths[site]) for site in sites},
        input_site_multiplicity={str(count): number
                                 for count, number in sorted(Counter(input_site_counts.values()).items())},
        by_minimum=thresholds,
        scope="actual constructor training events only; no full Native trace",
        shared_pressure_observed=False, constructor_can_assess_shared_pressure=False,
        joint_native_speedup_certified=False,
    )


def _r15_batches(events, values):
    batch, size = [], 0
    for event in events:
        amount = len(values[event][1])
        need(amount <= _R15_BATCH_BYTES, "r15_result_batch_bound")
        if batch and (len(batch) == _R15_BATCH_EVENTS or size + amount > _R15_BATCH_BYTES):
            yield batch
            batch, size = [], 0
        batch.append(event)
        size += amount
    if batch:
        yield batch


def _r15_measure_once(events, values, name, sites):
    configuration = _r15_config(name)
    original = json.loads
    need(original is _STDLIB_LOADS, "r15_measure_original_parser")
    memo = None if configuration is None else PureJsonParseMemo(
        original, sites=sites, cap_bytes=_R15_PARSE_CAP, recheck_every=128, **configuration)
    elapsed = exact = mutable = batches = 0
    try:
        for batch in _r15_batches(events, values):
            start = time.process_time_ns()
            if memo is None:
                outputs = [original(values[event][0]) for event in batch]
            else:
                outputs = [memo.parse(event[0], values[event][0]) if event[0] in memo.sites
                           else original(values[event][0]) for event in batch]
            elapsed += time.process_time_ns() - start
            ids = [id(value) for value in outputs if type(value) in (dict, list)]
            need(len(ids) == len(set(ids)), "r15_mutable_output_alias")
            mutable += len(ids)
            for event, output in zip(batch, outputs, strict=True):
                need(_result_payload(output) == values[event][1], "r15_exact_parse_result")
            exact += len(batch)
            batches += 1
            del outputs
        stats = memo.report() if memo is not None else None
        if stats is not None:
            need(stats["calls"] == sum(event[0] in memo.sites for event in events)
                 and stats["failures"] == stats["unknown_site_calls"] == 0
                 and stats["entries"] <= configuration["max_entries"]
                 and stats["max_entries"] == configuration["max_entries"]
                 and stats["min_input_bytes"] == configuration["min_input_bytes"]
                 and stats["cap_bytes"] == _R15_PARSE_CAP
                 and stats["peak_accounted_cache_bytes"] <= _R15_PARSE_CAP,
                 "r15_measured_parse_contract")
        need(elapsed > 0 and exact == len(events), "r15_measurement")
        return dict(cpu_ns=elapsed, exact_results=exact, mutable_outputs_checked=mutable,
                    timing_batches=batches, output_batch_cap_bytes=_R15_BATCH_BYTES,
                    untrained_site_bypasses=sum(event[0] not in sites for event in events), stats=stats)
    finally:
        if memo is not None:
            memo.clear()


def r15_measure(events, values, policies, sites):
    sites, policies = tuple(sites), tuple(policies)
    need(sites and len(sites) <= 16 and len(sites) == len(set(sites))
         and set(sites) <= set(PARSE_SOURCES), "r15_measured_sites")
    need(policies and len(policies) == len(set(policies))
         and set(policies) <= set(_R15_POLICIES), "r15_measured_policies")
    rows = {name: [] for name in policies}
    for trial in range(_R15_TRIALS):
        order = policies[trial % len(policies):] + policies[:trial % len(policies)]
        if trial % 2:
            order = tuple(reversed(order))
        for name in order:
            rows[name].append(_r15_measure_once(events, values, name, sites))
    return {name: dict(configuration=_r15_config(name), selectable=name in _R15_SELECTABLE,
                        trials=trials,
                        median_cpu_ns=int(statistics.median(row["cpu_ns"] for row in trials)))
            for name, trials in rows.items()}


def _r15_bound_runner(frozen, *, allow_missing_runner=False):
    runner = frozen["runner"]
    current = os.environ.get("RUNNER_NAME")
    need(frozen["boot"] == boot() and type(runner) is str and bool(runner)
         and (current == runner or (allow_missing_runner and current is None)),
         "r15_frozen_execution_identity")
    return runner


def _r15_frozen(out, *, allow_missing_runner=False):
    path = out / "r66-r15-frozen.json"
    frozen = read(path)
    _r15_bound_runner(frozen, allow_missing_runner=allow_missing_runner)
    chosen = frozen["selected"]
    need(chosen is None or chosen in _R15_SELECTABLE, "r15_frozen_selected")
    need(frozen["selected_config"] == (_r15_config(chosen) if chosen else None)
         and frozen["configuration_matrix"] == _r15_matrix()
         and frozen["capture_source"] == _r15_capture_source()
         and frozen["parse_sources"] == PARSE_SOURCES
         and frozen["resource_contract"] == _R15_RESOURCE_CONTRACT
         and frozen["finite_executable_candidates"] == list(_R15_SELECTABLE)
         and frozen["controls"] == list(_R15_CONTROLS)
         and frozen["active_now"] is False and frozen["future_only"] is True
         and frozen["rollback_performed"] is False
         and frozen["status"] == ("PROVISIONAL" if chosen else "NO_CHANGE")
         and frozen["heldout_event_split_only"] is True
         and frozen["heldout_input_disjoint"] is False
         and frozen["full_live_workload_observed"] is False
         and all(frozen[key] == value for key, value in _R15_EXPERIMENT_SCOPE.items())
         and all(frozen[key] == value for key, value in FLAGS.items()), "r15_frozen_scope")
    return frozen, h(path.read_bytes())


def r15_observe(repo, root, out, mode, phase):
    need(mode in _R15_MODES and bool(sys.flags.optimize) == (mode == "optimized")
         and phase in ("train", "heldout"), "r15_observe_scope")
    base, m, r8, modules = r15_setup(repo, root, out)
    r7, adapter, r5, r6, cycle, types = modules
    events, values, trace = base.r13_capture(root, r6)
    parse_sites(root)
    need(len(events) <= _R15_MAX_EVENTS and trace["accounted_payload_bytes"] <= _R15_TRACE_BYTES
         and trace["max_events"] == _R15_MAX_EVENTS
         and trace["unique_payload_cap"] == _R15_TRACE_BYTES, "r15_parent_capture_bounds")
    train, heldout, counts = r7.split(events)
    pin = base.r13_trace_pin(train, values)
    need(train and heldout, "r15_split_domain")
    frozen_sha = None
    if phase == "train":
        selected_events, policies = train, _R15_POLICIES
        accepted_sites = sorted({event[0] for event in train})
    else:
        frozen, frozen_sha = _r15_frozen(out)
        prior_path = out / ("r66-r15-train-" + mode + ".json")
        prior = read(prior_path)
        need(frozen["training_receipts"][mode] == h(prior_path.read_bytes())
             and prior["training_pin"] == pin and prior["heldout_events"] == len(heldout)
             and prior["site_counts"] == dict(counts)
             and prior["trace"]["trace_sha256"] == trace["trace_sha256"]
             and prior["selected_sites"] == frozen["accepted_sites"], "r15_heldout_binding")
        chosen = frozen["selected"]
        selected_events = heldout
        policies = _R15_CONTROLS + ((chosen,) if chosen else ())
        accepted_sites = frozen["accepted_sites"]
    observations = {}
    for order in _R15_ORDERS:
        sequence = selected_events if order == "observed" else list(reversed(selected_events))
        observations[order] = r15_measure(sequence, values, policies, accepted_sites)
    # Diagnostics cannot perturb the scored trial and are never selection inputs.
    diagnostics = (r15_train_diagnostics(train, values, accepted_sites) if phase == "train" else None)
    result = dict(
        mode=mode, phase=phase, boot=boot(), runner=os.environ["RUNNER_NAME"],
        root=MAIN, tree=TREE, parse_sources=PARSE_SOURCES, capture_source=_r15_capture_source(),
        configuration_matrix=_r15_matrix(), measured_policies=list(policies),
        controls=list(_R15_CONTROLS), resource_contract=dict(_R15_RESOURCE_CONTRACT),
        selected_sites=accepted_sites, observed_sites=sorted({event[0] for event in selected_events}),
        candidate_observed_events=sum(event[0] in accepted_sites for event in selected_events),
        captured_sites=sorted(counts), training_pin=pin, heldout_events=len(heldout),
        site_counts=dict(counts), trace=trace, observed_events=len(selected_events),
        observations=observations, train_diagnostics=diagnostics,
        frozen_plan_sha256=frozen_sha, active_now=False, full_live_workload_observed=False,
        heldout_event_split_only=True, heldout_input_disjoint=False,
        **_R15_EXPERIMENT_SCOPE, **FLAGS)
    put(out / ("r66-r15-" + phase + "-" + mode + ".json"), result)
    return result


def r15_reports(out, phase, policies, expected_runner=None):
    current_runner = os.environ.get("RUNNER_NAME")
    if expected_runner is None:
        need(type(current_runner) is str and bool(current_runner), "r15_report_runner_required")
        expected_runner = current_runner
    else:
        need(phase == "heldout" and type(expected_runner) is str and bool(expected_runner)
             and (current_runner is None or current_runner == expected_runner),
             "r15_report_bound_runner")
    result = {}
    for mode in _R15_MODES:
        report = read(out / ("r66-r15-" + phase + "-" + mode + ".json"))
        need(report["mode"] == mode and report["phase"] == phase
             and report["boot"] == boot() and report["runner"] == expected_runner
             and report["root"] == MAIN and report["tree"] == TREE
             and report["parse_sources"] == PARSE_SOURCES
             and report["capture_source"] == _r15_capture_source()
             and report["configuration_matrix"] == _r15_matrix()
             and report["measured_policies"] == list(policies)
             and report["controls"] == list(_R15_CONTROLS)
             and report["resource_contract"] == _R15_RESOURCE_CONTRACT
             and set(report["observations"]) == set(_R15_ORDERS)
             and 0 < len(report["selected_sites"]) <= 16
             and len(set(report["selected_sites"])) == len(report["selected_sites"])
             and set(report["selected_sites"]) <= set(PARSE_SOURCES)
             and report["trace"]["actual_constructor_observation"] is True
             and report["trace"]["full_live_workload_observed"] is False
             and report["full_live_workload_observed"] is False
             and report["heldout_event_split_only"] is True
             and report["heldout_input_disjoint"] is False
             and report["active_now"] is False
             and all(report[key] == value for key, value in _R15_EXPERIMENT_SCOPE.items())
             and all(report[key] == value for key, value in FLAGS.items()), "r15_report_scope")
        if phase == "train":
            diagnostic = report["train_diagnostics"]
            need(diagnostic["train_only"] is True and diagnostic["used_for_selection"] is False
                 and diagnostic["raw_inputs_persisted"] is False
                 and diagnostic["events"] == report["observed_events"], "r15_train_diagnostic_scope")
        else:
            need(report["train_diagnostics"] is None, "r15_no_heldout_diagnostics")
        for measurements in report["observations"].values():
            need(set(measurements) == set(policies), "r15_report_policies")
            for name, measured in measurements.items():
                configuration = _r15_config(name)
                trials = measured["trials"]
                need(measured["configuration"] == configuration
                     and measured["selectable"] is (name in _R15_SELECTABLE)
                     and len(trials) == _R15_TRIALS
                     and measured["median_cpu_ns"] == int(statistics.median(x["cpu_ns"] for x in trials))
                     and all(x["cpu_ns"] > 0 and x["exact_results"] == report["observed_events"]
                             and x["timing_batches"] > 0 for x in trials), "r15_report_trials")
                if configuration is None:
                    need(all(x["stats"] is None for x in trials), "r15_original_control")
                else:
                    need(all(x["stats"]["calls"] == report["candidate_observed_events"]
                             and x["untrained_site_bypasses"] + x["stats"]["calls"] == report["observed_events"]
                             and x["stats"]["failures"] == x["stats"]["unknown_site_calls"] == 0
                             and x["stats"]["entries"] <= configuration["max_entries"]
                             and x["stats"]["max_entries"] == configuration["max_entries"]
                             and x["stats"]["min_input_bytes"] == configuration["min_input_bytes"]
                             and x["stats"]["cap_bytes"] == _R15_PARSE_CAP
                             and x["stats"]["peak_accounted_cache_bytes"] <= _R15_PARSE_CAP
                             for x in trials), "r15_report_cache")
        result[mode] = report
    return result


def r15_freeze(repo, root, out):
    base, m, r8, modules = r15_setup(repo, root, out)
    cycle, types = modules[-2:]
    reports = r15_reports(out, "train", _R15_POLICIES)
    normal, optimized = reports["normal"], reports["optimized"]
    need(normal["training_pin"] == optimized["training_pin"]
         and normal["trace"]["trace_sha256"] == optimized["trace"]["trace_sha256"]
         and normal["site_counts"] == optimized["site_counts"]
         and normal["selected_sites"] == optimized["selected_sites"]
         and normal["train_diagnostics"] == optimized["train_diagnostics"], "r15_two_mode_training")
    coordinates = tuple(mode + "-" + order for mode in _R15_MODES for order in _R15_ORDERS)
    protected = ("cpu_limit", "wall_limit", "exact_checks", "combined_cache_bytes",
                 "combined_cache_entries", "current_observation", "restoration_checks")
    names = coordinates + protected
    state = types.StructureState(0, tuple(sorted((name, 1.0) for name in names)),
                                 tuple(sorted(protected)))
    contexts = tuple(types.ObservationContext(
        coordinate, tuple(sorted((name, 0.0 if name in coordinates else 1.0) for name in names)),
        tuple(sorted((name, 1.0 if name == coordinate or name in protected else 0.0) for name in names)),
    ) for coordinate in coordinates)
    policy = types.SelfOrganizationPolicy(
        max_candidates=1, max_changed_coordinates=len(coordinates),
        require_shadow_nonworsening=True, require_strict_shadow_improvement=True,
        require_reobservation_nonworsening=True,
    )
    diagnosis = cycle.diagnose_structure(state, cycle.observe_structure(state, contexts[0]), contexts[0])
    ratios = {name: {mode + "-" + order:
                    report["observations"][order][name]["median_cpu_ns"] /
                    report["observations"][order]["original"]["median_cpu_ns"]
                    for mode, report in reports.items() for order in _R15_ORDERS}
              for name in _R15_POLICIES if name != "original"}
    candidates, reasons = [], {}
    for name in _R15_SELECTABLE:
        eligible = all(report["observations"][order][name]["median_cpu_ns"] * 100 <=
                       report["observations"][order]["original"]["median_cpu_ns"] * 95
                       for report in reports.values() for order in _R15_ORDERS)
        if eligible:
            candidates.append(types.FiniteStructureCandidate(
                name, state.digest, tuple(sorted((key, value - 1.0) for key, value in ratios[name].items())),
                diagnosis.digest))
        else:
            reasons[name] = "NO_COMMON_FIVE_PERCENT_MARGIN"
    need(len(candidates) <= 1, "r15_finite_candidates")
    evaluated = cycle.evaluate_finite_candidates(state, tuple(candidates), contexts, policy)
    chosen = cycle.select_internal_candidate(evaluated)
    selected = chosen[1].candidate_id if chosen else None
    need(selected is None or selected in _R15_SELECTABLE, "r15_control_cannot_be_selected")
    result = dict(
        selected=selected, selected_config=_r15_config(selected) if selected else None,
        boot=normal["boot"], runner=normal["runner"],
        training_receipts={mode: h((out / ("r66-r15-train-" + mode + ".json")).read_bytes())
                           for mode in _R15_MODES},
        ratios={name: ratios[name] for name in _R15_SELECTABLE},
        control_ratios={name: ratios[name] for name in _R15_CONTROLS if name != "original"},
        reasons=reasons, evaluated=[dict(candidate=c.to_dict(), assessment=a.to_dict(), state=s.to_dict())
                                   for s, c, a in evaluated],
        source_state=state.to_dict(), policy=policy.to_dict(), diagnosis=diagnosis.to_dict(),
        finite_executable_candidates=list(_R15_SELECTABLE), controls=list(_R15_CONTROLS),
        configuration_matrix=_r15_matrix(), resource_contract=dict(_R15_RESOURCE_CONTRACT),
        status="PROVISIONAL" if chosen else "NO_CHANGE", rollback_performed=False,
        accepted_sites=normal["selected_sites"], capture_source=_r15_capture_source(),
        parse_sources=PARSE_SOURCES, active_now=False, future_only=True,
        heldout_event_split_only=True, heldout_input_disjoint=False,
        full_live_workload_observed=False, **_R15_EXPERIMENT_SCOPE, **FLAGS)
    put(out / "r66-r15-frozen.json", result)
    return result


def _r15_budget(configuration):
    m = r10_at()
    need(m.TOTAL == 64 * 1024 * 1024 and m.RESTORE_CAP == 8 * 1024 * 1024
         and m.RESTORE_ENTRIES == 16 and m.SHARED_CAP == 56 * 1024 * 1024
         and m.SHARED_ENTRIES == 496, "r15_parent_budget")
    entries = configuration["max_entries"]
    need(entries == 16, "r15_parse_slot_domain")
    result = dict(parse_bytes=_R15_PARSE_CAP, parse_entries=entries,
                  restore_bytes=m.RESTORE_CAP, restore_entries=m.RESTORE_ENTRIES,
                  shared_bytes=m.SHARED_CAP - _R15_PARSE_CAP,
                  shared_entries=m.SHARED_ENTRIES - entries)
    need(result["parse_bytes"] + result["restore_bytes"] + result["shared_bytes"] == m.TOTAL
         and result["parse_entries"] + result["restore_entries"] + result["shared_entries"] == 512,
         "r15_combined_budget")
    return result


def _r15_heldout_comparisons(out, frozen, frozen_sha, *, allow_missing_runner=False):
    chosen = frozen["selected"]
    runner = _r15_bound_runner(frozen, allow_missing_runner=allow_missing_runner)
    reports = r15_reports(out, "heldout", _R15_CONTROLS + ((chosen,) if chosen else ()),
                          expected_runner=runner)
    comparisons, controls = {}, {}
    for mode, report in reports.items():
        prior_path = out / ("r66-r15-train-" + mode + ".json")
        prior = read(prior_path)
        need(frozen["training_receipts"][mode] == h(prior_path.read_bytes())
             and prior["boot"] == frozen["boot"] and prior["runner"] == runner
             and report["frozen_plan_sha256"] == frozen_sha
             and report["selected_sites"] == prior["selected_sites"] == frozen["accepted_sites"]
             and report["training_pin"] == prior["training_pin"]
             and report["site_counts"] == prior["site_counts"]
             and report["trace"]["trace_sha256"] == prior["trace"]["trace_sha256"],
             "r15_heldout_plan_binding")
        for order, measured in report["observations"].items():
            old = measured["original"]["median_cpu_ns"]
            new = measured[chosen]["median_cpu_ns"] if chosen else None
            comparisons[mode + "-" + order] = dict(
                original_cpu_ns=old, candidate_cpu_ns=new,
                retained_with_margin=new is not None and new * 100 <= old * 95)
            controls[mode + "-" + order] = dict(
                original_cpu_ns=old,
                capacity64_min4096_cpu_ns=measured["capacity64_min4096"]["median_cpu_ns"])
    return comparisons, controls


def r15_qualify(out):
    frozen, frozen_sha = _r15_frozen(out)
    chosen = frozen["selected"]
    comparisons, controls = _r15_heldout_comparisons(out, frozen, frozen_sha)
    accepted = chosen is not None and all(row["retained_with_margin"] for row in comparisons.values())
    configuration = _r15_config(chosen) if accepted else None
    result = dict(
        selected=chosen if accepted else None, selected_config=configuration,
        boot=frozen["boot"], runner=frozen["runner"],
        provisional=chosen, provisional_config=_r15_config(chosen) if chosen else None,
        status="ADMITTED_FOR_BOUNDED_LIVE_TRIAL" if accepted else "NO_CHANGE" if chosen is None else "ROLLED_BACK",
        rollback_performed=chosen is not None and not accepted,
        comparisons=comparisons, control_comparisons=controls, frozen_sha256=frozen_sha,
        heldout_receipts={mode: h((out / ("r66-r15-heldout-" + mode + ".json")).read_bytes())
                          for mode in _R15_MODES},
        configuration_matrix=_r15_matrix(), resource_contract=dict(_R15_RESOURCE_CONTRACT),
        budget=_r15_budget(configuration) if accepted else None,
        parse_sources=PARSE_SOURCES, capture_source=_r15_capture_source(),
        accepted_sites=frozen["accepted_sites"], active_now=False, future_only=True,
        full_live_workload_observed=False, heldout_event_split_only=True, heldout_input_disjoint=False,
        canonical_scoped_live_reexecution_certified=False, independent_runner_certified=False,
        **_R15_EXPERIMENT_SCOPE, **FLAGS)
    put(out / "r66-r15-live-plan.json", result)
    return result


def r15_live(out):
    path = out / "r66-r15-live-plan.json"
    plan = read(path)
    frozen, frozen_sha = _r15_frozen(out, allow_missing_runner=True)
    selected = plan["selected"]
    need(selected in _R15_SELECTABLE and selected == plan["provisional"] == frozen["selected"],
         "r15_live_selected")
    configuration = _r15_config(selected)
    need(plan["selected_config"] == plan["provisional_config"] == frozen["selected_config"] == configuration
         and plan["boot"] == frozen["boot"] == boot() and plan["runner"] == frozen["runner"]
         and plan["status"] == "ADMITTED_FOR_BOUNDED_LIVE_TRIAL"
         and plan["rollback_performed"] is plan["active_now"] is False
         and plan["future_only"] is True and plan["parse_sources"] == PARSE_SOURCES
         and plan["capture_source"] == _r15_capture_source()
         and plan["configuration_matrix"] == _r15_matrix()
         and plan["resource_contract"] == _R15_RESOURCE_CONTRACT
         and plan["accepted_sites"] == frozen["accepted_sites"]
         and 0 < len(plan["accepted_sites"]) <= 16
         and len(set(plan["accepted_sites"])) == len(plan["accepted_sites"])
         and set(plan["accepted_sites"]) <= set(PARSE_SOURCES)
         and plan["frozen_sha256"] == frozen_sha
         and plan["budget"] == _r15_budget(configuration)
         and plan["full_live_workload_observed"] is False
         and plan["heldout_event_split_only"] is True
         and plan["heldout_input_disjoint"] is False
         and plan["canonical_scoped_live_reexecution_certified"] is False
         and plan["independent_runner_certified"] is False
         and all(plan[key] == value for key, value in _R15_EXPERIMENT_SCOPE.items())
         and all(plan[key] == value for key, value in FLAGS.items()), "r15_live_admission")
    comparisons, controls = _r15_heldout_comparisons(out, frozen, frozen_sha,
                                                   allow_missing_runner=True)
    need(plan["comparisons"] == comparisons and plan["control_comparisons"] == controls
         and all(row["retained_with_margin"] is True for row in comparisons.values()),
         "r15_live_common_margin")
    for mode in _R15_MODES:
        need(plan["heldout_receipts"][mode] == h((out / ("r66-r15-heldout-" + mode + ".json")).read_bytes()),
             "r15_live_heldout_receipt")
    return plan, h(path.read_bytes())

def worker(kind, repo, root, out, mode, *args):
    need(kind in ("old", "fresh") and mode in MODES and repo == root
         and os.geteuid() > 0 and bool(sys.flags.optimize) == (mode == "optimized"),
         "worker_scope")
    plan_document, plan_sha = r15_live(out.parents[2])
    plan = plan_document["selected"]
    configuration = plan_document["selected_config"]
    entries = configuration["max_entries"]
    minimum = configuration["min_input_bytes"]
    sites = {filename: site for filename, site in parse_sites(root).items()
             if site in plan_document["accepted_sites"]}
    original = json.loads
    memo = PureJsonParseMemo(original, sites=plan_document["accepted_sites"],
                             cap_bytes=PARSE_CAP, max_entries=entries,
                             min_input_bytes=minimum)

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
    m = r10_at()
    m.HERE = HERE
    old_r9 = m.r9_at
    shared_cap = m.SHARED_CAP - PARSE_CAP
    shared_entries = m.SHARED_ENTRIES - entries
    need(m.RESTORE_CAP + shared_cap + PARSE_CAP == m.TOTAL
         and m.RESTORE_ENTRIES + shared_entries + entries == 512,
         "unchanged_total_budget")

    def wrapped_r9():
        r = old_r9()
        original_worker = r.seal_worker

        def wrapped_worker(*worker_args):
            # R10 installs its partition before calling this function.
            prior = r.r8_at

            def repartitioned_r8():
                module = prior()
                need((module.CAP, module.ENTRIES) == (m.SHARED_CAP, m.SHARED_ENTRIES),
                     "retained_R10_partition")
                module.CAP = shared_cap
                module.ENTRIES = shared_entries
                return module

            r.r8_at = repartitioned_r8
            try:
                return original_worker(*worker_args)
            finally:
                r.r8_at = prior

        r.seal_worker = wrapped_worker
        return r

    m.r9_at = wrapped_r9
    failed = False
    error = None
    start = time.process_time_ns()
    # Installed before the R10 RestoreMemo captures json.loads identity.
    json.loads = dispatch
    try:
        m.worker(kind, repo, root, out, mode, *args)
    except BaseException:
        failed = True
        raise
    finally:
        stats = None
        try:
            stats = memo.report()
            need(json.loads is dispatch and memo.active(), "parse_dispatch_identity")
            parse_sites(root)
            need(stats["hits"] > 0 and stats["original_rechecks"] > 0
                 and stats["entries"] <= entries
                 and stats["peak_accounted_cache_bytes"] <= PARSE_CAP
                 and stats["cross_site_hits"] == sum(x[2] for x in stats["source_pairs"])
                 and stats["checked_source_pairs"] == [x[:2] for x in stats["source_pairs"]],
                 "actual_parse_reuse")
        except BaseException as exc:
            error = repr(exc)
            if not failed:
                raise
        finally:
            json.loads = original
            try:
                put(out / ("r66-r15-parse-" + mode + ".json"), dict(
                    schema="r66-r15-parse-slot-rebalance-worker-v1", kind=kind, mode=mode,
                    boot=boot(), pid=os.getpid(), root_head=MAIN, root_tree=TREE,
                    plan=plan, plan_sha256=plan_sha, source_pins=PARSE_SOURCES,
                    selected_sites=plan_document["accepted_sites"], selected_config=configuration,
                    worker_exception=failed, worker_cpu_ns=time.process_time_ns() - start,
                    stats=stats, audit_error=error, parse_bytes=PARSE_CAP,
                    parse_entries=entries, shared_bytes=shared_cap, shared_entries=shared_entries,
                    restore_bytes=m.RESTORE_CAP, restore_entries=m.RESTORE_ENTRIES,
                    combined_cache_bytes=m.TOTAL, combined_cache_entries=512,
                    cache_process_local=True, current_read_checks_skipped=False,
                    canonical_checks_skipped=False, qualification_results_cached=False,
                    unsupported_sites_original=True, full_native_oracle_required=True, **FLAGS))
            finally:
                memo.clear()


def finish(repo, ref, hist, root, out):
    plan_document, plan_sha = r15_live(out)
    plan = plan_document["selected"]
    configuration = plan_document["selected_config"]
    entries = configuration["max_entries"]
    minimum = configuration["min_input_bytes"]
    m = r10_at()
    # Retain exact historical verifier outputs. Their legacy "canonical"
    # labels apply only to MAIN/TREE; they cannot certify OBSERVED_MAIN.
    scope_path = out / "r66-r15-oracle-scope.json"
    try:
        m.finish(repo, ref, hist, root, out)
    finally:
        legacy = {}
        for name in ("r66-result.json", "r66-r10-result.json"):
            path = out / name
            if path.is_file():
                document = read(path)
                legacy[name] = dict(sha256=h(path.read_bytes()),
                                    status=document.get("status"),
                                    fixed_execution_root=MAIN, fixed_execution_tree=TREE,
                                    legacy_certification_labels_apply_to_fixed_root_only=True)
        put(scope_path, dict(fixed_execution_root=MAIN, fixed_execution_tree=TREE,
                             observed_main=OBSERVED_MAIN, observed_main_tree=OBSERVED_MAIN_TREE,
                             legacy_verifier_outputs=legacy, legacy_bytes_unchanged=True,
                             current_base_matches=False, current_main_certified=False,
                             canonical_scoped_live_reexecution_certified=False,
                             canonical_scoped_qualification_observed=False, **FLAGS))
    independent_oracle = fixed(I_SOURCE, I_BLOB)
    r = m.r9_at()
    current = independent_oracle.audit(m, r, root, out, boot(), os.environ["RUNNER_NAME"])
    prior = read(out / "r66-r10-independent-prior-audit.json")["prior"]
    need(current["oracle"]["raw"]["projection"] == prior["oracle"]["raw"]["projection"]
         and current["oracle"]["history"] == prior["oracle"]["history"],
         "retained_R10_semantic_projection")
    need(current["restored"] == prior["restored"], "retained_restore_observations")
    fresh_fields = ("old_request_sha256", "fresh_request_sha256", "old_intent_sha256",
                    "new_intent_sha256", "new_completion_sha256", "old_read_sha256",
                    "new_read_sha256", "raw_wire_sha256")
    for mode in MODES:
        need(all(current["fresh_raw"][mode][key] != prior["fresh_raw"][mode][key]
                 for key in fresh_fields), "fresh_actual_wire:" + mode)
    rows, cpus = {}, {}
    for mode in MODES:
        cycle = read(out / ("r65-cycle-" + mode + ".json"))
        cpus[mode] = cycle["total_cpu_usec"]
        need(cycle["limits"] == dict(cpu_usec=180000000, wall_ns=240000000000)
             and cycle["poll_interval_ms"] == 20 and 0 < cpus[mode] <= 180000000,
             "unchanged_whole_cycle_contract")
        for kind, sub in (("old", "crash"), ("fresh", "fresh")):
            directory = out / "reexecution/replay" / sub
            path = directory / ("r66-r15-parse-" + mode + ".json")
            result = read(path)
            shared = read(directory / ("r66-r9-shared-" + mode + ".json"))
            restored = read(directory / ("r66-r10-restore-" + mode + ".json"))
            need(result["kind"] == kind and result["mode"] == mode
                 and result["boot"] == shared["boot"] == restored["boot"] == boot()
                 and result["pid"] == shared["pid"] == restored["pid"]
                 and result["root_head"] == MAIN and result["root_tree"] == TREE
                 and result["plan"] == plan and result["plan_sha256"] == plan_sha
                 and result["source_pins"] == PARSE_SOURCES
                 and result["selected_sites"] == plan_document["accepted_sites"]
                 and result["selected_config"] == configuration
                 and result["worker_exception"] == shared["worker_exception"] == restored["worker_exception"]
                 and result["audit_error"] is None
                 and result["current_read_checks_skipped"] is result["canonical_checks_skipped"]
                 is result["qualification_results_cached"] is False
                 and all(result[k] == v for k, v in FLAGS.items()), "worker_evidence_binding")
            st, sh, re = result["stats"], shared["stats"], restored["stats"]
            need(st["calls"] == st["hits"] + st["misses"] + st["bypasses"]
                 and st["hits"] > 0 and st["original_rechecks"] > 0
                 and st["exact_immutable_input"] is st["fresh_mutable_output"]
                 is st["type_distinct_keys"] is st["default_json_only"] is True
                 and st["external_pickle_loaded"] is st["failed_parse_results_cached"]
                 is st["source_input_recorded"] is False, "parse_semantics")
            need(result["parse_bytes"] == PARSE_CAP
                 and result["parse_entries"] == st["max_entries"] == entries
                 and result["shared_bytes"] == m.SHARED_CAP - PARSE_CAP
                 and result["shared_entries"] == m.SHARED_ENTRIES - entries
                 and result["restore_bytes"] == m.RESTORE_CAP
                 and result["restore_entries"] == m.RESTORE_ENTRIES
                 and result["combined_cache_bytes"] == m.TOTAL
                 and result["combined_cache_entries"] == 512
                 and st["peak_accounted_cache_bytes"] <= PARSE_CAP
                 and sh["peak_accounted_cache_bytes"] <= m.SHARED_CAP - PARSE_CAP
                 and sh["entries"] <= m.SHARED_ENTRIES - entries
                 and st["entries"] <= entries
                 and st["min_input_bytes"] == minimum
                 and sum(x["peak_accounted_cache_bytes"] for x in (st, sh, re)) <= m.TOTAL
                 and sum(x["entries"] for x in (st, sh, re)) <= 512, "combined_budget")
            rows[kind + "-" + mode] = dict(report_sha256=h(path.read_bytes()), stats=st,
                                           shared_peak=sh["peak_accounted_cache_bytes"],
                                           restored_peak=re["peak_accounted_cache_bytes"])
    parent_audit = read(out / "r66-r15-parent-audit.json")
    need(parent_audit["exact_git_bytes"] is True
         and parent_audit["prior_R14_HOLD_retained"] is True
         and parent_audit["prior_R14_headroom_observed"] is False
         and parent_audit["prior_R14_headroom_target_usec"] == HEADROOM_TARGET
         and parent_audit["prior_R14_full_original_native_oracle_reconstructed"] is True
         and parent_audit["prior_R14_hard_resource_contract_pass"] is True
         and parent_audit["prior_R14_selection"]["configuration"] == dict(max_entries=64, min_input_bytes=4096)
         and parent_audit["prior_R14_whole_cycle_cpu_usec"] == dict(normal=145434127, optimized=145196882),
         "prior_obstructions_preserved")
    # Preserve the R11 additional research margin, separately from the hard
    # R65 resource contract. Passing one gate cannot stand in for the other.
    headroom = all(cpu <= HEADROOM_TARGET for cpu in cpus.values())
    audit_path = out / "r66-r15-cycle-audit.json"
    put(audit_path, dict(cpus_usec=cpus, headroom_target_usec=HEADROOM_TARGET,
                        headroom_observed=headroom, native_oracle_completed=True,
                        exact_R10_semantic_projection=True, exact_R10_restore_observations=True,
                        parse_reports=rows, raw_oracle=current, **FLAGS))
    need(headroom, "insufficient_cycle_headroom")
    # Construct the new result explicitly. Do not copy legacy certification
    # booleans into a record produced after main has advanced.
    result = dict(status="R66_R15_PARSE_SLOT_REBALANCE_FIXED_ROOT_LIVE_PASS",
                  fixed_execution_root=MAIN, fixed_execution_tree=TREE,
                  observed_main=OBSERVED_MAIN, observed_main_tree=OBSERVED_MAIN_TREE,
                  boot=boot(), runner=os.environ["RUNNER_NAME"],
                  selected_parse_policy=plan, parse_plan_sha256=plan_sha,
                  selected_parse_sites=plan_document["accepted_sites"], selected_parse_config=configuration,
                  prior_R13_NO_CHANGE_retained=True, prior_R14_headroom_failure_retained=True,
                  prior_R14_failure_members=755, prior_R14_selected_config=dict(max_entries=64, min_input_bytes=4096),
                  same_runner_R14_native_control_executed=False,
                  incremental_gain_over_R14_certified=False,
                  actual_parse_reports=rows, cycle_headroom_target_usec=HEADROOM_TARGET,
                  cycle_headroom_observed=True, whole_cycle_cpu_usec=cpus,
                  cycle_audit_sha256=h(audit_path.read_bytes()),
                  legacy_oracle_scope_sha256=h(scope_path.read_bytes()),
                  legacy_R10_result_sha256=h((out / "r66-r10-result.json").read_bytes()),
                  main_change_scope_sha256=h((out / "r66-r15-main-change-scope.json").read_bytes()),
                  fixed_root_live_reexecution_certified=True,
                  fixed_root_whole_cycle_budget_certified=True,
                  fixed_root_normal_optimized_semantics_exact=True,
                  fixed_root_scoped_operations_completed=2,
                  fixed_root_stale_request_refusals=2, fixed_root_nested_fault_refusals=3,
                  combined_cache_bytes=m.TOTAL, combined_cache_entries=512,
                  constructor_shadow_is_not_native_qualification=True,
                  heldout_event_split_only=True, heldout_input_disjoint=False,
                  current_base_matches=False, current_main_certified=False,
                  formal_compatibility_bridge_certified=False,
                  canonical_scoped_live_reexecution_certified=False,
                  canonical_scoped_qualification_observed=False,
                  independent_runner_certified=False, universal_speedup_certified=False,
                  active_now=False, future_only=True, resource_contract_changed=False, **FLAGS)
    put(out / "r66-r15-result.json", result)


def summary(out):
    m = r10_at()
    m.summary(out)
    rows = {}
    for mode in MODES:
        for kind, sub in (("old", "crash"), ("fresh", "fresh")):
            path = out / "reexecution/replay" / sub / ("r66-r15-parse-" + mode + ".json")
            rows[kind + "-" + mode] = dict(sha256=h(path.read_bytes()), report=read(path)) if path.is_file() else None
    put(out / "r66-r15-summary.json", dict(reports=rows, missing_reports_retained=True,
                                          canonical_scoped_live_reexecution_certified=False, **FLAGS))


if __name__ == "__main__":
    command = sys.argv[1]
    if command == "parent":
        parent(*(Path(x).resolve() for x in sys.argv[2:]))
    elif command in ("train", "heldout"):
        r15_observe(*(Path(x).resolve() for x in sys.argv[2:5]), sys.argv[5], command)
    elif command == "freeze":
        r15_freeze(*(Path(x).resolve() for x in sys.argv[2:]))
    elif command == "qualify":
        r15_qualify(Path(sys.argv[2]).resolve())
    elif command == "admit":
        r15_live(Path(sys.argv[2]).resolve())
    elif command in ("outer", "inner"):
        out = Path(sys.argv[4]).resolve()
        r15_live(out)
        m = r10_at()
        m.live_plan(out)
        m.HERE = HERE
        m.r9_at().cycle(command, *(Path(x).resolve() for x in sys.argv[2:5]),
                        sys.argv[5], int(sys.argv[6]), int(sys.argv[7]), *sys.argv[8:])
    elif command == "seal-worker":
        worker(sys.argv[2], *(Path(x).resolve() for x in sys.argv[3:6]), *sys.argv[6:])
    elif command == "finish":
        finish(*(Path(x).resolve() for x in sys.argv[2:]))
    elif command == "summary":
        summary(Path(sys.argv[2]).resolve())
    elif command == "selftest":
        print(json.dumps(parse_memo_selftest(), **KW))
    else:
        raise ValueError("command")

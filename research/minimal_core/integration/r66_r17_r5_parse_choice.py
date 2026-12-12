"""R66 R17 R5: honor the original R15 parse-selection NO_CHANGE outcome.

The admitted path calls the pinned, unmodified R15 live validator. The
disabled path revalidates the same current frozen/heldout evidence and keeps
the original rejected plan bytes. It does not retry measurements, lower the
five-percent gate, create a memo, replace json.loads, or release the fixed
8 MiB / 16-entry comparison reservation. Saved-evidence tests use explicit
historical context and never substitute the host boot or clock.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import statistics
import sys
import tempfile

HERE = Path(__file__).resolve()
R15_SOURCE = "r66_r15_parse_slot_rebalance.py"
R15_BLOB = "5fcbecba09bdc4c777ce155e0117c4acd2a4559a"
RESERVED_CONFIG = {"max_entries": 16, "min_input_bytes": 4096}
RESERVED_CAP = 8 * 1024 * 1024
FILES = ("r66-r15-frozen.json", "r66-r15-live-plan.json",
         "r66-r15-train-normal.json", "r66-r15-train-optimized.json",
         "r66-r15-heldout-normal.json", "r66-r15-heldout-optimized.json")
FLAGS = dict(authority=False, execution_permission=False, production_activation=False,
    current_native_execution_eligibility="HOLD", current_main_certified=False,
    independent_runner_certified=False, qualification_certified=False)
KW = dict(sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False)


def need(ok, reason):
    if not ok:
        raise ValueError("r66r17r5_parse_choice:" + reason)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def raw(value):
    return (json.dumps(value, **KW) + "\n").encode()


def _bytes(path):
    path = Path(path)
    need(path.is_file() and not path.is_symlink() and path.resolve() == path
         and path.stat().st_size <= 16 * 1024 * 1024, "bounded_exact_file:" + path.name)
    return path.read_bytes()


def r15_at():
    path = HERE.with_name(R15_SOURCE)
    need(blob(_bytes(path)) == R15_BLOB, "original_R15_source")
    spec = importlib.util.spec_from_file_location("r66r17r5_original_parse_R15", path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    need(module.PARSE_CAP == module._R15_PARSE_CAP == RESERVED_CAP
         and module._r15_config("capacity16_min4096") == RESERVED_CONFIG
         and module._R15_EXPERIMENT_SCOPE["original_margin_percent"] == 5,
         "unchanged_original_reservation_and_margin")
    return module


def empty_stats():
    """No memo exists. Ordinary parser invocation counts remain unobserved."""
    return dict(schema="r66-r17-r5-disabled-parse-stats-v1", calls=None,
        calls_status="UNOBSERVED", calls_observed=False, hits=0, misses=0,
        bypasses=None, original_rechecks=0, entries=0, evictions=0,
        accounted_cache_bytes=0, peak_accounted_cache_bytes=0,
        metadata_reserved_bytes=0, memo_created=False, json_loads_replaced=False,
        results_cached=False, qualification_results_cached=False,
        current_reads_skipped=False, active_sites=[], by_site={},
        reserved_config=dict(RESERVED_CONFIG), reserved_cap_bytes=RESERVED_CAP,
        reservation_is_observed_usage=False)


def _load(out):
    directory = Path(out).resolve()
    payloads = {name: _bytes(directory / name) for name in FILES}
    documents = {name: json.loads(data) for name, data in payloads.items()}
    need(all(type(value) is dict for value in documents.values()), "document_objects")
    return directory, payloads, documents


def _expected_plan(p, frozen, frozen_sha, comparisons, controls, heldout_receipts):
    chosen = frozen["selected"]
    accepted = chosen is not None and all(row["retained_with_margin"] for row in comparisons.values())
    configuration = p._r15_config(chosen) if accepted else None
    return dict(selected=chosen if accepted else None, selected_config=configuration,
        boot=frozen["boot"], runner=frozen["runner"], provisional=chosen,
        provisional_config=p._r15_config(chosen) if chosen else None,
        status="ADMITTED_FOR_BOUNDED_LIVE_TRIAL" if accepted else
               "NO_CHANGE" if chosen is None else "ROLLED_BACK",
        rollback_performed=chosen is not None and not accepted,
        comparisons=comparisons, control_comparisons=controls, frozen_sha256=frozen_sha,
        heldout_receipts=heldout_receipts, configuration_matrix=p._r15_matrix(),
        resource_contract=dict(p._R15_RESOURCE_CONTRACT),
        budget=p._r15_budget(configuration) if accepted else None,
        parse_sources=p.PARSE_SOURCES, capture_source=p._r15_capture_source(),
        accepted_sites=frozen["accepted_sites"], active_now=False, future_only=True,
        full_live_workload_observed=False, heldout_event_split_only=True,
        heldout_input_disjoint=False, canonical_scoped_live_reexecution_certified=False,
        independent_runner_certified=False, **p._R15_EXPERIMENT_SCOPE, **p.FLAGS)


def _match_plan(p, plan, frozen, frozen_sha, comparisons, controls, heldout_receipts):
    coordinates = {mode + "-" + order for mode in p._R15_MODES for order in p._R15_ORDERS}
    need(set(comparisons) == set(controls) == coordinates, "all_four_comparisons")
    for row in comparisons.values():
        old, new = row["original_cpu_ns"], row["candidate_cpu_ns"]
        need(type(old) is int and old > 0 and (new is None or type(new) is int and new > 0)
             and row["retained_with_margin"] is (new is not None and new * 100 <= old * 95),
             "unchanged_five_percent_margin")
    expected = _expected_plan(p, frozen, frozen_sha, comparisons, controls, heldout_receipts)
    need(raw(plan) == raw(expected), "exact_original_qualification_plan")
    if plan["selected"] is None:
        need(plan["selected_config"] is plan["budget"] is None
             and plan["status"] in ("ROLLED_BACK", "NO_CHANGE")
             and not all(row["retained_with_margin"] for row in comparisons.values()),
             "disabled_only_when_original_selection_rejected")
    return plan


def live(out):
    """Return the unmodified original plan and its actual SHA; current boot only."""
    directory, payloads, documents = _load(out)
    p = r15_at()
    original = documents["r66-r15-live-plan.json"]
    if original["selected"] is not None:
        # Never turn an error from the original admitted validator into NO_CHANGE.
        plan, plan_sha = p.r15_live(directory)
        need(raw(plan) == raw(original) and plan_sha == sha(payloads["r66-r15-live-plan.json"]),
             "unchanged_original_admitted_plan")
    else:
        frozen, frozen_sha = p._r15_frozen(directory, allow_missing_runner=True)
        comparisons, controls = p._r15_heldout_comparisons(
            directory, frozen, frozen_sha, allow_missing_runner=True)
        heldout_receipts = {mode: sha(payloads["r66-r15-heldout-" + mode + ".json"])
                            for mode in p._R15_MODES}
        plan = _match_plan(p, original, frozen, frozen_sha, comparisons, controls, heldout_receipts)
        need(plan["selected"] is None, "disabled_plan_not_promoted")
        plan_sha = sha(payloads["r66-r15-live-plan.json"])
    need(all(_bytes(directory / name) == data for name, data in payloads.items()),
         "plan_and_receipts_unchanged_during_validation")
    return plan, plan_sha


def admit(out):
    """Append a future-trial choice receipt; never rewrite the R15 plan."""
    directory = Path(out).resolve()
    plan, plan_sha = live(directory)
    enabled = plan["selected"] is not None
    result = dict(schema="r66-r17-r5-parse-choice-admission-v1",
        status="PARSE_CANDIDATE_RETAINED" if enabled else "ORIGINAL_PARSE_NO_CHANGE_RETAINED",
        original_R15_source_blob=R15_BLOB, original_plan_sha256=plan_sha,
        original_plan_status=plan["status"], selected=plan["selected"],
        selected_config=plan["selected_config"], provisional=plan["provisional"],
        boot=plan["boot"], runner=plan["runner"], parse_enabled_for_future_trial=enabled,
        reserved_config=dict(RESERVED_CONFIG), reserved_cap_bytes=RESERVED_CAP,
        reservation_retained_when_disabled=True, reservation_is_observed_usage=False,
        original_margin_percent=5, measurements_retried=False, margin_relaxed=False,
        original_plan_modified=False, memo_created_here=False, json_loads_replaced_here=False,
        full_original_native_oracle_required=True, full_original_native_oracle_completed=False,
        active_now=False, future_only=True, **FLAGS)
    path = directory / "r66-r17-r5-parse-choice-admission.json"
    with path.open("xb") as stream:
        stream.write(raw(result)); stream.flush(); os.fsync(stream.fileno())
    return result


def _saved_frozen(p, frozen, expected_boot, expected_runner):
    """Pure counterpart of original frozen contract with explicit saved context."""
    need(type(expected_boot) is str and bool(expected_boot)
         and type(expected_runner) is str and bool(expected_runner)
         and frozen["boot"] == expected_boot and frozen["runner"] == expected_runner,
         "saved_frozen_identity")
    chosen = frozen["selected"]
    need(chosen is None or chosen in p._R15_SELECTABLE, "saved_frozen_selected")
    need(frozen["selected_config"] == (p._r15_config(chosen) if chosen else None)
         and frozen["configuration_matrix"] == p._r15_matrix()
         and frozen["capture_source"] == p._r15_capture_source()
         and frozen["parse_sources"] == p.PARSE_SOURCES
         and frozen["resource_contract"] == p._R15_RESOURCE_CONTRACT
         and frozen["finite_executable_candidates"] == list(p._R15_SELECTABLE)
         and frozen["controls"] == list(p._R15_CONTROLS)
         and frozen["active_now"] is False and frozen["future_only"] is True
         and frozen["rollback_performed"] is False
         and frozen["status"] == ("PROVISIONAL" if chosen else "NO_CHANGE")
         and frozen["heldout_event_split_only"] is True
         and frozen["heldout_input_disjoint"] is False
         and frozen["full_live_workload_observed"] is False
         and all(frozen[key] == value for key, value in p._R15_EXPERIMENT_SCOPE.items())
         and all(frozen[key] == value for key, value in p.FLAGS.items()), "saved_frozen_scope")


def _saved_report(p, report, mode, phase, policies, expected_boot, expected_runner):
    """Original report contracts, with caller-supplied historical identity."""
    need(report["mode"] == mode and report["phase"] == phase
         and report["boot"] == expected_boot and report["runner"] == expected_runner
         and report["root"] == p.MAIN and report["tree"] == p.TREE
         and report["parse_sources"] == p.PARSE_SOURCES
         and report["capture_source"] == p._r15_capture_source()
         and report["configuration_matrix"] == p._r15_matrix()
         and report["measured_policies"] == list(policies)
         and report["controls"] == list(p._R15_CONTROLS)
         and report["resource_contract"] == p._R15_RESOURCE_CONTRACT
         and set(report["observations"]) == set(p._R15_ORDERS)
         and 0 < len(report["selected_sites"]) <= 16
         and len(set(report["selected_sites"])) == len(report["selected_sites"])
         and set(report["selected_sites"]) <= set(p.PARSE_SOURCES)
         and report["trace"]["actual_constructor_observation"] is True
         and report["trace"]["full_live_workload_observed"] is False
         and report["full_live_workload_observed"] is False
         and report["heldout_event_split_only"] is True
         and report["heldout_input_disjoint"] is False and report["active_now"] is False
         and all(report[key] == value for key, value in p._R15_EXPERIMENT_SCOPE.items())
         and all(report[key] == value for key, value in p.FLAGS.items()), "saved_report_scope")
    if phase == "train":
        d = report["train_diagnostics"]
        need(d["train_only"] is True and d["used_for_selection"] is False
             and d["raw_inputs_persisted"] is False and d["events"] == report["observed_events"],
             "saved_training_scope")
    else:
        need(report["train_diagnostics"] is None, "saved_heldout_scope")
    for measurements in report["observations"].values():
        need(set(measurements) == set(policies), "saved_measured_policies")
        for name, measured in measurements.items():
            configuration, trials = p._r15_config(name), measured["trials"]
            need(measured["configuration"] == configuration
                 and measured["selectable"] is (name in p._R15_SELECTABLE)
                 and len(trials) == p._R15_TRIALS
                 and measured["median_cpu_ns"] == int(statistics.median(row["cpu_ns"] for row in trials))
                 and all(row["cpu_ns"] > 0 and row["exact_results"] == report["observed_events"]
                         and row["timing_batches"] > 0 for row in trials), "saved_measurement_trials")
            if configuration is None:
                need(all(row["stats"] is None for row in trials), "saved_original_control")
            else:
                need(all(row["stats"]["calls"] == report["candidate_observed_events"]
                         and row["untrained_site_bypasses"] + row["stats"]["calls"] == report["observed_events"]
                         and row["stats"]["failures"] == row["stats"]["unknown_site_calls"] == 0
                         and row["stats"]["entries"] <= configuration["max_entries"]
                         and row["stats"]["max_entries"] == configuration["max_entries"]
                         and row["stats"]["min_input_bytes"] == configuration["min_input_bytes"]
                         and row["stats"]["cap_bytes"] == p._R15_PARSE_CAP
                         and row["stats"]["peak_accounted_cache_bytes"] <= p._R15_PARSE_CAP
                         for row in trials), "saved_cache_contract")


def _audit_saved_documents(p, documents, payloads, expected_boot, expected_runner):
    frozen = documents["r66-r15-frozen.json"]
    plan = documents["r66-r15-live-plan.json"]
    frozen_sha = sha(payloads["r66-r15-frozen.json"])
    _saved_frozen(p, frozen, expected_boot, expected_runner)
    chosen = frozen["selected"]
    comparisons, controls = {}, {}
    for mode in p._R15_MODES:
        prior = documents["r66-r15-train-" + mode + ".json"]
        report = documents["r66-r15-heldout-" + mode + ".json"]
        _saved_report(p, prior, mode, "train", p._R15_POLICIES, expected_boot, expected_runner)
        _saved_report(p, report, mode, "heldout", p._R15_CONTROLS + ((chosen,) if chosen else ()),
                      expected_boot, expected_runner)
        need(frozen["training_receipts"][mode] == sha(payloads["r66-r15-train-" + mode + ".json"])
             and report["frozen_plan_sha256"] == frozen_sha
             and report["selected_sites"] == prior["selected_sites"] == frozen["accepted_sites"]
             and report["training_pin"] == prior["training_pin"]
             and report["site_counts"] == prior["site_counts"]
             and report["trace"]["trace_sha256"] == prior["trace"]["trace_sha256"],
             "saved_heldout_binding")
        for order, measured in report["observations"].items():
            old = measured["original"]["median_cpu_ns"]
            new = measured[chosen]["median_cpu_ns"] if chosen else None
            comparisons[mode + "-" + order] = dict(original_cpu_ns=old, candidate_cpu_ns=new,
                retained_with_margin=new is not None and new * 100 <= old * 95)
            controls[mode + "-" + order] = dict(original_cpu_ns=old,
                capacity64_min4096_cpu_ns=measured["capacity64_min4096"]["median_cpu_ns"])
    heldout_receipts = {mode: sha(payloads["r66-r15-heldout-" + mode + ".json"])
                        for mode in p._R15_MODES}
    return _match_plan(p, plan, frozen, frozen_sha, comparisons, controls, heldout_receipts)


def audit_saved(out, *, expected_boot, expected_runner):
    """Historical validation only; this API never issues a current live plan."""
    _, payloads, documents = _load(out)
    plan = _audit_saved_documents(r15_at(), documents, payloads, expected_boot, expected_runner)
    return dict(schema="r66-r17-r5-saved-parse-choice-v1", original_R15_source_blob=R15_BLOB,
        original_plan_sha256=sha(payloads["r66-r15-live-plan.json"]),
        status=plan["status"], selected=plan["selected"], selected_config=plan["selected_config"],
        historical_boot=expected_boot, historical_runner=expected_runner,
        comparisons=plan["comparisons"], current_live_admission=False,
        historical_context_not_substituted_for_current_boot=True,
        source_files={name: dict(sha256=sha(data), bytes=len(data)) for name, data in payloads.items()},
        original_native_oracle_executed=False, **FLAGS)


_SAVED_CASES = {
    "R4": dict(boot="efd16a2e-26ce-4f63-8dd7-46b140e9c749", runner="GitHub Actions 1000449235",
        expected_status="ROLLED_BACK", hashes={
            "r66-r15-frozen.json": "78edb142459b4a2e030dfe9534fb4f3b9ab172b13c16f635ae4e72d18939f1ca",
            "r66-r15-live-plan.json": "d65e9d81cb7a9ed249d5ecf879a8047fc268466ad724feb85b4f8921846b103e",
            "r66-r15-train-normal.json": "55a3dc114c895f0922d4974dfa0950677990478e1b5cf7ed91f54fe991617a21",
            "r66-r15-train-optimized.json": "8f6b4a6aa3714561fcc400e2757d25f305035eed0d2f5e1cb53b60b897dc50aa",
            "r66-r15-heldout-normal.json": "41be498442054f713ba789e4ebd379f41e14c0d6bb740ffd741cb3151f1386c6",
            "r66-r15-heldout-optimized.json": "e8fb0322e14c5cb6ebfb97d89478c97a06ebfb806ace7db7ab381113644b82f3"}),
    "R3": dict(boot="f3faae34-2d2a-4686-9f8b-59aed36e642d", runner="GitHub Actions 1000449234",
        expected_status="ADMITTED_FOR_BOUNDED_LIVE_TRIAL", hashes={
            "r66-r15-frozen.json": "2d351c3621a5d65aed0968d8881c097d300590b574064c4fcb0c9843805fe745",
            "r66-r15-live-plan.json": "88d71ba80d0db8610b73aec0e410166feae939a54c2bceb8ed6f1648e3ba5d3b",
            "r66-r15-train-normal.json": "0a55062e8fdc53fc00fced837be4dd79b1692f834f06aae415e56cfc821a8cf6",
            "r66-r15-train-optimized.json": "325f7351811e3932503db633f72806b5484b8b748c8c3f9ec8b536a221bf67f6",
            "r66-r15-heldout-normal.json": "e07add277ef2d7bb0628a0edfc8235d1c9a90cb49697e0cae031cefbc480825b",
            "r66-r15-heldout-optimized.json": "d02e6e9d4c047ea4a7c89b1c9bef23760701bbd6fcab53ac27c538142a8f4306"})}


def _current_metadata_copy(p, documents):
    """Mechanism fixture only: copied observations with fresh identity/hash links."""
    copied = copy.deepcopy(documents)
    for value in copied.values():
        value["boot"] = p.boot()
        value["runner"] = "MECHANISM_ONLY_PARSE_CHOICE"
    frozen = copied["r66-r15-frozen.json"]
    frozen["training_receipts"] = {mode: sha(raw(copied["r66-r15-train-" + mode + ".json"]))
                                    for mode in p._R15_MODES}
    frozen_sha = sha(raw(frozen))
    for mode in p._R15_MODES:
        copied["r66-r15-heldout-" + mode + ".json"]["frozen_plan_sha256"] = frozen_sha
    plan = copied["r66-r15-live-plan.json"]
    plan["frozen_sha256"] = frozen_sha
    plan["heldout_receipts"] = {mode: sha(raw(copied["r66-r15-heldout-" + mode + ".json"]))
                                 for mode in p._R15_MODES}
    return copied


def selftest(actual_r4, actual_r3):
    """Actual saved bytes, negative mutations, then explicitly marked API fixtures."""
    p = r15_at()
    observed, refused, current_fixtures = {}, {}, {}
    original_loads = json.loads
    for name, directory in (("R4", actual_r4), ("R3", actual_r3)):
        case = _SAVED_CASES[name]
        directory, payloads, documents = _load(directory)
        need({key: sha(data) for key, data in payloads.items()} == case["hashes"],
             "actual_saved_case_bytes:" + name)
        observed[name] = audit_saved(directory, expected_boot=case["boot"], expected_runner=case["runner"])
        need(observed[name]["status"] == case["expected_status"], "actual_saved_outcome:" + name)
        # Changes are applied to parsed copies after original-byte verification.
        mutations = {
            "relaxed_margin": ("r66-r15-live-plan.json", ("original_margin_percent",), 4),
            "invented_budget": ("r66-r15-live-plan.json", ("budget",), {"parse_bytes": 1}),
            "wrong_plan_boot": ("r66-r15-live-plan.json", ("boot",), "another-boot"),
            "wrong_plan_runner": ("r66-r15-live-plan.json", ("runner",), "another-runner"),
            "wrong_frozen_source": ("r66-r15-frozen.json", ("capture_source", "blob"), "0" * 40),
            "wrong_frozen_selected": ("r66-r15-frozen.json", ("selected",), "capacity64_min4096"),
            "wrong_heldout_receipt": ("r66-r15-live-plan.json", ("heldout_receipts", "normal"), "0" * 64),
            "wrong_training_receipt": ("r66-r15-frozen.json", ("training_receipts", "normal"), "0" * 64),
            "wrong_heldout_boot": ("r66-r15-heldout-normal.json", ("boot",), "another-boot"),
            "wrong_heldout_median": ("r66-r15-heldout-normal.json", ("observations", "observed", "original", "median_cpu_ns"), 1),
            "authority_promotion": ("r66-r15-live-plan.json", ("authority",), True),
            "inactive_changed": ("r66-r15-live-plan.json", ("active_now",), True),
            "relaxed_resource_limit": ("r66-r15-frozen.json", ("resource_contract", "cpu_limit_seconds"), 181),
        }
        if name == "R4":
            mutations.update(
                threshold_lie=("r66-r15-live-plan.json", ("comparisons", "optimized-reversed", "retained_with_margin"), True),
                forced_admission=("r66-r15-live-plan.json", ("selected",), "capacity16_min4096"),
                rollback_erased=("r66-r15-live-plan.json", ("rollback_performed",), False),
                status_promoted=("r66-r15-live-plan.json", ("status",), "ADMITTED_FOR_BOUNDED_LIVE_TRIAL"))
        else:
            mutations["arbitrary_disable"] = ("r66-r15-live-plan.json", ("selected",), None)
        for label, (filename, keys, value) in mutations.items():
            changed = copy.deepcopy(documents)
            target = changed[filename]
            for key in keys[:-1]:
                target = target[key]
            target[keys[-1]] = value
            try:
                _audit_saved_documents(p, changed, payloads, case["boot"], case["runner"])
            except (ValueError, KeyError, TypeError) as exc:
                refused[name + ":" + label] = str(exc)
            else:
                raise ValueError("r66r17r5_parse_choice:mutation_accepted:" + name + ":" + label)
        # Test the actual current live API without substituting p.boot or the
        # host clock. These copied metadata fixtures are not Native evidence.
        copied = _current_metadata_copy(p, documents)
        old_runner = os.environ.pop("RUNNER_NAME", None)
        try:
            with tempfile.TemporaryDirectory(prefix="r17r5-parse-choice-mechanism-") as tmp:
                folder = Path(tmp).resolve()
                for filename, document in copied.items():
                    (folder / filename).write_bytes(raw(document))
                plan, plan_sha = live(folder)
                need(raw(plan) == raw(copied["r66-r15-live-plan.json"])
                     and plan_sha == sha((folder / "r66-r15-live-plan.json").read_bytes()),
                     "actual_current_api_preserves_plan:" + name)
                admission = admit(folder)
                need(admission["original_plan_sha256"] == plan_sha
                     and admission["reserved_config"] == RESERVED_CONFIG
                     and admission["reserved_cap_bytes"] == RESERVED_CAP,
                     "future_trial_receipt:" + name)
                os.environ["RUNNER_NAME"] = "WRONG_MECHANISM_RUNNER"
                try:
                    live(folder)
                except ValueError:
                    pass
                else:
                    raise ValueError("r66r17r5_parse_choice:wrong_current_runner_accepted")
                finally:
                    os.environ.pop("RUNNER_NAME", None)
                current_fixtures[name] = dict(status=plan["status"], runner_environment_absent=True,
                    original_plan_unchanged=True, admission_append_only=True,
                    wrong_runner_rejected=True, current_boot_read_normally=True,
                    copied_metadata_mechanism_only=True, native_evidence_created=False)
        finally:
            if old_runner is not None:
                os.environ["RUNNER_NAME"] = old_runner
        need(all(_bytes(directory / filename) == data for filename, data in payloads.items()),
             "actual_saved_case_unmodified:" + name)
    disabled = empty_stats()
    need(disabled["calls"] is None and disabled["calls_status"] == "UNOBSERVED"
         and disabled["entries"] == disabled["hits"] == disabled["original_rechecks"]
         == disabled["peak_accounted_cache_bytes"] == 0
         and disabled["memo_created"] is disabled["json_loads_replaced"] is False
         and json.loads is original_loads, "disabled_no_invented_usage_or_dispatch")
    return dict(schema="r66-r17-r5-parse-choice-selftest-v1", status="PASS",
        original_R15_source_blob=R15_BLOB, actual_saved_cases=observed,
        rejected_mutations=refused, current_api_metadata_fixtures=current_fixtures,
        disabled_stats=disabled, original_R15_source_modified=False,
        current_boot_or_clock_substituted=False, native_executed=False,
        native_evidence_created=False, original_native_oracle_executed=False,
        performance_certified=False, **FLAGS)


if __name__ == "__main__":
    if len(sys.argv) == 3 and sys.argv[1] == "admit":
        result = admit(Path(sys.argv[2]))
    elif len(sys.argv) == 4 and sys.argv[1] == "selftest":
        result = selftest(Path(sys.argv[2]), Path(sys.argv[3]))
    else:
        raise SystemExit("usage: admit OUT | selftest ACTUAL_R4 ACTUAL_R3")
    print(json.dumps(result, **KW))

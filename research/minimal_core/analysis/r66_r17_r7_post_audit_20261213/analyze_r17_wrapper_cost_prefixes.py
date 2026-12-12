"""Analyze saved R17 R7 Wrapper prefixes; no Native execution or cache tuning.

Usage: python3 -B analyze_r17_wrapper_cost_prefixes.py ARTIFACT --output NEW.json
Optional --receipt RECEIPT verifies hashes of every artifact file actually read.
Missing, censored and obstructed observations remain explicit. CPU timers from
nested scopes are never added, and no causal speedup is certified by this script.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import argparse
import ast
import hashlib
import importlib.util
import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve()
DEFAULT_SOURCES = HERE.parent.parent / "candidate/research/minimal_core/integration"
MAIN_NAME = "r66_r17_r7_native_child_restoration.py"
MAIN_BLOB = "6acac033dc47a5d92281daf451ad7ee4723a5136"
PINS = {
    "wrapper": ("r66_r17_r6_wrapper_cost_observer.py", "c02bc6922d7f239222a530db69f79b89da12a563"),
    "checkpoints": ("r66_r17_r6_parent_cost_checkpoints.py", "73f68be98be07d60aae416100ccd74b2646b5c5d"),
    "cost": ("r66_r17_r7_cost_audit.py", "0f102cfa8bc98f07f79eb9af144f47293daa36a2"),
    "trials": ("r66_r17_r7_trial_audit.py", "9c767502a2b3259db0254f56cfa17bc0ba6dd3a9"),
    "selector": ("r66_r17_r4_child_selection.py", "f48ec03f971ccb3bfebbcfb84a4345ac3a8b9b8f"),
}
MODES = ("normal", "optimized")
KINDS = (("old", "crash"), ("fresh", "fresh"))
COUNTERS = ("hits", "misses", "bypasses", "evictions", "cross_site_hits", "periodic_and_overlap_rechecks")
RESOURCES = ("entries", "accounted_cache_bytes", "peak_accounted_cache_bytes")
KW = dict(ensure_ascii=False, sort_keys=True, indent=2, allow_nan=False)


def need(ok, reason):
    if not ok:
        raise ValueError(reason)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def unique_object(pairs):
    answer = {}
    for key, value in pairs:
        need(key not in answer, "duplicate_JSON_key:" + key)
        answer[key] = value
    return answer


def decode(data):
    return json.loads(data, object_pairs_hook=unique_object,
        parse_constant=lambda value: (_ for _ in ()).throw(ValueError("nonfinite_JSON:" + value)))


class Evidence:
    def __init__(self, root):
        self.root, self.files = root, {}

    def data(self, path, limit=16 * 1024 * 1024):
        path = Path(path)
        need(path.is_file() and not path.is_symlink() and path.resolve() == path
             and path.stat().st_size <= limit, "bounded_regular_file:" + str(path))
        data = path.read_bytes()
        name = path.relative_to(self.root).as_posix() if path.is_relative_to(self.root) else str(path)
        self.files[name] = dict(path=name, bytes=len(data), sha256=sha(data), git_blob=blob(data))
        return data

    def document(self, path):
        value = decode(self.data(path))
        need(type(value) is dict, "JSON_object:" + str(path))
        return value

    def optional(self, path):
        return self.document(path) if path.exists() else None

    def stream(self, path, policy):
        data = self.data(path, policy["limit_bytes"])
        need(data.endswith(b"\n"), "complete_JSONL_lines:" + str(path))
        rows = [decode(line) for line in data.splitlines()]
        need(1 <= len(rows) <= policy["limit_records"] and all(type(row) is dict for row in rows), "bounded_JSONL_rows")
        return rows


def validators(directory, evidence):
    data = evidence.data(directory / MAIN_NAME)
    need(blob(data) == MAIN_BLOB, "pinned_R7_main")
    constants = {}
    for node in ast.parse(data).body:
        if isinstance(node, ast.Assign) and len(node.targets) == 1 and isinstance(node.targets[0], ast.Name):
            try:
                constants[node.targets[0].id] = ast.literal_eval(node.value)
            except (ValueError, TypeError):
                pass
    for name, expected in constants["HELPER_PINS"].items():
        need(blob(evidence.data(directory / name)) == expected, "main_helper_pin:" + name)
    modules = {}
    for key, (name, expected) in PINS.items():
        path = directory / name
        need(blob(evidence.data(path)) == expected, "validator_pin:" + name)
        spec = importlib.util.spec_from_file_location("r17_wrapper_analysis_" + key, path)
        module = importlib.util.module_from_spec(spec)
        sys.modules[spec.name] = module
        spec.loader.exec_module(module)
        modules[key] = module
    return constants, modules


def cost_summary(report):
    metrics = {name: dict(row, cpu_seconds=row["cpu_ns"] / 1e9,
        cpu_ns_per_observed_call=row["cpu_ns"] / row["calls"] if row["calls"] else None)
        for name, row in report["metrics"].items()}
    stats = report["original_shared_stats"]
    return dict(metrics=metrics, sites=report["sites"],
        original_shared_counters=None if stats is None else {key: stats[key] for key in COUNTERS},
        current_cache_resources=None if stats is None else {key: stats[key] for key in RESOURCES},
        shared_cap_bytes=report["shared_cap_bytes"], shared_entry_limit=report["shared_entry_limit"],
        shared_nested_original_cpu_ns=report["shared_nested_original_cpu_ns"],
        shared_inclusive_minus_nested_ns=report["shared_inclusive_minus_nested_ns"],
        residual_is_copy_CPU=False, residual_is_exclusive_original_CPU=False,
        residual_scope="Shared bookkeeping, observer costs and other unseparated work",
        parser_cpu_ns=None, copy_cpu_ns=None, parser_copy_status=report["parser_copy_status"],
        process_cpu_since_install_ns=report["process_cpu_since_install_ns"], setup_cpu_ns=report["setup_cpu_ns"],
        progress_cpu_ns=report["progress_cpu_ns"], progress_calls=report["progress_calls"], progress_pending=report["progress_pending"],
        progress_CPU_excluded_from_shared_inclusive=report["progress_CPU_excluded_from_shared_inclusive"],
        progress_CPU_included_in_outer_envelope=report["progress_CPU_included_in_outer_envelope"],
        other_observer_overhead_cpu_ns=None, other_observer_overhead_status=report["other_observer_overhead_status"],
        source_pins=report["source_pins"], source_bindings=report["source_bindings"],
        observer_blob=report["observer_blob"], observer_sha256=report["observer_sha256"],
        timer_scope=report["timer_scope"], timers_added=False)


def cycle_records(evidence, outcomes, module):
    answer = {}
    for trial, directory in (("candidate", evidence.root), ("control", evidence.root / "r17-control-evidence")):
        answer[trial] = {}
        for mode in MODES:
            path = directory / ("r65-cycle-" + mode + ".json")
            row = dict(status="NO_DATA", present=path.exists(), original_native_oracle_completed=False)
            if path.exists():
                try:
                    raw = evidence.document(path)
                    collected = outcomes.get("trials", {}).get(trial, {}).get(mode) if outcomes else None
                    if collected is None:
                        collected = evidence.optional(evidence.root / ("r66-r17-r4-cycle-" + trial + "-" + mode + ".json"))
                    need(collected is not None, "NO_DATA_saved_launcher_outcome")
                    need(collected["cycle_sha256"] == sha(evidence.data(path)), "collector_cycle_hash")
                    row = module.inspect_cycle(raw, mode, collected["boot"], collected["exit_code"])
                    row.update(present=True, saved_boot=raw["boot"], raw_file_sha256=sha(evidence.data(path)), saved_collector_binding=True)
                except Exception as error:
                    row.update(status="UNVERIFIED_CYCLE_RECORD", obstruction=type(error).__name__ + ": " + str(error))
            answer[trial][mode] = row
    return answer


def wrapper_stream(path, trial, mode, kind, cycle, main, modules, evidence, saved_cost, outcomes):
    rows = evidence.stream(path, modules["checkpoints"].POLICY)
    context = rows[0]["context"]
    need(context["trial"] == trial and context["mode"] == mode and context["kind"] == kind
         and context["root_head"] == main["MAIN"] and context["root_tree"] == main["TREE"]
         and context["main_blob"] == MAIN_BLOB and context["helper_source_blobs"] == main["HELPER_PINS"], "parent_source_context")
    need(path.name == "r66-r17-r6-parent-cost-" + mode + "-" + str(context["pid"]) + ".jsonl", "filename_PID")
    schedule = modules["checkpoints"].validate_rows(rows, context, allow_obstruction=True)
    trial_root = evidence.root if trial == "candidate" else evidence.root / "r17-control-evidence"
    plan_path, parse_path = trial_root / "r66-r17-child-live-plan.json", trial_root / "r66-r15-live-plan.json"
    need(context["child_plan_sha256"] == sha(evidence.data(plan_path))
         and context["parse_plan_sha256"] == sha(evidence.data(parse_path)), "local_plan_bytes")
    plan = evidence.document(plan_path)
    configuration = plan["selected_config"] if trial == "candidate" else dict(cap_bytes=0, max_entries=0, audit_every=16)
    budget = modules["selector"].budget(configuration)
    marker = evidence.document(trial_root / "r66-r17-trial.json")
    need(marker["trial"] == trial and marker["boot"] == context["boot"]
         and marker["plan_sha256"] == context["child_plan_sha256"], "prepared_trial_marker")
    if outcomes:
        need(outcomes["boot"] == context["boot"] and outcomes["main_blob"] == MAIN_BLOB
             and outcomes["helper_source_blobs"] == context["helper_source_blobs"]
             and outcomes["plan_sha256"] == context["child_plan_sha256"]
             and outcomes["parse_plan_sha256"] == context["parse_plan_sha256"], "collector_context")
    previous, valid = None, []
    for row in rows:
        if row["wrapper_cost"] is None:
            need(row["snapshot_report_compact"] is True and row["observation_obstruction"] is not None, "compact_obstruction")
            continue
        cost = row["wrapper_cost"]
        need(cost["mode"] == mode and cost["shared_cap_bytes"] == budget["shared_bytes"]
             and cost["shared_entry_limit"] == budget["shared_entries"], "report_mode_and_budget")
        modules["wrapper"].validate_report(cost, context["pid"], expected_thread=context["thread_id"],
            previous=previous, expected_observer_blob=PINS["wrapper"][1])
        need(cost["observer_sha256"] == sha(evidence.data(Path(modules["wrapper"].__file__).resolve())), "observer_SHA256")
        if cycle.get("saved_collector_binding"):
            need(context["boot"] == cycle["saved_boot"] and cycle["start_ns"] <= row["monotonic_ns"] <= cycle["end_ns"], "saved_cycle_scope")
        previous = cost
        valid.append(row)
    need(valid, "NO_DATA_valid_wrapper_snapshot")
    latest = valid[-1]
    joined, binding_errors = dict(current_source_and_plan_bytes=True,
        saved_cycle_bound=cycle.get("saved_collector_binding", False), original_context_joined=False,
        saved_cost_audit_pair_bound=False), []
    child_paths = sorted(path.parent.glob("r66-r17-child-" + mode + "-*.jsonl"))
    if len(child_paths) == 1:
        try:
            child_rows = evidence.stream(child_paths[0], dict(limit_bytes=2*1024*1024, limit_records=128))
            identity = child_rows[0]["identity"]
            scope, context_files = modules["cost"].partial_native_scope(path.parent, mode, kind)
            modules["cost"].identity_join(identity, context, scope)
            for item in context_files:
                need(sha(evidence.data(path.parent / item["path"])) == item["sha256"], "original_context_file")
            joined.update(original_context_joined=True, original_context_files=context_files,
                          original_context_scope=scope, child_identity=identity)
        except Exception as error:
            binding_errors.append("original_context_join: " + str(error))
    if saved_cost and saved_cost.get("status") == "PREFIX_COST_OBSERVATIONS_REDERIVED":
        try:
            pair = saved_cost["parent_child_pairs"][trial + "-" + mode + "-" + kind]
            need(saved_cost["audit_source_blob"] == PINS["cost"][1]
                 and pair["parent_context"] == context and pair["parent_stream"]["sha256"] == sha(evidence.data(path))
                 and pair["wrapper_cost_latest"] == rows[-1]["wrapper_cost"]
                 and saved_cost["main_blob"] == MAIN_BLOB and saved_cost["helper_source_blobs"] == main["HELPER_PINS"], "saved_cost_pair")
            joined.update(saved_cost_audit_pair_bound=True, saved_cost_audit_verification_head=saved_cost["verification_head"])
        except Exception as error:
            binding_errors.append("saved_cost_pair: " + str(error))
    final_path = path.parent / ("r66-r17-parent-" + mode + ".json")
    final_summary, final_obstruction = None, None
    if final_path.exists():
        try:
            final = evidence.document(final_path)
            need(all(final[key] == context[key] for key in ("pid", "boot", "kind", "mode", "trial", "root_head", "root_tree"))
                 and final["helper_source_blobs"] == context["helper_source_blobs"] and final["parent_cost_prefix_file"] == path.name
                 and final["parse_plan_sha256"] == context["parse_plan_sha256"]
                 and final["child_plan_sha256"] == context["child_plan_sha256"], "final_context")
            modules["wrapper"].validate_report(final["wrapper_cost_observation"], context["pid"],
                expected_thread=context["thread_id"], previous=latest["wrapper_cost"], expected_observer_blob=PINS["wrapper"][1])
            final_summary = dict(source_file=final_path.name, worker_exception=final["worker_exception"],
                worker_cpu_ns=final["worker_cpu_ns"], cost=cost_summary(final["wrapper_cost_observation"]))
        except Exception as error:
            final_obstruction = str(error)
    best = final_summary["cost"] if final_summary else cost_summary(latest["wrapper_cost"])
    return dict(status="OBSERVED_WRAPPER_PREFIX", trial=trial, mode=mode, kind=kind, context=context,
        context_binding=joined, context_binding_obstructions=binding_errors, source_file=path.relative_to(evidence.root).as_posix(),
        records=len(rows), valid_cost_snapshots=len(valid), schedule_validation=schedule,
        terminal_record_observed=rows[-1]["terminal"], terminal_event=rows[-1]["event"] if rows[-1]["terminal"] else None,
        observation_obstructions=sorted({row["observation_obstruction"] for row in rows if row["observation_obstruction"]}),
        last_usable_sequence=latest["sequence"], last_usable_monotonic_ns=latest["monotonic_ns"],
        last_record_monotonic_ns=rows[-1]["monotonic_ns"],
        observed_parent_process_cpu_ns=dict(first=rows[0]["process_cpu_ns"], last=rows[-1]["process_cpu_ns"]),
        checkpoint_cpu_ns_before_last_record=rows[-1]["checkpoint_cpu_ns_before"],
        last_checkpoint_IO_cost_excluded_from_its_own_counter=True,
        latest_prefix_cost=cost_summary(latest["wrapper_cost"]), final_parent=final_summary,
        final_parent_file_present=final_path.exists(), final_parent_obstruction=final_obstruction,
        selected_summary_source="final_parent_report" if final_summary else "latest_valid_prefix",
        selected_cost_summary=best, budget=budget,
        snapshot_scope="since observer installation to selected report; terminal is not a full Native cycle certificate",
        prefix_only=True, complete_lifetime_claimed=False, whole_cycle_record_status=cycle["status"],
        whole_cycle_completed_record=cycle["status"] == "FULL_CYCLE_RECORD", causal_speedup_certified=False)


def completed_workload(root, result, cycles, evidence, main):
    conditions = ("candidate_original_native_oracle_completed", "control_original_native_oracle_completed",
                  "cross_trial_semantic_equality_certified", "completed_control_performance_available")
    answer = dict(established=False, causal_speedup_certified=False,
                  reason="NO_DATA_matching_completed_workload_and_original_oracles")
    if not result or not all(result.get(key) is True for key in conditions):
        return answer
    need(result["main_blob"] == MAIN_BLOB and result["source_pins"] == main["HELPER_PINS"], "result_source")
    need(all(cycles[t][m]["status"] == "FULL_CYCLE_RECORD" for t in ("control", "candidate") for m in MODES), "full_cycle_records")
    paths = {"candidate":root/"r66-r17-trial-audit.json", "control":root/"r17-control-evidence/r66-r17-trial-audit.json"}
    need(sha(evidence.data(paths["candidate"])) == result["trial_audit_sha256"]
         and sha(evidence.data(paths["control"])) == result["control_audit_sha256"], "native_audit_hashes")
    audits = {name:evidence.document(path) for name,path in paths.items()}
    need(all(row["original_native_oracle_completed"] is True and row["trial"] == name
             and row["boot"] == result["boot"] for name,row in audits.items()), "saved_native_oracle_completed")
    need(audits["candidate"]["raw_oracle"]["oracle"]["raw"]["projection"]
         == audits["control"]["raw_oracle"]["oracle"]["raw"]["projection"], "saved_completed_projection")
    return dict(established=True, reason="Exact saved full-cycle/oracle records and equal projection",
                saved_records_only=True, original_native_oracle_reexecuted=False, causal_speedup_certified=False)


def analyze(root, source_dir, receipt_path=None):
    need(root.is_dir() and root.resolve() == root and not root.is_symlink(), "artifact_directory")
    evidence = Evidence(root)
    main, modules = validators(source_dir, evidence)
    outcomes = evidence.optional(root / "r66-r17-r4-trial-outcomes.json")
    saved_cost = evidence.optional(root / "r66-r17-r6-cost-audit.json")
    result = evidence.optional(root / "r66-r17-result.json")
    cycles = cycle_records(evidence, outcomes, modules["trials"])
    rows = {}
    for trial, directory in (("control", root/"r17-control-evidence"), ("candidate", root)):
        for mode in MODES:
            for kind, sub in KINDS:
                key = trial + "-" + mode + "-" + kind
                matches = sorted((directory/"reexecution/replay"/sub).glob("r66-r17-r6-parent-cost-"+mode+"-*.jsonl"))
                rows[key] = dict(status="NO_DATA", trial=trial, mode=mode, kind=kind, source_files=[], causal_speedup_certified=False)
                if matches:
                    try:
                        need(len(matches) == 1, "one_wrapper_stream")
                        rows[key] = wrapper_stream(matches[0], trial, mode, kind, cycles[trial][mode], main, modules, evidence, saved_cost, outcomes)
                    except Exception as error:
                        rows[key].update(status="OBSTRUCTION", source_files=[str(p.relative_to(root)) for p in matches],
                                         obstruction=type(error).__name__ + ": " + str(error))
    equality = completed_workload(root, result, cycles, evidence, main)
    comparisons = {}
    for mode in MODES:
        for kind, _ in KINDS:
            a,b = (rows[t+"-"+mode+"-"+kind] for t in ("control", "candidate"))
            if any(x["status"] != "OBSERVED_WRAPPER_PREFIX" for x in (a,b)):
                comparisons[mode+"-"+kind] = dict(status="NO_DATA_two_valid_prefixes", causal_speedup_certified=False)
                continue
            x,y = a["selected_cost_summary"],b["selected_cost_summary"]
            delta = {name:{k:y["metrics"][name][k]-x["metrics"][name][k] for k in ("calls","errors","cpu_ns")} for name in x["metrics"]}
            counts = (None if any(z["original_shared_counters"] is None for z in (x,y)) else
                      {k:y["original_shared_counters"][k]-x["original_shared_counters"][k] for k in COUNTERS})
            comparisons[mode+"-"+kind] = dict(status="DESCRIPTIVE_CANDIDATE_MINUS_CONTROL", metric_differences=delta,
                original_shared_count_differences=counts, same_completed_workload_established=equality["established"],
                same_observed_Shared_call_count=x["metrics"]["shared_encode_inclusive"]["calls"]==y["metrics"]["shared_encode_inclusive"]["calls"],
                unmatched_prefixes_may_have_different_workload=True, signed_CPU_difference_is_not_causal_savings=True,
                causal_speedup_certified=False, performance_adoption_evaluated=False)
    receipt_check = dict(present=False, all_artifact_files_reaudited=False)
    if receipt_path is not None:
        receipt = evidence.document(receipt_path)
        matched = []
        for name,row in list(evidence.files.items()):
            if not Path(name).is_absolute() and name != "receipt.json":
                need(receipt["files"].get(name) == row["sha256"], "receipt_used_file:"+name)
                matched.append(name)
        if outcomes:
            need(receipt["tested_head"] == outcomes["verification_head"], "receipt_verification_head")
        receipt_check = dict(present=True, used_artifact_file_hashes_verified=matched, all_artifact_files_reaudited=False,
            tested_head=receipt.get("tested_head"), run_id=receipt.get("run_id"), saved_status=receipt.get("status"))
    return dict(schema="r66-r17-r7-wrapper-cost-prefix-analysis-v1", artifact_directory=str(root),
        status="SAVED_EVIDENCE_ANALYZED" if any(r["status"]=="OBSERVED_WRAPPER_PREFIX" for r in rows.values()) else "NO_DATA_OR_OBSTRUCTED",
        expected_main_source_blob=MAIN_BLOB, fixed_execution_root=main["MAIN"], fixed_execution_tree=main["TREE"],
        saved_cost_audit_status=None if saved_cost is None else saved_cost.get("status"),
        saved_result_status=None if result is None else result.get("status"),
        saved_result_obstructions=None if result is None else result.get("obstructions"),
        cycle_records=cycles, wrapper_observations=rows, completed_workload=equality,
        descriptive_candidate_control_differences=comparisons, receipt_binding=receipt_check,
        source_and_evidence_files=evidence.files,
        metric_interpretation=dict(shared_encode_inclusive="includes nested key/encoder timers and instrumentation",
            fast_key_shared_first="first original key construction inside Shared.encode",
            fast_key_shared_mutation_recheck="post-miss original mutation check inside Shared.encode",
            fast_key_outside_shared="separate outside-Shared calls, excluded from its nested subtraction",
            encoder_shared_miss="original encoder on Shared miss", encoder_shared_bypass="original encoder on Shared fallback",
            shared_inclusive_minus_nested="arithmetic residual; not copy CPU or exclusive original CPU"),
        limitations=["Prefixes and terminal/final reports do not certify a complete Native workload.",
            "Old-wrapper exception state follows its original protocol; no arbitrary failure conclusion is inferred.",
            "Nested timers, worker/process CPU and whole-cycle CPU overlap and are never added.",
            "Copy/parse cost and other isolated instrumentation overhead remain NO_DATA.",
            "Current cache entries may fall after original cache.clear; cumulative counters and peaks remain monotonic.",
            "Censored stopping CPU or unmatched prefix differences do not measure savings."],
        original_native_oracle_reexecuted=False, new_native_execution_performed=False,
        benchmark_executed=False, cache_tuning_performed=False, GitHub_mutations=False,
        timers_added_across_nested_domains=False, causal_speedup_certified=False,
        performance_adoption_evaluated=False, current_main_certified=False, authority=False, execution_permission=False)


def cli():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("artifact_directory", type=Path)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--source-dir", type=Path, default=DEFAULT_SOURCES)
    parser.add_argument("--receipt", type=Path)
    args = parser.parse_args()
    root, output, sources = args.artifact_directory.resolve(), args.output.resolve(), args.source_dir.resolve()
    need(not output.exists() and output.parent.is_dir(), "new_append_only_output_path")
    try:
        report = analyze(root, sources, None if args.receipt is None else args.receipt.resolve())
    except Exception as error:
        report = dict(schema="r66-r17-r7-wrapper-cost-prefix-analysis-v1", status="ANALYSIS_OBSTRUCTION",
            artifact_directory=str(root), obstruction=type(error).__name__ + ": " + str(error),
            new_native_execution_performed=False, causal_speedup_certified=False,
            current_main_certified=False, authority=False, execution_permission=False)
    own = HERE.read_bytes()
    report["analysis_source"] = dict(path=str(HERE), sha256=sha(own), git_blob=blob(own), bytes=len(own))
    with output.open("xb") as stream:
        stream.write((json.dumps(report, **KW)+"\n").encode())
    print(json.dumps(dict(output=str(output), status=report["status"], sha256=sha(output.read_bytes())), sort_keys=True))
    return 1 if report["status"] == "ANALYSIS_OBSTRUCTION" else 0


if __name__ == "__main__":
    raise SystemExit(cli())

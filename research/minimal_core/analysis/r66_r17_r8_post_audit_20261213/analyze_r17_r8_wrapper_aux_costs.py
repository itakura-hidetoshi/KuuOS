"""Read saved R17 R8 Wrapper costs; never execute a Native workload or benchmark.

Use --check-sources before evidence exists.  For an actual artifact:
  python3 -B analyze_r17_r8_wrapper_aux_costs.py ARTIFACT --receipt RECEIPT \
      --receipt-sha256 SHA256 --output NEW.json

The pinned pure validators receive saved identities explicitly.  No boot,
environment, source or evidence file is rewritten.  Auxiliary self CPU only
subtracts auxiliary nested intervals; Shared overlap is not subtracted or
added.  Missing observations and incomplete calls remain NO_DATA/pending.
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
EXPECTED_CANDIDATE = "16d5fd81d36e1b5f37ffd37a9955d3bec754c8e1"
EXPECTED_RUN = "49010524025"
MAIN_NAME = "r66_r17_r8_native_child_restoration.py"
MAIN_BLOB = "e71002bfab463ccffe6b6d3c6a96c6684d76ab59"
PINS = {
    "wrapper": ("r66_r17_r6_wrapper_cost_observer.py", "c02bc6922d7f239222a530db69f79b89da12a563"),
    "auxiliary": ("r66_r17_r8_wrapper_aux_cost_observer.py", "a5209776dbe7fcfea75deb5e655bb41a19f1f9c1"),
    "checkpoints": ("r66_r17_r8_parent_cost_checkpoints.py", "185a3238677cd32f3c186a179770958a6c3fb689"),
    "cost": ("r66_r17_r8_cost_audit.py", "50c2d16227f70f8f079ff3f7bd91a7cf36f2eee5"),
    "trials": ("r66_r17_r8_trial_audit.py", "3c97e8377fd3a0b8f4b85e0f73e7195c7648be5a"),
    "selector": ("r66_r17_r4_child_selection.py", "f48ec03f971ccb3bfebbcfb84a4345ac3a8b9b8f"),
    "parse_choice": ("r66_r17_r5_parse_choice.py", "f7aa3e49425cc11030bc40dd467f40953b4ff749"),
}
R15_SOURCE = "r66_r15_parse_slot_rebalance.py"
R15_BLOB = "5fcbecba09bdc4c777ce155e0117c4acd2a4559a"
MODES = ("normal", "optimized")
KINDS = (("old", "crash"), ("fresh", "fresh"))
SLOTS = ("parse_memo", "restore_memo")
SCHEMA = "r66-r17-r8-Wrapper-aux-saved-analysis-v1"
KW = dict(ensure_ascii=False, sort_keys=True, indent=2, allow_nan=False)


def need(ok, reason):
    if not ok:
        raise ValueError(reason)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def unique_object(pairs):
    result = {}
    for key, value in pairs:
        need(key not in result, "duplicate_JSON_key:" + key)
        result[key] = value
    return result


def decode(data):
    return json.loads(data, object_pairs_hook=unique_object,
        parse_constant=lambda value: (_ for _ in ()).throw(ValueError("nonfinite_JSON:"+value)))


class Evidence:
    def __init__(self, root):
        self.root, self.files = root, {}

    def data(self, path, limit=16*1024*1024):
        path = Path(path)
        if not path.exists():
            raise FileNotFoundError("NO_DATA:saved_file:"+str(path))
        need(path.is_absolute() and path.resolve() == path and path.is_file()
             and not path.is_symlink() and path.stat().st_size <= limit,
             "bounded_regular_file:" + str(path))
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
        need(1 <= len(rows) <= policy["limit_records"]
             and all(type(row) is dict for row in rows), "bounded_JSONL")
        return rows


def validators(source_dir, evidence):
    data = evidence.data(source_dir / MAIN_NAME)
    need(blob(data) == MAIN_BLOB, "pinned_R8_main")
    constants = {}
    for node in ast.parse(data).body:
        if type(node) is ast.Assign and len(node.targets) == 1 and type(node.targets[0]) is ast.Name:
            try:
                constants[node.targets[0].id] = ast.literal_eval(node.value)
            except (ValueError, TypeError):
                pass
    for name, pin in constants["HELPER_PINS"].items():
        need(blob(evidence.data(source_dir/name)) == pin, "main_helper_pin:"+name)
    need(blob(evidence.data(source_dir/R15_SOURCE)) == R15_BLOB, "fixed_R15_source")
    modules = {}
    for key, (name, pin) in PINS.items():
        path = source_dir/name
        need(constants["HELPER_PINS"][name] == pin and blob(evidence.data(path)) == pin,
             "validator_pin:"+key)
        spec = importlib.util.spec_from_file_location("r17_r8_wrapper_analysis_"+key, path)
        module = importlib.util.module_from_spec(spec)
        sys.modules[spec.name] = module
        spec.loader.exec_module(module)
        modules[key] = module
    return constants, modules


def saved_parse_plan(directory, evidence, module):
    paths = [directory/name for name in module.FILES]
    missing = [path.name for path in paths if not path.exists()]
    if missing:
        return dict(status="NO_DATA", missing_files=missing, live_admission_issued=False)
    payloads = {path.name: evidence.data(path) for path in paths}
    documents = {name: decode(data) for name, data in payloads.items()}
    raw_plan = documents["r66-r15-live-plan.json"]
    boot, runner = raw_plan["boot"], raw_plan["runner"]
    # This pure fixed helper accepts the historical identity explicitly.
    # It does not substitute that identity for the host boot or rerun timing.
    plan = module._audit_saved_documents(module.r15_at(), documents, payloads, boot, runner)
    need(plan == raw_plan and all(evidence.data(directory/name) == data for name, data in payloads.items()),
         "saved_parse_bytes_stable")
    return dict(status="SAVED_SELECTION_REDERIVED", saved_boot=boot, saved_runner=runner,
        selected=plan["selected"], selected_config=plan["selected_config"], parse_enabled=plan["selected"] is not None,
        original_status=plan["status"], plan_sha256=sha(payloads["r66-r15-live-plan.json"]),
        accepted_sites=plan["accepted_sites"], comparisons=plan["comparisons"],
        original_five_percent_margin_preserved=True, frozen_and_heldout_bytes_bound=True,
        heldout_input_disjoint=plan["heldout_input_disjoint"],
        reserved_config=dict(module.RESERVED_CONFIG), reserved_cap_bytes=module.RESERVED_CAP,
        current_live_admission_issued=False, historical_context_not_substituted_for_current_boot=True)


def cycle_records(evidence, outcomes, module):
    result = {}
    for trial, directory in (("candidate", evidence.root), ("control", evidence.root/"r17-control-evidence")):
        result[trial] = {}
        for mode in MODES:
            path = directory/("r65-cycle-"+mode+".json")
            row = dict(status="NO_DATA", present=path.exists(), original_native_oracle_completed=False)
            if path.exists():
                try:
                    cycle = evidence.document(path)
                    need(cycle.get("mode") == mode and type(cycle.get("boot")) is str
                         and bool(cycle["boot"]), "cycle_identity_shape")
                    collected = outcomes.get("trials", {}).get(trial, {}).get(mode) if outcomes else None
                    if collected is None:
                        collected = evidence.optional(evidence.root/("r66-r17-r4-cycle-"+trial+"-"+mode+".json"))
                    if collected is None:
                        raise FileNotFoundError("NO_DATA:saved_launcher_outcome_missing")
                    need(collected["cycle_sha256"] == sha(evidence.data(path)), "collector_cycle_hash")
                    row = module.inspect_cycle(cycle, mode, collected["boot"], collected["exit_code"])
                    row.update(present=True, saved_boot=cycle["boot"], raw_file_sha256=sha(evidence.data(path)),
                               saved_collector_binding=True)
                except FileNotFoundError as error:
                    row.update(status="NO_DATA", reason="cycle_present_but_binding_dependency_missing",
                               binding_dependency=str(error), cycle_bytes_interpreted_as_complete=False)
                except Exception as error:
                    row.update(status="INVALID_CYCLE_RECORD", obstruction=type(error).__name__+": "+str(error))
            result[trial][mode] = row
    return result


def auxiliary_summary(report):
    metrics = {}
    for name in SLOTS:
        row = report["metrics"][name]
        completed = row["returned"]+row["errors"]
        metrics[name] = dict(row, completed_calls=completed,
            inclusive_cpu_seconds=None if row["inclusive_cpu_ns"] is None else row["inclusive_cpu_ns"]/1e9,
            self_cpu_seconds=None if row["self_cpu_ns"] is None else row["self_cpu_ns"]/1e9,
            inclusive_ns_per_completed_call=(row["inclusive_cpu_ns"]/completed
                if row["inclusive_cpu_ns"] is not None and completed else None),
            average_is_marginal_cache_gain=False)
    return dict(metrics=metrics, parse_enabled=report["parse_enabled"],
        cpu_clock="process_time_ns",
        owner_PID_thread_selects_invocations_not_exclusive_thread_CPU=True,
        concurrent_other_thread_CPU_separately_excluded=False,
        pending_calls=report["pending_calls"], pending_CPU_status=report["pending_CPU_status"],
        pending_nested_completed_cpu_ns=report["pending_nested_completed_cpu_ns"],
        completed_outer_cpu_ns=report["completed_outer_cpu_ns"],
        completed_self_union_cpu_ns=report["completed_self_union_cpu_ns"],
        original_parse_scalars=report["original_parse_scalars"],
        original_restore_scalars=report["original_restore_scalars"],
        parse_budget=report["parse_budget"], restore_budget=report["restore_budget"],
        source_pins=report["source_pins"], source_bindings=report["source_bindings"],
        memory_source_pins=report["memory_source_pins"], memory_source_bindings=report["memory_source_bindings"],
        observer_blob=report["observer_blob"], observer_sha256=report["observer_sha256"],
        timer_scope=report["timer_scope"], setup_cpu_ns=report["setup_cpu_ns"],
        process_cpu_since_install_ns=report["process_cpu_since_install_ns"],
        report_calls=report["report_calls"], report_cpu_ns=report["report_cpu_ns"],
        report_CPU_can_overlap_in_flight_memo=report["report_CPU_can_overlap_in_flight_memo"],
        Shared_overlap_status=report["Shared_overlap_status"],
        direct_default_parser_cpu_ns=None, direct_pickle_copy_cpu_ns=None,
        dispatch_outside_memos_cpu_ns=None, unassigned_Wrapper_cpu_ns=None,
        unmeasured_component_status="NO_DATA_NOT_ATTRIBUTED",
        memo_inclusive_includes_original_guards_cache_copies_and_observer_cost=True,
        self_means_only_auxiliary_nested_intervals_removed=True,
        Shared_and_auxiliary_CPU_added=False, performance_certified=False)


def shared_summary(report):
    return dict(cpu_clock="process_time_ns",
        metrics={name:dict(row, cpu_seconds=row["cpu_ns"]/1e9)
                        for name,row in report["metrics"].items()},
        original_shared_stats=report["original_shared_stats"], sites=report["sites"],
        shared_cap_bytes=report["shared_cap_bytes"], shared_entry_limit=report["shared_entry_limit"],
        shared_nested_original_cpu_ns=report["shared_nested_original_cpu_ns"],
        shared_inclusive_minus_nested_ns=report["shared_inclusive_minus_nested_ns"],
        residual_is_copy_CPU=False, residual_is_exclusive_original_CPU=False,
        progress_calls=report["progress_calls"], progress_cpu_ns=report["progress_cpu_ns"],
        source_pins=report["source_pins"], source_bindings=report["source_bindings"],
        observer_blob=report["observer_blob"], observer_sha256=report["observer_sha256"],
        timer_scope=report["timer_scope"], nested_metrics_added=False,
        Shared_and_auxiliary_CPU_added=False)


def stream_observation(path, trial, mode, kind, cycle, parse_plan, main, modules, evidence, outcomes, saved_cost):
    rows = evidence.stream(path, modules["checkpoints"].POLICY)
    context = rows[0]["context"]
    need(context["trial"] == trial and context["mode"] == mode and context["kind"] == kind
         and context["root_head"] == main["MAIN"] and context["root_tree"] == main["TREE"]
         and context["main_blob"] == MAIN_BLOB and context["helper_source_blobs"] == main["HELPER_PINS"]
         and type(context["pid"]) is int and context["pid"] > 0
         and type(context["thread_id"]) is int and context["thread_id"] > 0,
         "source_owner_context")
    need(path.name == "r66-r17-r8-parent-cost-"+mode+"-"+str(context["pid"])+".jsonl", "filename_PID")
    schedule = modules["checkpoints"].validate_rows(rows, context, allow_obstruction=True)
    if parse_plan["status"] == "NO_DATA":
        raise FileNotFoundError("NO_DATA:saved_parse_plan_dependencies:"+",".join(parse_plan["missing_files"]))
    need(parse_plan["status"] == "SAVED_SELECTION_REDERIVED"
         and context["parse_plan_sha256"] == parse_plan["plan_sha256"]
         and context["boot"] == context["boot_id"] == parse_plan["saved_boot"], "saved_parse_plan_scope")
    trial_root = evidence.root if trial == "candidate" else evidence.root/"r17-control-evidence"
    plan_path = trial_root/"r66-r17-child-live-plan.json"
    plan = evidence.document(plan_path)
    need(context["child_plan_sha256"] == sha(evidence.data(plan_path))
         and plan["boot"] == context["boot"] and plan["runner"] == parse_plan["saved_runner"],
         "saved_child_plan_bytes")
    configuration = plan["selected_config"] if trial == "candidate" else dict(cap_bytes=0,max_entries=0,audit_every=16)
    need(configuration is not None, "NO_CHANGE_candidate_has_no_execution")
    budget = modules["selector"].budget(configuration)
    marker = evidence.document(trial_root/"r66-r17-trial.json")
    need(marker["trial"] == trial and marker["boot"] == context["boot"]
         and marker["plan_sha256"] == context["child_plan_sha256"], "trial_marker")
    if outcomes:
        need(outcomes["verification_head"] == EXPECTED_CANDIDATE and outcomes["boot"] == context["boot"]
             and outcomes["main_blob"] == MAIN_BLOB and outcomes["helper_source_blobs"] == main["HELPER_PINS"]
             and outcomes["plan_sha256"] == context["child_plan_sha256"]
             and outcomes["parse_plan_sha256"] == context["parse_plan_sha256"], "collector_context")
    previous_shared = previous_aux = None
    usable, in_flight = [], []
    for row in rows:
        shared, auxiliary = row["wrapper_cost"], row["wrapper_aux_cost"]
        if shared is None or auxiliary is None:
            need(shared is auxiliary is None and row["snapshot_report_compact"] is True
                 and row["observation_obstruction"] is not None, "compact_obstruction")
            continue
        need(shared["mode"] == auxiliary["mode"] == mode
             and shared["shared_cap_bytes"] == budget["shared_bytes"]
             and shared["shared_entry_limit"] == budget["shared_entries"]
             and auxiliary["parse_enabled"] is parse_plan["parse_enabled"]
             and shared["closed"] is auxiliary["closed"] is False,
             "current_mode_choice_and_budget")
        modules["wrapper"].validate_report(shared, context["pid"], expected_thread=context["thread_id"],
            previous=previous_shared, expected_observer_blob=PINS["wrapper"][1])
        modules["auxiliary"].validate_report(auxiliary, context["pid"], expected_thread=context["thread_id"],
            previous=previous_aux, expected_observer_blob=PINS["auxiliary"][1])
        for key, report in (("wrapper", shared), ("auxiliary", auxiliary)):
            need(report["observer_sha256"] == sha(evidence.data(Path(modules[key].__file__).resolve())),
                 "observer_SHA256:"+key)
        need(not row["terminal"] or auxiliary["pending_calls"] == 0, "terminal_pending_zero")
        if cycle.get("saved_collector_binding"):
            need(context["boot"] == cycle["saved_boot"]
                 and cycle["start_ns"] <= row["monotonic_ns"] <= cycle["end_ns"], "saved_cycle_scope")
        previous_shared, previous_aux = shared, auxiliary
        usable.append(row)
        if auxiliary["pending_calls"]:
            in_flight.append(dict(sequence=row["sequence"], pending_calls=auxiliary["pending_calls"],
                pending_by_slot={name:auxiliary["metrics"][name]["pending"] for name in SLOTS},
                pending_CPU_status=auxiliary["pending_CPU_status"]))
    need(usable, "no_valid_snapshot")
    latest = usable[-1]
    bindings = dict(source_PID_thread_parse_plan_verified=True,
        saved_cycle_bound=cycle.get("saved_collector_binding",False), original_context_joined=False,
        saved_cost_audit_pair_bound=False)
    binding_errors = []
    child_paths = sorted(path.parent.glob("r66-r17-child-"+mode+"-*.jsonl"))
    if len(child_paths) == 1:
        try:
            child = evidence.stream(child_paths[0], dict(limit_bytes=2*1024*1024,limit_records=128))
            child_identity = child[0]["identity"]
            scope, paths = modules["cost"].partial_native_scope(path.parent, mode, kind)
            modules["cost"].identity_join(child_identity, context, scope)
            for item in paths:
                need(sha(evidence.data(path.parent/item["path"])) == item["sha256"], "original_context_bytes")
            bindings.update(original_context_joined=True, child_identity=child_identity,
                            original_context_scope=scope, original_context_files=paths)
        except Exception as error:
            binding_errors.append("original_context_join:"+type(error).__name__+":"+str(error))
    if saved_cost and saved_cost.get("status") == "PREFIX_COST_OBSERVATIONS_REDERIVED":
        try:
            pair = saved_cost["parent_child_pairs"][trial+"-"+mode+"-"+kind]
            need(saved_cost["audit_source_blob"] == PINS["cost"][1]
                 and saved_cost["verification_head"] == EXPECTED_CANDIDATE
                 and saved_cost["main_blob"] == MAIN_BLOB and saved_cost["helper_source_blobs"] == main["HELPER_PINS"]
                 and pair["parent_context"] == context and pair["parent_stream"]["sha256"] == sha(evidence.data(path))
                 and pair["wrapper_cost_latest"] == rows[-1]["wrapper_cost"]
                 and pair["wrapper_aux_cost_latest"] == rows[-1]["wrapper_aux_cost"], "saved_cost_pair")
            bindings["saved_cost_audit_pair_bound"] = True
        except Exception as error:
            binding_errors.append("saved_cost_pair:"+type(error).__name__+":"+str(error))
    final_path = path.parent/("r66-r17-parent-"+mode+".json")
    final_summary, final_error = None, None
    if final_path.exists():
        try:
            final = evidence.document(final_path)
            need(all(final[key] == context[key] for key in ("pid","boot","kind","mode","trial","root_head","root_tree"))
                 and final["helper_source_blobs"] == main["HELPER_PINS"]
                 and final["parent_cost_prefix_file"] == path.name
                 and final["child_plan_sha256"] == context["child_plan_sha256"]
                 and final["parse_plan_sha256"] == context["parse_plan_sha256"]
                 and final["parse_cache_enabled"] is final["parse_dispatch_installed"] is parse_plan["parse_enabled"]
                 and final["parse_reservation_only"] is (not parse_plan["parse_enabled"]), "final_context_choice")
            shared, auxiliary = final["wrapper_cost_observation"], final["wrapper_aux_cost_observation"]
            modules["wrapper"].validate_report(shared,context["pid"],expected_thread=context["thread_id"],
                previous=previous_shared,expected_observer_blob=PINS["wrapper"][1])
            modules["auxiliary"].validate_report(auxiliary,context["pid"],expected_thread=context["thread_id"],
                previous=previous_aux,expected_observer_blob=PINS["auxiliary"][1])
            need(shared["mode"] == auxiliary["mode"] == mode and shared["closed"] is auxiliary["closed"] is False
                 and auxiliary["parse_enabled"] is parse_plan["parse_enabled"] and auxiliary["pending_calls"] == 0,
                 "final_auxiliary_completion")
            final_summary = dict(source_file=final_path.name, worker_exception=final["worker_exception"],
                worker_cpu_ns=final["worker_cpu_ns"], auxiliary=auxiliary_summary(auxiliary),
                Shared=shared_summary(shared))
        except Exception as error:
            final_error = type(error).__name__+":"+str(error)
    best_aux = final_summary["auxiliary"] if final_summary else auxiliary_summary(latest["wrapper_aux_cost"])
    best_shared = final_summary["Shared"] if final_summary else shared_summary(latest["wrapper_cost"])
    measured_order = sorted((name for name,row in best_aux["metrics"].items()
                             if row["enabled"] and row["completed_calls"]),
                            key=lambda name:(-best_aux["metrics"][name]["self_cpu_ns"],name))
    return dict(status="OBSERVED_WRAPPER_PREFIX", trial=trial,mode=mode,kind=kind,context=context,
        source_file=path.relative_to(evidence.root).as_posix(), records=len(rows), usable_snapshots=len(usable),
        schedule_validation=schedule, context_binding=bindings, context_binding_obstructions=binding_errors,
        terminal_record_observed=rows[-1]["terminal"], terminal_auxiliary_pending_calls=(
            rows[-1]["wrapper_aux_cost"]["pending_calls"] if rows[-1]["terminal"] and rows[-1]["wrapper_aux_cost"] else None),
        observation_obstructions=sorted({row["observation_obstruction"] for row in rows if row["observation_obstruction"]}),
        in_flight_snapshots=in_flight, last_usable_sequence=latest["sequence"],
        latest_prefix_auxiliary=auxiliary_summary(latest["wrapper_aux_cost"]),
        latest_prefix_Shared=shared_summary(latest["wrapper_cost"]),
        final_parent=final_summary, final_parent_file_present=final_path.exists(), final_parent_obstruction=final_error,
        selected_summary_source="final_parent_report" if final_summary else "latest_valid_prefix",
        selected_auxiliary=best_aux, selected_Shared=best_shared, common_budget=budget,
        measured_auxiliary_order_by_completed_self_cpu=measured_order,
        ordering_scope="only these two measured auxiliary targets in this exact Wrapper prefix; no global hotspot ranking",
        original_native_oracle_completed=False, whole_cycle_record_status=cycle["status"],
        whole_cycle_completed_record=cycle["status"] == "FULL_CYCLE_RECORD",
        prefix_only=True, complete_lifetime_claimed=False, causal_speedup_certified=False,
        future_candidate_or_priority_selected=False)


def matched_workload(evidence, result, cycles, main):
    fields = ("candidate_original_native_oracle_completed","control_original_native_oracle_completed",
              "cross_trial_semantic_equality_certified","completed_control_performance_available")
    absent = dict(established=False, reason="NO_DATA_matching_completed_workload_and_original_oracles",
                  causal_speedup_certified=False)
    if not result or not all(result.get(key) is True for key in fields):
        return absent
    need(result["main_blob"] == MAIN_BLOB and result["source_pins"] == main["HELPER_PINS"], "result_sources")
    need(all(cycles[t][m]["status"] == "FULL_CYCLE_RECORD" for t in ("control","candidate") for m in MODES),
         "matching_full_cycles")
    audits = {}
    for trial,key,directory in (("candidate","trial_audit_sha256",evidence.root),
                                ("control","control_audit_sha256",evidence.root/"r17-control-evidence")):
        path = directory/"r66-r17-trial-audit.json"
        need(sha(evidence.data(path)) == result[key], "completed_oracle_hash:"+trial)
        audits[trial] = evidence.document(path)
        need(audits[trial]["original_native_oracle_completed"] is True
             and audits[trial]["trial"] == trial and audits[trial]["boot"] == result["boot"], "completed_oracle_scope")
    need(audits["candidate"]["raw_oracle"]["oracle"]["raw"]["projection"]
         == audits["control"]["raw_oracle"]["oracle"]["raw"]["projection"], "matching_completed_projection")
    return dict(established=True,reason="exact saved full cycles and original oracle projections match",
                saved_records_only=True,original_native_oracle_reexecuted=False,causal_speedup_certified=False)


def analyze(root, source_dir, receipt_path=None, receipt_sha256=None):
    need(root.is_dir() and root.resolve() == root and not root.is_symlink(), "artifact_directory")
    evidence = Evidence(root)
    main, modules = validators(source_dir,evidence)
    receipt = None
    if receipt_path is not None:
        receipt_bytes = evidence.data(receipt_path)
        need(receipt_sha256 is None or sha(receipt_bytes) == receipt_sha256, "trusted_receipt_SHA256")
        receipt = decode(receipt_bytes)
        need(receipt["tested_head"] == EXPECTED_CANDIDATE and str(receipt["run_id"]) == EXPECTED_RUN
             and receipt["r17_revision"] == 8 and type(receipt["files"]) is dict,
             "R8_candidate_receipt_context")
    outcomes = evidence.optional(root/"r66-r17-r4-trial-outcomes.json")
    if outcomes:
        need(outcomes["verification_head"] == EXPECTED_CANDIDATE, "R8_outcomes_candidate")
    saved_cost = evidence.optional(root/"r66-r17-r8-cost-audit.json")
    result = evidence.optional(root/"r66-r17-result.json")
    cycles = cycle_records(evidence,outcomes,modules["trials"])
    plans, rows = {}, {}
    for trial,directory in (("control",root/"r17-control-evidence"),("candidate",root)):
        try:
            plans[trial] = saved_parse_plan(directory,evidence,modules["parse_choice"])
        except Exception as error:
            plans[trial] = dict(status="INVALID_SAVED_PARSE_PLAN",obstruction=type(error).__name__+":"+str(error),
                                live_admission_issued=False)
        for mode in MODES:
            for kind,sub in KINDS:
                key = trial+"-"+mode+"-"+kind
                paths = sorted((directory/"reexecution/replay"/sub).glob("r66-r17-r8-parent-cost-"+mode+"-*.jsonl"))
                rows[key] = dict(status="NO_DATA",trial=trial,mode=mode,kind=kind,
                    reason="no_saved_Wrapper_stream",measurements=None,causal_speedup_certified=False)
                if paths:
                    try:
                        need(len(paths) == 1,"one_Wrapper_stream")
                        rows[key] = stream_observation(paths[0],trial,mode,kind,cycles[trial][mode],
                            plans[trial],main,modules,evidence,outcomes,saved_cost)
                    except FileNotFoundError as error:
                        rows[key].update(status="NO_DATA",reason="prefix_present_but_binding_dependency_missing",
                            unbound_prefix_present=True,binding_dependency=str(error))
                    except Exception as error:
                        rows[key].update(status="INVALID_OBSERVATION",reason="saved_evidence_contract_rejected",
                            obstruction=type(error).__name__+":"+str(error))
    equality = matched_workload(evidence,result,cycles,main)
    comparisons = {}
    for mode in MODES:
        for kind,_ in KINDS:
            left,right = rows["control-"+mode+"-"+kind],rows["candidate-"+mode+"-"+kind]
            comparison = dict(status="NOT_COMPARABLE_FOR_SAVINGS",same_completed_workload_established=equality["established"],
                signed_auxiliary_CPU_differences=None,causal_speedup_certified=False,
                Shared_and_auxiliary_CPU_added=False,performance_adoption_evaluated=False)
            if equality["established"] and all(row["status"] == "OBSERVED_WRAPPER_PREFIX"
                    and row["final_parent"] is not None and row["context_binding"]["original_context_joined"]
                    for row in (left,right)):
                x,y = left["selected_auxiliary"]["metrics"],right["selected_auxiliary"]["metrics"]
                need(left["selected_auxiliary"]["parse_enabled"] is right["selected_auxiliary"]["parse_enabled"],
                     "same_parse_choice_for_comparison")
                comparison.update(status="DESCRIPTIVE_MATCHED_SAVED_WORKLOAD",
                    signed_auxiliary_CPU_differences={name:{field:(y[name][field]-x[name][field]
                        if x[name][field] is not None and y[name][field] is not None else None)
                        for field in ("inclusive_cpu_ns","nested_cpu_ns","self_cpu_ns")} for name in SLOTS},
                    signed_difference_is_not_causal_gain=True)
            comparisons[mode+"-"+kind] = comparison
    receipt_binding = dict(present=False,all_artifact_bytes_reaudited=False)
    if receipt is not None:
        matched = []
        for name,item in list(evidence.files.items()):
            if not Path(name).is_absolute() and name != "receipt.json":
                need(receipt["files"].get(name) == item["sha256"], "receipt_used_file:"+name)
                matched.append(name)
        receipt_binding = dict(present=True,trusted_receipt_SHA256_verified=receipt_sha256 is not None,
            receipt_sha256=sha(evidence.data(receipt_path)),used_artifact_file_hashes_verified=matched,
            all_artifact_bytes_reaudited=False,tested_head=receipt["tested_head"],run_id=receipt["run_id"],
            saved_status=receipt.get("status"))
    observed = any(row["status"] == "OBSERVED_WRAPPER_PREFIX" for row in rows.values())
    invalid = (any(row["status"] == "INVALID_OBSERVATION" for row in rows.values())
        or any(plan["status"] == "INVALID_SAVED_PARSE_PLAN" for plan in plans.values())
        or any(cycle["status"] == "INVALID_CYCLE_RECORD" for group in cycles.values() for cycle in group.values()))
    return dict(schema=SCHEMA,status=("SAVED_COSTS_WITH_OBSTRUCTIONS" if observed else "OBSERVATION_OBSTRUCTION")
        if invalid else "SAVED_COSTS_ANALYZED" if observed else "NO_DATA",
        artifact_directory=str(root),expected_candidate=EXPECTED_CANDIDATE,expected_run=EXPECTED_RUN,
        expected_main_source_blob=MAIN_BLOB,fixed_execution_root=main["MAIN"],fixed_execution_tree=main["TREE"],
        saved_result_status=None if result is None else result.get("status"),
        saved_result_obstructions=None if result is None else result.get("obstructions"),
        saved_cost_audit_status=None if saved_cost is None else saved_cost.get("status"),
        receipt_binding=receipt_binding,parse_selections=plans,cycle_records=cycles,
        Wrapper_observations=rows,matched_completed_workload=equality,
        candidate_control_descriptions=comparisons,source_and_evidence_files=evidence.files,
        measurement_boundaries=dict(
            Wrapper_aux_clock="process_time_ns: process-CPU interval during owner PID/thread memo invocation",
            Wrapper_Shared_clock="process_time_ns: process-CPU interval during owner PID/thread Shared invocation",
            Native_clock="thread_time_ns: separate Native child owner-thread intervals",
            owner_identity_is_exclusive_thread_CPU_proof=False,
            clocks_or_process_totals_added=False,
            original_cycle="R65 outer cgroup CPU plus external monitor; includes in-cycle observers/checkpoints",
            original_cycle_excludes=["post-cycle saved-prefix and original Native oracle audit","before/after boundary scripts",
                "training and heldout","publication"],
            post_cycle_audit="separate R8 waited-CPU observation, analyzed independently; not added to per-Wrapper timers here",
            all_pipeline_CPU=None,R16R2_record_validation_upper_is_same_boundary=False),
        next_selection_scope=dict(status="NOT_SELECTED_BY_THIS_ANALYZER",
            actual_valid_cost_observations_available=observed,
            required_conditions=["finite declared candidates and NO_CHANGE","same-runner normal and optimized modes",
                "frozen selection before appropriate heldout","exact outputs and original Native oracle",
                "unchanged common 64 MiB and 512-entry allocation","5 percent whole-cycle condition and 135 CPU-second target",
                "180 CPU-second and 240 elapsed-second limits","preserve rollback and every obstruction"],
            memo_inclusive_cost_is_not_direct_parse_or_copy_cost=True,
            repeated_input_counts_or_cache_gain_inferred_from_CPU=False),
        pending_intervals_claimed_complete=False,Shared_and_auxiliary_CPU_added=False,
        unassigned_Wrapper_CPU_attributed=False,new_native_execution_performed=False,
        original_native_oracle_reexecuted=False,benchmark_executed=False,cache_tuning_performed=False,
        GitHub_mutations=False,causal_speedup_certified=False,current_main_certified=False,
        authority=False,execution_permission=False)


def cli():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("artifact_directory",type=Path,nargs="?")
    parser.add_argument("--source-dir",type=Path,default=DEFAULT_SOURCES)
    parser.add_argument("--receipt",type=Path)
    parser.add_argument("--receipt-sha256")
    parser.add_argument("--output",type=Path)
    parser.add_argument("--check-sources",action="store_true")
    args = parser.parse_args()
    sources = args.source_dir.resolve()
    need(args.receipt is not None or args.receipt_sha256 is None,"receipt_SHA_requires_receipt")
    if args.check_sources:
        need(args.artifact_directory is None and args.receipt is None,"source_check_has_no_measurement_input")
        evidence = Evidence(sources)
        main,_ = validators(sources,evidence)
        report = dict(schema="r66-r17-r8-wrapper-analyzer-preparation-v1",status="PINNED_SOURCES_READY",
            expected_candidate=EXPECTED_CANDIDATE,expected_run=EXPECTED_RUN,main_blob=MAIN_BLOB,
            fixed_execution_root=main["MAIN"],validator_pins=PINS,source_files=evidence.files,
            actual_measurements_loaded=False,Native_or_benchmark_executed=False,
            future_candidate_or_priority_selected=False,GitHub_mutations=False)
    else:
        need(args.artifact_directory is not None,"artifact_required")
        root = args.artifact_directory.resolve()
        try:
            report = analyze(root,sources,None if args.receipt is None else args.receipt.resolve(),args.receipt_sha256)
        except Exception as error:
            report = dict(schema=SCHEMA,status="ANALYSIS_OBSTRUCTION",artifact_directory=str(root),
                obstruction=type(error).__name__+":"+str(error),new_native_execution_performed=False,
                causal_speedup_certified=False,current_main_certified=False,authority=False,execution_permission=False)
    own = HERE.read_bytes()
    report["analysis_source"] = dict(path=str(HERE),bytes=len(own),sha256=sha(own),git_blob=blob(own))
    if args.output is not None:
        output = args.output.resolve()
        need(not output.exists() and output.parent.is_dir(),"new_append_only_output")
        with output.open("xb") as stream:
            stream.write((json.dumps(report,**KW)+"\n").encode())
        print(json.dumps(dict(output=str(output),status=report["status"],sha256=sha(output.read_bytes())),sort_keys=True))
    else:
        print(json.dumps(report,**KW))
    return 1 if report["status"] == "ANALYSIS_OBSTRUCTION" else 0


if __name__ == "__main__":
    raise SystemExit(cli())

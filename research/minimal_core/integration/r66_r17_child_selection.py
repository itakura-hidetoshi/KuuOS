"""R66 R17 exact child-restoration boundary experiment.

The 53-call order is derived from pinned Archive/AuthenticatedArchive source;
it is not an observed Native execution trace. Training and heldout restoration
keys are disjoint. Frozen finite candidates are compared using KuuOS's pinned
self-organization evaluator. A local boundary gain admits only a later bounded
Native trial; it never certifies full-cycle speedup or current qualification.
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
import time

MAIN = "78697db8eae1471c7291e5d3c8d204175c529a73"
TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
SOURCES = {
    "research/minimal_core/r33_r3/bound_archive.py": "d7d6f9d57e137c7df95295cef59a5a909a850bc2",
    "research/minimal_core/r34/terminal_read.py": "a98d3a45974c503e73422b000c701b77ae1f207c",
    "research/minimal_core/r23/memory_image.py": "558ea0c5707d87ec90b36b8e6944f6f909f1cfce",
    "runtime/kuuos_minimal_core_reassembly_v9_r21_r8.py": "a32c9ab9499f9bbbc27be0d8d4660684386f5af1",
    "runtime/kuuos_self_organization_cycle_v0_78.py": "143209ae860586c251a05681093d23886ae9a005",
    "runtime/kuuos_self_organization_types_v0_78.py": "2e1f28a6df730df1e30849ac8d6dd8c2ec3e1678",
    "runtime/kuuos_gauge_field_self_organization_types_v0_60.py": "8d9e200ca7bd646cb994178cf3c222e7e15c02e7",
}
INPUTS = {
    "memory-image.json": "9f8287b34f42b3b8bbe21fed1efcd20d6eecb1d7f85048561d97e28542701e96",
    "provenance-image.json": "7f355b201c8f21baa22559d1ab893d0b1ac4bfd29c965e407919a745ae7ebc3e",
    "root-inventory.json": "f97b18a838c39b0f5f141060882c0a3ac2edc78b10babec7730027f60378d526",
}
OLD = ("r18-initial", "r18-independent", "r21")
NEW = ("r22-first-g3", "r22-first-g4", "r22-independent-g3", "r22-independent-g4")
TRAIN_LABELS = ("r18-initial", "r21", "r22-first-g3", "r22-independent-g3")
HELDOUT_LABELS = ("r18-independent", "r22-first-g4", "r22-independent-g4")
MODES = ("normal", "optimized")
ORDERS = ("observed", "reversed")
TRIALS = 5
CONFIGS = {"child_%dmib_%dentries" % (mib, entries):
           dict(cap_bytes=mib * 1024 * 1024, max_entries=entries, audit_every=16)
           for mib in (4, 8) for entries in (8, 16, 32)}
CONTRACT = dict(combined_cache_bytes=64 * 1024 * 1024, combined_cache_entries=512,
                cpu_limit_usec=180000000, wall_limit_ns=240000000000,
                headroom_target_usec=135000000, resident_cache_only=True,
                transient_allocations_included=False)
FLAGS = dict(authority=False, execution_permission=False, production_activation=False,
             current_main_certified=False, independent_runner_certified=False,
             current_native_execution_eligibility="HOLD", full_native_oracle_required=True,
             full_native_trace_observed=False, joint_native_speedup_certified=False,
             qualification_results_cached=False, current_reads_skipped=False,
             active_now=False, future_only=True)


def need(ok, why):
    if not ok:
        raise ValueError("r66r17_selection:" + why)


def h(raw):
    return hashlib.sha256(raw).hexdigest()


def blob(raw):
    return hashlib.sha1(b"blob " + str(len(raw)).encode() + b"\0" + raw).hexdigest()


def raw(value):
    return (json.dumps(value, sort_keys=True, separators=(",", ":"),
                       ensure_ascii=False, allow_nan=False) + "\n").encode()


def put(path, value):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("xb") as handle:
        handle.write(raw(value))
        handle.flush()
        os.fsync(handle.fileno())


def read(path):
    return json.loads(Path(path).read_bytes())


def boot():
    return Path("/proc/sys/kernel/random/boot_id").read_text().strip()


def _own_sources():
    here = Path(__file__).resolve()
    core = here.with_name("r66_r17_child_exact_restore_cache.py")
    return {here.name: blob(here.read_bytes()), core.name: blob(core.read_bytes())}


def _source_check(root):
    root = Path(root).resolve()
    for name, expected in SOURCES.items():
        path = root / name
        need(path.is_file() and not path.is_symlink() and blob(path.read_bytes()) == expected,
             "pinned_source:" + name)
    return root


def _load(name, path):
    path = Path(path).resolve()
    prior = sys.modules.get(name)
    if prior is not None:
        need(Path(prior.__file__).resolve() == path, "module_path:" + name)
        return prior
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[name] = module
    spec.loader.exec_module(module)
    return module


def _boundary(root, fixture_dir):
    root = _source_check(root)
    fixture_dir = Path(fixture_dir)
    data = {}
    for name, expected in INPUTS.items():
        path = fixture_dir / name
        need(path.is_file() and not path.is_symlink(), "original_input:" + name)
        data[name] = path.read_bytes()
        need(h(data[name]) == expected, "original_input_hash:" + name)
    bound = _load("r66r17_boundary_bound_archive", root / "research/minimal_core/r33_r3/bound_archive.py")
    codec = _load("r66r17_boundary_memory_image", root / "research/minimal_core/r23/memory_image.py")
    # Materialize only the original pure method's state. Do not invoke the
    # constructor, which would restore heldout keys before the freeze.
    archive = object.__new__(bound.Archive)
    archive._image_bytes = data["memory-image.json"]
    archive._inventory_bytes = data["root-inventory.json"]
    archive._graph_bytes = data["provenance-image.json"]
    archive.codec = codec
    inventory = archive.inventory()
    need(len(inventory) == 25 and {k.split("/")[0] for k in inventory} == set(OLD + NEW),
         "source_key_domain")
    sequence = list(inventory)
    for label in OLD:
        sequence.extend(label + "/" + kind for kind in ("journal", "basis", "memorial"))
    for label in NEW:
        sequence.extend(label + "/" + kind for kind in ("basis", "journal", "memorial"))
    sequence.extend(label + "/memorial" for label in OLD + NEW)
    need(len(sequence) == 53 and set(sequence) == set(inventory), "source_sequence")
    train = [k for k in sequence if k.split("/")[0] in TRAIN_LABELS]
    heldout = [k for k in sequence if k.split("/")[0] in HELDOUT_LABELS]
    need(train and heldout and set(train).isdisjoint(heldout)
         and set(train) | set(heldout) == set(inventory), "input_disjoint_split")
    return bound, codec, archive, {"train": train, "heldout": heldout}, data


def _canonical(root):
    root = _source_check(root)
    sys.path.insert(0, str(root))
    modules = []
    for name in ("runtime.kuuos_gauge_field_self_organization_types_v0_60",
                 "runtime.kuuos_self_organization_types_v0_78",
                 "runtime.kuuos_self_organization_cycle_v0_78"):
        module = importlib.import_module(name)
        relative = name.replace(".", "/") + ".py"
        need(Path(module.__file__).resolve() == (root / relative).resolve()
             and blob(Path(module.__file__).read_bytes()) == SOURCES[relative],
             "canonical_evaluator:" + name)
        modules.append(module)
    return modules[-1], modules[-2]


def _memo():
    path = Path(__file__).resolve().with_name("r66_r17_child_exact_restore_cache.py")
    return _load("r66r17_selection_cache", path).ChildRestoreMemo


def budget(configuration):
    child_bytes = 0 if configuration is None else configuration["cap_bytes"]
    child_entries = 0 if configuration is None else configuration["max_entries"]
    result = dict(child_bytes=child_bytes, child_entries=child_entries,
                  parse_bytes=8 * 1024 * 1024, parse_entries=16,
                  restore_bytes=8 * 1024 * 1024, restore_entries=16,
                  shared_bytes=48 * 1024 * 1024 - child_bytes,
                  shared_entries=480 - child_entries,
                  simultaneous_wrapper_child=True,
                  parent_cache_results_transferred=False)
    need(sum(result[k] for k in ("child_bytes", "parse_bytes", "restore_bytes", "shared_bytes"))
         == CONTRACT["combined_cache_bytes"]
         and sum(result[k] for k in ("child_entries", "parse_entries", "restore_entries", "shared_entries"))
         == CONTRACT["combined_cache_entries"]
         and result["shared_bytes"] > 0 and result["shared_entries"] > 0, "joint_budget")
    return result


def _measure(bound, codec, archive, sequence, policies):
    original = bound.Archive.restore
    # Only this phase's keys are evaluated to construct the exact oracle.
    expected = [original(archive, key) for key in sequence]
    Memo = _memo()
    result = {name: [] for name in policies}
    for trial in range(TRIALS):
        order = policies[trial % len(policies):] + policies[:trial % len(policies)]
        if trial % 2:
            order = tuple(reversed(order))
        for name in order:
            memo = None
            start = time.process_time_ns()
            try:
                if name == "original":
                    outputs = [original(archive, key) for key in sequence]
                    stats = None
                else:
                    memo = Memo(bound, codec, **CONFIGS[name])
                    outputs = [memo.restore(archive, key) for key in sequence]
                    stats = memo.report()
            finally:
                if memo is not None:
                    memo.close()
                    memo.clear()
            elapsed = time.process_time_ns() - start
            need(elapsed > 0 and outputs == expected
                 and all(type(value) is bytes for value in outputs), "exact_boundary_results")
            need(bound.Archive.restore is original, "original_method_retained")
            if stats is not None:
                need(stats["calls"] == len(sequence)
                     and stats["entries"] <= CONFIGS[name]["max_entries"]
                     and stats["peak_accounted_cache_bytes"] <= CONFIGS[name]["cap_bytes"],
                     "bounded_candidate_measurement")
            result[name].append(dict(cpu_ns=elapsed, exact_results=len(outputs), stats=stats))
    return {name: dict(trials=rows, median_cpu_ns=int(statistics.median(row["cpu_ns"] for row in rows)))
            for name, rows in result.items()}


def observe(root, fixture_dir, out, mode, phase):
    need(mode in MODES and phase in ("train", "heldout")
         and bool(sys.flags.optimize) == (mode == "optimized"), "observation_mode")
    root, out = Path(root).resolve(), Path(out).resolve()
    bound, codec, archive, sequences, data = _boundary(root, fixture_dir)
    chosen = None
    frozen_sha = None
    if phase == "train":
        policies = ("original",) + tuple(CONFIGS)
    else:
        frozen_path = out / "r66-r17-child-frozen.json"
        frozen = _verified_frozen(root, out)
        chosen = frozen["selected"]
        frozen_sha = h(frozen_path.read_bytes())
        policies = ("original",) + ((chosen,) if chosen is not None else ())
    sequence = sequences[phase]
    observations = {}
    for order in ORDERS:
        events = sequence if order == "observed" else list(reversed(sequence))
        observations[order] = _measure(bound, codec, archive, events, policies)
    report = dict(
        schema="r66-r17-child-boundary-observation-v1", phase=phase, mode=mode,
        boot=boot(), runner=os.environ.get("RUNNER_NAME", "LOCAL_RUNNER"),
        source_root=str(root), root=MAIN, tree=TREE, source_pins=SOURCES,
        experiment_sources=_own_sources(), input_sha256=INPUTS,
        input_bytes={name: len(value) for name, value in data.items()},
        trace_kind="source_derived_53_call_boundary_sequence_filtered_by_disjoint_labels",
        actual_authenticated_constructor_executed=False, actual_child_execution_observed=False,
        original_archive_restore_executed=True, initial_archive_constructor_skipped_for_split=True,
        source_sequence_calls=53, events=len(sequence), keys=sorted(set(sequence)),
        train_labels=list(TRAIN_LABELS), heldout_labels=list(HELDOUT_LABELS),
        train_keys=sorted(set(sequences["train"])), heldout_keys=sorted(set(sequences["heldout"])),
        sequence_sha256=h(raw(sequence)), input_disjoint=True, heldout_warmed_before_freeze=False,
        original_output_oracle_used_only_for_current_phase=True, source_input_bytes_persisted=False,
        output_bytes_persisted=False, fresh_cache_each_trial=True,
        timing_scope="memo construction, restoration calls, memo report and cleanup; exact output comparison excluded",
        observations=observations, selected=chosen, frozen_sha256=frozen_sha,
        configuration_matrix=CONFIGS, no_change_permitted=True, trials=TRIALS,
        resource_contract=CONTRACT, **FLAGS)
    put(out / ("r66-r17-" + phase + "-" + mode + ".json"), report)
    return report


def _reports(out, phase, policies):
    reports = {}
    for mode in MODES:
        path = Path(out) / ("r66-r17-" + phase + "-" + mode + ".json")
        row = read(path)
        need(row["schema"] == "r66-r17-child-boundary-observation-v1"
             and row["phase"] == phase and row["mode"] == mode
             and row["root"] == MAIN and row["tree"] == TREE
             and row["source_pins"] == SOURCES and row["input_sha256"] == INPUTS
             and row["experiment_sources"] == _own_sources()
             and row["configuration_matrix"] == CONFIGS and row["resource_contract"] == CONTRACT
             and row["input_disjoint"] is row["fresh_cache_each_trial"] is row["no_change_permitted"] is True
             and row["heldout_warmed_before_freeze"] is row["actual_child_execution_observed"] is False
             and set(row["train_keys"]).isdisjoint(row["heldout_keys"])
             and len(set(row["train_keys"]) | set(row["heldout_keys"])) == 25
             and row["keys"] == row[phase + "_keys"]
             and all(row[k] == value for k, value in FLAGS.items()), "bound_report:" + mode)
        need(set(row["observations"]) == set(ORDERS), "order_domain")
        for measured in row["observations"].values():
            need(set(measured) == set(policies), "finite_policy_domain")
            for name, record in measured.items():
                trials = record["trials"]
                need(len(trials) == TRIALS
                     and record["median_cpu_ns"] == int(statistics.median(t["cpu_ns"] for t in trials))
                     and all(type(t["cpu_ns"]) is int and t["cpu_ns"] > 0
                             and t["exact_results"] == row["events"] for t in trials), "measurement_rederived")
                if name == "original":
                    need(all(t["stats"] is None for t in trials), "original_control")
                else:
                    need(all(t["stats"]["calls"] == row["events"]
                             and t["stats"]["entries"] <= CONFIGS[name]["max_entries"]
                             and t["stats"]["peak_accounted_cache_bytes"] <= CONFIGS[name]["cap_bytes"]
                             for t in trials), "candidate_resource_accounting")
        reports[mode] = row
    left, right = (reports[mode] for mode in MODES)
    for key in ("boot", "runner", "source_root", "keys", "train_keys", "heldout_keys", "events",
                "sequence_sha256", "input_bytes", "selected", "frozen_sha256"):
        need(left[key] == right[key], "two_mode_binding:" + key)
    return reports


def _derive(root, out):
    cycle, types = _canonical(root)
    reports = _reports(out, "train", ("original",) + tuple(CONFIGS))
    normal = reports["normal"]
    need(normal["source_root"] == str(Path(root).resolve())
         and normal["selected"] is normal["frozen_sha256"] is None, "training_scope")
    coordinates = tuple(mode + "-" + order for mode in MODES for order in ORDERS)
    protected = ("cpu_limit", "wall_limit", "exact_bytes", "source_contract", "current_observation",
                 "combined_cache_bytes", "combined_cache_entries", "process_thread_local")
    names = coordinates + protected
    state = types.StructureState(0, tuple(sorted((name, 1.0) for name in names)), tuple(sorted(protected)))
    contexts = tuple(types.ObservationContext(
        coordinate, tuple(sorted((name, 0.0 if name in coordinates else 1.0) for name in names)),
        tuple(sorted((name, 1.0 if name == coordinate or name in protected else 0.0) for name in names)))
        for coordinate in coordinates)
    policy = types.SelfOrganizationPolicy(max_candidates=len(CONFIGS), max_changed_coordinates=len(coordinates),
        require_shadow_nonworsening=True, require_strict_shadow_improvement=True,
        require_reobservation_nonworsening=True)
    diagnosis = cycle.diagnose_structure(state, cycle.observe_structure(state, contexts[0]), contexts[0])
    candidates, reasons, ratios = [], {}, {}
    for name in CONFIGS:
        ratios[name] = {mode + "-" + order: row["observations"][order][name]["median_cpu_ns"] /
                        row["observations"][order]["original"]["median_cpu_ns"]
                        for mode, row in reports.items() for order in ORDERS}
        eligible = all(row["observations"][order][name]["median_cpu_ns"] * 100 <=
                       row["observations"][order]["original"]["median_cpu_ns"] * 95
                       for row in reports.values() for order in ORDERS)
        if eligible:
            candidates.append(types.FiniteStructureCandidate(name, state.digest,
                tuple(sorted((key, value - 1.0) for key, value in ratios[name].items())), diagnosis.digest))
        else:
            reasons[name] = "NO_COMMON_FIVE_PERCENT_BOUNDARY_MARGIN"
    evaluated = cycle.evaluate_finite_candidates(state, tuple(candidates), contexts, policy)
    selected = cycle.select_internal_candidate(evaluated)
    chosen = selected[1].candidate_id if selected else None
    return dict(schema="r66-r17-child-frozen-selection-v1", source_root=str(Path(root).resolve()),
        boot=normal["boot"], runner=normal["runner"], root=MAIN, tree=TREE, source_pins=SOURCES,
        experiment_sources=_own_sources(), input_sha256=INPUTS, configuration_matrix=CONFIGS,
        train_keys=normal["train_keys"], heldout_keys=normal["heldout_keys"], input_disjoint=True,
        training_receipts={mode: h((Path(out) / ("r66-r17-train-" + mode + ".json")).read_bytes()) for mode in MODES},
        selected=chosen, selected_config=CONFIGS[chosen] if chosen else None,
        status="PROVISIONAL" if chosen else "NO_CHANGE", no_change_permitted=True,
        baseline_candidate="NO_CHANGE", baseline_policy="original", local_margin_percent=5,
        source_state=state.to_dict(), contexts=[context.to_dict() for context in contexts],
        policy=policy.to_dict(), diagnosis=diagnosis.to_dict(), ratios=ratios, reasons=reasons,
        evaluated=[dict(state=s.to_dict(), candidate=c.to_dict(), assessment=a.to_dict()) for s,c,a in evaluated],
        resource_contract=CONTRACT, budget=budget(CONFIGS[chosen] if chosen else None), **FLAGS)


def freeze(root, out):
    result = _derive(root, out)
    need(result["boot"] == boot() and result["runner"] == os.environ.get("RUNNER_NAME", "LOCAL_RUNNER"),
         "same_runner_freeze")
    put(Path(out) / "r66-r17-child-frozen.json", result)
    return result


def _verified_frozen(root, out):
    result = read(Path(out) / "r66-r17-child-frozen.json")
    need(raw(result) == raw(_derive(root, out)), "frozen_selection_rederived")
    need(result["boot"] == boot() and result["runner"] == os.environ.get("RUNNER_NAME", "LOCAL_RUNNER"),
         "same_runner_frozen")
    return result


def qualify(out):
    out = Path(out).resolve()
    frozen_path = out / "r66-r17-child-frozen.json"
    preliminary = read(frozen_path)
    frozen = _verified_frozen(Path(preliminary["source_root"]), out)
    chosen = frozen["selected"]
    reports = _reports(out, "heldout", ("original",) + ((chosen,) if chosen else ()))
    comparisons = {}
    for mode, row in reports.items():
        need(row["frozen_sha256"] == h(frozen_path.read_bytes()) and row["selected"] == chosen
             and row["boot"] == frozen["boot"] and row["runner"] == frozen["runner"]
             and row["source_root"] == frozen["source_root"]
             and row["train_keys"] == frozen["train_keys"] and row["heldout_keys"] == frozen["heldout_keys"],
             "heldout_frozen_binding")
        for order in ORDERS:
            old = row["observations"][order]["original"]["median_cpu_ns"]
            new = row["observations"][order][chosen]["median_cpu_ns"] if chosen else None
            comparisons[mode + "-" + order] = dict(original_cpu_ns=old, candidate_cpu_ns=new,
                retained_with_margin=new is not None and new * 100 <= old * 95)
    admitted = chosen is not None and all(row["retained_with_margin"] for row in comparisons.values())
    result = dict(schema="r66-r17-child-bounded-trial-plan-v1", root=MAIN, tree=TREE,
        source_root=frozen["source_root"], boot=frozen["boot"], runner=frozen["runner"],
        source_pins=SOURCES, experiment_sources=_own_sources(), input_sha256=INPUTS,
        selected=chosen if admitted else None, selected_config=CONFIGS[chosen] if admitted else None,
        provisional=chosen, status="ADMITTED_FOR_BOUNDED_NATIVE_TRIAL" if admitted
            else "NO_CHANGE" if chosen is None else "ROLLED_BACK",
        rollback_performed=chosen is not None and not admitted, no_change_permitted=True,
        configuration_matrix=CONFIGS, resource_contract=CONTRACT,
        budget=budget(CONFIGS[chosen] if admitted else None), comparisons=comparisons,
        frozen_sha256=h(frozen_path.read_bytes()),
        heldout_receipts={mode: h((out / ("r66-r17-heldout-" + mode + ".json")).read_bytes()) for mode in MODES},
        train_keys=frozen["train_keys"], heldout_keys=frozen["heldout_keys"], input_disjoint=True,
        baseline="R15 Wrapper configuration plus original Native child restoration",
        local_boundary_gain_only=True, whole_cycle_comparison_performed=False,
        whole_cycle_margin_required_before_adoption=True, **FLAGS)
    put(out / "r66-r17-child-live-plan.json", result)
    return result


if __name__ == "__main__":
    command = sys.argv[1]
    if command in ("train", "heldout"):
        observe(*(Path(p).resolve() for p in sys.argv[2:5]), sys.argv[5], command)
    elif command == "freeze":
        freeze(*(Path(p).resolve() for p in sys.argv[2:4]))
    elif command == "qualify":
        qualify(Path(sys.argv[2]).resolve())
    else:
        raise ValueError("unknown_command")

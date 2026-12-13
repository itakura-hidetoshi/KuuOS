"""Append-only source and exit bindings for R18 observer comparison trials.

Both arms use the original serializer. The original serializer selection is
retained as evidence and does not select this separately declared observer
experiment. Each actual observer choice is sealed in the trial context.

No Native authority or resource limit changes.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import importlib.util
import os
from pathlib import Path
import sys

HERE = Path(__file__).resolve()
MAIN_NAME = "r66_r17_r32_native_child_restoration.py"
MAIN_BLOB = '79fc0f88ba577efb569c67669b45b9dad41b9ffd'
ORDER = [("control", "normal"), ("candidate", "normal"),
         ("candidate", "optimized"), ("control", "optimized")]

def need(value, reason):
    if not value:
        raise ValueError("r66r17r18_records:" + reason)

def h(data):
    return hashlib.sha256(data).hexdigest()

def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def load_main():
    path = HERE.parent / MAIN_NAME
    need(path.is_file() and not path.is_symlink() and path.resolve() == path
         and blob(path.read_bytes()) == MAIN_BLOB, "current_main_source")
    spec = importlib.util.spec_from_file_location("r17r4_records_main", path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module

def sources(main):
    need(blob(main.HERE.read_bytes()) == MAIN_BLOB, "main_source_recheck")
    actual = {name:blob((main.HERE.parent / name).read_bytes()) for name in main.HELPER_PINS}
    need(actual == main.HELPER_PINS, "helper_source_recheck")
    return actual

def binding(main, out, control):
    plan, plan_sha, _, _ = main.live_plan(out)
    _, parse_sha = main.parse_live(out)
    serializer_plan, serializer_sha = main.serializer_live(out)
    observer_trials = {"candidate":main.observer_live(out), "control":main.observer_live(control)}
    need(all(value["trial"] == trial and value["serializer_choice"] == "NO_CHANGE"
             and value["diagnostic_only"] is True and value["adoption_selected"] is False
             for trial,value in observer_trials.items()), "declared_observer_experiment")
    need(observer_trials["candidate"]["observer_blob"] == observer_trials["control"]["observer_blob"]
         and observer_trials["candidate"]["type_walk_choice"] == observer_trials["control"]["type_walk_choice"]
         == "EXACT_R19_GUARDED", "matched_observer")
    return dict(verification_head=os.environ["GITHUB_SHA"], boot=main.boot(),
        runner=os.environ["RUNNER_NAME"], fixed_execution_root=main.MAIN,
        fixed_execution_tree=main.TREE, plan_sha256=plan_sha,
        parse_plan_sha256=parse_sha, main_blob=MAIN_BLOB,
        helper_source_blobs=sources(main), serializer_plan_sha256=serializer_sha,
        serializer_selected=serializer_plan["selected"],
        original_serializer_selected=serializer_plan["selected"], actual_serializer_choice="NO_CHANGE",
        observer_trials=observer_trials, guarded_type_walk_experiment_bound=True,
        root_reuse_experiment_bound=True, matched_observer=True,
        candidate_skipped_for_no_change=False)

def target(main, out, control, trial, mode):
    need((trial, mode) in ORDER and out != control and out.parent == control.parent,
         "trial_directory_scope")
    directory = control if trial == "control" else out
    marker = main.read(directory / "r66-r17-trial.json")
    need(marker["trial"] == trial and marker["boot"] == main.boot(), "trial_marker")
    need((directory / "r66-r17-child-live-plan.json").read_bytes()
         == (out / "r66-r17-child-live-plan.json").read_bytes(), "same_plan")
    need((directory / "r66-r17-r11-serializer-plan.json").read_bytes()
         == (out / "r66-r17-r11-serializer-plan.json").read_bytes(), "same_serializer_plan")
    main.live_plan(directory)
    need(marker["observer_trial"] == main.observer_live(directory), "sealed_observer_trial")
    return directory

def path(out, trial, mode, phase):
    return out / ("r66-r17-r4-" + phase + "-" + trial + "-" + mode + ".json")

def before(out, control, trial, mode):
    main = load_main()
    directory = target(main, out, control, trial, mode)
    common = binding(main, out, control)
    need(common["candidate_skipped_for_no_change"] is False
         and common["observer_trials"][trial] == main.observer_live(directory),
         "separately_declared_observer_trial")
    need(not (directory / ("r65-cycle-" + mode + ".json")).exists(), "fresh_cycle_output")
    main.put(path(out, trial, mode, "before"), dict(schema="r66-r17-r20-observer-cycle-before-v1",
        trial=trial, mode=mode, observer_trial=common["observer_trials"][trial],
        trial_receipt_sha256=h((directory / "r66-r17-trial.json").read_bytes()),
        **common, authority=False, execution_permission=False))


def after(out, control, trial, mode, exit_code):
    main = load_main()
    directory = target(main, out, control, trial, mode)
    common = binding(main, out, control)
    start = main.read(path(out, trial, mode, "before"))
    need(all(start[key] == value for key,value in common.items())
         and start["observer_trial"] == common["observer_trials"][trial]
         and start["trial"] == trial and start["mode"] == mode, "unchanged_trial_binding")
    need(start["trial_receipt_sha256"] == h((directory / "r66-r17-trial.json").read_bytes()),
         "unchanged_launch_context")
    cycle_path = directory / ("r65-cycle-" + mode + ".json")
    present = cycle_path.is_file()
    row = dict(schema="r66-r17-r20-observer-cycle-outcome-v1", trial=trial, mode=mode,
        observer_trial=common["observer_trials"][trial],
        exit_code=exit_code, cycle_present=present,
        trial_receipt_sha256=start["trial_receipt_sha256"],
        cycle_sha256=h(cycle_path.read_bytes()) if present else None,
        main_blob_before=start["main_blob"], main_blob_after=common["main_blob"],
        helper_blobs_before=start["helper_source_blobs"], helper_blobs_after=common["helper_source_blobs"],
        **common, authority=False, execution_permission=False)
    main.put(path(out, trial, mode, "cycle"), row)
    need(present, "missing_bounded_cycle_record")
    cycle = main.read(cycle_path)
    remaining = cycle["remaining_child_groups"]
    need(type(remaining) is dict and all(type(row) is dict and row.get("populated") == 0
         for row in remaining.values()), "no_populated_child_group_before_next_trial")
    need(cycle["drained"] is True and cycle["boot"] == main.boot()
         and cycle["limits"] == dict(cpu_usec=180000000, wall_ns=240000000000),
         "bounded_cycle_cleanup_required")

def finish(out, control):
    main = load_main()
    common = binding(main, out, control)
    attempted = list(ORDER)
    trials = dict(control={}, candidate={})
    for trial, mode in attempted:
        row = main.read(path(out, trial, mode, "cycle"))
        need(all(row[key] == value for key,value in common.items())
             and row["observer_trial"] == common["observer_trials"][trial]
             and row["trial"] == trial and row["mode"] == mode, "outcome_binding")
        trials[trial][mode] = row
    main.put(out / "r66-r17-r4-trial-outcomes.json", dict(
        schema="r66-r17-r20-observer-trial-outcomes-v1", trial_order=[t+"-"+m for t,m in attempted],
        trials=trials, **common, authority=False, execution_permission=False))

if __name__ == "__main__":
    command = sys.argv[1]
    out, control = (Path(x).resolve() for x in sys.argv[2:4])
    if command == "before":
        need(len(sys.argv) == 6, "before_arguments")
        before(out, control, *sys.argv[4:6])
    elif command == "after":
        need(len(sys.argv) == 7, "after_arguments")
        after(out, control, *sys.argv[4:6], int(sys.argv[6]))
    elif command == "finish":
        need(len(sys.argv) == 4, "finish_arguments")
        finish(out, control)
    else:
        need(False, "command")

"""R33 timer repair, bound to the exact retained R32 finish command.

The timer/output revision is R13; the command main remains R12.  There is no
R13 Native main or new Native cycle introduced by this module.

wait4 and RUSAGE_CHILDREN are two readings of the same waited-child scope;
they are compared, never added. The launcher's SELF delta is a separate
process domain. Detached/unwaited descendants are not proved covered, and
no upper bound for the entire CI pipeline is claimed. The existing Native
180 CPU-second/240 elapsed-second contract is untouched.
The preflight command source-binds the supplied workflow finish argv without
launching it. The same exact argv must later be supplied to run.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import json
import os
from pathlib import Path
import resource
import subprocess
import sys
import tempfile
import threading
import time

HERE = Path(__file__).resolve()
D = "research/minimal_core/integration/"
MAIN_FILE = "r66_r17_r32_native_child_restoration.py"
MAIN_BLOB = "79fc0f88ba577efb569c67669b45b9dad41b9ffd"
OUTPUT = "r66-r17-r33-r32-post-cycle-cpu.json"
ROOT = "78697db8eae1471c7291e5d3c8d204175c529a73"
TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
LIMITS = dict(cpu_usec=180000000, wall_ns=240000000000)
KW = dict(sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False)
FLAGS = dict(authority=False, execution_permission=False, production_activation=False,
    current_main_certified=False, independent_runner_certified=False,
    candidate_certified=False, full_original_native_oracle_completed=False,
    performance_certified=False, current_native_execution_eligibility="HOLD")


def need(value, reason):
    if not value:
        raise ValueError("r66r17r13_post_cycle_cpu:" + reason)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def raw(value):
    return (json.dumps(value, **KW) + "\n").encode()


def file_bytes(path):
    need(path.is_file() and not path.is_symlink() and path.resolve() == path,
         "exact_regular_file:" + str(path))
    return path.read_bytes()


def put(path, value):
    with path.open("xb") as target:
        target.write(raw(value))
        target.flush()
        os.fsync(target.fileno())


def git(repo, reference):
    return subprocess.check_output(["git", "-C", str(repo), "rev-parse", reference]).decode().strip()


def usage(which):
    return usage_values(resource.getrusage(which))


def usage_values(value):
    # rusage exposes seconds with microsecond accounting precision; conversion
    # preserves that CPU counter, and does not involve elapsed wall time.
    user, system = round(value.ru_utime * 1_000_000_000), round(value.ru_stime * 1_000_000_000)
    return dict(user_cpu_ns=user, system_cpu_ns=system, total_cpu_ns=user + system)


def delta(after, before):
    result = {key: after[key] - before[key] for key in before}
    need(all(type(value) is int and value >= 0 for value in result.values())
         and result["total_cpu_ns"] == result["user_cpu_ns"] + result["system_cpu_ns"],
         "monotonic_CPU_counters")
    return result


def proc_identity(pid):
    try:
        fields = Path("/proc/" + str(pid) + "/stat").read_text().rsplit(")", 1)[1].split()
        return dict(pid=pid, parent_pid=int(fields[1]), start_ticks=int(fields[19]),
                    cgroup=Path("/proc/" + str(pid) + "/cgroup").read_text().strip())
    except FileNotFoundError:
        return dict(pid=pid, start_ticks=None, cgroup=None, observation="NO_DATA_PROCESS_ALREADY_EXITED")


def measure(command, *, environment=None):
    """Measure one direct child and waited-descendant accounting; no shell."""
    need(type(command) is list and command and all(type(value) is str for value in command), "argv")
    owner_pid, owner_thread = os.getpid(), threading.get_ident()
    self_before, children_before = usage(resource.RUSAGE_SELF), usage(resource.RUSAGE_CHILDREN)
    process_before = time.process_time_ns()
    start = time.monotonic_ns()
    child = None
    launch_error = None
    waited, wait_status = None, None
    child_identity = None
    try:
        child = subprocess.Popen(command, env=environment, close_fds=True)
        child_identity = proc_identity(child.pid)
        while True:
            try:
                pid, wait_status, counters = os.wait4(child.pid, 0)
                break
            except InterruptedError:
                continue
        need(pid == child.pid, "waited_original_child")
        child.returncode = os.waitstatus_to_exitcode(wait_status)
        waited = usage_values(counters)
        return_code = child.returncode
    except OSError as error:
        if child is not None:
            # A wait-system failure must not leave an unobserved child running.
            child.kill()
            child.wait()
        launch_error = dict(type=type(error).__name__, message=str(error)[:1024])
        return_code = 127
    finally:
        end = time.monotonic_ns()
        process_after = time.process_time_ns()
        children_after, self_after = usage(resource.RUSAGE_CHILDREN), usage(resource.RUSAGE_SELF)
    self_delta = delta(self_after, self_before)
    children_delta = delta(children_after, children_before)
    need(os.getpid() == owner_pid and threading.get_ident() == owner_thread
         and end >= start and process_after >= process_before, "same_launcher_identity_and_clocks")
    # rusage exports rounded seconds; permit at most two microseconds per
    # component, and retain both raw counter deltas for review.
    accounting_matches = waited is not None and all(
        abs(waited[key] - children_delta[key]) <= 2000 for key in waited)
    observed = None if waited is None else waited["total_cpu_ns"] + self_delta["total_cpu_ns"]
    return dict(status="POST_CYCLE_WAITED_CPU_OBSERVED" if accounting_matches
                else "POST_CYCLE_CPU_ACCOUNTING_OBSTRUCTION",
        launcher_pid=owner_pid, launcher_thread=owner_thread, child_identity=child_identity,
        start_monotonic_ns=start, end_monotonic_ns=end, elapsed_ns=end - start,
        launcher_self_before=self_before, launcher_self_after=self_after, launcher_self_delta=self_delta,
        launcher_process_clock_delta_ns=process_after - process_before,
        children_before=children_before, children_after=children_after,
        waited_children_delta=children_delta, direct_child_wait4_usage=waited,
        wait4_and_CHILDREN_are_same_scope=True, wait4_CHILDREN_consistent=accounting_matches,
        wait4_CHILDREN_added_together=False, measured_post_cycle_waited_CPU_ns=observed,
        raw_wait_status=wait_status, command_returncode=return_code,
        propagated_shell_exit_code=return_code if return_code >= 0 else 128 - return_code,
        command_launch_error=launch_error, child_reaped=child is not None and child.returncode is not None,
        CPU_clock="getrusage_USER_SYSTEM_and_wait4", CPU_counter_precision_ns=1000,
        wall_clock="monotonic_ns", wall_time_converted_to_CPU=False,
        counted_child_scope="direct child plus descendant usage propagated through completed waits",
        detached_or_unwaited_descendant_coverage_proved=False,
        full_process_tree_CPU_upper_bound_certified=False)


def command_shape(record, command):
    need(len(command) == 11 and command[1:3] == ["-I", "-B"] and command[4] == "finish",
         "exact_isolated_finish_command")
    executable, main = Path(command[0]), Path(command[3])
    need(executable.is_absolute() and executable.resolve() == Path(sys.executable).resolve()
         and main.is_absolute() and main.name == MAIN_FILE and main.resolve() == main,
         "absolute_python_and_pinned_R32_main")
    paths = tuple(Path(value) for value in command[5:])
    need(all(path.is_absolute() and path.resolve() == path for path in paths), "six_absolute_finish_paths")
    repo, ref, hist, root, out, control = paths
    need(main == repo / D / MAIN_FILE and record.is_absolute() and record.resolve() == record
         and record.parent == out and record.name == OUTPUT and not record.exists()
         and out != control and out.parent == control.parent, "exact_output_and_command_namespace")
    return paths


def source_binding(record, command, expected_sha):
    repo, ref, hist, root, out, control = command_shape(record, command)
    need(all(path.is_dir() and not path.is_symlink() for path in (repo, ref, hist, root, out, control))
         and HERE == repo / D / HERE.name, "fixed_command_directories")
    main_data, own_data = file_bytes(repo / D / MAIN_FILE), file_bytes(HERE)
    need(git(repo, "HEAD") == expected_sha
         and git(repo, "HEAD:" + D + MAIN_FILE) == blob(main_data) == MAIN_BLOB
         and git(repo, "HEAD:" + D + HERE.name) == blob(own_data)
         and git(root, "HEAD") == ROOT and git(root, "HEAD^{tree}") == TREE,
         "committed_command_and_fixed_Native_root")
    return dict(verification_head=expected_sha, verification_tree=git(repo, "HEAD^{tree}"),
        main_path=str(repo / D / MAIN_FILE), main_blob=blob(main_data), main_sha256=sha(main_data),
        timer_path=str(HERE), timer_blob=blob(own_data), timer_sha256=sha(own_data),
        fixed_execution_root=ROOT, fixed_execution_tree=TREE,
        arguments=dict(repo=str(repo), ref=str(ref), historical_root=str(hist), native_root=str(root),
                       candidate_output=str(out), control_output=str(control)))


def preflight(record, command):
    """Check the real supplied command before cycles; no measured child starts."""
    binding = source_binding(record, command, os.environ["GITHUB_SHA"])
    return dict(schema="r66-r17-r13-post-cycle-CPU-preflight-v1", status="PASS",
        command=command, command_binding=binding, expected_output=str(record),
        supplied_command_source_bound=True, finish_command_executed=False,
        measurement_executed=False, native_execution_performed=False,
        Native_cycle_limits=LIMITS, Native_cycle_measurement_boundary_changed=False,
        Native_budget_relaxed=False, **FLAGS)


def cycle_segments(out, control, boot, start):
    """A diagnostic sum of disjoint observed segments, never an upper bound."""
    rows, total, complete, intervals, groups = {}, 0, True, [], set()
    for trial, directory in (("candidate", out), ("control", control)):
        for mode in ("normal", "optimized"):
            key = trial + "-" + mode
            path = directory / ("r65-cycle-" + mode + ".json")
            if not path.is_file() or path.is_symlink():
                rows[key] = dict(status="NO_DATA_ABSENT_CYCLE")
                complete = False
                continue
            data = file_bytes(path)
            cycle = json.loads(data)
            valid = (cycle.get("boot") == boot and cycle.get("mode") == mode
                and cycle.get("limits") == LIMITS and type(cycle.get("total_cpu_usec")) is int
                and cycle["total_cpu_usec"] > 0 and type(cycle.get("start_ns")) is int
                and type(cycle.get("end_ns")) is int and type(cycle.get("elapsed_ns")) is int
                and cycle["end_ns"] - cycle["start_ns"] == cycle["elapsed_ns"] > 0
                and cycle["end_ns"] <= start and cycle.get("drained") is True
                and cycle.get("scope") == "inclusive_cycle_cgroup_plus_external_monitor"
                and cycle.get("poll_interval_ms") == 20
                and type(cycle.get("outer_cgroup")) is str and cycle["outer_cgroup"] not in groups
                and type(cycle.get("monitor_cpu_usec")) is int and cycle["monitor_cpu_usec"] >= 0
                and cycle["cpu_after"]["usage_usec"] - cycle["cpu_before"]["usage_usec"]
                    == cycle["cgroup_cpu"]["usage_usec"] >= 0
                and cycle["total_cpu_usec"] == cycle["cgroup_cpu"]["usage_usec"] + cycle["monitor_cpu_usec"])
            rows[key] = dict(path=str(path), sha256=sha(data), git_blob=blob(data), scope_verified=valid,
                observed_CPU_usec=cycle.get("total_cpu_usec"), refusal=cycle.get("refusal"),
                completed_workload=cycle.get("exit_code") == 0 and cycle.get("refusal") is None,
                censored_value_is_completed_workload_CPU=False)
            if valid:
                total += cycle["total_cpu_usec"] * 1000
                intervals.append((cycle["start_ns"], cycle["end_ns"]))
                groups.add(cycle["outer_cgroup"])
            else:
                complete = False
    intervals.sort()
    complete = complete and all(a[1] <= b[0] for a, b in zip(intervals, intervals[1:]))
    return dict(records=rows, all_four_observed_cycle_scopes_verified=complete,
        all_four_observed_cycles_CPU_ns=total if complete else None,
        sum_proves_native_success=False, censored_cycles_remain_failures=True)


def run(record, command):
    environment = dict(os.environ)
    boot = Path("/proc/sys/kernel/random/boot_id").read_text().strip()
    identity = proc_identity(os.getpid())
    binding = source_binding(record, command, environment["GITHUB_SHA"])
    measurement = measure(command, environment=environment)
    obstructions = []
    try:
        unchanged = (source_binding(record, command, environment["GITHUB_SHA"]) == binding
            and dict(os.environ) == environment
            and Path("/proc/sys/kernel/random/boot_id").read_text().strip() == boot)
        if not unchanged:
            obstructions.append("post_measurement_source_or_environment_changed")
    except Exception as error:
        unchanged = False
        obstructions.append("post_measurement_binding:" + type(error).__name__ + ":" + str(error)[:2048])
    try:
        segments = cycle_segments(Path(command[9]), Path(command[10]), boot, measurement["start_monotonic_ns"])
    except (OSError, ValueError, KeyError, TypeError) as error:
        # Preserve the original command's failure and its measured CPU even
        # when the command leaves incomplete or invalid cycle metadata.
        segments = dict(status="NO_DATA_INVALID_CYCLE_METADATA", records={},
            all_four_observed_cycle_scopes_verified=False, all_four_observed_cycles_CPU_ns=None,
            obstruction=type(error).__name__ + ":" + str(error)[:2048],
            sum_proves_native_success=False, censored_cycles_remain_failures=True)
    selected_sum = None
    if unchanged and segments["all_four_observed_cycle_scopes_verified"] and measurement["wait4_CHILDREN_consistent"]:
        selected_sum = segments["all_four_observed_cycles_CPU_ns"] + measurement["measured_post_cycle_waited_CPU_ns"]
    report = dict(schema="r66-r17-r13-post-cycle-CPU-v1",
        status=measurement["status"] if unchanged else "POST_CYCLE_CONTEXT_OBSTRUCTION",
        boot=boot, runner=environment.get("RUNNER_NAME"), launcher_identity=identity,
        command=command, command_binding=binding, measurement=measurement, saved_cycle_segments=segments,
        observed_cycles_plus_post_cycle_waited_CPU_ns=selected_sum,
        selected_segment_sum_is_full_pipeline_CPU=False, full_pipeline_CPU_ns=None,
        full_pipeline_CPU_status="NO_DATA_UNMEASURED_SEGMENTS_AND_UNWAITED_DESCENDANT_SCOPE",
        Native_cycle_limits=LIMITS, Native_cycle_measurement_boundary_changed=False,
        post_cycle_audit_added_to_original_cycle_limit=False,
        Native_budget_relaxed=False, post_cycle_command_changes_original_audit=False,
        measured_interval_includes=["original finish process", "its propagated waited descendant CPU",
                                    "launcher CPU from prelaunch sample through completed wait"],
        measured_interval_excludes=["launcher startup and source guards", "postmeasurement source guards",
            "this record serialization/write/fsync", "training and heldout", "artifact packaging/publication",
            "other workflow steps", "unwaited or detached descendant CPU not propagated into wait4"],
        record_write_occurs_after_measurement=True, original_command_exit_preserved=True,
        source_and_environment_unchanged=unchanged, obstructions=obstructions,
        original_Native_success_inferred=False, **FLAGS)
    put(record, report)
    return measurement["propagated_shell_exit_code"]


def selftest():
    """Real process accounting mechanism only; no Native run or fixture."""
    python = str(Path(sys.executable).resolve())
    cpu = "sum(i*i for i in range(300000))"
    child_code = "import subprocess,sys;" + cpu + ";subprocess.run([sys.executable,'-I','-B','-c'," + repr(cpu) + "],check=True)"
    result = measure([python, "-I", "-B", "-c", child_code])
    need(result["status"] == "POST_CYCLE_WAITED_CPU_OBSERVED" and result["command_returncode"] == 0
         and result["propagated_shell_exit_code"] == 0 and result["child_reaped"] is True
         and result["waited_children_delta"]["total_cpu_ns"] > 0
         and result["measured_post_cycle_waited_CPU_ns"]
             == result["direct_child_wait4_usage"]["total_cpu_ns"] + result["launcher_self_delta"]["total_cpu_ns"],
         "actual_waited_child_and_descendant_accounting")
    failed = measure([python, "-I", "-B", "-c", "raise SystemExit(7)"])
    signaled = measure([python, "-I", "-B", "-c", "import os,signal;os.kill(os.getpid(),signal.SIGTERM)"])
    need(failed["command_returncode"] == failed["propagated_shell_exit_code"] == 7
         and signaled["command_returncode"] == -15 and signaled["propagated_shell_exit_code"] == 143,
         "original_failure_and_signal_exit_preserved")
    rejected = []
    with tempfile.TemporaryDirectory(prefix="r17-r13-post-cycle-selftest-") as temporary:
        base = Path(temporary).resolve()
        args = [python, "-I", "-B", str(base / D / MAIN_FILE), "finish"]
        args += [str(base), str(base / "ref"), str(base / "hist"), str(base / "root"),
                 str(base / "out"), str(base / "control")]
        record = base / "out" / OUTPUT
        command_shape(record, args)
        cases = [("arbitrary_operation", 4, "worker"), ("relative_python", 0, "python3"),
                 ("missing_isolation", 1, "-O"), ("other_main", 3, str(base / D / "other.py")),
                 ("rejected_R20_main", 3, str(base / D / "r66_r17_r20_native_child_restoration.py")),
                 ("previous_R8_main", 3, str(base / D / "r66_r17_r8_native_child_restoration.py")),
                 ("unconfigured_R13_main", 3, str(base / D / "r66_r17_r13_native_child_restoration.py")),
                 ("relative_argument", 8, "root")]
        for label, index, value in cases:
            changed = list(args)
            changed[index] = value
            try:
                command_shape(record, changed)
            except ValueError:
                rejected.append(label)
            else:
                need(False, "negative_accepted:" + label)
        for label, name in (("previous_R8_output", "r66-r17-r8-post-cycle-cpu.json"),
                            ("previous_R12_output", "r66-r17-r12-post-cycle-cpu.json")):
            try:
                command_shape(record.with_name(name), args)
            except ValueError:
                rejected.append(label)
            else:
                need(False, "negative_accepted:" + label)
        record.parent.mkdir()
        record.write_bytes(b"already present\n")
        try:
            command_shape(record, args)
        except ValueError:
            rejected.append("existing_output")
        else:
            need(False, "negative_accepted:existing_output")
    return dict(schema="r66-r17-r13-post-cycle-CPU-selftest-v1", status="PASS",
        actual_waited_child_and_descendant_test=True, real_return_code_7_preserved=True,
        real_signal_15_status_143_preserved=True, negative_cases_rejected=rejected,
        selftest_CPU_values_are_not_Native_measurements=True, wall_time_converted_to_CPU=False,
        wait4_CHILDREN_double_counted=False, native_execution_performed=False,
        Native_cycle_boundary_changed=False, Native_budget_relaxed=False, **FLAGS)


if __name__ == "__main__":
    need(len(sys.argv) > 1, "command_required")
    if sys.argv[1] == "run":
        need(len(sys.argv) == 14, "run_arguments")
        sys.exit(run(Path(sys.argv[2]).resolve(), sys.argv[3:]))
    elif sys.argv[1] == "preflight":
        need(len(sys.argv) == 14, "preflight_arguments")
        sys.stdout.buffer.write(raw(preflight(Path(sys.argv[2]).resolve(), sys.argv[3:])))
    elif sys.argv[1] == "selftest":
        need(len(sys.argv) == 2, "selftest_arguments")
        sys.stdout.buffer.write(raw(selftest()))
    else:
        need(False, "unknown_command")

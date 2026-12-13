"""R12 integration regression with durable per-case runner-boundary evidence.

Usage: selftest MAIN_SOURCE OUT CONTROL

Only the real main's read-only boundary_probe is executed.  Every subprocess
starts with PATH/LANG only, except the explicit conflicting-runner refusal case.
No runner is restored from the subject serializer plan.  No clock/environment
reader is replaced, no benchmark is repeated, and no Native/cgroup entry runs.
All evidence mutations are confined to disposable independent file copies.
Every actual subprocess response is recorded and flushed before it is judged.
R11's boundary schema, delegated context, selector and forty cases are retained.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""

import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile


SCHEMA = "r66-r17-r12-runner-boundary-selftest-v1"
PROGRESS_SCHEMA = "r66-r17-r12-runner-boundary-progress-v1"
PROGRESS_FILE = "r66-r17-r12-runner-boundary-progress.jsonl"
BOUNDARY_SCHEMA = "r66-r17-r11-runner-boundary-probe-v1"
MARKER = "r66-r17-trial.json"
RUNNER_OBSERVATION = "r65-r3-runner-observation.json"
SELECTOR = "r66_r17_r11_serializer_selection.py"
MODES = ("normal", "optimized")
SANITIZED_ENV = {"PATH": "/usr/bin:/bin", "LANG": "C.UTF-8"}

DRIVER = r'''
import importlib.util, json, os, sys
from pathlib import Path
source, evidence, mode, operation = sys.argv[1:]
spec = importlib.util.spec_from_file_location("r11_runner_probe_actual_main", source)
main = importlib.util.module_from_spec(spec)
sys.modules[spec.name] = main
spec.loader.exec_module(main)
if bool(sys.flags.optimize) != (mode == "optimized"):
    raise ValueError("probe_interpreter_mode")
try:
    if operation == "boundary":
        result = main.boundary_probe(Path(evidence), mode)
    elif operation == "direct_without_context":
        result = main.helper("r66_r17_r11_serializer_selection.py").live(Path(evidence))
    else:
        raise ValueError("probe_operation")
except Exception as error:
    print(json.dumps(dict(status="REFUSED", operation=operation,
        error_type=type(error).__name__, error_message=str(error),
        environment_keys=sorted(os.environ)), sort_keys=True))
    raise SystemExit(3)
print(json.dumps(dict(status="RETURNED", operation=operation, result=result,
    environment_keys=sorted(os.environ)), sort_keys=True))
'''


def need(value, label):
    if not value:
        raise ValueError("r66r17r12_runner_probe:" + label)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def read(path):
    return json.loads(path.read_bytes())


class Progress:
    """One exclusively created stream, only appended to, including on failure."""

    def __init__(self, stream, metadata):
        self.stream, self.metadata, self.sequence = stream, dict(metadata), 0

    def record(self, **entry):
        row = dict(self.metadata, schema=PROGRESS_SCHEMA, sequence=self.sequence, **entry)
        self.stream.write((json.dumps(row, sort_keys=True, separators=(",", ":"),
                                      ensure_ascii=False, allow_nan=False) + "\n").encode())
        self.stream.flush()
        os.fsync(self.stream.fileno())
        self.sequence += 1


def write_disposable(path, value):
    """Caller supplies only a path inside its current temporary evidence copy."""
    path.write_bytes((json.dumps(value, sort_keys=True, separators=(",", ":"),
                                ensure_ascii=False, allow_nan=False) + "\n").encode())


def evidence_snapshot(directory):
    need(directory.is_dir(), "evidence_directory")
    files = {}
    for path in sorted(directory.iterdir()):
        if path.suffix != ".json":
            continue
        need(path.is_file() and not path.is_symlink(), "regular_evidence_json:" + path.name)
        files[path.name] = sha(path.read_bytes())
    need(MARKER in files and RUNNER_OBSERVATION in files, "delegated_context_files")
    return files


def copy_evidence(source, destination, snapshot):
    """The live boundary reads top-level plans/profile/report JSON only.

    Source-root references inside those exact bytes remain unchanged.  A
    positive relocated-copy test must pass before any mutation is tested.
    No hardlinks or symlinks are used, so a fault cannot change the originals.
    """
    destination.mkdir(parents=True)
    for name, expected in snapshot.items():
        source_path, destination_path = source / name, destination / name
        need(sha(source_path.read_bytes()) == expected, "original_evidence_changed:" + name)
        shutil.copy2(source_path, destination_path)
        need(sha(destination_path.read_bytes()) == expected, "copy_bytes:" + name)


def invoke(main_source, directory, mode, operation="boundary", conflicting_runner=None,
           *, progress, case, trial):
    environment = dict(SANITIZED_ENV)
    if conflicting_runner is not None:
        environment["RUNNER_NAME"] = conflicting_runner
    argv = [sys.executable, "-I", "-B"]
    if mode == "optimized":
        argv.append("-O")
    argv += ["-c", DRIVER, str(main_source), str(directory), mode, operation]
    try:
        completed = subprocess.run(argv, env=environment, capture_output=True, text=True,
                                   timeout=60, check=False)
    except (OSError, subprocess.TimeoutExpired) as error:
        progress.record(event="subprocess_error", case=case, trial=trial, mode=mode,
            operation=operation, code=None, response=None,
            error_type=type(error).__name__, error_message=str(error),
            environment_keys=sorted(environment))
        raise
    response, protocol_error = None, None
    try:
        response = json.loads(completed.stdout)
    except (ValueError, TypeError) as error:
        protocol_error = dict(error_type=type(error).__name__, error_message=str(error))
    # Persist the actual response before protocol, environment or acceptance
    # assertions. In particular, FileNotFoundError is evidence, not a pass.
    progress.record(event="case_response", case=case, trial=trial, mode=mode,
        operation=operation, code=completed.returncode, response=response,
        stdout=completed.stdout, stderr=completed.stderr, protocol_error=protocol_error,
        environment_keys=sorted(environment))
    if protocol_error is not None:
        raise ValueError("r66r17r12_runner_probe:subprocess_protocol:" +
                         completed.stderr[-2000:])
    need(type(response) is dict and response.get("operation") == operation
         and response.get("environment_keys") == sorted(environment), "exact_sanitized_environment")
    return completed.returncode, response


def positive(main_source, directory, mode, expected_trial, *, progress):
    code, response = invoke(main_source, directory, mode, progress=progress,
                            case="valid_context", trial=expected_trial)
    need(code == 0 and response.get("status") == "RETURNED", "valid_context_must_pass:" + mode)
    result = response["result"]
    marker = read(directory / MARKER)
    need(type(result) is dict and result.get("schema") == BOUNDARY_SCHEMA
         and result.get("status") == "PASS" and result.get("trial") == expected_trial
         and marker["trial"] == expected_trial and result.get("mode") == mode
         and result.get("runner") == marker["runner"] and result.get("boot") == marker["boot"]
         and result.get("environment_runner_present") is False
         and result.get("raw_oracle_executed") is False, "positive_boundary_contract")
    for result_key, marker_key in (("child_plan_sha256", "plan_sha256"),
                                   ("serializer_plan_sha256", "serializer_plan_sha256"),
                                   ("parse_plan_sha256", "parse_plan_sha256")):
        need(result[result_key] == marker[marker_key], "positive_plan_binding:" + result_key)
    need(result["trial_receipt_sha256"] == sha((directory / MARKER).read_bytes()),
         "positive_trial_receipt_bytes")
    return dict(trial=expected_trial, mode=mode, status="PASS", runner=result["runner"],
                boot=result["boot"], trial_receipt_sha256=result["trial_receipt_sha256"],
                environment_runner_present=False, raw_oracle_executed=False)


def different_hex(value, length):
    replacement = "0" * length
    return "f" * length if value == replacement else replacement


def mutate(directory, case):
    marker_path = directory / MARKER
    marker = read(marker_path)
    if case == "missing_trial_context":
        marker_path.unlink()
        return
    if case == "authority_escalation":
        marker["authority"] = True
    elif case == "active_now_escalation":
        marker["active_now"] = True
    elif case == "future_only_removed":
        marker["future_only"] = False
    elif case == "stale_marker_runner":
        marker["runner"] += ":stale-probe"
    elif case == "stale_marker_boot":
        marker["boot"] = "00000000-0000-0000-0000-000000000000"
        need(marker["boot"] != read(marker_path)["boot"], "stale_boot_differs")
    elif case == "invalid_trial_label":
        marker["trial"] = "outside-the-finite-trial-domain"
    elif case == "changed_marker_schema":
        marker["schema"] = "not-the-R11-context-schema"
    elif case == "stale_verification_head":
        marker["verification_head"] = different_hex(marker["verification_head"], 40)
    elif case == "changed_main_blob":
        marker["main_blob"] = different_hex(marker["main_blob"], 40)
    elif case == "changed_helper_blob":
        name = sorted(marker["helper_source_blobs"])[0]
        marker["helper_source_blobs"][name] = different_hex(marker["helper_source_blobs"][name], 40)
    elif case in ("changed_child_plan_digest", "changed_serializer_plan_digest",
                  "changed_parse_plan_digest", "changed_runner_observation_digest"):
        field = {"changed_child_plan_digest": "plan_sha256",
                 "changed_serializer_plan_digest": "serializer_plan_sha256",
                 "changed_parse_plan_digest": "parse_plan_sha256",
                 "changed_runner_observation_digest": "runner_observation_sha256"}[case]
        marker[field] = different_hex(marker[field], 64)
    elif case == "coherent_stale_runner_records":
        observation_path = directory / RUNNER_OBSERVATION
        observation = read(observation_path)
        stale = marker["runner"] + ":coherent-stale-probe"
        marker["runner"] = observation["runner"] = stale
        write_disposable(observation_path, observation)
        marker["runner_observation_sha256"] = sha(observation_path.read_bytes())
    elif case in ("conflicting_environment_runner", "absent_delegated_context"):
        return
    else:
        raise ValueError("unknown_probe_mutation:" + case)
    write_disposable(marker_path, marker)


CASES = ("stale_marker_runner", "stale_marker_boot", "conflicting_environment_runner",
         "absent_delegated_context", "missing_trial_context", "authority_escalation",
         "active_now_escalation", "future_only_removed", "invalid_trial_label", "changed_marker_schema",
         "stale_verification_head", "changed_main_blob", "changed_helper_blob",
         "changed_child_plan_digest", "changed_serializer_plan_digest",
         "changed_parse_plan_digest", "changed_runner_observation_digest",
         "coherent_stale_runner_records")


def selftest(main_source, out, control):
    main_source, out, control = (Path(value).resolve() for value in (main_source, out, control))
    need(main_source.is_file() and not main_source.is_symlink()
         and out != control, "main_and_evidence_paths")
    source_before = main_source.read_bytes()
    snapshots = {"candidate": evidence_snapshot(out), "control": evidence_snapshot(control)}
    need(read(out / MARKER)["trial"] == "candidate"
         and read(control / MARKER)["trial"] == "control", "prepared_trial_markers")
    prepared = read(out / MARKER)
    metadata = dict(main_blob=blob(source_before), main_sha256=sha(source_before),
        main_source=str(main_source), probe_blob=blob(Path(__file__).read_bytes()),
        prepared_verification_head=prepared["verification_head"],
        workflow_head=os.environ.get("GITHUB_SHA"), workflow_run_id=os.environ.get("GITHUB_RUN_ID"),
        workflow_run_attempt=os.environ.get("GITHUB_RUN_ATTEMPT"))
    successes, refusals = [], []
    progress_path = out / PROGRESS_FILE
    with progress_path.open("xb") as progress_stream, tempfile.TemporaryDirectory(prefix="r12-runner-boundary-") as temporary:
        progress = Progress(progress_stream, metadata)
        progress.record(event="started", positive_cases=4, refusal_cases=len(CASES) * len(MODES),
                        positive_runner_environment_injected=False)
        temporary = Path(temporary)
        for trial, source in (("candidate", out), ("control", control)):
            directory = temporary / ("valid-" + trial)
            copy_evidence(source, directory, snapshots[trial])
            for mode in MODES:
                successes.append(positive(main_source, directory, mode, trial, progress=progress))
        for case in CASES:
            for mode in MODES:
                directory = temporary / (case + "-" + mode)
                copy_evidence(control, directory, snapshots["control"])
                mutate(directory, case)
                operation = "direct_without_context" if case == "absent_delegated_context" else "boundary"
                conflicting = (read(directory / MARKER)["runner"] + ":conflicting-environment-probe"
                               if case == "conflicting_environment_runner" else None)
                code, response = invoke(main_source, directory, mode, operation, conflicting,
                                        progress=progress, case=case, trial="control")
                allowed_errors = ("ValueError", "TypeError") if case == "absent_delegated_context" else ("ValueError",)
                need(code == 3 and response.get("status") == "REFUSED"
                     and response.get("error_type") in allowed_errors,
                     "mutation_not_refused_by_contract:" + case + ":" + mode)
                refusals.append(dict(case=case, mode=mode, status="REFUSED",
                    error_type=response["error_type"], error_message=response["error_message"],
                    explicit_conflicting_environment=conflicting is not None))
        progress.record(event="all_cases_observed", positive_count=len(successes),
                        refusal_count=len(refusals))
    need(main_source.read_bytes() == source_before, "original_main_unchanged")
    for trial, source in (("candidate", out), ("control", control)):
        need(evidence_snapshot(source) == snapshots[trial], "original_evidence_unchanged:" + trial)
    return dict(schema=SCHEMA, status="PASS", main_blob=blob(source_before),
        main_sha256=sha(source_before), probe_blob=blob(Path(__file__).read_bytes()),
        progress_file=PROGRESS_FILE, progress_sha256=sha(progress_path.read_bytes()),
        case_responses_flushed_before_assertions=True,
        positive_cases=successes, refused_cases=refusals,
        positive_count=len(successes), refusal_count=len(refusals), modes=list(MODES),
        positive_environment_keys=sorted(SANITIZED_ENV), positive_runner_environment_injected=False,
        relocated_evidence_supported=True, source_and_original_evidence_unchanged=True,
        actual_main_boundary_called=True, direct_missing_context_refused=True,
        environment_or_clock_reader_monkeypatched=False, benchmark_executed=False,
        cgroups_created=False, raw_oracle_executed=False, native_cycles_executed=False,
        authority=False, production_activation=False, current_main_certified=False)


if __name__ == "__main__":
    need(len(sys.argv) == 5 and sys.argv[1] == "selftest", "usage:selftest MAIN_SOURCE OUT CONTROL")
    print(json.dumps(selftest(*sys.argv[2:]), sort_keys=True))

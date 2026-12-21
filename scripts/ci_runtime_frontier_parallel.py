#!/usr/bin/env python3
"""CI scheduling for the pinned cumulative runtime suite. Keep the original CLI intact."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import hashlib
import os
import sys

ROOT = Path(__file__).resolve().parents[1]
RUNNER = ROOT / "scripts/run_kuuos_runtime_full_check_v0_55.py"
PIN = "e529fca18f44687c271c3c958890dfb3940bc62a"


def run_lane(runner, steps, env):
    for validator, module in steps:
        status = runner._run_validator(validator, env)
        if status:
            return status
        status = runner._run_command(module, (sys.executable, "-m", "unittest", "-v", module), env)
        if status:
            return status
    return 0


def run(runner):
    # These are the same serial prerequisites as the pinned main().
    for check in (runner.run_v054_full_check, runner.check_modular_evolution_mesh_v0_1,
                  runner.check_v055):
        if check() != 0:
            return 1
    env = runner._runtime_environment()
    if runner._run_validators(runner.VALIDATORS_AFTER_V055, env) != 0:
        return 1

    # Keep the repository transaction chain and the Lean/Python chain ordered
    # internally. Every original pair, including repeated validators, runs.
    steps = runner.FRONTIER_STEPS_AFTER_V095
    split = next(i for i, (_, name) in enumerate(steps)
                 if name == "tests.test_kuuos_adaptive_retrieval_policy_v0_1")
    print(f"Runtime frontier: {split} repository and {len(steps)-split} policy/bridge pairs",
          flush=True)
    with ThreadPoolExecutor(max_workers=2) as pool:
        jobs = [pool.submit(run_lane, runner, lane, env.copy())
                for lane in (steps[:split], steps[split:])]
        codes = [job.result() for job in jobs]
    return codes[0] or codes[1]


if __name__ == "__main__":
    if sys.argv[1:] != ["python3", str(RUNNER.relative_to(ROOT))]:
        raise SystemExit("expected the canonical python3 runtime command")
    data = RUNNER.read_bytes()
    blob = hashlib.sha1(b"blob %d\0" % len(data) + data).hexdigest()
    if blob != PIN or os.cpu_count() == 1:
        print("Using serial runtime entrypoint", flush=True)
        os.execvp(sys.argv[1], sys.argv[1:])
    sys.path.insert(0, str(ROOT))
    from scripts import run_kuuos_runtime_full_check_v0_55 as runtime
    raise SystemExit(run(runtime))

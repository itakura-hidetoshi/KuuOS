# R46 — exact append recovery and observed worker-group death

This additive experiment starts from the actual independently certified
R45 final transcript and observed term history, preserving all nine
rows and the selected R42 GRAVE archive. The old R45 test is replayed
and its output and both replay files compared with the pinned artifact.

One retained trusted single-threaded host owns the current tip and
exact pending append intent. A prepared append binds old byte length,
old image hash, parent tip, exact new row bytes and new tip. A local
prefix may be repaired only by appending the missing part of that
exact row. The old bytes must be intact. A forked suffix, truncated
base, missing file, unregistered full suffix or missing retained
intent cannot be repaired by guessing. Every byte cut of the same
350-byte authorized configuration row, including zero and full length,
is exercised with actual fsync'd files. These are injected interruption
fixtures, not proof of filesystem or power-loss atomicity.

The existing R45 worker runs in a separate Linux process group.
Recovery requires an observed abnormal exit of the exact selected
worker, prior confirmation of its group identity, no non-zombie group
members, and the same retained transcript reservation. The test kills
a disposable worker while a deliberately surviving child remains:
parent death alone is HOLD. Only after explicitly ending that owned
fixture group and observing no running members does the owner permit
a new boot. A second group failure is also executed. This is cooperative
same-host containment; it does not cover escaping descendants, PID
reuse under an adversarial host, a worker that died before identity
confirmation, or disappearance of the retained host. A nonrunning
zombie is not an active process. No general process-killing API is
exposed to consumers.

The tests start from the final three allowed roots, preserve both
prior revocations, append one additional revocation, and compare all
25 roots against an independent causal traversal after each actual
restart. Boot reservation 8 is committed but never launched. Actual
observations are for incarnations 6, 7 and 9 only; replay of the reserved
term is not evidence of a historical live worker. Old ports and
old evidence remain invalid. Output includes the full append-only
transcript, real death observations, restart observations and the
complete byte-cut inventory.

No automatic restart, live reconfiguration, durable external authority,
recovery from unconfirmed death, host crash or power-loss guarantee,
new execution permission, production authority, source retirement,
new Lean proof or Python refinement. The retained host and exclusive
ownership remain trust premises. An old transcript plus an externally
accepted old tip still reproduces the old policy; the total trust reset
obstruction is preserved. Historical read bytes already delivered
cannot be recalled by this mechanism.

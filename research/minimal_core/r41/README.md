# R41 shared read kernel with explicitly distinct contracts

R41 reduces orchestration duplication, not the number of distinct
observable contracts. It introduces no additional retained trust layer.

The one frame constructor preserves the R37 scalar order: current
coordinator capability; outer term (read only); R35 domain/alias guard;
membership (read only); genuine root lookup; unanimous pin and exact
projection; terminal point/boundary construction; epoch check (read only);
R34/R33 gate. For batch read it retains R38's different order: canonical
bundle check; capability; domain/alias guard; term/membership; unanimous
pin and projection; epoch; individual root lookup and terminal checks.
Batch validation and immediate observation use the same batch preflight.
Local refusal records, order, evidence types and read bytes are preserved.

One existing R39 ordered stream traversal and R40 immediate adapter are
reused. Each exposed operation acquires the common frame once. A scalar
operation still raises its error, a batch operation returns its ordered
local errors, and an immediate observation returns separate validation
and read outcomes. No later delivery is authorized by an earlier
observation. A successful read never grants execution authority.

The tests replay the exact R40 result; compare five original operations
with the candidate on 25 genuine roots, including context ABA, cumulative
revocation, member/coordinator turnover, empty and unknown requests,
forged/malformed evidence, mixed fault priorities, injected read refusal,
missing/truncated terminal DB, and reobservation. An isolated probe makes
the old scalar and batch orchestration entry points unavailable and
counts new frame, pin, projection and terminal acquisitions.

Scope: trusted controlled same-host fixture, exclusive raw IPC, stable
inputs in the differential comparison. No all-input equivalence, no
latency or overall code-size benchmark, no distributed fencing or
atomic delivery, no Lean/Python refinement, no real revocation. The
old source modules remain dependencies and the total trust reset
counterexample remains. No production cutover, source deletion or GRAVE
receipt is implied. Retirement of an active route requires a separately
authenticated, scoped lifecycle handover; the general scalar and delayed
contracts must remain available. Prior evidence is append-only.

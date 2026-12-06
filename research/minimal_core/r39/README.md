# R39 stream-wise authenticated replay sharing

New finite shadow candidate. Reuses R38's shared scope and wire format,
R34's terminal checked context and R33 R3's root gate. It acquires the
authenticated terminal replay once per stream per operation, retaining
individual root checks, distinct errors and order. Interleaved requests
return results in the original order. No additional issuer or authority.

Tests reexecute the R38 certified result and compare R38/R39 against 25
actual roots over finite stable states, including context ABA, witness
and coordinator turnover, revocation and reobservation. Unknown roots,
four forged fields, missing/truncated terminal copies and lock exclusion
are checked. Counters measure invocations of terminal checked contexts
and the durable-stream subset, not timing or memory. On a failed stream
transaction, no successful value from that stream is returned.

Retirement analysis: R37 scalar and R38/R39 batch APIs do not have the
same error precedence on mixed faults. The actual tests retain two
counterexamples: an unbound root with pending witnesses; an unbound root
with a stale projection. Scalar returns local NO_DATA, batch returns the
common-scope HOLD. Thus no global scalar retirement. R39 deliberately
reuses SharedRead._scope and _root, so no retirement of the R38 source.
This supports a narrower reduction of duplicated work under stable
inputs, not a new lifecycle GRAVE receipt. Existing routes remain.

Assumptions: trusted fixture, existing fence and exclusive witness IPC,
stable terminal inputs during comparisons. Holding a stream lock across
roots changes scheduling, so no claim of arbitrary concurrent
observational equivalence or atomic external delivery. Retain total
trust reset counterexample. No source deletion, production permission,
actual revocation, formal Python refinement, native F55 bridge, or new
Lean proof.

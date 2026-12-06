# R40 immediate observation: a restricted composition of existing routes

R39's stream traversal, R38's common scope, and R34/R33's authenticated
terminal and root checks are reused verbatim. The new operation explicitly
requests immediate materialization rather than a separately timed read.
It acquires the same fence, witness pin and projection transaction once
and invokes the existing R39 stream traversal once. At each root it
performs Gate.revalidate and Gate.read with the returned evidence, under
the same terminal checked context. It does not bypass Gate.read's second
validation or final checkpoint comparison. It returns the existing
Bundle format, ordered validation refusals, read bytes and ordered read
refusals. No new authority or lifecycle state is added.

Compare with R39's two-pass operation on actual R23 archive roots over
nine measured stable states and five supplementary cases (unknown root,
empty request, read-stage refusal, missing and truncated terminal).
Count entries into group pin, projection exact check and terminal checked
context, including attempts that fail. These counts are not latency or
heap benchmarks. Compare exact evidence, bytes and local refusal reasons.

Retain the R39 scalar/batch error precedence counterexamples and add an
actual intervening update between legacy validation and read: the delayed
read must fail on stale evidence, whereas an earlier immediate observation
has already materialized. Its returned evidence cannot authorize a later
read without rechecking. This is a contract distinction, not a relaxation
of freshness. The retained fence and exclusive raw endpoints are still
trusted. Stream locks do not imply atomic delivery after unlock.

Only the immediate observation contract is a candidate for omitting the
separate two-pass activity. The general scalar diagnostic route, delayed
evidence reads and existing R39/R38/R34/R33 sources must remain. No GRAVE
receipt, production cutover, source deletion, actual revocation, new Lean
proof, formal Python refinement, distributed fencing or native F55
semantic bridge is claimed. Total trust reset remains an explicit
counterexample. The R39 independent result is replayed and fixed by its
actual output digest.

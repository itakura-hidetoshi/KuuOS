# R35 retained process witness and durable read-only projection

Additive finite research fixture. R34 and R33 R3 remain unchanged.

A spawned witness process owns a monotonically extended configuration
history for the seven authenticated terminal streams. The domain binds
the actual 25 root identities, all terminal identities, and the 99-node
causal graph. A separately held writer channel uses exact-tip CAS; the
read channel can pin and release, but cannot advance. The configuration
contains a single global cumulative revocation set and per-stream read
contexts. Each epoch commits to its parent and entire configuration.

SQLite is only a durable projection of the witnessed history. On read,
the exact history must match. Recovery appends only a missing witnessed
suffix to an exact prefix. Missing files, divergent histories, ahead
projections and unavailable witnesses fail closed. No read or reopening
automatically provisions a replacement. Read materialization holds the
witness pin, projection write-exclusion lock, and R34 terminal boundary in
that order. R33 R3 Point and ReadEvidence are reused; the outer evidence
also binds the complete epoch chain tip to prevent history substitution
when the visible configuration is equal.

The regression replays the independently certified R34 result, exercises
all 25 real roots, checks global revocation across all seven streams,
tests exact-prefix interruption recovery and fork refusal, CAS contention,
read pin exclusion and context ABA. It compares cumulative revocation on
all 99 nodes against independent ancestor traversal on every root.

Trust model: the witness is a separate process, not a physically
independent or durable production service. Its in-memory history and
IPC endpoints are trusted in the fixture; process death fails closed.
If the entire trusted witness is replaced with a fresh genesis and the
local projection is rolled back, revocation history can be lost. The
regression explicitly retains that counterexample. No claim of protection
when every trust domain is rolled back; no atomic delivery outside the
locks, no real revocation, production authority, old ingress, canonical
lifecycle mutation, R33 R2 integration, native F55 semantics or Lean proof.

The process witness is an explicit new experiment, not recovery of the
missing R33 R1 source. No prior certification is promoted.

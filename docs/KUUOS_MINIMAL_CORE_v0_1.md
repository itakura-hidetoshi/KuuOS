# KuuOS Minimal Core v0.1 — main integration candidate

Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

## Goal and scope

The core is the smallest common boundary for turning free candidate generation
into a checked, persistent native transition. Main already contains the
six native kernels/stores and the v0.10 checked pure transition adapter.
Do not port the research branch's fixture credentials, process manager,
historical test archives or a parallel lifecycle engine into main.

Use one optional runtime entry, observe_native / commit_native, against the
already initialized DecisionOS, PlanOS, ActOS, ObserveOS, VerifyOS, LearnOS
stores. Original kernels, validators, store format, locks, replay and
snapshot writer remain unchanged. No new database, migration, daemon,
role issuer, or automatically selected authority. The core retains the
original JSONL commit format and appends exactly one original commit row.

The trusted host retains a NativeTip independently of the mutable store:
OS, local root, genesis bytes hash, full ledger bytes hash, native commit
digest, state digest, count. Under the original native store lock, replay
the original store and compare the actual canonical snapshot, complete
ledger bytes and retained tip. Use existing v0.10 to check the actual
native transition before any append. Return native REJECTED/REPLAYED
unchanged without appending. On APPLIED write the original native commit
and use the original atomic snapshot writer, then reobserve the exact
append. A failed write/reobservation is NO_DATA, never an automatic retry.

Observation is not an independently trusted anchor or authorization.
The caller, not a generated candidate, must supply the root and retained
tip. Original direct store access remains available for existing callers;
the opt-in path is not enforced across all applications yet.

## Integration path (rather than more research-only service layers)

1. Integrate the six native stores under one versioned entry and verify
   byte-identical complete native ledgers, unchanged old readers/writers,
   negative cases and a real competing-writer test. This is the first
   main-targeted change; independent CI and normal PR Governance required.
2. Connect existing v0.3 Decision -> Plural -> Wa -> Plan, v0.4 Plan -> Act
   and v0.2 Act -> Observe -> Verify -> Learn typed handoffs at actual
   initialization/activation sites. No direct Decision -> Plan shortcut.
   No new OS semantics or a new universal sequential state machine.
3. Add only necessary existing provenance revocation, recovery and
   lifecycle components when a real main caller needs them. Preserve
   alternative hypotheses and unresolved obstructions. Default routing
   can change only after original-call-site comparison, independent
   tests and review; do not import research fixtures as production authority.

R56 independent CI run 47647971380 and retained research commit
ad3406812c2c0253d714623a279e495b70413547 preserve the limited stopped/idle
recovery result. That experiment is not an integration dependency.
Existing R46-R56 mechanisms are research evidence, not required runtime
layers. The new main candidate is based on 32d324059b1f9c940f5270617e77f83bba36fcc5.

## Boundaries and remaining work

Only native local pure event persistence is in scope. The initial native
store, existing OS rules, and caller's trusted host are premises. No
external effect dispatch, new ActOS license, authentication of historic
receipt issuers, cross-store atomicity, durable external head service,
global rollback resistance, or Python-to-Lean refinement. No new Lean
theorem; existing Wa and ActOS no-authority theorems retain their stated
premises. The original stores remain a bypass for callers who do not
choose this versioned entry. The same local lock is required of all
cooperating writers. No protection against a malicious host replacing the
whole trust domain. On snapshot mismatch or uncertain append the core
does not repair, delete, or silently adopt the observed head; separately
authorized native recovery remains necessary. R56 in-flight death is
unresolved; it is not needed for this pure event boundary.

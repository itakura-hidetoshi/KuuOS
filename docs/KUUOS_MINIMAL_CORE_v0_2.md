# Minimal Core v0.2 — eight native stores and typed upper initialization

Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

## Main integration, not another research service

v0.1 is already integrated by PR #3720 (main
e29b3e3d614c5fdbaebd4a9f74a78253fc1f4d88). Retain its exact historical
module. v0.2 reuses its NativeTip/NativeObservation/NativeCommit and
original locked observation; one successor writer uses the same row
construction/append algorithm across all eight native stores. The six
original pure-event guards are v0.10; the already implemented Plural/Wa
guards are v0.12. No fixture monkeypatch, extra database, issuer,
supervisor, or replacement scoring/evaluation logic.

The three supported initialization edges are exactly:
DecisionOS -> DecisionOSPlural -> DecisionOSWa -> PlanOS.
initialize_successor reads the actual original committed source under
its native lock and compares the externally retained NativeTip. The host
supplies only the original constructor's configuration and, for Wa ->
Plan, the already supplied original replan activation receipt. Source
states and lineage cannot be replaced by candidate configuration.
Call the unchanged original target constructor and v0.3 edge auditor
before using the unchanged original target store.initialize. Reobserve
the target genesis, empty ledger and snapshot and unchanged source
while retaining the source lock. Preserve a partial initialization
as NO_DATA, with no automatic repair, retry or deletion.

The returned handoff binds the observed source and target tips; the
original genesis retains its own native source identifiers and digests.
It is not a new durable cross-store receipt registry. No direct Decision
to Plan shortcut. Veto/appeal history and Wa route remain with the
existing v0.3/v0.12 checks.

## Acceptance

Replay actual original v1.3 native fixture events through the successor
entry for eight stores; use real initialize_successor calls for the
three upper edges. Compare complete native genesis/ledger/snapshot
bytes, native replay/rejection and source retention. Test stale tips,
uncommitted sources, invalid/absent Wa receipts, direct shortcuts,
injected source fields, competing mediator writers and interrupted
native initialization. Existing v0.1 tests and native mediator and
handoff regressions remain selected. This is an opt-in callable runtime
entry, not proof that every application already uses it.

## Scope

Cooperating same-host writers and a trusted host selecting disjoint
roots and retaining expected tips are assumptions. The source lock and
target native initialization do not give atomic cross-store commit,
external issuer authentication, global one-use receipt consumption,
crash atomicity, or arbitrary hostile filesystem protection. A
historical native replay does not prove the historical use of this
guard. No real-number/Python Wa refinement or Lean theorem is added,
no host action or authority is granted. v0.1 source and all original
OS source/store code remain unchanged. Downstream cross-store
initialization (Plan -> Act -> Observe -> Verify -> Learn), default
call-site migration and lifecycle retirement remain separate next steps.

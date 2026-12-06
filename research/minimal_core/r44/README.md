# R44 — bounded byte protocol, retained owner boundary

This additive experiment replays R43 and reuses its actual authenticated R42
GRAVE archive, existing R37 fence transfer and R41 five-operation kernel.
A spawned trusted worker owns the successor controller and all witness
processes. A separate consumer receives only the read-channel endpoint.
No controller, raw witness handle, object reference or executable callback
is sent across the protocol. Both channels accept canonical bounded JSON
bytes, not pickle. The read contract transports existing typed evidence
through R38's canonical bundle codec and revalidates it at the live
R41 boundary. The management channel has only status, exact-scope
configuration and stop; it cannot return a controller or select a legacy
implementation. Configuration uses existing R35/R36/R37 CAS and cumulative
revocation checks. The worker is not restarted automatically after loss.

The test reproduces the archived 58-result probe in a separate consumer
process, compares exact typed values after R43 term transport, and tests
12 non-read operations, malformed and noncanonical messages, cross-root
evidence, forged authority, stale configuration, replay, revocation
relaxation, and 17/8 post-revocation outcomes. It retains the original
14-row GRAVE record and does not create an authority-granting receipt.

Design constraints inspected at canonical main
c3d8e46e37cd6237ce67d696988a4dae680a9ee1:

- formal/KUOS/ActOS/AuthorityBoundInvocationV0_1.lean
  (c08c8412d435553d9c2a20e309c7cdd4d649f360):
  invocation_requires_host_license, authorization_is_single_use,
  authorization_cannot_widen_license, successfulReceipt_is_not_truth_authority.
- formal/KUOS/DecisionOS/WaRelationalHarmonyV0_3.lean
  (c278f21eb3459bef28df8f99c42e5f6cccedc22e):
  waPlurality_forbids_silent_substitution, wa_does_not_execute,
  wa_does_not_grant_host_license.

These are existing formal theorems under their own premises, not proofs
of this Python protocol. No genuine WaOS/PlanOS/ActOS mission receipts
are supplied by the fixture; no direct DecisionOS-to-PlanOS bypass,
host license or execution authority is manufactured. Management access
is an explicitly provisioned research endpoint, not production permission.

Scope: cooperative same-host process separation and a bounded wire
grammar, not an OS sandbox, confidentiality of underlying archives,
or protection from a malicious host/worker owner. The consumer test
also reads the pinned archive for its comparison oracle. The trusted
bootstrap owns source paths and raw process handles; process isolation
does not prevent a privileged owner from reissuing old code. Denial
of service, durable restart, partial-update recovery after worker loss,
cross-host independence, total trust reset, global old-route revocation,
source retirement, production authority, new Lean proof and semantic
refinement remain unestablished. Prior failures and counterexamples
remain unchanged.

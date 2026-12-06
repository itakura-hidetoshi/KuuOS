# R45 — controlled stop/restart with an externally retained transcript tip

Additive experiment. Preserve R44's exact regression, R42's independently
certified GRAVE archive and R43's bound successor. Reuse R35's policy
successor and full history validator, R36's unanimous group, R37's
handover, R41's read kernel and R44's bounded JSON byte protocol.

The trusted single-threaded host owns a retained current transcript tip
separate from the append-only fsync'd file. The file binds the genuine
archive domain, terminal lifecycle tip and successor profile. Its events
are only configuration changes and boot incarnations, each linked to the
previous row. There is no self-selected trusted tip on reopening. A
valid earlier prefix, missing log, changed profile or malformed history
fails closed. No repair from an untrusted copy is attempted.

Configuration is deliberately restricted to confirmed stopped workers.
Before startup, the retained transcript is checked and a new boot event
appended. A fresh worker replays R43, all prior configuration events using
the original R35/R36/R37 operations and every prior R37 handover. Each
boot name binds its exact transcript event hash. The host compares all
policy rows, term record prefix, final policy state and live checkpoint
before returning the read endpoint. Old evidence cannot become current
again merely because the policy configuration is unchanged. The worker
does not export its controller or accept live configuration. This is a
limited offline reconfiguration contract, not a replacement for R44's
live management contract.

Tests run five actual sequential worker incarnations on all 25 roots;
compare initial and first restart with the genuine archived 58-case
probe, compare admissibility with an independent ancestor traversal,
retain revocations and contexts, refuse overlapping starts, and retain
raw transcript and observed term/policy histories as output members.
Stop acknowledgement, process exit and unchanged report are required.
There is no automatic restart or recovery from ambiguous death.

Limits: deterministic fixture identity, trusted host, private source
and IPC state, no protection against malicious host, no independent
durable authority, no concurrent host operations, no arbitrary process
crash recovery, no proof of power-loss durability or distributed
fencing. Full replay cost increases with history length; no performance
improvement is claimed. The same-host host-retained tip is a real
remaining trust premise, and accepting an old tip together with an old
prefix preserves the rollback obstruction. The prior total trust reset
counterexample remains. No genuine WaOS/PlanOS/ActOS mission receipts,
production permission, source retirement, new Lean theorem or formal
Python refinement is asserted. The R42 terminal record is not modified.

# R50 — full-history validated read-only seed witnesses

A restricted stopped-service experiment continuing the actual independent
R49 history through incarnation 14. Every new seed witness independently
runs R45's retained-tip transcript validator and R35's complete policy
history validator inside its own spawned process before returning its
startup receipt. The receipt is a trusted fixture IPC observation, not
a cryptographic identity, authority or an independent durable trust root.
The witness retains all policy rows and serves the existing R35 pin and
release protocol; its writer channel only permits stop. There is no
mutable import or live advance path on this witness. R35 internal IPC
still assumes trusted exclusive endpoints and uses Python serialization.

The real R43 genesis activation is retained. In the unpublished fence,
hold its original three genesis witnesses pinned, provision three fresh
seed witnesses, check three distinct process identities and full
unanimous history, replace the private genesis endpoints, close and
observe the former processes stopped, and synchronize the complete
projection once. Then use R48's checked historical term/image
installation and current actual R37 handover. This is private
initialization, not an active R36 membership rotation or general
substitution of a live witness group. No port is exposed before the
whole worker is confirmed. Any exception after candidate provisioning
begins closes the unpublished fence; no old endpoint resurrection.

The R49 service loop and read/stop contract are reused by a child-local
fixture substitution of its bootstrap callback, not an extra public
entry. R49 remains unchanged. Compare five fixed states with R49's
batch writer replay, all 25 roots, all report fields except call counts,
the archived 58-case initial probe, full policy and term/image history.
Test actual child refusal of missing/stale tip, wrong profile,
noncanonical transcript and revocation relaxation, all three
candidate interruption positions, projection failure, and refusal
of any live writer operation. Continue actual incarnations 15 and 16,
with one stopped context update and preserved cumulative revocations.

Counts of Writer.advance RPC calls drop to zero on the new route.
This does not omit the semantic validation of any historical successor:
each seed process validates the full sequence. It adds three fresh
seed processes to the three original genesis processes. No elapsed-time,
CPU, memory or total-work reduction is asserted. The old writable
contract is not retired. Same-host trusted owner, retained external tip,
exclusive endpoints, cooperative process groups and confirmed stops
remain premises. Accepting an old prefix with its old trusted tip is
still a reproduced obstruction. No arbitrary crash/power-loss recovery,
global anti-rollback, genuine WaOS/PlanOS/ActOS authorization, production
authority, new Lean proof or all-input Python refinement.

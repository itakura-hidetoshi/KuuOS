# R37 controlled coordinator transfer

An additive finite fixture building on the independently certified R36
witness group and the unchanged R35/R34/R33 R3 read boundary.

A retained in-process fence serializes all exposed controller and reader
ports, and owns an opaque current capability. A controlled handover pins
all three current witnesses and validates the complete configuration and
membership history, retired labels, and exact transfer image. It adopts
the existing witness endpoints into a distinct R36 group object without
reprovisioning or resetting any witness. The old group is detached and
the old capability is invalidated. The term record binds the predecessor
term, exact transfer image, old/new coordinator identities and cumulative
retired identities. Old transfer images remain available.

Read evidence binds coordinator term, witness membership, configuration
epoch and genuine archive root/content. A prepared update is scoped to
the current term, membership and configuration tip; replay after a
successful update is rejected by R36's existing compare-and-advance
boundary. Pending updates must be reconciled before a handover. A
fixture interruption before transfer commit leaves the old term active.
The tests replay the R36 independently certified result, exercise three
coordinator handovers and three witness rotations, preserve revocation
across all 25 actual roots, and test stale ports, proposals and evidence.

Trust and limits: the retained fence, fixture owner, private Python state
and exclusive raw witness channels are trusted. This is a logical
coordinator exchange, not OS process migration or cryptographic identity
authentication. Access to private fields or raw IPC endpoints is not
prevented by Python naming conventions. No claim of security against
malicious in-process code, distributed fencing, durable fence restart,
physical host independence, or recovery from total trust reset. The
latter counterexample is explicitly retained. No production authority,
actual revocation, new Lean proof, atomic external delivery, canonical
writeback, R33 R2 integration or native F55 semantics is claimed.

# R36 unanimous witnesses and joint membership handover

This is an additive finite research fixture using R35's unchanged process
witness, projection and read boundary. Three distinct processes are used.
All three must agree with the retained coordinator's exact history. The
coordinator and exclusive protocol channels are trusted. This is NOT
Byzantine fault tolerant consensus, majority selection or an independently
durable membership authority.

Updates bind one exact successor. The coordinator retains the pending
proposal before any member advances. While it is pending no read or
handover is allowed. Recovery accepts only the exact old or proposed
history at every member and completes the missing append; any fork is HOLD.
An unregistered unanimous change is also HOLD. Unavailable members stop
reads and reconfiguration rather than silently lowering the threshold.

Membership handover pins the old three members, replays their complete
history into a newly provisioned process, and pins that process before
committing the new roster. Each step retains two members. The membership
record binds previous roster hash, configuration tip, old/new identities
and cumulative retired labels. A retired label cannot be reused. The old
fixture process is closed after the joint handover commits; the retained
record is not deleted. Read evidence binds the current membership tip in
addition to R35's epoch and R33 R3's genuine root/content identities.

The tests replay R35's exact independently certified result, verify partial
update recovery, forbid fork selection, exercise all 25 genuine roots
through three handovers replacing all original members, test continuation
after replacement, and retain the total-trust-reset counterexample.

Limits: the coordinator, witness processes, and their trusted channels
are a same-host research model. No durable coordinator restart or recovery
after member death, remote independent identity, distributed consensus,
Byzantine resistance, actual production revocation, external delivery
atomicity, production authority, new Lean theorem, R33 R2 integration or
native F55 semantic bridge is claimed. The old raw endpoints outside
this controlled fixture are not proven revoked. All previous files,
including failure evidence, remain unchanged.

# R55 — bounded launch request port

Reuse R44 Channel/parse/fields, R37 CoordinatorFence, R54 archive admission
and R52 common execution. A spawned trusted worker owns the existing R37
credential. A separately spawned consumer receives a JSON-byte connection,
not the controller, source path, callback, or management channel. The worker
replays the actual R53 archive and performs a fresh R37 transfer matching
the independently certified R54 term and complete comparison evidence.
Only status and fixed-scope launch are consumer operations. Admin has
status and stop only. Four common modes and two fixed historical states
are checked against the R54 actual eight cases. Every launch is stopped.
Malformed, stale, retired and out-of-scope requests are refused before
a worker launch. Stop is explicitly observed. No new credential registry.

This is cooperative same-host protocol separation, not OS-level privilege
isolation. The trusted host can still import the old Python implementation;
the raw host obstruction is reproduced. No production authority, global
revocation, durable restart of the retained fence, source retirement, or
Lean theorem. Prior evidence is preserved, not recursively reexecuted.

# R66 R17 R35 — spawned historical archive startup scope (2026-12-14 JST)
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

R34 R2 is Sandbox GREEN (19 evidence members); no simultaneous Native cycle
was executed. Reaudit R34 and restore the exact R31 historical staging.
Construct R33's original pure JSON memo only after binding original code and
global identities of typed seal, replay_rows, replay_archive, run_common.restore,
terminal.replay_record and AuthenticatedArchive.__init__. Restrict reuse to
that exact ordered call stack; direct replay_rows, Ledger replay, current read
boundary (including old-stream replay) and other typed seal calls cannot use it.
Install stable dispatcher before the original child restore memo and R20
observer; preserve all original validation, HMAC, step and read operations.
Test the actual AuthenticatedArchive constructor used by R8 serve, in fresh
multiprocessing spawn processes (not the R8 serve IPC entry). Authenticate all
seven histories and 92 rows; run original disposable SQLite fixture and old
and new read paths, external checkpoint refusal and direct signed replay.
No real authority or production service is used. Compare original (no added
dispatcher), scope-only, and cache arms; four paired cold startups per mode,
24 processes total. Record startup and total probe CPU, exact outputs and
original counters. Candidate may be NO_CHANGE; require 5% startup gain and no
total probe CPU regression in both modes for next-trial selection, not adoption.
Use fixed diagnostic child allocation 4 MiB/16, R33 4 MiB/32, R30 8 MiB/64
and R34 joint 64 MiB/512 reservation; no claim of simultaneous actual parent
allocation. Whole-cycle target 135s / ceiling 180s, elapsed 240s, original
Native oracle unchanged. No generalization to live current reads or actual
Native serve until a source-bound spawn adapter and oracle validation succeed.

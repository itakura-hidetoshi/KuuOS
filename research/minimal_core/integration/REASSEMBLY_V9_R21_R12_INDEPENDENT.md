# R21 R12 — independent read-only feedback certification candidate

Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

Sandbox run 48054989305 SUCCESS, candidate 39ce62e3c4668a02ba841aeb3997235ba4e3040d, saved evidence e424c2ba6a7ecb3cc621c261266e7ebc206df8e0, receipt blob 07016ca0f6747060c213dbf4f3c67bf23d33a4b6. Preserve all previous files.

- Verify 141 fixed R18/R9/R11/R12 evidence members. Independently decode 24 parent roots, 32 R12 roots and 880 R12 shared objects; preserve distinct lineage bindings.
- Independently reconstruct compiler inputs from exact R18 PlanOS/WaOS/VerifyOS snapshots and independently certified R11 witness. Invoke the original compiler directly for 24 scoped checks; match actual return/rejection, request digest and complete raw diagnostic bytes. Do not use R12 diagnose as the independent oracle.
- Reconstruct the concrete feedback proposal and compare its full bytes; replay 40 native LearnStore commits in eight new stores, compare genesis/ledger/snapshot, unchanged VerifyOS source and future-only learning delta/next basis.
- Regenerate R12 through the actual implementation in four R9 modes and require full Sandbox product byte equality and raw observation equality. Independently compare qualification and canonical organization state. 84 explicit refusal tests (including missing/corrupt parent, wrong parent root, request, authority, archive and creation pin); four actual worker deaths and cold copies.
- Separate runner, normal/optimized equality, fixed evidence retention, no modification of original candidates or protected refs. Counts are candidate expectations until execution. Same historical VerifyOS fork, not a new mission cycle; no compiler repair or real ActOS/VerifyOS receipt. Retry avoidance is a learned proposal, not yet an enforced global execution guard.

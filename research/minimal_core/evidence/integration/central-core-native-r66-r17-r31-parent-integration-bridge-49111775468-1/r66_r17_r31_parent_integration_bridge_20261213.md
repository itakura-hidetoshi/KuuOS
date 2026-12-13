# R66 R17 R31 R1 — Whole-cycle parent integration bridge preflight
2026-12-13 JST. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

R30 R2 independently reproduced four >=5% gains (8.45–9.02%),
2238/2280 root hits, 42 root misses, 18 rechecks, 106 semantic members
per arm and exact counts and semantic manifests. R30 independent evidence
e2fb1b32482c4082dbe750aa0425f0b9ad6fc049; run 49108803464.
This does not imply a whole-cycle performance certificate.

R31 first reaudits all 921 independent evidence members (72 hidden) against
actual Git bytes, receipt and raw per-arm metrics, reproducing saved results.
Then verify the actual R20 worker's source-bound integration seams.
R9 invokes r8.selftest(r6) after the actual nested R6 loader, before the Shared
instance is constructed. R10 invokes memory_at(root) before RestoreMemo.
R20 already installs the original SharedCostObserver at this selftest seam.
Keep this observer intact; the GroupMemo calls the actual observed R6
fast_key outside Shared, rather than replacing the observer or loading a
different R6. Only the qualified memory.mi codec is eligible; the bare
terminal_read codec must remain unchanged.

Exercise the exact R30 candidate with the pinned original R9 dispatch,
R6 SharedCostObserver, R10 memory module and actual R23 image/inventory.
All 25 exact roots, forward and reverse demands, mutation/nonreuse,
invalid input refusal and teardown are tested in both interpreter modes.
Test all seven existing finite child-cache allocations (including NO_CHANGE).
Reserve GroupMemo 8 MiB/64 entries by subtracting from the parent Shared
reservation; restore and parse allocations stay 8 MiB/16 entries each.
The existing R20 child allocation remains untouched. Total remains 64 MiB
and 512 entries, accounted cache only, not total temporary RSS.

Important whole-cycle residuals: R20's control and candidate arms use different
type-walk observers; the next matched full-cycle experiment must hold that
choice fixed to isolate GroupMemo. R20's existing accounting audit assumes
the old partition; a new explicit tightened extension must report actual
smaller Shared limits and GroupMemo peaks without fabricating the old report.
R31 neither installs a full-cycle entry adapter nor executes the full
Native oracle. No relaxation of current reads, IPC, SQLite, signatures,
resource cap, 135 s target, or 5% whole-cycle adoption criteria. No authority
or production change. Active Inference remains a future-only evidence-driven
allocation direction, not a certified performance guarantee.

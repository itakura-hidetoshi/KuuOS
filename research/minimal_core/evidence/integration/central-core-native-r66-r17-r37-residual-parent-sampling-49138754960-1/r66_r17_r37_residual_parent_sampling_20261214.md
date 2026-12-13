# R66 R17 R37 — residual parent CPU sampling (2026-12-14 JST)

Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

R35 and R36 are GREEN for their fixture scope, NO_CHANGE for performance.
R36 24 processes, 33 exact evidence files, startup regression 1.29%/2.05%,
total regression 6.68%/7.25%. Retain both negative selections. R32 candidate
normal old parent CPU 71.21 s, Shared inclusive 9.45 s; bound_archive site
8.53 s (overlapping, not additive). Other costs are not attributed. R30 is
independently certified only for the actual retained R36 integration parent
subpath; it removes most reconstruction misses but residual demand remains.
R28 measured original per-site calls, not the residual profile with R30.

Reaudit all 921 R30 independent and 33 R36 archive members. Restore exact
8166-member historical fixture stage. Do not rerun or adopt R33 startup
optimization. Run original R30 candidate worker with no sampler and with
13/23 ms ITIMER_PROF intervals in normal and -O (six cgroup-metered trials).
Single owner root worker only, bounded scalar sample counts by current Python
frame and nearest fixed or research-project frame. No values, keys, frame
locals, or stack records retained; two alternative disjoint partitions of
the same samples, never sum them. C execution may be attributed to the
calling Python frame, delivery can coalesce or be delayed; sample share is
not CPU seconds or full-cycle attribution. Keep skipped and overflow labels;
sampled root process and cgroup descendant costs separate. Restore prior
signal handler and timer; fail if timer is occupied or changed. Measure
handler CPU and original versus sampling-envelope CPU, not a performance
improvement claim. No cache/qualification/observation bypass; no new
cache slots. Require exact original R30 106 semantic member digest, root
hits 2238/2280, original Shared counts, origin demand and original oracle.
Keep 175 CPU-second worker envelope plus 5-second supervisor reserve,
total 180 CPU seconds and 240 elapsed seconds. Select common sample-share
ranking for future research only. Current policy and authority unchanged;
actual whole-cycle CPU<=135 remains unverified. This is not live Native
serve or a full-cycle comparison; sampling is diagnostic and cannot prove
a causal or precise exclusive CPU partition. Preserve prior evidence,
append-only candidate and recursive ZIP/Git subtree audit.

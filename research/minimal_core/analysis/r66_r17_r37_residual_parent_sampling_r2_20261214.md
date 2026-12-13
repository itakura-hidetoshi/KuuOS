# R66 R17 R37 R2 — exact low-cost supervisor reads (2026-12-14 JST)
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

R1 failed only on the first unsampled normal trial's supervisor CPU limit:
worker cgroup 104888365 us, monitor 5392411 us > 5000000, total 110280776 us,
elapsed 103691950763 ns, worker exit 0, drained, R30 hit count 2238.
Retain the failure and all 126 ZIP/Git members; rederive 106 semantic files
against the independently retained R30 digest. No residual samples existed.
Reaudit original CI logs and all prior R30/R36 evidence.

The fixed cgroup observation implementation remains unchanged. Replace only
its three read helpers for the experiment: use direct complete file reads,
avoid Path/text wrapper overhead, keep the exact stat, cgroup, full cmdline
hash and counter parsing on every original poll. No caching of process
identities, no omitted membership/qualification checks, no slower polling.
Original 20 ms CPU/wall polling, startup UID/GID/no_new_privs, descendant
witness, drain and kill logic remain. Test original/direct readers, repeated
real process identity comparison, counter refusals, and actual cgroup
success/CPU/wall/nonzero cases in both modes. Timing is observed, not assumed
improved. Keep worker 175 seconds, monitor 5 seconds, total 180 CPU seconds,
240 elapsed seconds; a new violation remains FAILURE. Keep R37 original
worker and sampler (13/23 ms), 6 actual parent trials and exact semantics.
No new cache capacity, production authority, full-cycle proof or performance
adoption. The parent subpath is not the whole Native cycle. Preserve 135-second
goal and R35/R36 NO_CHANGE. The alternative direct read helper is a diagnostic
candidate; no independent or formal integration claim.

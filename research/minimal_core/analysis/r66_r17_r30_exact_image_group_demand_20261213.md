# R66 R17 R30 R1 — Exact image-group demand and caller attribution
2026-12-13 JST. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

R29 is diagnostic GREEN, NO_CHANGE, not adopted. All four comparison
pairs retained exact semantic bytes, but gains ranged from -3.02% to +0.89%.
The 32-entry reference observation returned only 780 different-unpack
reoccurrences among 88,440 valid immediate-template/expanded-byte observations.
This does not measure long-distance reuse or full transitive equality.

Prior source review: R40 memoizes Archive.restore by complete image/inventory
bytes plus root key; R6 retains all fresh Archive prefix reads and memoizes
the historical suffix; R10 returns fresh copies from exact capsule bytes.
MemoryOS lazy_history, adaptive_residency and dependency_residency retain
bounded decoded templates, not root authority. R30 does not replace these.
It probes the separately observed package codec's unpack boundary.

Group immutable result bytes by the complete typed image input
(R6 fast_key, exact bytes, never unpickled), then exact root name and expected
digest. Recompute the full input key at every eligible call, recheck root
digest on every hit, original on first and every 128th hit; misses execute
the original codec including dependency checks. Cache only successful exact
results. Unsupported mappings, custom types and oversized keys fall back.
Changes in any part of the input prevent a stale hit. This is a conservative
whole-image dependency key, not a fine-grained incremental graph yet.
No reuse of live checks, no permission or mutable return caching.

Record both actual memory-image import aliases' immediate callers, calls,
inclusive CPU, byte demand and hits; only memory.mi receives the candidate
cache, second alias is observation-only. Both control and candidate use
caller instrumentation. Account 8 MiB/64 entries by taking those slots
from R28 Shared; keep all other reservations unchanged. Full temporary
allocator memory is not the same as accounted cache residency. Compare two
alternating-order pairs in normal and -O under the original R36 parent
subpath oracle and cgroup meter. Require exact semantic bytes and >=5%
total CPU gain in every pair plus nonzero root reuse; otherwise NO_CHANGE.
No result is promoted to full Native cycle or independent certification.

Reaudit all 1031 R29 ZIP/Git members (81 hidden) and preserve negative results.
Future-only evidence informs Active Inference resource allocation; a fixed
experimental policy is not a certified active controller.

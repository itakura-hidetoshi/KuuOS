# R66 R17 R38 — residual exact digest demand (2026-12-14 JST)
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

R37 R2 GREEN, all 706 ZIP members, 6 parent subpath runs, 106 exact semantics.
Monitor CPU 1.10–1.40s, original 20ms complete polling retained. 11,064 CPU
samples: JSON dump path 21.38–22.87%, load path 14.60–16.16%, bound_archive.sha
13.39–16.41%, fast_key 6.98–7.46%. These are nearest-frame sample shares,
not precise CPU attribution or guaranteed savings. R35/R36 NO_CHANGE retained.

Existing R6 already has private ByteDigestMemo instances for historical archive
prefix and r22 input construction; do not duplicate or replace them. Observe
only actual bound_archive.sha invocations that reach the real hash constructor.
Use local hashlib view in that pinned module, retaining original callable/code,
no change to global hashlib; every original SHA-256 call executed, original
result object returned, no hash result cache. Shadow exact bytes (not digest)
in bounded 4 MiB/32-entry LRU; do not retain or persist digest results, do not
skip source reads, checks, signature validation or qualification. Per-caller
scalar counts, input bytes and measured hash-constructor/lookup CPU; existing
private memo misses and audits can appear; do not claim full process or child
hash coverage. Only record aggregate statistics. Restore module identity.

Use R30 candidate parent subpath, subtract 4 MiB/32 entries from Shared in
both matched arms (32 MiB/352 entries). Existing named reservations sum 64
MiB/512; existing R6 private memo accounting is separately unresolved, since
each instance has its own historical cap. Report existing memo stats, do not
claim global resident bound from reservation sums. R37 R2 direct read monitor
retained, 175+5 CPU seconds, 240 elapsed. One baseline and one trace per mode;
no improvement claim from a shadow trace. Require original 106 semantic
member digest and exact R30 group demand. R38 evidence is diagnostic only;
actual full Native cycle, adoption and independent certification are absent.

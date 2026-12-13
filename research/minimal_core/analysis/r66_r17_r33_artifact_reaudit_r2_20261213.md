# R66 R17 R33 R2 — artifact evidence reaudit (2026-12-13 JST)

Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

R1 run 49116037750 / job 151086404965 remains FAILURE. The last ZIP download
returned HTTP 404 after successful upload; it did not report a byte mismatch.
Do not rewrite R1's source, workflow, receipt, or evidence. R2 is an additive
evidence-transport repair only. Pin R1 artifact 16676998009, 33588 bytes, SHA-256
bd392d5b462c3785034d7867acd09c81242f105a9faae5a84b82f717b1dcdc35,
all 11 members, original evidence commit/tree and receipt/result blobs.

Bounded retry: only curl exit 22 + final HTTP 404; six attempts total, delays
2/4/8/16/30 seconds, per-attempt timeout 90 seconds. Other failures fail closed.
No digest, CRC, full member-domain, byte equality, or receipt hash check is
weakened. Test retry exhaustion, non-404 refusal, partial HTTP 200 transfer,
and successful 404 recovery under ordinary and optimized Python.

Append-save both the original R1 evidence re-audit and a separate final audit
receipt of R2's new uploaded ZIP. No inference from metadata alone.
No new performance measurement, independent performance certification,
adoption, live Native execution, production activation, or authority follows.
After R2 passes, independently rerun original historical replay comparisons
on another runner, with all eight performance conditions and original counters
and refusals unchanged. Then examine R30+R33 aggregate allocation and full-cycle
compatibility; no extrapolation to the 135-second objective. Retain 180-second
CPU ceiling, 240-second elapsed ceiling, 64 MiB / 512 total capacity, 5% full
cycle adoption margin, same-root, future-only, and all current-read/qualification
checks. Protect canonical main and PR #1558.

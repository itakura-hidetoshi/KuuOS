# CI timings for PR #3905

Single observations, not latency guarantees. Job log spans in seconds, excluding queue time. Runner and network variability apply.

| Job | Before | After |
|---|---|---|
| DO eta v34 sandbox | 156783206627 (311) | 156834681645 (232) |
| Independent | 156786239620 (342) | 156837350268 (307) |
| Runtime main | 156793916573 (234) | 156850672855 (192) |
| Cache readback | 156798943245 (94) | 156854568868 (94) |

Timing replay 50818517851 used the same Lean blob and parent and exercised overlap before adding the 8-minute dependency step bound. Historical workflows remain unchanged. Runtime validation 50819493212 and initial Governance 50819586351 exposed the missing explicit runtime entrypoint. The correction in the PR passed validation 50819706068 and Governance. Both main runtime logs contain 2788 tests in 38 summaries.

Isolated comparison 50819975034 used artifact 17434594538. Unpack and verify took 57.66 s then 35.54 s on one runner. Both maps of 18424 file paths and digests had digest 10c303b1a4b328dff7a3463304ec6e1057060f664090410c40372c87480ba757. This excludes download time. Full-audit job timing snapshot 50823027919 shows remaining cost of repository version suites. No end-to-end Governance speedup inferred.

Separate readback confirmed the published artifact and v34 olean SHA-256 5263b08b68da071e947d1384e1ff1e0625e2e9a3295d56790feb6825fe4a80e1.

# R66 R17 R30 R2 — Nested R6 loader repair
2026-12-13 JST. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

R30 R1: FAILURE at first normal control, not a performance result.
Run 49104945168 job 151051298783. Tested 9b269f545b9924a478ea4b285fc0d5f14085a08d.
Evidence commit 8ab11ec85e88d8af68cf4d43628bdbfe5d5fed39.
Artifact 16671904682; ZIP SHA-256 d9837b5c6620c7fced6b6f7d5a16e0c46951064f03305fd88b103834967b0255.
Exact failure: KeyError 'r6', 427096 us observed total CPU, WORKER_NONZERO,
no descendant witness and no comparative result. Both differential selftests
and full R29 evidence re-audit completed successfully. Retain failure unchanged.

R28 actual path loads r23 via its own loader, then calls r23.load for R6.
R1 intercepted only r28.load; it never captured the R6 object. R2 intercepts
the actual nested loader, checks fixed path/blob and captures the returned
module instance. All codec memos must reference that exact instance.
No new R6 module or substitute implementation is loaded for this repair.
No changes to original fixed runtime, source root, oracle or threshold.

Reaudit all 11 saved R1 Git/ZIP members including receipt/log/meter, verify
the precise failure and no result; retain R29 NO_CHANGE and re-audit all
1031 R29 members. Repeat the original R30 differential tests and both-mode
alternating paired R36 subpath trials. The same 8 MiB/64 entry allocation,
64 MiB/512 total, 180 s CPU/240 s wall and all-four-pair >=5% threshold hold.
Complete typed input key construction cost and root hits are measured.
No candidate adoption, authority, or full native cycle certification here.

# 23.25 Lean CLI 01

2026-12-29 JST, official Lean v4.30.0-rc2 build 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc. Linux archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 OK.
Source commit 2136ae1eee0a8202f93811428d5ced43ed80bdb4; blob 79db0474cdb38cff2fa5f87f2576e39a41d5875e; SHA256 0e817af1758ab0e004aff90b0a8a9f54ffe04c0c0000aa51f00cc4ab1c2db854.
Initial actual CLI exit 0; no errors or warnings. 56 theorems 21 axiom-free,35 propext only, no sorry/admit/native_decide/new axioms. No CI invocation or independent runner certification. Independent finite enumeration {"states":27,"execCases":216,"stops":9,"pairCases":729,"genuine":9,"receiptCases":11664,"receipts":9,"deleted":27,"visible":54,"presenceCases":9,"postAmbiguity":9,"mismatch":0,"threeTimeTraces":27,"stopAtFirstInterval":3,"relapse":1}. All scope/tag/status combinations, allowed/requested/performed cases, pre/post evidence mask and permission/execution receipt combinations; tiny status histories. Scope as reading.

```text
"4.30.0-rc2"
'Madhyamaka.Ch23V25.absent_not_inactive' does not depend on any axioms
'Madhyamaka.Ch23V25.absent_and_inactive_not_acting' depends on axioms: [propext]
'Madhyamaka.Ch23V25.present_inactive' depends on axioms: [propext]
'Madhyamaka.Ch23V25.active_implies_present' depends on axioms: [propext]
'Madhyamaka.Ch23V25.joint_predicates_identify' depends on axioms: [propext]
'Madhyamaka.Ch23V25.acting_not_identify' depends on axioms: [propext]
'Madhyamaka.Ch23V25.no_acting_decoder' depends on axioms: [propext]
'Madhyamaka.Ch23V25.stop_absent' depends on axioms: [propext]
'Madhyamaka.Ch23V25.stop_inactive' depends on axioms: [propext]
'Madhyamaka.Ch23V25.stop_active' depends on axioms: [propext]
'Madhyamaka.Ch23V25.stop_preserves_presence' depends on axioms: [propext]
'Madhyamaka.Ch23V25.stop_no_active' depends on axioms: [propext]
'Madhyamaka.Ch23V25.stop_idempotent' depends on axioms: [propext]
'Madhyamaka.Ch23V25.exact_stop_change' depends on axioms: [propext]
'Madhyamaka.Ch23V25.remove_all_absent' does not depend on any axioms
'Madhyamaka.Ch23V25.remove_not_stop' depends on axioms: [propext]
'Madhyamaka.Ch23V25.create_supported' depends on axioms: [propext]
'Madhyamaka.Ch23V25.create_unsupported' depends on axioms: [propext]
'Madhyamaka.Ch23V25.existence_depends_on_support' depends on axioms: [propext]
'Madhyamaka.Ch23V25.no_support_absorption' depends on axioms: [propext]
'Madhyamaka.Ch23V25.stop_not_original_absence' depends on axioms: [propext]
'Madhyamaka.Ch23V25.stop_sameFrame' depends on axioms: [propext]
'Madhyamaka.Ch23V25.remove_sameFrame' does not depend on any axioms
'Madhyamaka.Ch23V25.genuine_stop_iff_active' depends on axioms: [propext]
'Madhyamaka.Ch23V25.remove_not_genuineStop' does not depend on any axioms
'Madhyamaka.Ch23V25.genuine_stop_preserves_presence' depends on axioms: [propext]
'Madhyamaka.Ch23V25.different_target_no_stop' depends on axioms: [propext]
'Madhyamaka.Ch23V25.different_context_no_stop' depends on axioms: [propext]
'Madhyamaka.Ch23V25.execute_blocked' depends on axioms: [propext]
'Madhyamaka.Ch23V25.execute_not_requested' depends on axioms: [propext]
'Madhyamaka.Ch23V25.execute_not_performed' depends on axioms: [propext]
'Madhyamaka.Ch23V25.execute_all' depends on axioms: [propext]
'Madhyamaka.Ch23V25.no_stop_self' does not depend on any axioms
'Madhyamaka.Ch23V25.genuine_execute_iff' depends on axioms: [propext]
'Madhyamaka.Ch23V25.stopped_and_noop_same_post' depends on axioms: [propext]
'Madhyamaka.Ch23V25.no_prior_reconstruction' depends on axioms: [propext]
'Madhyamaka.Ch23V25.hidden_absent_not_absent' does not depend on any axioms
'Madhyamaka.Ch23V25.verified_absent' does not depend on any axioms
'Madhyamaka.Ch23V25.inactive_not_absent_view' does not depend on any axioms
'Madhyamaka.Ch23V25.hidden_all_equal' does not depend on any axioms
'Madhyamaka.Ch23V25.no_missing_status_decoder' does not depend on any axioms
'Madhyamaka.Ch23V25.observed_status_not_frame' does not depend on any axioms
'Madhyamaka.Ch23V25.no_view_target_decoder' does not depend on any axioms
'Madhyamaka.Ch23V25.receipt_genuine' does not depend on any axioms
'Madhyamaka.Ch23V25.receipt_needs_both_observations' depends on axioms: [propext]
'Madhyamaka.Ch23V25.receipt_for_stop' depends on axioms: [propext]
'Madhyamaka.Ch23V25.no_receipt_without_execution' depends on axioms: [propext]
'Madhyamaka.Ch23V25.preabsence_no_receipt' does not depend on any axioms
'Madhyamaka.Ch23V25.arrival_initial_absent' does not depend on any axioms
'Madhyamaka.Ch23V25.arrival_later_active' does not depend on any axioms
'Madhyamaka.Ch23V25.single_absence_not_universal' does not depend on any axioms
'Madhyamaka.Ch23V25.universal_absence_no_active' does not depend on any axioms
'Madhyamaka.Ch23V25.relapse_stop_then_active' does not depend on any axioms
'Madhyamaka.Ch23V25.timed_receipt_order' does not depend on any axioms
'Madhyamaka.Ch23V25.no_same_time_receipt' depends on axioms: [propext]
'Madhyamaka.Ch23V25.timed_receipt_relapse' does not depend on any axioms
EXIT=0
79db0474cdb38cff2fa5f87f2576e39a41d5875e
0e817af1758ab0e004aff90b0a8a9f54ffe04c0c0000aa51f00cc4ab1c2db854  Ch23V25.lean
```

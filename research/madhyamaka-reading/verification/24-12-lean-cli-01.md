# 24.12 実Lean CLI証拠（2026-12-29 JST）
- Source commit eca7aad4a9e3da4c428d0ef5d473544097cbe87f
- Git blob 47303a5954f134dc45568b111193c17343c30f0e
- SHA-256 a1b0093672b411720d94c1580b67db32d2df759cc52f5c16888397b82c324435
- Lean 4.30.0-rc2 official release archive SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 verified; Lean commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc.
- Actual invocation: `lean Ch24V12.lean` official binary; initial 42-theorem candidate exit 1 (field cases rfl failed in direct_ready_unchanged/hold_ready_unchanged; compiler error recovery sorryAx not accepted). Repaired by simp, 42 exit 0; after review 57 exit 0. No sorry/admit/native_decide in final. Final 56 propext only, 1 axiom-free. CI not run.
- Final output:
```text
"4.30.0-rc2"
'Madhyamaka.Ch24V12.unsupported_content_hold' depends on axioms: [propext]
'Madhyamaka.Ch24V12.estimate_ready_direct' depends on axioms: [propext]
'Madhyamaka.Ch24V12.support_when_uncertain' depends on axioms: [propext]
'Madhyamaka.Ch24V12.support_when_unready' depends on axioms: [propext]
'Madhyamaka.Ch24V12.uncertain_no_support_hold' depends on axioms: [propext]
'Madhyamaka.Ch24V12.urgent_direct' depends on axioms: [propext]
'Madhyamaka.Ch24V12.hold_no_receipt' depends on axioms: [propext]
'Madhyamaka.Ch24V12.direct_no_prep' depends on axioms: [propext]
'Madhyamaka.Ch24V12.hold_no_prep' depends on axioms: [propext]
'Madhyamaka.Ch24V12.direct_ready_unchanged' depends on axioms: [propext]
'Madhyamaka.Ch24V12.hold_ready_unchanged' depends on axioms: [propext]
'Madhyamaka.Ch24V12.received_requires_access' depends on axioms: [propext]
'Madhyamaka.Ch24V12.received_requires_authorization' depends on axioms: [propext]
'Madhyamaka.Ch24V12.received_requires_delivery' depends on axioms: [propext]
'Madhyamaka.Ch24V12.acquired_iff' depends on axioms: [propext]
'Madhyamaka.Ch24V12.acquired_requires_truth' depends on axioms: [propext]
'Madhyamaka.Ch24V12.acquired_requires_receipt' depends on axioms: [propext]
'Madhyamaka.Ch24V12.acquired_requires_readiness' depends on axioms: [propext]
'Madhyamaka.Ch24V12.hold_no_acquisition' depends on axioms: [propext]
'Madhyamaka.Ch24V12.understanding_without_new_acquisition' depends on axioms: [propext]
'Madhyamaka.Ch24V12.without_prior_understanding_new' depends on axioms: [propext]
'Madhyamaka.Ch24V12.ready_can_be_preserved' depends on axioms: [propext]
'Madhyamaka.Ch24V12.stage_changes_readiness' depends on axioms: [propext]
'Madhyamaka.Ch24V12.stage_enables_acquisition' depends on axioms: [propext]
'Madhyamaka.Ch24V12.stage_may_fail' depends on axioms: [propext]
'Madhyamaka.Ch24V12.prepared_but_no_delivery' depends on axioms: [propext]
'Madhyamaka.Ch24V12.correct_content_not_enough' depends on axioms: [propext]
'Madhyamaka.Ch24V12.authorized_not_enough' depends on axioms: [propext]
'Madhyamaka.Ch24V12.ready_not_authority' depends on axioms: [propext]
'Madhyamaka.Ch24V12.no_permission_no_acquisition' depends on axioms: [propext]
'Madhyamaka.Ch24V12.received_not_understood' depends on axioms: [propext]
'Madhyamaka.Ch24V12.false_content_received' depends on axioms: [propext]
'Madhyamaka.Ch24V12.already_understands_without_teaching' depends on axioms: [propext]
'Madhyamaka.Ch24V12.missing_report' depends on axioms: [propext]
'Madhyamaka.Ch24V12.checked_report' depends on axioms: [propext]
'Madhyamaka.Ch24V12.same_missing_different_understanding' depends on axioms: [propext]
'Madhyamaka.Ch24V12.no_understanding_decoder' depends on axioms: [propext]
'Madhyamaka.Ch24V12.fixed_estimate_divergent' depends on axioms: [propext]
'Madhyamaka.Ch24V12.no_uniform_success' depends on axioms: [propext]
'Madhyamaka.Ch24V12.no_guarantee_from_estimate' depends on axioms: [propext]
'Madhyamaka.Ch24V12.stage_readiness_update_not_truth' depends on axioms: [propext]
'Madhyamaka.Ch24V12.stage_readiness_update_not_authority' depends on axioms: [propext]
'Madhyamaka.Ch24V12.hidden_readiness_common_success' depends on axioms: [propext]
'Madhyamaka.Ch24V12.fast_world_unique' depends on axioms: [propext]
'Madhyamaka.Ch24V12.guided_world_unique' depends on axioms: [propext]
'Madhyamaka.Ch24V12.disjoint_success_sets' depends on axioms: [propext]
'Madhyamaka.Ch24V12.no_common_policy_same_observation' depends on axioms: [propext]
'Madhyamaka.Ch24V12.both_worlds_individually_feasible' depends on axioms: [propext]
'Madhyamaka.Ch24V12.separation_general' does not depend on any axioms
'Madhyamaka.Ch24V12.hold_misses_when_needed' depends on axioms: [propext]
'Madhyamaka.Ch24V12.hold_without_deadline' depends on axioms: [propext]
'Madhyamaka.Ch24V12.hold_prior_not_miss' depends on axioms: [propext]
'Madhyamaka.Ch24V12.stage_too_late' depends on axioms: [propext]
'Madhyamaka.Ch24V12.positive_can_be_false' depends on axioms: [propext]
'Madhyamaka.Ch24V12.negative_can_be_false' depends on axioms: [propext]
'Madhyamaka.Ch24V12.same_positive_different_understanding' depends on axioms: [propext]
'Madhyamaka.Ch24V12.no_imperfect_report_decoder' depends on axioms: [propext]
EXIT=0
47303a5954f134dc45568b111193c17343c30f0e
a1b0093672b411720d94c1580b67db32d2df759cc52f5c16888397b82c324435  Ch24V12.lean
```

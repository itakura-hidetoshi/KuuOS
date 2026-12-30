# 24.36 Lean CLI 実検査

- 2026-12-30 23:00 JST 定時回（第376回）
- Lean 4.30.0-rc2 Linux release commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。配布archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功。
- source commit 5c72e67f717a007de11febf8822b36911db34299, blob a3fab5b5d5c956993cf8b71412ebf28cb570b2e4, SHA256 f1bef4e12a07fc74a23bc4556bcd39478ed04e841bc43658097de149e2678440。
- invocation: `lean Ch24V36.lean`（固定checker）。44定理初回成功、決定性・空関係・欠測8件追加→52成功、任意観測No-Goと独立受領健全性5件追加→57成功。exit 0。sorry/admit/native_decideなし。全57定理の公理一覧: 56公理なし、1 propextのみ。通常Lean CLI検証、別runner Governanceではない。

```
"4.30.0-rc2"
'Madhyamaka.Ch24V36.move_ready' does not depend on any axioms
'Madhyamaka.Ch24V36.move_authority' does not depend on any axioms
'Madhyamaka.Ch24V36.move_step' does not depend on any axioms
'Madhyamaka.Ch24V36.move_functional' does not depend on any axioms
'Madhyamaka.Ch24V36.ready_authority_result' does not depend on any axioms
'Madhyamaka.Ch24V36.executable_iff' does not depend on any axioms
'Madhyamaka.Ch24V36.no_ready_no_execute' does not depend on any axioms
'Madhyamaka.Ch24V36.no_authority_no_execute' does not depend on any axioms
'Madhyamaka.Ch24V36.no_result_no_execute' does not depend on any axioms
'Madhyamaka.Ch24V36.run_nil_iff' does not depend on any axioms
'Madhyamaka.Ch24V36.run_one_iff' does not depend on any axioms
'Madhyamaka.Ch24V36.run_two_iff' does not depend on any axioms
'Madhyamaka.Ch24V36.run_append' does not depend on any axioms
'Madhyamaka.Ch24V36.run_split' does not depend on any axioms
'Madhyamaka.Ch24V36.run_append_iff' does not depend on any axioms
'Madhyamaka.Ch24V36.sim_refl' does not depend on any axioms
'Madhyamaka.Ch24V36.sim_comp' does not depend on any axioms
'Madhyamaka.Ch24V36.sim_executable' does not depend on any axioms
'Madhyamaka.Ch24V36.sim_run' does not depend on any axioms
'Madhyamaka.Ch24V36.sim_goal' does not depend on any axioms
'Madhyamaka.Ch24V36.bad_first' does not depend on any axioms
'Madhyamaka.Ch24V36.bad_other_at_start' does not depend on any axioms
'Madhyamaka.Ch24V36.bad_blocked_after' does not depend on any axioms
'Madhyamaka.Ch24V36.individual_not_serial' does not depend on any axioms
'Madhyamaka.Ch24V36.good_move' does not depend on any axioms
'Madhyamaka.Ch24V36.good_serial' does not depend on any axioms
'Madhyamaka.Ch24V36.same_direct_result_all' does not depend on any axioms
'Madhyamaka.Ch24V36.denied_ready' does not depend on any axioms
'Madhyamaka.Ch24V36.denied_possible_output' does not depend on any axioms
'Madhyamaka.Ch24V36.denied_no_execute' does not depend on any axioms
'Madhyamaka.Ch24V36.allowed_no_result' does not depend on any axioms
'Madhyamaka.Ch24V36.dead_has_authority' does not depend on any axioms
'Madhyamaka.Ch24V36.dead_no_execute' does not depend on any axioms
'Madhyamaka.Ch24V36.bad_to_good_sim' does not depend on any axioms
'Madhyamaka.Ch24V36.good_not_bad_sim' does not depend on any axioms
'Madhyamaka.Ch24V36.start_snapshot_same' does not depend on any axioms
'Madhyamaka.Ch24V36.snapshot_no_serial_classifier' does not depend on any axioms
'Madhyamaka.Ch24V36.confirm_move' does not depend on any axioms
'Madhyamaka.Ch24V36.confirm_performed_flag' does not depend on any axioms
'Madhyamaka.Ch24V36.confirm_not_unperformed' does not depend on any axioms
'Madhyamaka.Ch24V36.feasible_not_receipt' does not depend on any axioms
'Madhyamaka.Ch24V36.receipt_flags_not_authority' does not depend on any axioms
'Madhyamaka.Ch24V36.same_endpoints_different_actions' does not depend on any axioms
'Madhyamaka.Ch24V36.no_goal_transfer_without_related_goal' does not depend on any axioms
'Madhyamaka.Ch24V36.run_unique' does not depend on any axioms
'Madhyamaka.Ch24V36.empty_relation_sim' does not depend on any axioms
'Madhyamaka.Ch24V36.empty_relation_no_start' does not depend on any axioms
'Madhyamaka.Ch24V36.reciprocal_executability' does not depend on any axioms
'Madhyamaka.Ch24V36.unobserved_not_observed_failure' depends on axioms: [propext]
'Madhyamaka.Ch24V36.observed_absence' does not depend on any axioms
'Madhyamaka.Ch24V36.unobserved_models_agree' does not depend on any axioms
'Madhyamaka.Ch24V36.observed_model_difference' does not depend on any axioms
'Madhyamaka.Ch24V36.hidden_context_no_go' does not depend on any axioms
'Madhyamaka.Ch24V36.hidden_authority_witness' does not depend on any axioms
'Madhyamaka.Ch24V36.hidden_authority_no_go' does not depend on any axioms
'Madhyamaka.Ch24V36.authenticated_receipt_actual' does not depend on any axioms
'Madhyamaka.Ch24V36.flag_not_independent_authentication' does not depend on any axioms
EXIT=0
a3fab5b5d5c956993cf8b71412ebf28cb570b2e4
f1bef4e12a07fc74a23bc4556bcd39478ed04e841bc43658097de149e2678440  Ch24V36.lean
```

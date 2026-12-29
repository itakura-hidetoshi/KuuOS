# 24.21 / 第361回 Lean CLI 実行証拠
 
- 検査対象コミット c23a6443193514a3930110624adbf37c09365b9c
- blob ee68a5d408bfc13976f7baa424fa6b48daa948f1
- SHA-256 b0bc150de5ade2e68a98fe9006d34a0eb08efd32bac38067383703bcc7cb5c2f
- Lean 4.30.0-rc2 x86_64 Linux release commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc、公式 archive SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合OK。
- 最初45定理: exit1、等式向きの誤り1件、未使用変数警告1件、blob 1c91428612ca492d0d60ea53c4cf2da4f6bc5cc1。失敗時sorryAx表示未採用。修復・観測型追加55定理 exit0、blob 87e94fbdf4d6660faf5a3830b2e3f26b634afb07。講評後12追加、最終67 exit0。
- invocation: lean Ch24V21.lean。公理なし54、propextのみ13、実出力エラー警告なし。sorry/admit/native_decide/新公理宣言なし。CI・独立runner未実行。
```
"4.30.0-rc2"
'Madhyamaka.Ch24V21.diff_not_stable' does not depend on any axioms
'Madhyamaka.Ch24V21.not_diff_stable' depends on axioms: [propext]
'Madhyamaka.Ch24V21.stable_iff_no_diff' depends on axioms: [propext]
'Madhyamaka.Ch24V21.restrict_stability' does not depend on any axioms
'Madhyamaka.Ch24V21.extend_diff' does not depend on any axioms
'Madhyamaka.Ch24V21.bridge_chain' does not depend on any axioms
'Madhyamaka.Ch24V21.condition_varies_first' does not depend on any axioms
'Madhyamaka.Ch24V21.time_preserves_first' does not depend on any axioms
'Madhyamaka.Ch24V21.time_varies_second' does not depend on any axioms
'Madhyamaka.Ch24V21.condition_preserves_second' does not depend on any axioms
'Madhyamaka.Ch24V21.intervention_not_time_change' depends on axioms: [propext]
'Madhyamaka.Ch24V21.time_change_not_intervention' depends on axioms: [propext]
'Madhyamaka.Ch24V21.constant_stable' does not depend on any axioms
'Madhyamaka.Ch24V21.both_stable_iff' does not depend on any axioms
'Madhyamaka.Ch24V21.both_diff_iff' does not depend on any axioms
'Madhyamaka.Ch24V21.load_supported' depends on axioms: [propext]
'Madhyamaka.Ch24V21.no_present_no_load' does not depend on any axioms
'Madhyamaka.Ch24V21.no_concern_no_load' does not depend on any axioms
'Madhyamaka.Ch24V21.load_present_concern' does not depend on any axioms
'Madhyamaka.Ch24V21.load_biconditional' does not depend on any axioms
'Madhyamaka.Ch24V21.present_not_sufficient' does not depend on any axioms
'Madhyamaka.Ch24V21.harmless_change' does not depend on any axioms
'Madhyamaka.Ch24V21.persistent_load' does not depend on any axioms
'Madhyamaka.Ch24V21.stable_nonzero_not_zero' does not depend on any axioms
'Madhyamaka.Ch24V21.physical_fixed_eval_changes' does not depend on any axioms
'Madhyamaka.Ch24V21.evaluation_not_physical_change' depends on axioms: [propext]
'Madhyamaka.Ch24V21.verified_reflects' depends on axioms: [propext]
'Madhyamaka.Ch24V21.verified_complete' does not depend on any axioms
'Madhyamaka.Ch24V21.missing_no_verified' does not depend on any axioms
'Madhyamaka.Ch24V21.right_missing_no_verified' does not depend on any axioms
'Madhyamaka.Ch24V21.missing_not_absence' does not depend on any axioms
'Madhyamaka.Ch24V21.known_absence' does not depend on any axioms
'Madhyamaka.Ch24V21.same_missing_distinct_presence' does not depend on any axioms
'Madhyamaka.Ch24V21.absence_label_not_witness' depends on axioms: [propext]
'Madhyamaka.Ch24V21.real_change_hidden' does not depend on any axioms
'Madhyamaka.Ch24V21.selected_diff_possible' does not depend on any axioms
'Madhyamaka.Ch24V21.no_selected_change' does not depend on any axioms
'Madhyamaka.Ch24V21.permitted_not_selected' depends on axioms: [propext]
'Madhyamaka.Ch24V21.guard_absent_without_condition' does not depend on any axioms
'Madhyamaka.Ch24V21.guard_birth' does not depend on any axioms
'Madhyamaka.Ch24V21.guard_persist' does not depend on any axioms
'Madhyamaka.Ch24V21.guard_withdrawal_not_cessation' does not depend on any axioms
'Madhyamaka.Ch24V21.history_changes_support' does not depend on any axioms
'Madhyamaka.Ch24V21.same_present_different_origin' does not depend on any axioms
'Madhyamaka.Ch24V21.no_decoder_prior' does not depend on any axioms
'Madhyamaka.Ch24V21.absent_not_missing' does not depend on any axioms
'Madhyamaka.Ch24V21.absent_not_zero' does not depend on any axioms
'Madhyamaka.Ch24V21.missing_metric_unknown' does not depend on any axioms
'Madhyamaka.Ch24V21.absent_metric_irrelevant' does not depend on any axioms
'Madhyamaka.Ch24V21.absent_no_metric_change' does not depend on any axioms
'Madhyamaka.Ch24V21.emerging_not_metric_change' does not depend on any axioms
'Madhyamaka.Ch24V21.same_existence_metric_change' does not depend on any axioms
'Madhyamaka.Ch24V21.metric_change_reflects_presence' depends on axioms: [propext]
'Madhyamaka.Ch24V21.actual_absent_hidden_not_same_report' does not depend on any axioms
'Madhyamaka.Ch24V21.metric_diff_not_birth' does not depend on any axioms
'Madhyamaka.Ch24V21.diagonal_condition_stable' does not depend on any axioms
'Madhyamaka.Ch24V21.diagonal_time_stable' does not depend on any axioms
'Madhyamaka.Ch24V21.scope_can_remove_counterfactuals' depends on axioms: [propext]
'Madhyamaka.Ch24V21.joint_observer_invariant' does not depend on any axioms
'Madhyamaka.Ch24V21.fixed_obs_hidden_state_change' does not depend on any axioms
'Madhyamaka.Ch24V21.latch_iff_prior_input' depends on axioms: [propext]
'Madhyamaka.Ch24V21.latch_append_false' depends on axioms: [propext]
'Madhyamaka.Ch24V21.managed_drop_hold_no_generation' does not depend on any axioms
'Madhyamaka.Ch24V21.managed_erasure' does not depend on any axioms
'Madhyamaka.Ch24V21.managed_persistence_requires_hold' does not depend on any axioms
'Madhyamaka.Ch24V21.managed_equiv_guard' does not depend on any axioms
'Madhyamaka.Ch24V21.managed_generation_without_hold' does not depend on any axioms
ee68a5d408bfc13976f7baa424fa6b48daa948f1
b0bc150de5ade2e68a98fe9006d34a0eb08efd32bac38067383703bcc7cb5c2f  Ch24V21.lean

```

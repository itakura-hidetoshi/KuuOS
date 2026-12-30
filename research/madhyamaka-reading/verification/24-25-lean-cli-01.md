# 24.25 — Lean CLI 実検査
2026-12-30 JST。source commit 2dee27825b18907e551c9a77cdc5d0b7ab3d7898, Git blob 67ef9d946da5026a55478a2269e8019c90da8ac5, SHA-256 cb15c1109286c1e86e4838761efb62c9d462aff0eedb489054d7c43b08e23549.
公式 Lean v4.30.0-rc2 Linux archive SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功。Lean commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。
初回41定理 exit0。査読反映54定理はTableGoal定義のDecidable未合成でexit1（一時sorryAx）、abbrevに修正して追加定理を含む最終59定理exit0。54無公理、3 propext、2標準3公理。新規axiom/sorry/admit/native_decideなし。GitHub CI未実行、独立runner認証ではない。

```text
lean Ch24V25.lean
"4.30.0-rc2"
'Madhyamaka.Ch24V25.empty_goal_no_success' does not depend on any axioms
'Madhyamaka.Ch24V25.empty_goal_iff_no_success_everywhere' does not depend on any axioms
'Madhyamaka.Ch24V25.success_goal_nonempty' does not depend on any axioms
'Madhyamaka.Ch24V25.path_zero_eq' does not depend on any axioms
'Madhyamaka.Ch24V25.path_positive_if_different' does not depend on any axioms
'Madhyamaka.Ch24V25.new_success_positive' does not depend on any axioms
'Madhyamaka.Ch24V25.initial_goal_reaches_zero' does not depend on any axioms
'Madhyamaka.Ch24V25.positive_path_need_not_new' does not depend on any axioms
'Madhyamaka.Ch24V25.new_success_first_step' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V25.path_preserves' does not depend on any axioms
'Madhyamaka.Ch24V25.barrier_no_success' does not depend on any axioms
'Madhyamaka.Ch24V25.nonempty_inaccessible' does not depend on any axioms
'Madhyamaka.Ch24V25.activity_without_goal' does not depend on any axioms
'Madhyamaka.Ch24V25.different_destination_same_path' does not depend on any axioms
'Madhyamaka.Ch24V25.target_inclusion' does not depend on any axioms
'Madhyamaka.Ch24V25.intersection_success_both' does not depend on any axioms
'Madhyamaka.Ch24V25.separate_success_not_joint' does not depend on any axioms
'Madhyamaka.Ch24V25.map_path' does not depend on any axioms
'Madhyamaka.Ch24V25.map_success' does not depend on any axioms
'Madhyamaka.Ch24V25.lift_path' does not depend on any axioms
'Madhyamaka.Ch24V25.reflect_success' does not depend on any axioms
'Madhyamaka.Ch24V25.no_lift_counter' does not depend on any axioms
'Madhyamaka.Ch24V25.collapse_success_not_reflection' does not depend on any axioms
'Madhyamaka.Ch24V25.death_implies_absent' does not depend on any axioms
'Madhyamaka.Ch24V25.initial_absent_not_death' does not depend on any axioms
'Madhyamaka.Ch24V25.absent_goal_reaches_without_death' does not depend on any axioms
'Madhyamaka.Ch24V25.new_absence_is_endpoint_death' depends on axioms: [propext]
'Madhyamaka.Ch24V25.stable_implies_absent' does not depend on any axioms
'Madhyamaka.Ch24V25.temporary_death' does not depend on any axioms
'Madhyamaka.Ch24V25.temporary_not_stable' does not depend on any axioms
'Madhyamaka.Ch24V25.stable_without_death' does not depend on any axioms
'Madhyamaka.Ch24V25.missing_not_false' does not depend on any axioms
'Madhyamaka.Ch24V25.missing_success_same' does not depend on any axioms
'Madhyamaka.Ch24V25.seen_success_reflects' depends on axioms: [propext]
'Madhyamaka.Ch24V25.visible_goal_reports' does not depend on any axioms
'Madhyamaka.Ch24V25.execution_wrong_recipient' does not depend on any axioms
'Madhyamaka.Ch24V25.right_recipient_no_execution' does not depend on any axioms
'Madhyamaka.Ch24V25.deliver_iff' does not depend on any axioms
'Madhyamaka.Ch24V25.out_of_scope_not_success' does not depend on any axioms
'Madhyamaka.Ch24V25.criterion_change_same_endpoint' does not depend on any axioms
'Madhyamaka.Ch24V25.independent_scope_may_vary' does not depend on any axioms
'Madhyamaka.Ch24V25.no_success_iff_disjoint_reach' does not depend on any axioms
'Madhyamaka.Ch24V25.new_success_map' does not depend on any axioms
'Madhyamaka.Ch24V25.new_reach_can_collapse' does not depend on any axioms
'Madhyamaka.Ch24V25.unknown_goal_not_known_empty' does not depend on any axioms
'Madhyamaka.Ch24V25.unknown_goal_masks_difference' does not depend on any axioms
'Madhyamaka.Ch24V25.no_unknown_goal_decoder' does not depend on any axioms
'Madhyamaka.Ch24V25.all_future_includes_current' does not depend on any axioms
'Madhyamaka.Ch24V25.closed_goal_all_future' does not depend on any axioms
'Madhyamaka.Ch24V25.all_future_iff_no_bad_reach' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V25.one_good_world_not_all_future' does not depend on any axioms
'Madhyamaka.Ch24V25.success_does_not_identify_action' does not depend on any axioms
'Madhyamaka.Ch24V25.effect_can_be_masked' does not depend on any axioms
'Madhyamaka.Ch24V25.unchanged_target_new_knowledge' does not depend on any axioms
'Madhyamaka.Ch24V25.transport_iff_of_lift' does not depend on any axioms
'Madhyamaka.Ch24V25.new_transport_iff_of_lift' does not depend on any axioms
'Madhyamaka.Ch24V25.false_report_not_actual_absence' does not depend on any axioms
'Madhyamaka.Ch24V25.false_report_requires_soundness' does not depend on any axioms
'Madhyamaka.Ch24V25.target_version_not_path_identity' depends on axioms: [propext]
EXIT=0
67ef9d946da5026a55478a2269e8019c90da8ac5
cb15c1109286c1e86e4838761efb62c9d462aff0eedb489054d7c43b08e23549  Ch24V25.lean

```

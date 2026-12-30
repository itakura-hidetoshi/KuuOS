# 24.24 — Lean CLI 実検査
2026-12-30 JST。source commit b13eb83e8758c66d86370ba5b5c354649d7c3827, Git blob 85c36f6fe9c9aff60306ac2326870950448f2069, SHA-256 52cc65174e3b70dd82de53e5c5782a871133e8f27101e498b38237220ea17ad9.
公式 Lean v4.30.0-rc2 Linux archive SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功。Lean commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。
初回45定理 exit1（帰納仮定への経路引数不足、Falseのbinder解釈、未使用変数警告）、修正45 exit0。追加55定理 exit1（Decidable未合成・閉性の反射性証明不足）、修正と査読反映62 exit0、命名修正後最終62 exit0。54無公理、4 propext、1 propext/Quot.sound、3標準3公理。新規axiom/sorry/admit/native_decideなし。GitHub CI未実行、独立runner認証ではない。

```text
lean Ch24V24.lean
"4.30.0-rc2"
'Madhyamaka.Ch24V24.fixed_no_improvement' does not depend on any axioms
'Madhyamaka.Ch24V24.improvement_not_fixed' does not depend on any axioms
'Madhyamaka.Ch24V24.bridge_excludes_improvement' does not depend on any axioms
'Madhyamaka.Ch24V24.reach_refl' does not depend on any axioms
'Madhyamaka.Ch24V24.reach_one' does not depend on any axioms
'Madhyamaka.Ch24V24.steps_append' does not depend on any axioms
'Madhyamaka.Ch24V24.reach_trans' does not depend on any axioms
'Madhyamaka.Ch24V24.steps_closed' does not depend on any axioms
'Madhyamaka.Ch24V24.reach_closed' does not depend on any axioms
'Madhyamaka.Ch24V24.closed_blocks_goal' does not depend on any axioms
'Madhyamaka.Ch24V24.goal_already' does not depend on any axioms
'Madhyamaka.Ch24V24.goal_via_step' does not depend on any axioms
'Madhyamaka.Ch24V24.reachable_goal_bounded' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V24.reachable_goal_of_progress' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V24.subset_reach' does not depend on any axioms
'Madhyamaka.Ch24V24.closed_goal_stable' does not depend on any axioms
'Madhyamaka.Ch24V24.stagnant_closed' does not depend on any axioms
'Madhyamaka.Ch24V24.nonfixed_not_reachable' does not depend on any axioms
'Madhyamaka.Ch24V24.decreasing_alone_vacuous' does not depend on any axioms
'Madhyamaka.Ch24V24.preparation_changes_condition' does not depend on any axioms
'Madhyamaka.Ch24V24.preparation_not_skill' does not depend on any axioms
'Madhyamaka.Ch24V24.training_without_condition_stalls' does not depend on any axioms
'Madhyamaka.Ch24V24.prepared_training' does not depend on any axioms
'Madhyamaka.Ch24V24.trained_training_no_increase' does not depend on any axioms
'Madhyamaka.Ch24V24.trained_forgetting' does not depend on any axioms
'Madhyamaka.Ch24V24.two_step_cultivation' does not depend on any axioms
'Madhyamaka.Ch24V24.cultivation_reaches_target' does not depend on any axioms
'Madhyamaka.Ch24V24.target_not_closed' does not depend on any axioms
'Madhyamaka.Ch24V24.train_only_closed_at_init' does not depend on any axioms
'Madhyamaka.Ch24V24.train_only_failure' does not depend on any axioms
'Madhyamaka.Ch24V24.prepare_then_train_not_reverse' does not depend on any axioms
'Madhyamaka.Ch24V24.not_available_keeps_state' depends on axioms: [propext]
'Madhyamaka.Ch24V24.not_selected_keeps_state' depends on axioms: [propext]
'Madhyamaka.Ch24V24.not_authorized_keeps_state' depends on axioms: [propext]
'Madhyamaka.Ch24V24.all_three_do_move' does not depend on any axioms
'Madhyamaka.Ch24V24.executed_training_can_stall' does not depend on any axioms
'Madhyamaka.Ch24V24.authorized_not_enough' does not depend on any axioms
'Madhyamaka.Ch24V24.training_effect_prepared' does not depend on any axioms
'Madhyamaka.Ch24V24.training_effect_absent' does not depend on any axioms
'Madhyamaka.Ch24V24.observational_agreement' does not depend on any axioms
'Madhyamaka.Ch24V24.controlled_effect_differs' does not depend on any axioms
'Madhyamaka.Ch24V24.hidden_skills_same' does not depend on any axioms
'Madhyamaka.Ch24V24.missing_is_not_failure' does not depend on any axioms
'Madhyamaka.Ch24V24.visible_different_skill' does not depend on any axioms
'Madhyamaka.Ch24V24.revealed_not_changed' does not depend on any axioms
'Madhyamaka.Ch24V24.rank_progress' does not depend on any axioms
'Madhyamaka.Ch24V24.all_states_reachable' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V24.no_forget_preserves_target' depends on axioms: [propext]
'Madhyamaka.Ch24V24.no_forget_subset' does not depend on any axioms
'Madhyamaka.Ch24V24.idle_can_delay_reachable_goal' does not depend on any axioms
'Madhyamaka.Ch24V24.local_progress_not_global' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V24.target_condition_does_not_identify_state' does not depend on any axioms
'Madhyamaka.Ch24V24.observable_improvement_not_training_cause' does not depend on any axioms
'Madhyamaka.Ch24V24.no_fixed_measure_not_enough_for_target' does not depend on any axioms
'Madhyamaka.Ch24V24.initially_goal_no_cultivation_needed' does not depend on any axioms
'Madhyamaka.Ch24V24.goal_unreachable_iff_barrier' does not depend on any axioms
'Madhyamaka.Ch24V24.suffering_fixed_skill_improves' does not depend on any axioms
'Madhyamaka.Ch24V24.constant_coordinate_not_skill_fixed' does not depend on any axioms
'Madhyamaka.Ch24V24.suffering_bridge_blocks_reduction' does not depend on any axioms
'Madhyamaka.Ch24V24.erased_action_label_not_identifiable' does not depend on any axioms
'Madhyamaka.Ch24V24.maintenance_without_gain' does not depend on any axioms
'Madhyamaka.Ch24V24.condition_observation_does_not_decode_effect' does not depend on any axioms
EXIT=0
85c36f6fe9c9aff60306ac2326870950448f2069
52cc65174e3b70dd82de53e5c5782a871133e8f27101e498b38237220ea17ad9  Ch24V24.lean

```

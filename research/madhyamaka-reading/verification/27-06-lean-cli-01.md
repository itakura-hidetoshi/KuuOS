# 27.6 Lean CLI 実行証拠（第419回）
- Lean 4.30.0-rc2 release commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。公式リリースアーカイブSHA-256照合OK。
- `lean -DwarningAsError=true Ch27V06.lean`
- source commit `10f2d8236b482267cae80a07c976461b80fd7971`、blob `e9b8ee59b2b5bb8846f360698252710d365b48db`、SHA-256 `6bbb7e090f7375b41baead41968f450b407d5fbbfa84e6d329e95714d71f7a61`；固定commit読み戻し同一。
- 初回はBool否定優先順位のchangeで失敗。Bool.notを明示し最終ファイルを再実行、exit0。
- 53 theorem、公理集計 {"none":43,"propext+Quot.sound":8,"propext+Classical.choice+Quot.sound":2}、標準公理以外に依存なし。
```text
"4.30.0-rc2"
'Madhyamaka.Ch27V06.static_no_change' does not depend on any axioms
'Madhyamaka.Ch27V06.change_no_static' does not depend on any axioms
'Madhyamaka.Ch27V06.static_of_pointwise_identity' does not depend on any axioms
'Madhyamaka.Ch27V06.changing_cannot_identify_fixed' does not depend on any axioms
'Madhyamaka.Ch27V06.static_label' does not depend on any axioms
'Madhyamaka.Ch27V06.fixed_label_requires_injective_for_static' does not depend on any axioms
'Madhyamaka.Ch27V06.change_of_observation' does not depend on any axioms
'Madhyamaka.Ch27V06.same_rule_trajectory_unique' does not depend on any axioms
'Madhyamaka.Ch27V06.stationary_of_fixed_initial' does not depend on any axioms
'Madhyamaka.Ch27V06.edge_actor' does not depend on any axioms
'Madhyamaka.Ch27V06.edge_target' does not depend on any axioms
'Madhyamaka.Ch27V06.disjoint_roles_irrefl' does not depend on any axioms
'Madhyamaka.Ch27V06.irreflexive_edge_distinct' does not depend on any axioms
'Madhyamaka.Ch27V06.self_edge_both_roles' does not depend on any axioms
'Madhyamaka.Ch27V06.disjoint_roles_no_two_steps' does not depend on any axioms
'Madhyamaka.Ch27V06.advancing_irrefl' does not depend on any axioms
'Madhyamaka.Ch27V06.advancing_asymm' does not depend on any axioms
'Madhyamaka.Ch27V06.chain_overlap' does not depend on any axioms
'Madhyamaka.Ch27V06.adjacent_advancing' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V06.increasing_not_disjoint' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V06.irreflexive_not_disjoint' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V06.self_action_exists' does not depend on any axioms
'Madhyamaka.Ch27V06.toggle_has_two_way' does not depend on any axioms
'Madhyamaka.Ch27V06.toggle_irrefl' does not depend on any axioms
'Madhyamaka.Ch27V06.irreflexive_not_asymmetric' does not depend on any axioms
'Madhyamaka.Ch27V06.rank_path' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V06.ranked_no_positive_cycle' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V06.projected_edge' does not depend on any axioms
'Madhyamaka.Ch27V06.projected_self_iff_collision' does not depend on any axioms
'Madhyamaka.Ch27V06.projection_can_create_self_loop' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V06.observed_rank_lifts_irrefl' does not depend on any axioms
'Madhyamaka.Ch27V06.toggle_evolves' does not depend on any axioms
'Madhyamaka.Ch27V06.toggle_changes_each' does not depend on any axioms
'Madhyamaka.Ch27V06.fixed_label_with_change' does not depend on any axioms
'Madhyamaka.Ch27V06.toggle_self_observing_feedback' does not depend on any axioms
'Madhyamaka.Ch27V06.temporal_feedback_ranks' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V06.guaranteed_implies_possible' does not depend on any axioms
'Madhyamaka.Ch27V06.actual_success_of_guarantee' does not depend on any axioms
'Madhyamaka.Ch27V06.no_guarantee_of_bad_outcome' does not depend on any axioms
'Madhyamaka.Ch27V06.no_vacuous_guarantee' does not depend on any axioms
'Madhyamaka.Ch27V06.same_intent_changed_availability' does not depend on any axioms
'Madhyamaka.Ch27V06.possible_and_success_not_guarantee' does not depend on any axioms
'Madhyamaka.Ch27V06.no_movement_not_no_role' does not depend on any axioms
'Madhyamaka.Ch27V06.advancing_vacuously_no_actor' does not depend on any axioms
'Madhyamaka.Ch27V06.advanced_not_transitive' does not depend on any axioms
'Madhyamaka.Ch27V06.paths_same_end_different_history' does not depend on any axioms
'Madhyamaka.Ch27V06.executed_implies_possible' does not depend on any axioms
'Madhyamaka.Ch27V06.possible_not_executed' does not depend on any axioms
'Madhyamaka.Ch27V06.intention_not_enablement' does not depend on any axioms
'Madhyamaka.Ch27V06.state_pair_rank_reflects_time_order' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V06.periodic_state_has_cycle' does not depend on any axioms
'Madhyamaka.Ch27V06.no_change_implies_static' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V06.arbitrary_change_iff_adjacent' depends on axioms: [propext, Classical.choice, Quot.sound]
EXIT=0
e9b8ee59b2b5bb8846f360698252710d365b48db
6bbb7e090f7375b41baead41968f450b407d5fbbfa84e6d329e95714d71f7a61  Ch27V06.lean

```

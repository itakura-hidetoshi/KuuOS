# 24.28 実Lean CLI検査01
- 2026-12-30 JST
- Lean v4.30.0-rc2, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc
- 公式archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 一致
- `lean Ch24V28.lean` exit0
- [固定ソース](https://github.com/itakura-hidetoshi/KuuOS/blob/70e5d17ebce088ea28615ba8d1c7dff4f41743c9/research/madhyamaka-reading/lean/Ch24V28.lean)
- blob 2f6fa15476ac2191d331f267a96050888852025f, SHA256 983c9c5268a59cebeea90aa2a9f913351d257da2e5a96a46bda54f1200e67474
- 初版45定理成功。講評後追加11定理の型推論・Decidable・Option noConfusionで2回exit1、明示型と構成的反証で修正し最終56定理exit0。公理なし50、propextのみ5、propext/Quot.sound1。新規公理、sorry/admit/native_decideなし。失敗時sorryAx補完は最終版に含まない。
- 独立講評取得済み、定性的。CI・別runner・本番統合未実行。研究専用ブランチに追記。

```text
"4.30.0-rc2"
'Madhyamaka.Ch24V28.no_gain_path' does not depend on any axioms
'Madhyamaka.Ch24V28.no_gain_iff_path' does not depend on any axioms
'Madhyamaka.Ch24V28.fixed_no_gain' does not depend on any axioms
'Madhyamaka.Ch24V28.no_gain_no_new' does not depend on any axioms
'Madhyamaka.Ch24V28.new_refutes_fixed' does not depend on any axioms
'Madhyamaka.Ch24V28.no_new_everywhere_iff' does not depend on any axioms
'Madhyamaka.Ch24V28.loss_no_gain' does not depend on any axioms
'Madhyamaka.Ch24V28.loss_not_fixed' does not depend on any axioms
'Madhyamaka.Ch24V28.no_gain_not_no_existing' does not depend on any axioms
'Madhyamaka.Ch24V28.nonfixed_not_all_acquire' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V28.absent_fruit_no_attainment' does not depend on any axioms
'Madhyamaka.Ch24V28.report_sound_fruit' does not depend on any axioms
'Madhyamaka.Ch24V28.path_unattained' does not depend on any axioms
'Madhyamaka.Ch24V28.attainment_new_refutes_relation_fixed' does not depend on any axioms
'Madhyamaka.Ch24V28.ineligible_no_attainment' does not depend on any axioms
'Madhyamaka.Ch24V28.fruit_exists_constant' does not depend on any axioms
'Madhyamaka.Ch24V28.subject_new' does not depend on any axioms
'Madhyamaka.Ch24V28.existence_fixed_relation_not_fixed' does not depend on any axioms
'Madhyamaka.Ch24V28.existence_not_attainment' does not depend on any axioms
'Madhyamaka.Ch24V28.subject_scope' does not depend on any axioms
'Madhyamaka.Ch24V28.fruit_scope' does not depend on any axioms
'Madhyamaka.Ch24V28.eligibility_not_sufficient' does not depend on any axioms
'Madhyamaka.Ch24V28.report_not_sufficient' does not depend on any axioms
'Madhyamaka.Ch24V28.existence_bridge_holds' does not depend on any axioms
'Madhyamaka.Ch24V28.sound_not_complete' does not depend on any axioms
'Madhyamaka.Ch24V28.aggregate_constant' does not depend on any axioms
'Madhyamaka.Ch24V28.aggregate_not_relation_fixed' does not depend on any axioms
'Madhyamaka.Ch24V28.aggregate_no_decoder' does not depend on any axioms
'Madhyamaka.Ch24V28.advance_consistent' depends on axioms: [propext]
'Madhyamaka.Ch24V28.ever_monotone' depends on axioms: [propext]
'Madhyamaka.Ch24V28.history_first_gain' depends on axioms: [propext]
'Madhyamaka.Ch24V28.first_gain' does not depend on any axioms
'Madhyamaka.Ch24V28.lost_but_ever' does not depend on any axioms
'Madhyamaka.Ch24V28.regained_not_first' does not depend on any axioms
'Madhyamaka.Ch24V28.no_current_not_never' depends on axioms: [propext]
'Madhyamaka.Ch24V28.same_current_different_history' does not depend on any axioms
'Madhyamaka.Ch24V28.transfer_has_gain' does not depend on any axioms
'Madhyamaka.Ch24V28.transfer_has_loss' does not depend on any axioms
'Madhyamaka.Ch24V28.transfer_distinct' does not depend on any axioms
'Madhyamaka.Ch24V28.demo_transfer' does not depend on any axioms
'Madhyamaka.Ch24V28.transfer_certificate_not_cause' does not depend on any axioms
'Madhyamaka.Ch24V28.reuse_needs_authority' does not depend on any axioms
'Madhyamaka.Ch24V28.attained_not_permission' does not depend on any axioms
'Madhyamaka.Ch24V28.new_scope_safe' does not depend on any axioms
'Madhyamaka.Ch24V28.unchanged_meaning_reuse' does not depend on any axioms
'Madhyamaka.Ch24V28.no_gain_union_iff' does not depend on any axioms
'Madhyamaka.Ch24V28.local_no_gain_not_global' does not depend on any axioms
'Madhyamaka.Ch24V28.track_no_gain_iff' does not depend on any axioms
'Madhyamaka.Ch24V28.tracked_path_no_gain' does not depend on any axioms
'Madhyamaka.Ch24V28.rename_preserves_unattained' depends on axioms: [propext]
'Madhyamaka.Ch24V28.untracked_name_can_change' does not depend on any axioms
'Madhyamaka.Ch24V28.finite_no_gain' does not depend on any axioms
'Madhyamaka.Ch24V28.finite_seq_reach' does not depend on any axioms
'Madhyamaka.Ch24V28.ideal_not_finite_reached' does not depend on any axioms
'Madhyamaka.Ch24V28.each_stage_unattained' does not depend on any axioms
'Madhyamaka.Ch24V28.extending_by_limit_changes_gain' does not depend on any axioms
EXIT=0
2f6fa15476ac2191d331f267a96050888852025f
983c9c5268a59cebeea90aa2a9f913351d257da2e5a96a46bda54f1200e67474  Ch24V28.lean
```

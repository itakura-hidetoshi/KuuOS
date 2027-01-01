# 27.17 — Lean CLI 実検査（#430、2027-01-02 05:00 JST）
- 公式配布アーカイブ SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功、Lean v4.30.0-rc2 commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。
- [入力](../lean/Ch27V17.lean)（[固定ソース](https://github.com/itakura-hidetoshi/KuuOS/blob/0f91f3f5efa4d99198aa01e7d526055a8bff792a/research/madhyamaka-reading/lean/Ch27V17.lean)）Git blob 110540acdd43106c70a318b87f4897f2246aaf9f、SHA-256 e06bcc1865bb88b6196d45c8da8ae2476a6402f94d0dfb89513d579714b698f3、再取得一致。
- `lean -DwarningAsError=true Ch27V17.lean` 初回終了0。35定理（無公理依存27、propext 4、Quot.sound 1、propext+Quot.sound 3）。新規公理・sorry/admit/native_decide なし。実Lean CLI、独立runnerや本体CIではない。

```text
"4.30.0-rc2"
'Madhyamaka.Ch27V17.mixed_consistent' does not depend on any axioms
'Madhyamaka.Ch27V17.mixed_distinct' does not depend on any axioms
'Madhyamaka.Ch27V17.mixed_not_all_pos' does not depend on any axioms
'Madhyamaka.Ch27V17.mixed_not_all_neg' does not depend on any axioms
'Madhyamaka.Ch27V17.all_conflict_nonempty' does not depend on any axioms
'Madhyamaka.Ch27V17.empty_all_both' does not depend on any axioms
'Madhyamaka.Ch27V17.empty_not_mixed' does not depend on any axioms
'Madhyamaka.Ch27V17.overlap_conflict' does not depend on any axioms
'Madhyamaka.Ch27V17.local_disjoint' does not depend on any axioms
'Madhyamaka.Ch27V17.disjoint_local_example' does not depend on any axioms
'Madhyamaka.Ch27V17.cover_pos' does not depend on any axioms
'Madhyamaka.Ch27V17.local_noncover_not_all' does not depend on any axioms
'Madhyamaka.Ch27V17.mixed_aggregation_conflict' does not depend on any axioms
'Madhyamaka.Ch27V17.mixed_pos_lift_alone' does not depend on any axioms
'Madhyamaka.Ch27V17.mixed_neg_lift_alone' does not depend on any axioms
'Madhyamaka.Ch27V17.existential_not_forall' does not depend on any axioms
'Madhyamaka.Ch27V17.neg_all_not_all_neg' does not depend on any axioms
'Madhyamaka.Ch27V17.same_scope_conflict' does not depend on any axioms
'Madhyamaka.Ch27V17.different_context_no_conflict' does not depend on any axioms
'Madhyamaka.Ch27V17.extension_compatible' does not depend on any axioms
'Madhyamaka.Ch27V17.glue_exists' depends on axioms: [propext]
'Madhyamaka.Ch27V17.glue_unique' depends on axioms: [Quot.sound]
'Madhyamaka.Ch27V17.glue_iff_compatible' depends on axioms: [propext]
'Madhyamaka.Ch27V17.glued_unique_under_cover' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V17.overlap_conflict_no_glue' does not depend on any axioms
'Madhyamaka.Ch27V17.missing_cover_nonunique' does not depend on any axioms
'Madhyamaka.Ch27V17.disjoint_glue_global_extra_constraint' does not depend on any axioms
'Madhyamaka.Ch27V17.pointwise_mixed_has_no_single_value' does not depend on any axioms
'Madhyamaka.Ch27V17.two_projections_preserve_difference' does not depend on any axioms
'Madhyamaka.Ch27V17.conserved_and_changed_components' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V17.distinct_time_not_same_prop' does not depend on any axioms
'Madhyamaka.Ch27V17.two_component_budget' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V17.odd_cycle_no_global' depends on axioms: [propext]
'Madhyamaka.Ch27V17.pairwise_distinct_constraints_possible' does not depend on any axioms
'Madhyamaka.Ch27V17.cycle_local_not_joint' depends on axioms: [propext]
EXIT=0
110540acdd43106c70a318b87f4897f2246aaf9f
e06bcc1865bb88b6196d45c8da8ae2476a6402f94d0dfb89513d579714b698f3  Ch27V17.lean
```

独立有限検査（JavaScript）：3点の全8二値述語・各二窓の全64組、全8×8局所値関数対、全8大域値関数を列挙。7369検査失敗0。混合述語6、重複非整合1352組は貼合不可、整合2744組のうち完全被覆1000組は一意、非被覆1744組は複数延長。完全被覆かつ整合でも全体定数という追加要求を満たさない750組。二値奇閉路の三辺差異制約は各辺で個別充足可能、全8割当てで同時充足0。合成模型であり一般層・C60・実環境の検証ではない。

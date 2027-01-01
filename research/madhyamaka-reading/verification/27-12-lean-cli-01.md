# 27.12 — Lean CLI 実検査（#425、2027-01-02 00:00 JST）

- 公式配布アーカイブの固定 SHA-256 照合成功：5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86。Lean v4.30.0-rc2 commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。
- [入力](../lean/Ch27V12.lean)（[固定ソース](https://github.com/itakura-hidetoshi/KuuOS/blob/6f415e95f61c45160f555ca5e6c123a62a39c521/research/madhyamaka-reading/lean/Ch27V12.lean)）Git blob `d6f663dd255f31246ba216bcc9a7f7210d1c340c`、SHA-256 `09d3eac37573e0e31b88d5e9cdd2223435bd63a25dcb1db07fc8875b66f30edc`、コミット後再取得一致。
- 初版47定理は検査成功、別経路講評後に8定理追加。追加版では clock の Decidable 検索が失敗したため unfold を明示、最終 `lean -DwarningAsError=true Ch27V12.lean` 終了0。
- 55定理：無公理依存46、propext 1、propext+Quot.sound 7、標準3公理1。新規公理、sorry/admit、native_decide なし。実Lean CLI、独立runnerや本体CIではない。

```text
"4.30.0-rc2"
'Madhyamaka.Ch27V12.first_present' does not depend on any axioms
'Madhyamaka.Ch27V12.first_unique' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V12.first_window' does not depend on any axioms
'Madhyamaka.Ch27V12.window_zero_iff' does not depend on any axioms
'Madhyamaka.Ch27V12.window_extend_left' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V12.window_start_first' does not depend on any axioms
'Madhyamaka.Ch27V12.first_succ_new' does not depend on any axioms
'Madhyamaka.Ch27V12.new_and_earlier_not_first' does not depend on any axioms
'Madhyamaka.Ch27V12.window_monotone' does not depend on any axioms
'Madhyamaka.Ch27V12.visible_cause_actual' does not depend on any axioms
'Madhyamaka.Ch27V12.uncaused_not_visible' does not depend on any axioms
'Madhyamaka.Ch27V12.actual_visible_of_coverage' does not depend on any axioms
'Madhyamaka.Ch27V12.visible_iff_under_coverage' does not depend on any axioms
'Madhyamaka.Ch27V12.missing_cause_not_actual_under_coverage' does not depend on any axioms
'Madhyamaka.Ch27V12.visible_monotone' does not depend on any axioms
'Madhyamaka.Ch27V12.sufficient_realized' does not depend on any axioms
'Madhyamaka.Ch27V12.necessary_realized' does not depend on any axioms
'Madhyamaka.Ch27V12.necessary_absent' does not depend on any axioms
'Madhyamaka.Ch27V12.both_cond_iff' does not depend on any axioms
'Madhyamaka.Ch27V12.first_no_earlier' does not depend on any axioms
'Madhyamaka.Ch27V12.present_no_earlier_first' does not depend on any axioms
'Madhyamaka.Ch27V12.trace_has_generator' does not depend on any axioms
'Madhyamaka.Ch27V12.trace_visible_generator' does not depend on any axioms
'Madhyamaka.Ch27V12.grounded_contains_seed' does not depend on any axioms
'Madhyamaka.Ch27V12.grounded_closed' does not depend on any axioms
'Madhyamaka.Ch27V12.grounded_least' does not depend on any axioms
'Madhyamaka.Ch27V12.grounded_seed_exists' does not depend on any axioms
'Madhyamaka.Ch27V12.no_ground_without_seed' does not depend on any axioms
'Madhyamaka.Ch27V12.grounded_monotone' does not depend on any axioms
'Madhyamaka.Ch27V12.clock_first' does not depend on any axioms
'Madhyamaka.Ch27V12.clock_new' does not depend on any axioms
'Madhyamaka.Ch27V12.clock_new_generated' does not depend on any axioms
'Madhyamaka.Ch27V12.clock_generated_ground' does not depend on any axioms
'Madhyamaka.Ch27V12.clock_unseen_cause' does not depend on any axioms
'Madhyamaka.Ch27V12.initial_window_not_global' does not depend on any axioms
'Madhyamaka.Ch27V12.recurrence_not_first' depends on axioms: [propext]
'Madhyamaka.Ch27V12.initial_observation_not_initial_presence' does not depend on any axioms
'Madhyamaka.Ch27V12.missing_cannot_distinguish' does not depend on any axioms
'Madhyamaka.Ch27V12.explicit_absence_not_missing' does not depend on any axioms
'Madhyamaka.Ch27V12.sufficient_without_realization' does not depend on any axioms
'Madhyamaka.Ch27V12.necessary_without_sufficiency' does not depend on any axioms
'Madhyamaka.Ch27V12.each_has_predecessor' does not depend on any axioms
'Madhyamaka.Ch27V12.cyclic_no_ground' does not depend on any axioms
'Madhyamaka.Ch27V12.cyclic_seed_ground' does not depend on any axioms
'Madhyamaka.Ch27V12.integer_every_predecessor' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V12.integer_no_minimum' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V12.integer_new_at_each_step' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V12.realized_step_allowed' does not depend on any axioms
'Madhyamaka.Ch27V12.realized_step_actual' does not depend on any axioms
'Madhyamaka.Ch27V12.allowed_not_realized' does not depend on any axioms
'Madhyamaka.Ch27V12.born_then_persistent' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V12.old_absent_generated' does not depend on any axioms
'Madhyamaka.Ch27V12.generated_record_may_be_hidden' does not depend on any axioms
'Madhyamaka.Ch27V12.int_first_per_label' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V12.int_label_preceded' depends on axioms: [propext, Quot.sound]
EXIT=0
d6f663dd255f31246ba216bcc9a7f7210d1c340c
09d3eac37573e0e31b88d5e9cdd2223435bd63a25dcb1db07fc8875b66f30edc  Ch27V12.lean

```

別途JS全列挙：5時点の32履歴、窓内初出現が全履歴初出現でない72件、再出現17件。3候補の原因/観測窓/条件の512組、実原因あり未観測152組、条件が空のため十分条件が空疎成立かつ無原因8組。3頂点全512有向関係×8種の初期証拠＝4096生成模型、全頂点に先行者があるのに初期証拠なし343関係。最小閉包の含意と上述の条件を含む18,272判定、不一致0。有限検査は実世界の生成または無始を証明しない。

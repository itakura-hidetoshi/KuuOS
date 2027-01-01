# 27.10 — Lean CLI 実検査（#423、2027-01-01 22:00 JST）

- 公式 Lean v4.30.0-rc2、配布アーカイブ SHA-256 照合成功：5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86。
- 入力: [Ch27V10.lean](../lean/Ch27V10.lean)（[固定ソース](https://github.com/itakura-hidetoshi/KuuOS/blob/a59ddbc42d84319aa60d12b573cbb98b977ba08c/research/madhyamaka-reading/lean/Ch27V10.lean)）。Git blob `9d2654e7f65ef6a4a669b3e56563b363dec708de`、SHA-256 `e32a78cc41630cd2cbc8db6dfedbb6665994d20f9a254be715867e51d625ec52`。コミット後再取得した内容は実検査入力と一致。
- コマンド: `lean -DwarningAsError=true Ch27V10.lean`。初回は Function.Injective の暗黙引数の扱いで失敗、明示 intro に修復。以下の最終実行は終了 0。
- 42 定理: 公理依存なし38、Classical.choice 2、Quot.sound 1、標準3公理1。新規公理・sorry/admit・native_decide なし。実Lean CLI であり、本体CIまたは独立runner認証ではない。

```text
"4.30.0-rc2"
'Madhyamaka.Ch27V10.direct_factor_at' does not depend on any axioms
'Madhyamaka.Ch27V10.direct_of_factor' does not depend on any axioms
'Madhyamaka.Ch27V10.direct_iff_factor' does not depend on any axioms
'Madhyamaka.Ch27V10.mediator_factor_at' does not depend on any axioms
'Madhyamaka.Ch27V10.mediator_iff_factor' does not depend on any axioms
'Madhyamaka.Ch27V10.direct_total_factor' does not depend on any axioms
'Madhyamaka.Ch27V10.direct_total_iff' does not depend on any axioms
'Madhyamaka.Ch27V10.direct_const_mediator_total' does not depend on any axioms
'Madhyamaka.Ch27V10.both_independent_total' does not depend on any axioms
'Madhyamaka.Ch27V10.fixed_mediator_total_iff' does not depend on any axioms
'Madhyamaka.Ch27V10.mediator_independent_total_iff_direct' does not depend on any axioms
'Madhyamaka.Ch27V10.total_difference_or' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V10.direct_difference_cancels' does not depend on any axioms
'Madhyamaka.Ch27V10.total_difference_without_direct' does not depend on any axioms
'Madhyamaka.Ch27V10.retains_trajectory' does not depend on any axioms
'Madhyamaka.Ch27V10.retains_comp' does not depend on any axioms
'Madhyamaka.Ch27V10.direct_feasible' does not depend on any axioms
'Madhyamaka.Ch27V10.feasible_full_iff' does not depend on any axioms
'Madhyamaka.Ch27V10.feasible_restrict' does not depend on any axioms
'Madhyamaka.Ch27V10.diagonal_feasible_any' does not depend on any axioms
'Madhyamaka.Ch27V10.agrees_trajectory' does not depend on any axioms
'Madhyamaka.Ch27V10.agrees_total' does not depend on any axioms
'Madhyamaka.Ch27V10.via_direct' does not depend on any axioms
'Madhyamaka.Ch27V10.via_total_dep' does not depend on any axioms
'Madhyamaka.Ch27V10.raw_not_direct' does not depend on any axioms
'Madhyamaka.Ch27V10.raw_via_same_trajectory' does not depend on any axioms
'Madhyamaka.Ch27V10.raw_via_intervention_diff' does not depend on any axioms
'Madhyamaka.Ch27V10.cancel_total_independent' does not depend on any axioms
'Madhyamaka.Ch27V10.cancel_direct_dep' does not depend on any axioms
'Madhyamaka.Ch27V10.raw_diagonal_feasible' does not depend on any axioms
'Madhyamaka.Ch27V10.bit_not_injective' does not depend on any axioms
'Madhyamaka.Ch27V10.carry_direct' does not depend on any axioms
'Madhyamaka.Ch27V10.carry_total_dep' does not depend on any axioms
'Madhyamaka.Ch27V10.carry_no_decoder' does not depend on any axioms
'Madhyamaka.Ch27V10.empty_direct_no_factor' does not depend on any axioms
'Madhyamaka.Ch27V10.direct_factor_unique' depends on axioms: [Quot.sound]
'Madhyamaka.Ch27V10.feasible_factor_at' depends on axioms: [Classical.choice]
'Madhyamaka.Ch27V10.feasible_factor_iff' depends on axioms: [Classical.choice]
'Madhyamaka.Ch27V10.survival_without_total_dependence' does not depend on any axioms
'Madhyamaka.Ch27V10.non_survival_without_total_dependence' does not depend on any axioms
'Madhyamaka.Ch27V10.survival_with_total_dependence' does not depend on any axioms
'Madhyamaka.Ch27V10.non_survival_with_total_dependence' does not depend on any axioms
EXIT=0
9d2654e7f65ef6a4a669b3e56563b363dec708de
e32a78cc41630cd2cbc8db6dfedbb6665994d20f9a254be715867e51d625ec52  Ch27V10.lean

```

別途 JS 有限全列挙（Leanとは独立の合成例）：2値 P,M,Y、全16関数 f、全4関数 g、許容組合せ全16マスク。64模型中、直接非依存16、自然軌跡非依存32、直接非依存だが全依存4、直接依存だが全非依存20。許容範囲で非依存だが全域では依存する組が528。自然軌跡一致の順序付き模型対256中192は全域上不一致。3,008判定、不一致0。時間的残存フラグについてはLeanで4組の例を個別証明。有限列挙は一般命題の証明ではない。

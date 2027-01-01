# 27.11 — Lean CLI 実検査（#424、2027-01-01 23:00 JST）

- 署名済み公式配布ではなく、公式 Lean 配布アーカイブ SHA-256 の固定値照合成功：5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86。Lean v4.30.0-rc2、commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。
- 入力: [Ch27V11.lean](../lean/Ch27V11.lean)（[固定ソース](https://github.com/itakura-hidetoshi/KuuOS/blob/b48c5f6626314461043649701a3e431ee0bf037d/research/madhyamaka-reading/lean/Ch27V11.lean)）。Git blob `4bc07c47c86ea39065cae4a597c8b35113fe3262`、SHA-256 `98dedf892c9161185e0eb9000a203e13b6eb17fea17f16a95c6fd9191c411181`。再取得内容が実検査入力と一致。
- コマンド `lean -DwarningAsError=true Ch27V11.lean`。初回・第二回は非同一遷移の congrArg が期待型の影響により不適合。中間等式を have で明示し修復。最終終了0。
- 50定理：公理依存なし45、Classical.choice 2、propext 2、Quot.sound 1。新規公理、sorry/admit、native_decide なし。実Lean CLI（本体CI・別runner認証ではない）。

```text
"4.30.0-rc2"
'Madhyamaka.Ch27V11.realized_origin_correct' depends on axioms: [Classical.choice]
'Madhyamaka.Ch27V11.realized_factor_iff' depends on axioms: [Classical.choice]
'Madhyamaka.Ch27V11.label_not_recoverable' does not depend on any axioms
'Madhyamaka.Ch27V11.preserves_under_refinement' does not depend on any axioms
'Madhyamaka.Ch27V11.no_relabel_recovery' does not depend on any axioms
'Madhyamaka.Ch27V11.justified_influence' does not depend on any axioms
'Madhyamaka.Ch27V11.justified_evidence' does not depend on any axioms
'Madhyamaka.Ch27V11.justified_permission' does not depend on any axioms
'Madhyamaka.Ch27V11.justified_of_all' does not depend on any axioms
'Madhyamaka.Ch27V11.no_justified_without_evidence' does not depend on any axioms
'Madhyamaka.Ch27V11.no_justified_without_permission' does not depend on any axioms
'Madhyamaka.Ch27V11.justified_sound' does not depend on any axioms
'Madhyamaka.Ch27V11.justified_complete_iff' does not depend on any axioms
'Madhyamaka.Ch27V11.sound_complete_iff' does not depend on any axioms
'Madhyamaka.Ch27V11.justified_restrict' does not depend on any axioms
'Madhyamaka.Ch27V11.origin_preserves_eligibility' does not depend on any axioms
'Madhyamaka.Ch27V11.eligibility_separation' does not depend on any axioms
'Madhyamaka.Ch27V11.comp_witness' does not depend on any axioms
'Madhyamaka.Ch27V11.comp_left_exists' does not depend on any axioms
'Madhyamaka.Ch27V11.comp_right_exists' does not depend on any axioms
'Madhyamaka.Ch27V11.comp_monotone' does not depend on any axioms
'Madhyamaka.Ch27V11.comp_assoc' does not depend on any axioms
'Madhyamaka.Ch27V11.comp_sound_of_links' does not depend on any axioms
'Madhyamaka.Ch27V11.shared_separate' does not depend on any axioms
'Madhyamaka.Ch27V11.shared_of_unique' does not depend on any axioms
'Madhyamaka.Ch27V11.no_shared_if_disjoint' does not depend on any axioms
'Madhyamaka.Ch27V11.separate_no_shared' depends on axioms: [propext]
'Madhyamaka.Ch27V11.separate_no_comp' depends on axioms: [propext]
'Madhyamaka.Ch27V11.forward_not_reverse' does not depend on any axioms
'Madhyamaka.Ch27V11.four_impact_evidence_cases' does not depend on any axioms
'Madhyamaka.Ch27V11.impact_claim_no_authority' does not depend on any axioms
'Madhyamaka.Ch27V11.permission_without_impact' does not depend on any axioms
'Madhyamaka.Ch27V11.empty_claim_sound_incomplete' does not depend on any axioms
'Madhyamaka.Ch27V11.all_claim_complete_unsound' does not depend on any axioms
'Madhyamaka.Ch27V11.partial_history_origin_preserved' does not depend on any axioms
'Madhyamaka.Ch27V11.partial_history_not_injective' does not depend on any axioms
'Madhyamaka.Ch27V11.outcome_not_origin_preserved' does not depend on any axioms
'Madhyamaka.Ch27V11.outcome_equal_distinct_origins' does not depend on any axioms
'Madhyamaka.Ch27V11.missing_not_negative' does not depend on any axioms
'Madhyamaka.Ch27V11.authority_not_determined_by_origin' does not depend on any axioms
'Madhyamaka.Ch27V11.same_origin_authority_not_constant' does not depend on any axioms
'Madhyamaka.Ch27V11.origin_retained_under_nonidentity' does not depend on any axioms
'Madhyamaka.Ch27V11.origin_nonidentity_transition' does not depend on any axioms
'Madhyamaka.Ch27V11.realized_factor_unique' depends on axioms: [Quot.sound]
'Madhyamaka.Ch27V11.cycle_no_global' does not depend on any axioms
'Madhyamaka.Ch27V11.every_two_cycle_constraints' does not depend on any axioms
'Madhyamaka.Ch27V11.origin_does_not_identify_cause' does not depend on any axioms
'Madhyamaka.Ch27V11.past_absent_impact_present' does not depend on any axioms
'Madhyamaka.Ch27V11.branching_origin_not_unique_recipient' does not depend on any axioms
'Madhyamaka.Ch27V11.permission_revocation_preserves_origin' does not depend on any axioms
EXIT=0
4bc07c47c86ea39065cae4a597c8b35113fe3262
98dedf892c9161185e0eb9000a203e13b6eb17fea17f16a95c6fd9191c411181  Ch27V11.lean

```

別途JS全列挙：二値 A,B,R の16関係を用い、I,E,P の4096組、完全性625組。4位置合計で影響なしEあり4096、影響ありEなし4096、影響とEありPなし2048。合成関係対256、各始終点の別々の証人あり共通媒介なし128、同一始点で二候補集合非空だが共通証人なし64。三関係の結合則16384ケースを含む26112判定、誤差0。有限合成例であり物理因果・倫理の検証ではない。

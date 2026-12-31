# 漢訳25.15（梵25.16）独立 Lean CLI 検査 01

- 2026-12-31 18:00 JST回、固定 Lean 4.30.0-rc2 (commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc)。
- 公式配布アーカイブ SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功。
- 検査対象 [Ch25V15.lean](../lean/Ch25V15.lean) source commit 3fdfe95f12aef7f191abd61e8e8d524ed95941a3 / blob 929372a65d42b37e49b2a9fe06692d8a0c12d6ad / SHA-256 99c9ab576153d1a10059ae755d6e36df7e7062f166c779b9bdebc625a3b023b4
- 実行 `lean -DwarningAsError=true Ch25V15.lean` exit 0。57定理の公理出力確認。初回候補は未導入の congrArg₂ と cases の名前指定で失敗。Prod.ext と分解パターンへ修正、残存差分の分離条件と到達不能観測の境界を追加し全件検査。最終出力にエラー・警告・sorryAx・新規公理なし。
- 直接CLI検査であり、main統合・独立CI・製品実装認証ではない。原典・哲学解釈と区別。

## 実出力

```text
"4.30.0-rc2"
'Madhyamaka.Ch25V15.factors_stable' depends on axioms: [propext]
'Madhyamaka.Ch25V15.stable_witness_exact' does not depend on any axioms
'Madhyamaka.Ch25V15.stable_factors' does not depend on any axioms
'Madhyamaka.Ch25V15.factor_iff_stable' depends on axioms: [propext]
'Madhyamaka.Ch25V15.classifier_agrees_reachable' does not depend on any axioms
'Madhyamaka.Ch25V15.witness_requires_reach' does not depend on any axioms
'Madhyamaka.Ch25V15.no_reach_no_witness' does not depend on any axioms
'Madhyamaka.Ch25V15.stable_on_injective' does not depend on any axioms
'Madhyamaka.Ch25V15.alias_no_factor' depends on axioms: [propext]
'Madhyamaka.Ch25V15.stable_neg' does not depend on any axioms
'Madhyamaka.Ch25V15.stable_and' does not depend on any axioms
'Madhyamaka.Ch25V15.stable_neither' does not depend on any axioms
'Madhyamaka.Ch25V15.stable_refine' does not depend on any axioms
'Madhyamaka.Ch25V15.refinement_not_enough' depends on axioms: [propext]
'Madhyamaka.Ch25V15.decoder_true_iff' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V15.stable_decoder_exact' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V15.neither00' does not depend on any axioms
'Madhyamaka.Ch25V15.neither01' does not depend on any axioms
'Madhyamaka.Ch25V15.neither10' does not depend on any axioms
'Madhyamaka.Ch25V15.neither11' does not depend on any axioms
'Madhyamaka.Ch25V15.neither_iff' depends on axioms: [propext]
'Madhyamaka.Ch25V15.constant_neither_no_factor' depends on axioms: [propext]
'Madhyamaka.Ch25V15.first_neither_no_factor' depends on axioms: [propext]
'Madhyamaka.Ch25V15.second_neither_no_factor' depends on axioms: [propext]
'Madhyamaka.Ch25V15.both_neither_factor' does not depend on any axioms
'Madhyamaka.Ch25V15.redundant_observation_no_factor' depends on axioms: [propext]
'Madhyamaka.Ch25V15.constant_observer_exists' does not depend on any axioms
'Madhyamaka.Ch25V15.observer_not_separating' depends on axioms: [propext]
'Madhyamaka.Ch25V15.classifier_neither_not_first' does not depend on any axioms
'Madhyamaka.Ch25V15.fits_none' does not depend on any axioms
'Madhyamaka.Ch25V15.fits_some_iff' depends on axioms: [propext]
'Madhyamaka.Ch25V15.no_data_compatible' does not depend on any axioms
'Madhyamaka.Ch25V15.fully_observed_compatible' does not depend on any axioms
'Madhyamaka.Ch25V15.fully_observed_exact' depends on axioms: [propext]
'Madhyamaka.Ch25V15.sound_decision' depends on axioms: [propext]
'Madhyamaka.Ch25V15.neither_missing' depends on axioms: [propext]
'Madhyamaka.Ch25V15.neither_left_false_unknown' depends on axioms: [propext]
'Madhyamaka.Ch25V15.neither_right_false_unknown' depends on axioms: [propext]
'Madhyamaka.Ch25V15.neither_left_true_reject' depends on axioms: [propext]
'Madhyamaka.Ch25V15.neither_right_true_reject' depends on axioms: [propext]
'Madhyamaka.Ch25V15.neither_both_false_certified' depends on axioms: [propext]
'Madhyamaka.Ch25V15.full_decision' depends on axioms: [propext]
'Madhyamaka.Ch25V15.unknown_ambiguous' depends on axioms: [propext]
'Madhyamaka.Ch25V15.unknown_no_uniform_value' depends on axioms: [propext]
'Madhyamaka.Ch25V15.sound_uniform_complete' depends on axioms: [propext]
'Madhyamaka.Ch25V15.missing_not_positive' does not depend on any axioms
'Madhyamaka.Ch25V15.missing_not_negative' does not depend on any axioms
'Madhyamaka.Ch25V15.sound_record_certified' depends on axioms: [propext]
'Madhyamaka.Ch25V15.bare_not_certified' depends on axioms: [propext]
'Madhyamaka.Ch25V15.record_label_alias' does not depend on any axioms
'Madhyamaka.Ch25V15.label_only_no_certifier' depends on axioms: [propext]
'Madhyamaka.Ch25V15.certified_implies_result' depends on axioms: [propext]
'Madhyamaka.Ch25V15.refinement_factor_iff' depends on axioms: [propext]
'Madhyamaka.Ch25V15.separates_residual' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V15.factor_requires_residual_separation' depends on axioms: [propext]
'Madhyamaka.Ch25V15.unreachable_true' does not depend on any axioms
'Madhyamaka.Ch25V15.unreachable_label_unconstrained' depends on axioms: [propext]
EXIT=0
929372a65d42b37e49b2a9fe06692d8a0c12d6ad
99c9ab576153d1a10059ae755d6e36df7e7062f166c779b9bdebc625a3b023b4  Ch25V15.lean
```

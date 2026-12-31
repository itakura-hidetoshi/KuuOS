# 25.14 独立 Lean CLI 検査 01

- 2026-12-31 17:00 JST回、固定 Lean 4.30.0-rc2 (commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc)。
- 公式配布アーカイブ SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功。
- 検査対象 [Ch25V14.lean](../lean/Ch25V14.lean) source commit da5497e8772ad51b430eb5bc2ae680fef2268148 / blob f2b0aef174c42e6ec43b0e1ea754039dba43856d / SHA-256 db2bf1de0d1b0ec5a7dc18c84ad49da6ab735238faa885a668bc31e27760c708
- 実行 `lean -DwarningAsError=true Ch25V14.lean` exit 0。56定理の個別公理出力を確認。初回候補は `decide at` の構文と定義展開不足で失敗、修正と重複窓の条件付き貼り合わせ・部分観測反例を追加して全件再実行。最終出力にエラー・警告・sorryAx・新規公理なし。
- 直接CLI検査であり、main統合・独立CI・製品実装認証ではない。原典・哲学解釈とは別。

## 実出力

```text
"4.30.0-rc2"
'Madhyamaka.Ch25V14.excl_no_joint' does not depend on any axioms
'Madhyamaka.Ch25V14.no_joint_excl' does not depend on any axioms
'Madhyamaka.Ch25V14.excl_iff_no_joint' does not depend on any axioms
'Madhyamaka.Ch25V14.joint_mixed' does not depend on any axioms
'Madhyamaka.Ch25V14.excl_symm' does not depend on any axioms
'Madhyamaka.Ch25V14.excl_restrict' does not depend on any axioms
'Madhyamaka.Ch25V14.joint_widen' does not depend on any axioms
'Madhyamaka.Ch25V14.mixed_widen' does not depend on any axioms
'Madhyamaka.Ch25V14.mixed_distinct' does not depend on any axioms
'Madhyamaka.Ch25V14.mixed_joint_singleton' does not depend on any axioms
'Madhyamaka.Ch25V14.excluded_singleton_not_mixed' does not depend on any axioms
'Madhyamaka.Ch25V14.cover_excl' does not depend on any axioms
'Madhyamaka.Ch25V14.cover_joint_split' does not depend on any axioms
'Madhyamaka.Ch25V14.match_excl' does not depend on any axioms
'Madhyamaka.Ch25V14.match_joint' does not depend on any axioms
'Madhyamaka.Ch25V14.match_symm' does not depend on any axioms
'Madhyamaka.Ch25V14.match_excl_iff' does not depend on any axioms
'Madhyamaka.Ch25V14.match_joint_iff' does not depend on any axioms
'Madhyamaka.Ch25V14.excl_implies_neg' does not depend on any axioms
'Madhyamaka.Ch25V14.exhaustive_neg_implies' does not depend on any axioms
'Madhyamaka.Ch25V14.complement_iff' does not depend on any axioms
'Madhyamaka.Ch25V14.bool_excl' depends on axioms: [propext]
'Madhyamaka.Ch25V14.bool_mixed' does not depend on any axioms
'Madhyamaka.Ch25V14.bool_no_joint' depends on axioms: [propext]
'Madhyamaka.Ch25V14.mixed_not_joint' depends on axioms: [propext]
'Madhyamaka.Ch25V14.bool_exhaustive' does not depend on any axioms
'Madhyamaka.Ch25V14.never_excl' does not depend on any axioms
'Madhyamaka.Ch25V14.never_not_exhaustive' does not depend on any axioms
'Madhyamaka.Ch25V14.exclusion_not_exhaustion' does not depend on any axioms
'Madhyamaka.Ch25V14.split_summary' does not depend on any axioms
'Madhyamaka.Ch25V14.clash_summary' does not depend on any axioms
'Madhyamaka.Ch25V14.split_excluded' does not depend on any axioms
'Madhyamaka.Ch25V14.clash_not_excluded' does not depend on any axioms
'Madhyamaka.Ch25V14.summary_alias' does not depend on any axioms
'Madhyamaka.Ch25V14.regional_no_classifier' does not depend on any axioms
'Madhyamaka.Ch25V14.jointBit_implies_summary' depends on axioms: [propext]
'Madhyamaka.Ch25V14.missing_cover_counterexample' does not depend on any axioms
'Madhyamaka.Ch25V14.sound_none' does not depend on any axioms
'Madhyamaka.Ch25V14.sound_some_iff' does not depend on any axioms
'Madhyamaka.Ch25V14.sound_joint_forbidden' does not depend on any axioms
'Madhyamaka.Ch25V14.sound_separate_reports' does not depend on any axioms
'Madhyamaka.Ch25V14.none_does_not_refute' does not depend on any axioms
'Madhyamaka.Ch25V14.none_does_not_establish' depends on axioms: [propext]
'Madhyamaka.Ch25V14.erased_point_eq' does not depend on any axioms
'Madhyamaka.Ch25V14.erase_not_injective' does not depend on any axioms
'Madhyamaka.Ch25V14.threshold_separated' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V14.threshold_gap' does not depend on any axioms
'Madhyamaka.Ch25V14.threshold_overlap' does not depend on any axioms
'Madhyamaka.Ch25V14.threshold_excl_not_exhaustive' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V14.overlap_threshold_not_excl' does not depend on any axioms
'Madhyamaka.Ch25V14.glue_left' depends on axioms: [propext]
'Madhyamaka.Ch25V14.glue_right' depends on axioms: [propext]
'Madhyamaka.Ch25V14.glue_excl' depends on axioms: [propext]
'Madhyamaka.Ch25V14.first_point_alias' does not depend on any axioms
'Madhyamaka.Ch25V14.first_point_no_classifier' does not depend on any axioms
'Madhyamaka.Ch25V14.no_overlap_match' does not depend on any axioms
EXIT=0
f2b0aef174c42e6ec43b0e1ea754039dba43856d
db2bf1de0d1b0ec5a7dc18c84ad49da6ab735238faa885a668bc31e27760c708  Ch25V14.lean
```

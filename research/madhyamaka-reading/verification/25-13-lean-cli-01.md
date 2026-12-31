# 第393回 25.13 直接Lean検査

- Lean 4.30.0-rc2, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc, archive SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 確認。
- invocation: lean Ch25V13.lean; exit 0、warning 0、55定理（53公理依存なし、1 propext、1 Quot.sound）。sorry/admit/native_decide/新規公理なし。
- 初回49定理exit0・未使用引数警告1を修正し、講評に基づき隠れ条件・定数写像の6定理を追加。最終55定理再実行成功。
- source commit: a32cc52c486893cea829c2d6ea0785cce2cc51f7
- source blob: 828b67e44e354a32594cfb2ebc955707b8acf175
- source SHA-256: ae9488ce3febc6b0c3776e237a045378b572f1aac0a3d47627287a0cec42a80d
- 実行ソースとGitHub取得ソース完全一致。

## 実出力
```
"4.30.0-rc2"
'Madhyamaka.Ch25V13.const_no_varies' does not depend on any axioms
'Madhyamaka.Ch25V13.const_on_rel' does not depend on any axioms
'Madhyamaka.Ch25V13.restrict_rel' does not depend on any axioms
'Madhyamaka.Ch25V13.pair_const_left' does not depend on any axioms
'Madhyamaka.Ch25V13.pair_const_right' does not depend on any axioms
'Madhyamaka.Ch25V13.both_const_pair' does not depend on any axioms
'Madhyamaka.Ch25V13.pair_const_iff' does not depend on any axioms
'Madhyamaka.Ch25V13.pair_varies_left' does not depend on any axioms
'Madhyamaka.Ch25V13.pair_varies_right' does not depend on any axioms
'Madhyamaka.Ch25V13.rel_pair_left' does not depend on any axioms
'Madhyamaka.Ch25V13.rel_pair_right' does not depend on any axioms
'Madhyamaka.Ch25V13.rel_pair_iff' does not depend on any axioms
'Madhyamaka.Ch25V13.const_comp' does not depend on any axioms
'Madhyamaka.Ch25V13.rel_comp' does not depend on any axioms
'Madhyamaka.Ch25V13.const_comp_reflect' does not depend on any axioms
'Madhyamaka.Ch25V13.rel_comp_reflect' does not depend on any axioms
'Madhyamaka.Ch25V13.varies_comp_injective' does not depend on any axioms
'Madhyamaka.Ch25V13.both_varies' does not depend on any axioms
'Madhyamaka.Ch25V13.fst_varies' does not depend on any axioms
'Madhyamaka.Ch25V13.snd_varies' does not depend on any axioms
'Madhyamaka.Ch25V13.both_parity_const' does not depend on any axioms
'Madhyamaka.Ch25V13.parity_on_diagonal' depends on axioms: [propext]
'Madhyamaka.Ch25V13.parity_not_injective' does not depend on any axioms
'Madhyamaka.Ch25V13.parity_both_flip' does not depend on any axioms
'Madhyamaka.Ch25V13.parity_first_flip' does not depend on any axioms
'Madhyamaka.Ch25V13.parity_second_flip' does not depend on any axioms
'Madhyamaka.Ch25V13.parity_diagonal_invariant' does not depend on any axioms
'Madhyamaka.Ch25V13.first_diagonal_not_invariant' does not depend on any axioms
'Madhyamaka.Ch25V13.second_diagonal_not_invariant' does not depend on any axioms
'Madhyamaka.Ch25V13.parity_varies' does not depend on any axioms
'Madhyamaka.Ch25V13.parity_not_full_invariant' does not depend on any axioms
'Madhyamaka.Ch25V13.diagonal_not_full' does not depend on any axioms
'Madhyamaka.Ch25V13.flat_constant' does not depend on any axioms
'Madhyamaka.Ch25V13.same_diag_flat_parity' does not depend on any axioms
'Madhyamaka.Ch25V13.flat_parity_distinct' does not depend on any axioms
'Madhyamaka.Ch25V13.flat_no_effect_first' does not depend on any axioms
'Madhyamaka.Ch25V13.flat_no_effect_second' does not depend on any axioms
'Madhyamaka.Ch25V13.parity_effect_first' does not depend on any axioms
'Madhyamaka.Ch25V13.parity_effect_second' does not depend on any axioms
'Madhyamaka.Ch25V13.diagonal_classifier_no_effect' does not depend on any axioms
'Madhyamaka.Ch25V13.full_four_points_identify' depends on axioms: [Quot.sound]
'Madhyamaka.Ch25V13.full_identity_preserves_effect' does not depend on any axioms
'Madhyamaka.Ch25V13.full_identity_preserves_second' does not depend on any axioms
'Madhyamaka.Ch25V13.one_off_diagonal_insufficient' does not depend on any axioms
'Madhyamaka.Ch25V13.model_constant_output' does not depend on any axioms
'Madhyamaka.Ch25V13.model_retains_construction' does not depend on any axioms
'Madhyamaka.Ch25V13.given_not_constructed' does not depend on any axioms
'Madhyamaka.Ch25V13.same_output_diff_provenance' does not depend on any axioms
'Madhyamaka.Ch25V13.output_classifier_provenance_no_go' does not depend on any axioms
'Madhyamaka.Ch25V13.hidden_invariant' does not depend on any axioms
'Madhyamaka.Ch25V13.hidden_effect_second' does not depend on any axioms
'Madhyamaka.Ch25V13.hidden_no_effect_first' does not depend on any axioms
'Madhyamaka.Ch25V13.hidden_varies' does not depend on any axioms
'Madhyamaka.Ch25V13.hidden_not_full_invariant' does not depend on any axioms
'Madhyamaka.Ch25V13.constant_summary_masks_change' does not depend on any axioms
EXIT=0
828b67e44e354a32594cfb2ebc955707b8acf175
ae9488ce3febc6b0c3776e237a045378b572f1aac0a3d47627287a0cec42a80d  Ch25V13.lean
```

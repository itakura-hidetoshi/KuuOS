# 24.34 — Lean CLI 検証 01

2026-12-30 JST、第374回。研究ブランチのみ。
- Lean: 4.30.0-rc2 (commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc, Linux x86_64 Release)
- 配布 archive SHA-256 照合成功: 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86
- 検査対象: [Ch24V34.lean](../lean/Ch24V34.lean)
- ソース commit: dc3ce322b0c3cd99a8428ba4e06ec8c7f4bfd8d2
- Git blob: 5e86b12e39fbd421897fa558632c20fd50c65595
- SHA-256: e4157dca3674e85182226313b0575ebfb72ab790b7273da706a7e208b2cf1dcf
- invocation: Lean CLI Ch24V34.lean
- 59定理初稿は2定理の8個のDecidable合成エラーでexit1。定義の展開を明示し59定理成功。4入力識別No-Go等10定理追加で69定理成功。空文脈、許容対照、評価分離7定理を追加、最終76定理 exit0、公理なし73、Quot.soundのみ1、標準3公理2。sorry/admit/native_decide・新規公理なし。GitHubソース同一性確認済み。
- 指定模型の定理であり自性や無因性・業報の教義の証明ではない。別runner独立認証、main統合、本番変更なし。

## 最終 CLI 出力

```text
"4.30.0-rc2"
'Madhyamaka.Ch24V34.independence_no_dependence' does not depend on any axioms
'Madhyamaka.Ch24V34.no_dependence_independence' does not depend on any axioms
'Madhyamaka.Ch24V34.dependence_iff_not_independence' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V34.independent_fruit_without_C' does not depend on any axioms
'Madhyamaka.Ch24V34.necessary_no_without' does not depend on any axioms
'Madhyamaka.Ch24V34.no_without_necessary' does not depend on any axioms
'Madhyamaka.Ch24V34.necessary_iff_no_without' does not depend on any axioms
'Madhyamaka.Ch24V34.independent_necessary_no_fruit' does not depend on any axioms
'Madhyamaka.Ch24V34.fruit_necessary_depends' does not depend on any axioms
'Madhyamaka.Ch24V34.without_not_necessary' does not depend on any axioms
'Madhyamaka.Ch24V34.positive_dependent' does not depend on any axioms
'Madhyamaka.Ch24V34.negative_dependent' does not depend on any axioms
'Madhyamaka.Ch24V34.dependent_has_contrast' does not depend on any axioms
'Madhyamaka.Ch24V34.monotone_no_negative' does not depend on any axioms
'Madhyamaka.Ch24V34.monotone_dependence_positive' does not depend on any axioms
'Madhyamaka.Ch24V34.necessity_monotone' does not depend on any axioms
'Madhyamaka.Ch24V34.sufficiency_monotone' does not depend on any axioms
'Madhyamaka.Ch24V34.both_independent_constant' does not depend on any axioms
'Madhyamaka.Ch24V34.restriction_inherits_independence' does not depend on any axioms
'Madhyamaka.Ch24V34.scoped_no_contrast' does not depend on any axioms
'Madhyamaka.Ch24V34.scope_shrink' does not depend on any axioms
'Madhyamaka.Ch24V34.scoped_depends_global' does not depend on any axioms
'Madhyamaka.Ch24V34.or_without_C' does not depend on any axioms
'Madhyamaka.Ch24V34.or_dependent_C' does not depend on any axioms
'Madhyamaka.Ch24V34.without_not_independent' does not depend on any axioms
'Madhyamaka.Ch24V34.or_sufficient_C' does not depend on any axioms
'Madhyamaka.Ch24V34.or_not_necessary_C' does not depend on any axioms
'Madhyamaka.Ch24V34.and_necessary_C' does not depend on any axioms
'Madhyamaka.Ch24V34.and_not_sufficient_C' does not depend on any axioms
'Madhyamaka.Ch24V34.and_dependent_C' does not depend on any axioms
'Madhyamaka.Ch24V34.and_positive_only_context' does not depend on any axioms
'Madhyamaka.Ch24V34.xor_both_directions' does not depend on any axioms
'Madhyamaka.Ch24V34.xor_not_monotone' does not depend on any axioms
'Madhyamaka.Ch24V34.independent_C_not_independent_B' does not depend on any axioms
'Madhyamaka.Ch24V34.empty_scope_vacuity' does not depend on any axioms
'Madhyamaka.Ch24V34.one_context_not_global_independence' does not depend on any axioms
'Madhyamaka.Ch24V34.redundant_joint_change' does not depend on any axioms
'Madhyamaka.Ch24V34.redundant_no_single_removal' does not depend on any axioms
'Madhyamaka.Ch24V34.redundant_depends_both' does not depend on any axioms
'Madhyamaka.Ch24V34.or_redundant' does not depend on any axioms
'Madhyamaka.Ch24V34.single_removal_not_global_independence' does not depend on any axioms
'Madhyamaka.Ch24V34.same_no_single_removal_diff_joint' does not depend on any axioms
'Madhyamaka.Ch24V34.same_diagonal_C_B' does not depend on any axioms
'Madhyamaka.Ch24V34.different_dependence_C_B' does not depend on any axioms
'Madhyamaka.Ch24V34.diagonal_no_dependence_decoder' depends on axioms: [Quot.sound]
'Madhyamaka.Ch24V34.off_diagonal_separates' does not depend on any axioms
'Madhyamaka.Ch24V34.single_probes_equal' does not depend on any axioms
'Madhyamaka.Ch24V34.no_joint_decoder' does not depend on any axioms
'Madhyamaka.Ch24V34.grounded_iff_or' does not depend on any axioms
'Madhyamaka.Ch24V34.independent_roots_both' does not depend on any axioms
'Madhyamaka.Ch24V34.remove_first_root' does not depend on any axioms
'Madhyamaka.Ch24V34.remove_second_root' does not depend on any axioms
'Madhyamaka.Ch24V34.remove_both_roots' does not depend on any axioms
'Madhyamaka.Ch24V34.joint_support_iff_and' does not depend on any axioms
'Madhyamaka.Ch24V34.joint_support_first_not_enough' does not depend on any axioms
'Madhyamaka.Ch24V34.joint_support_second_not_enough' does not depend on any axioms
'Madhyamaka.Ch24V34.missing_compatible_both' does not depend on any axioms
'Madhyamaka.Ch24V34.missing_not_negative' does not depend on any axioms
'Madhyamaka.Ch24V34.negative_read_not_missing' does not depend on any axioms
'Madhyamaka.Ch24V34.zero_independent' does not depend on any axioms
'Madhyamaka.Ch24V34.point_dependent' does not depend on any axioms
'Madhyamaka.Ch24V34.point_agrees_away' does not depend on any axioms
'Madhyamaka.Ch24V34.missing_corner_no_identification' does not depend on any axioms
'Madhyamaka.Ch24V34.all_corners_identify' does not depend on any axioms
'Madhyamaka.Ch24V34.identifies_iff_all_corners' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V34.single_withdrawals_allowed_joint_not' does not depend on any axioms
'Madhyamaka.Ch24V34.allowed_probes_not_identify' does not depend on any axioms
'Madhyamaka.Ch24V34.demonstrated_support_not_necessarily_effect' does not depend on any axioms
'Madhyamaka.Ch24V34.no_fruit_does_not_imply_dependency' does not depend on any axioms
'Madhyamaka.Ch24V34.empty_context_vacuous' does not depend on any axioms
'Madhyamaka.Ch24V34.context_dependence_remains' does not depend on any axioms
'Madhyamaka.Ch24V34.every_allowed_pair_agrees_for_or' does not depend on any axioms
'Madhyamaka.Ch24V34.negative_fruit_exists' does not depend on any axioms
'Madhyamaka.Ch24V34.no_fruit_not_negative' does not depend on any axioms
'Madhyamaka.Ch24V34.same_existence_not_same_fruit' does not depend on any axioms
'Madhyamaka.Ch24V34.identical_fruit_different_evaluation' does not depend on any axioms
EXIT=0
5e86b12e39fbd421897fa558632c20fd50c65595
e4157dca3674e85182226313b0575ebfb72ab790b7273da706a7e208b2cf1dcf  Ch24V34.lean
```

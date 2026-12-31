# 第392回 25.12 直接Lean検査

- Lean 4.30.0-rc2, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc, archive SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 確認。
- invocation: lean Ch25V12.lean; exit 0、warning 0、66定理（34公理依存なし、32 propextのみ）。sorry/admit/native_decide/新規公理なし。
- source commit: f58ee1c67ea74813a8275aa32b4144cb03b02a2d
- source blob: f8f67392f63bead31882ed9b99506085065374af
- source SHA-256: 2310b8ca3bd5e4387fe80a8a000ea5ecb4ee6c18e45e80354d2028a9ed798a80
- 実行ソースとGitHub取得ソース完全一致。

## 実出力
```
"4.30.0-rc2"
'Madhyamaka.Ch25V12.positive_requires_ref' does not depend on any axioms
'Madhyamaka.Ch25V12.negative_requires_ref' does not depend on any axioms
'Madhyamaka.Ch25V12.pos_neg_exclusive' does not depend on any axioms
'Madhyamaka.Ch25V12.described_iff_ref' does not depend on any axioms
'Madhyamaka.Ch25V12.absent_not_positive' does not depend on any axioms
'Madhyamaka.Ch25V12.absent_not_negative' does not depend on any axioms
'Madhyamaka.Ch25V12.not_pos_not_neg_missing' does not depend on any axioms
'Madhyamaka.Ch25V12.neg_not_missing' does not depend on any axioms
'Madhyamaka.Ch25V12.pair_described_references' depends on axioms: [propext]
'Madhyamaka.Ch25V12.joint_signed_pair' does not depend on any axioms
'Madhyamaka.Ch25V12.pair_not_joint' depends on axioms: [propext]
'Madhyamaka.Ch25V12.joint_signed_distinct' does not depend on any axioms
'Madhyamaka.Ch25V12.joint_signed_same_impossible' does not depend on any axioms
'Madhyamaka.Ch25V12.pair_without_first_ref' depends on axioms: [propext]
'Madhyamaka.Ch25V12.pair_without_second_ref' depends on axioms: [propext]
'Madhyamaka.Ch25V12.withdraw_preserves_value' does not depend on any axioms
'Madhyamaka.Ch25V12.withdraw_erases_description' does not depend on any axioms
'Madhyamaka.Ch25V12.withdraw_pair_left' depends on axioms: [propext]
'Madhyamaka.Ch25V12.withdraw_pair_right' depends on axioms: [propext]
'Madhyamaka.Ch25V12.latent_value_not_determined_by_missing' does not depend on any axioms
'Madhyamaka.Ch25V12.includes_refl' does not depend on any axioms
'Madhyamaka.Ch25V12.includes_trans' does not depend on any axioms
'Madhyamaka.Ch25V12.zero_included' does not depend on any axioms
'Madhyamaka.Ch25V12.full_includes' does not depend on any axioms
'Madhyamaka.Ch25V12.fixed_closed' does not depend on any axioms
'Madhyamaka.Ch25V12.ground_two_iterations' does not depend on any axioms
'Madhyamaka.Ch25V12.ground_fixed' does not depend on any axioms
'Madhyamaka.Ch25V12.ground_closed' does not depend on any axioms
'Madhyamaka.Ch25V12.ground_least_closed' depends on axioms: [propext]
'Madhyamaka.Ch25V12.ground_least_fixed' depends on axioms: [propext]
'Madhyamaka.Ch25V12.ground_a_iff' depends on axioms: [propext]
'Madhyamaka.Ch25V12.ground_b_iff' depends on axioms: [propext]
'Madhyamaka.Ch25V12.root_a_grounded' depends on axioms: [propext]
'Madhyamaka.Ch25V12.root_b_grounded' depends on axioms: [propext]
'Madhyamaka.Ch25V12.b_to_a_grounded' depends on axioms: [propext]
'Madhyamaka.Ch25V12.a_to_b_grounded' depends on axioms: [propext]
'Madhyamaka.Ch25V12.no_roots_ground_zero' depends on axioms: [propext]
'Madhyamaka.Ch25V12.cyclic_without_roots' does not depend on any axioms
'Madhyamaka.Ch25V12.cycle_fixed_not_grounded' does not depend on any axioms
'Madhyamaka.Ch25V12.extra_fixed_characterization' depends on axioms: [propext]
'Madhyamaka.Ch25V12.extra_fixed_is_cycle' depends on axioms: [propext]
'Madhyamaka.Ch25V12.root_a_unique' depends on axioms: [propext]
'Madhyamaka.Ch25V12.root_b_unique' depends on axioms: [propext]
'Madhyamaka.Ch25V12.not_cycle_unique' depends on axioms: [propext]
'Madhyamaka.Ch25V12.drop_a_value' does not depend on any axioms
'Madhyamaka.Ch25V12.drop_a_other_root' does not depend on any axioms
'Madhyamaka.Ch25V12.drop_a_edges' does not depend on any axioms
'Madhyamaka.Ch25V12.drop_ground_a_iff' depends on axioms: [propext]
'Madhyamaka.Ch25V12.drop_ground_b_iff' depends on axioms: [propext]
'Madhyamaka.Ch25V12.drop_root_preserves_alternate' depends on axioms: [propext]
'Madhyamaka.Ch25V12.drop_root_ungrounds' depends on axioms: [propext]
'Madhyamaka.Ch25V12.drop_monotone' depends on axioms: [propext]
'Madhyamaka.Ch25V12.old_fixed_after_drop' does not depend on any axioms
'Madhyamaka.Ch25V12.no_support_unknown' depends on axioms: [propext]
'Madhyamaka.Ch25V12.supported_missing_unknown' depends on axioms: [propext]
'Madhyamaka.Ch25V12.supported_present_decides' depends on axioms: [propext]
'Madhyamaka.Ch25V12.ungrounded_truth_not_false' does not depend on any axioms
'Madhyamaka.Ch25V12.ungrounded_false_not_known' does not depend on any axioms
'Madhyamaka.Ch25V12.fixed_not_grounded_can_decide' does not depend on any axioms
'Madhyamaka.Ch25V12.both_depend_on_reference' does not depend on any axioms
'Madhyamaka.Ch25V12.both_baseline_equal' does not depend on any axioms
'Madhyamaka.Ch25V12.stable_no_effect' depends on axioms: [propext]
'Madhyamaka.Ch25V12.sensitive_effect' depends on axioms: [propext]
'Madhyamaka.Ch25V12.reference_dependence_not_effect' depends on axioms: [propext]
'Madhyamaka.Ch25V12.baseline_cannot_classify_effect' depends on axioms: [propext]
'Madhyamaka.Ch25V12.same_ground_different_retraction' does not depend on any axioms
EXIT=0
f8f67392f63bead31882ed9b99506085065374af
2310b8ca3bd5e4387fe80a8a000ea5ecb4ee6c18e45e80354d2028a9ed798a80  Ch25V12.lean
```

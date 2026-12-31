# 第396回 中論漢訳25.16（梵25.15） Lean CLI実検査

- 実行：2026-12-31 19:00 JST回。Lean 4.30.0-rc2 x86_64 Linux、公式配布archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 一致、Lean commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。
- invocation: `lean -DwarningAsError=true Ch25V16.lean`。初版58定理成功、追加証明の空証拠排除で展開不足を修正。最終68定理を実行、exit0、警告なし。
- source commit: c3700d554366eaeb7efbff7ccfa805797cfc1875
- source blob: 7ab7a9026a16dfc144286330da4750e49a1778c4
- source SHA256: 8f49b5885e511207fedc8072c7599f1f2e5f2c04087ddaf0bf07350b61e38c11
- ソースcommitから取得した内容は実行ファイルと一致。公理内訳 {"none":32,"propext":35,"propext,Quot.sound":1}。sorryAx/new axiom/native_decideなし。
- 別経路論理批評済み（原典校合・Lean実行ではない）。

```text
"4.30.0-rc2"
'Madhyamaka.Ch25V16.neg_na' does not depend on any axioms
'Madhyamaka.Ch25V16.neg_yes' does not depend on any axioms
'Madhyamaka.Ch25V16.neg_no' does not depend on any axioms
'Madhyamaka.Ch25V16.neg_involutive' does not depend on any axioms
'Madhyamaka.Ch25V16.neg_applicable' depends on axioms: [propext]
'Madhyamaka.Ch25V16.neg_positive' depends on axioms: [propext]
'Madhyamaka.Ch25V16.neg_negative' depends on axioms: [propext]
'Madhyamaka.Ch25V16.negative_not_positive' depends on axioms: [propext]
'Madhyamaka.Ch25V16.complement_on_domain' depends on axioms: [propext]
'Madhyamaka.Ch25V16.na_not_positive' depends on axioms: [propext]
'Madhyamaka.Ch25V16.na_not_negative' depends on axioms: [propext]
'Madhyamaka.Ch25V16.not_positive_not_negative' depends on axioms: [propext]
'Madhyamaka.Ch25V16.neither_applicable' depends on axioms: [propext]
'Madhyamaka.Ch25V16.neither_yes_iff' depends on axioms: [propext]
'Madhyamaka.Ch25V16.neither_no_iff' depends on axioms: [propext]
'Madhyamaka.Ch25V16.neither_na_iff' depends on axioms: [propext]
'Madhyamaka.Ch25V16.neither_comm' depends on axioms: [propext]
'Madhyamaka.Ch25V16.neither_requires_both' depends on axioms: [propext]
'Madhyamaka.Ch25V16.negation_without_positive_witness' does not depend on any axioms
'Madhyamaka.Ch25V16.defined_predicate_no_witness' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V16.any_iff' depends on axioms: [propext]
'Madhyamaka.Ch25V16.domain_iff' depends on axioms: [propext]
'Madhyamaka.Ch25V16.neg_mask_exact' does not depend on any axioms
'Madhyamaka.Ch25V16.neg_mask_sound' depends on axioms: [propext]
'Madhyamaka.Ch25V16.neg_mask_involutive' does not depend on any axioms
'Madhyamaka.Ch25V16.image_sound' depends on axioms: [propext]
'Madhyamaka.Ch25V16.image_complete' depends on axioms: [propext]
'Madhyamaka.Ch25V16.image_exact' depends on axioms: [propext]
'Madhyamaka.Ch25V16.refines_refl' does not depend on any axioms
'Madhyamaka.Ch25V16.refines_trans' does not depend on any axioms
'Madhyamaka.Ch25V16.neg_refines' does not depend on any axioms
'Madhyamaka.Ch25V16.image_refines' depends on axioms: [propext]
'Madhyamaka.Ch25V16.unknown_all' does not depend on any axioms
'Madhyamaka.Ch25V16.unseen_not_na' depends on axioms: [propext]
'Madhyamaka.Ch25V16.unseen_both' does not depend on any axioms
'Madhyamaka.Ch25V16.unknown_not_unseen' depends on axioms: [propext]
'Madhyamaka.Ch25V16.unseen_refines_unknown' does not depend on any axioms
'Madhyamaka.Ch25V16.off_not_unknown_value' depends on axioms: [propext]
'Madhyamaka.Ch25V16.known_no_neg_yes' does not depend on any axioms
'Madhyamaka.Ch25V16.unseen_neg_unseen' does not depend on any axioms
'Madhyamaka.Ch25V16.unknown_neg_unknown' does not depend on any axioms
'Madhyamaka.Ch25V16.off_neg_off' does not depend on any axioms
'Madhyamaka.Ch25V16.known_no_neither_no' does not depend on any axioms
'Madhyamaka.Ch25V16.known_yes_unseen' does not depend on any axioms
'Madhyamaka.Ch25V16.known_yes_unknown' does not depend on any axioms
'Madhyamaka.Ch25V16.known_no_unknown' does not depend on any axioms
'Madhyamaka.Ch25V16.off_unknown' does not depend on any axioms
'Madhyamaka.Ch25V16.off_empty' does not depend on any axioms
'Madhyamaka.Ch25V16.known_yes_unknown_ambiguous' depends on axioms: [propext]
'Madhyamaka.Ch25V16.unknown_domain_prevents_negative' depends on axioms: [propext]
'Madhyamaka.Ch25V16.correlated_marginals' does not depend on any axioms
'Madhyamaka.Ch25V16.correlated_neither' depends on axioms: [propext]
'Madhyamaka.Ch25V16.marginal_alias_yes' does not depend on any axioms
'Madhyamaka.Ch25V16.correlated_yes_unrealizable' depends on axioms: [propext]
'Madhyamaka.Ch25V16.threshold_fixed_value_change' does not depend on any axioms
'Madhyamaka.Ch25V16.threshold_neg_changes' does not depend on any axioms
'Madhyamaka.Ch25V16.no_measurement_only_neg_classifier' does not depend on any axioms
'Madhyamaka.Ch25V16.unique_known_no' depends on axioms: [propext]
'Madhyamaka.Ch25V16.unique_empty_impossible' depends on axioms: [propext]
'Madhyamaka.Ch25V16.unseen_no_unique' does not depend on any axioms
'Madhyamaka.Ch25V16.admitted_no_certified' depends on axioms: [propext]
'Madhyamaka.Ch25V16.rejected_no_not_certified' does not depend on any axioms
'Madhyamaka.Ch25V16.unobserved_no_not_certified' does not depend on any axioms
'Madhyamaka.Ch25V16.same_declared_result_not_same_certification' depends on axioms: [propext]
'Madhyamaka.Ch25V16.certified_correct' does not depend on any axioms
'Madhyamaka.Ch25V16.joint_image_subset' depends on axioms: [propext]
'Madhyamaka.Ch25V16.joint_image_complete_if_product' depends on axioms: [propext]
'Madhyamaka.Ch25V16.joint_image_not_always_product' depends on axioms: [propext]
EXIT=0
7ab7a9026a16dfc144286330da4750e49a1778c4
8f49b5885e511207fedc8072c7599f1f2e5f2c04087ddaf0bf07350b61e38c11  Ch25V16.lean
```

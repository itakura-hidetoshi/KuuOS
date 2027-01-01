# 27.5 Lean CLI 実行証拠（第418回）

- Lean 4.30.0-rc2 release commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。公式配布アーカイブ SHA-256 照合OK。
- `lean -DwarningAsError=true Ch27V05.lean`
- source commit `7f93dbf247c4e6fe0c8ff297a096cb2d9035c95a`、blob `53a3bf42ed9e1f6448c62e7edb1497e69e55ccbd`、SHA-256 `7b19f3e1905375307c74dc4b63702d22598c53122d7f1fe674a85a77d040a456`。固定commit読み戻し同一。
- 初回は未使用変数によるwarningAsError、修正・反例追加後の最終実行でexit0。
- 45 theorem、公理集計 {"none":25,"Classical.choice":9,"Quot.sound":1,"propext+Classical.choice+Quot.sound":1,"propext+Classical.choice":2,"Classical.choice+Quot.sound":1,"propext":5,"propext+Quot.sound":1}。標準公理のみ。
```text
"4.30.0-rc2"
'Madhyamaka.Ch27V05.refines_refl' does not depend on any axioms
'Madhyamaka.Ch27V05.refines_trans' does not depend on any axioms
'Madhyamaka.Ch27V05.samefibers_iff_refines' does not depend on any axioms
'Madhyamaka.Ch27V05.factor_sound' does not depend on any axioms
'Madhyamaka.Ch27V05.factor_complete' depends on axioms: [Classical.choice]
'Madhyamaka.Ch27V05.factor_iff' depends on axioms: [Classical.choice]
'Madhyamaka.Ch27V05.image_surjective' does not depend on any axioms
'Madhyamaka.Ch27V05.factor_unique' depends on axioms: [Quot.sound]
'Madhyamaka.Ch27V05.total_factor_implies_factor' does not depend on any axioms
'Madhyamaka.Ch27V05.total_factor_of_inhabited' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V05.total_factor_of_surjective' depends on axioms: [Classical.choice]
'Madhyamaka.Ch27V05.mutual_factor_iff' depends on axioms: [propext, Classical.choice]
'Madhyamaka.Ch27V05.imageMap_at' depends on axioms: [Classical.choice]
'Madhyamaka.Ch27V05.imageMap_unique' depends on axioms: [Classical.choice, Quot.sound]
'Madhyamaka.Ch27V05.imageMap_roundtrip' depends on axioms: [Classical.choice]
'Madhyamaka.Ch27V05.equivalent_images_iff' depends on axioms: [Classical.choice]
'Madhyamaka.Ch27V05.joint_redundant' depends on axioms: [propext]
'Madhyamaka.Ch27V05.join_injective_iff' depends on axioms: [propext]
'Madhyamaka.Ch27V05.duplicate_does_not_restore' depends on axioms: [propext]
'Madhyamaka.Ch27V05.reconstruct_requires_injective' does not depend on any axioms
'Madhyamaka.Ch27V05.subset_eq_iff_reverse' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V05.role_iff_witness' does not depend on any axioms
'Madhyamaka.Ch27V05.role_requires_support' does not depend on any axioms
'Madhyamaka.Ch27V05.no_role_without_support' does not depend on any axioms
'Madhyamaka.Ch27V05.no_role_without_satisfaction' does not depend on any axioms
'Madhyamaka.Ch27V05.support_not_sufficient' does not depend on any axioms
'Madhyamaka.Ch27V05.multiple_roles_same_support' does not depend on any axioms
'Madhyamaka.Ch27V05.exhaustive_needed' does not depend on any axioms
'Madhyamaka.Ch27V05.not_independent_not_dichotomy' does not depend on any axioms
'Madhyamaka.Ch27V05.not_independent_not_role' does not depend on any axioms
'Madhyamaka.Ch27V05.not_independent_with_role' does not depend on any axioms
'Madhyamaka.Ch27V05.empty_factor_no_total' depends on axioms: [Classical.choice]
'Madhyamaka.Ch27V05.one_way_factor' depends on axioms: [Classical.choice]
'Madhyamaka.Ch27V05.reverse_factor_fails' does not depend on any axioms
'Madhyamaka.Ch27V05.examples_same_fibers' depends on axioms: [propext]
'Madhyamaka.Ch27V05.example_equivalent_images' depends on axioms: [propext, Classical.choice]
'Madhyamaka.Ch27V05.shared_blind_spot' does not depend on any axioms
'Madhyamaka.Ch27V05.joint_new_window_recovers' does not depend on any axioms
'Madhyamaka.Ch27V05.hidden_cannot_be_recovered' does not depend on any axioms
'Madhyamaka.Ch27V05.equivalent_reencoding_not_restore' depends on axioms: [propext]
'Madhyamaka.Ch27V05.proper_subset' does not depend on any axioms
'Madhyamaka.Ch27V05.same_image_not_full_type_equivalence' depends on axioms: [Classical.choice]
'Madhyamaka.Ch27V05.factors_nonunique_on_unrealized' does not depend on any axioms
'Madhyamaka.Ch27V05.role_survives_support_shrink' does not depend on any axioms
'Madhyamaka.Ch27V05.role_extension_preserves_witness' does not depend on any axioms
EXIT=0
53a3bf42ed9e1f6448c62e7edb1497e69e55ccbd
7b19f3e1905375307c74dc4b63702d22598c53122d7f1fe674a85a77d040a456  Ch27V05.lean

```

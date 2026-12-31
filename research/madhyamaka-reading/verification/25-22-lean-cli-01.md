# 25.22 — Lean CLI 検査（第402回）

- 2027-01-01 01:00 JST 定期回。[検査ソース](https://github.com/itakura-hidetoshi/KuuOS/blob/a83466137d1ccf82e43d33c406febc1f406efb8e/research/madhyamaka-reading/lean/Ch25V22.lean)
- source commit `a83466137d1ccf82e43d33c406febc1f406efb8e`, blob `c2e521b82b6d72848bc83fe74ea07a1893b6b92b`, SHA-256 `2b463310c47eb03d208b942c1c2d82bbbb249b1db3a674feb31846318a1d3405`。固定commitの読戻し内容完全一致。
- Lean 4.30.0-rc2 commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。公式アーカイブSHA-256照合成功、import Lean。 `lean -DwarningAsError=true Ch25V22.lean`、exit 0。
- 64 theorem: 40公理なし、2 propext、18 propext+Quot.sound、4標準3公理。禁止公理なし。初回証人の構文、Decidable推論を修正。独立講評に応じ自然数有界非空の最大元、上に共終な埋込み、有界性を反映しない例を追加、linter指摘を修正。最終64定理警告エラーなし。
```text
"4.30.0-rc2"
'Madhyamaka.Ch25V22.greatest_bounded' does not depend on any axioms
'Madhyamaka.Ch25V22.greatest_maximal' does not depend on any axioms
'Madhyamaka.Ch25V22.greatest_unique' does not depend on any axioms
'Madhyamaka.Ch25V22.upper_mono' does not depend on any axioms
'Madhyamaka.Ch25V22.bounded_mono' does not depend on any axioms
'Madhyamaka.Ch25V22.maximal_is_greatest_if_total' does not depend on any axioms
'Madhyamaka.Ch25V22.upper_extends' does not depend on any axioms
'Madhyamaka.Ch25V22.empty_bounded' does not depend on any axioms
'Madhyamaka.Ch25V22.empty_no_greatest' does not depend on any axioms
'Madhyamaka.Ch25V22.empty_finite' does not depend on any axioms
'Madhyamaka.Ch25V22.no_bound_if_no_objects' does not depend on any axioms
'Madhyamaka.Ch25V22.singleton_greatest' does not depend on any axioms
'Madhyamaka.Ch25V22.nat_no_bound' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V22.nat_no_greatest' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V22.nat_infinite' does not depend on any axioms
'Madhyamaka.Ch25V22.reverse_nat_greatest' does not depend on any axioms
'Madhyamaka.Ch25V22.same_carrier_different_bound' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V22.identity_bijection_not_order_preserving' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V22.top_refl' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V22.top_trans' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V22.top_anti' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V22.top_greatest' does not depend on any axioms
'Madhyamaka.Ch25V22.nat_part_bounded' does not depend on any axioms
'Madhyamaka.Ch25V22.nat_part_no_greatest' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V22.nat_part_infinite' does not depend on any axioms
'Madhyamaka.Ch25V22.top_full_infinite' does not depend on any axioms
'Madhyamaka.Ch25V22.infinite_bounded_no_greatest' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V22.infinite_with_greatest' does not depend on any axioms
'Madhyamaka.Ch25V22.eq_order_refl' does not depend on any axioms
'Madhyamaka.Ch25V22.eq_order_trans' does not depend on any axioms
'Madhyamaka.Ch25V22.eq_order_anti' does not depend on any axioms
'Madhyamaka.Ch25V22.bool_finite' depends on axioms: [propext]
'Madhyamaka.Ch25V22.eq_order_all_maximal' does not depend on any axioms
'Madhyamaka.Ch25V22.eq_order_unbounded' does not depend on any axioms
'Madhyamaka.Ch25V22.finite_not_bounded' depends on axioms: [propext]
'Madhyamaka.Ch25V22.maximal_not_greatest' does not depend on any axioms
'Madhyamaka.Ch25V22.map_upper' does not depend on any axioms
'Madhyamaka.Ch25V22.reflect_upper' does not depend on any axioms
'Madhyamaka.Ch25V22.map_bounded' does not depend on any axioms
'Madhyamaka.Ch25V22.reflect_bounded_surj' does not depend on any axioms
'Madhyamaka.Ch25V22.bounded_iff_order_equiv' does not depend on any axioms
'Madhyamaka.Ch25V22.map_greatest' does not depend on any axioms
'Madhyamaka.Ch25V22.greatest_iff_order_reflection' does not depend on any axioms
'Madhyamaka.Ch25V22.some_preserves_nat' does not depend on any axioms
'Madhyamaka.Ch25V22.some_reflects_nat' does not depend on any axioms
'Madhyamaka.Ch25V22.image_some_full' does not depend on any axioms
'Madhyamaka.Ch25V22.embedding_not_reflecting_boundedness' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V22.not_applicable_neither' does not depend on any axioms
'Madhyamaka.Ch25V22.applicable_not_conflict' does not depend on any axioms
'Madhyamaka.Ch25V22.applicable_exhaustive' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V22.nat_bounded_nonempty_greatest_aux' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V22.nat_bounded_nonempty_greatest' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V22.finite_list_nat_bound' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V22.finite_nat_bounded' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V22.finite_nat_nonempty_greatest' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V22.no_uniform_carrier_only_classifier' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V22.reflect_bounded_cofinal' does not depend on any axioms
'Madhyamaka.Ch25V22.some_not_cofinal' does not depend on any axioms
'Madhyamaka.Ch25V22.bounded_iff_cofinal_embedding' does not depend on any axioms
'Madhyamaka.Ch25V22.double_cofinal' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V22.double_not_surjective' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V22.double_preserves' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V22.double_reflects' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V22.double_reflects_bounds' depends on axioms: [propext, Quot.sound]
EXIT=0
c2e521b82b6d72848bc83fe74ea07a1893b6b92b
2b463310c47eb03d208b942c1c2d82bbbb249b1db3a674feb31846318a1d3405  Ch25V22.lean
```

独立JS有限総当たり：ラベル付き4点部分順序219個、全部分集合との3504組。上界あり2513、最大あり2128、非空有界最大なし166、非有界991、極大元があるがその元は最大でない集合1157。共終部分集合1121件、各部分集合に対する上界存在の移送反映の差0。有限例であって一般定理・無限集合・仏教教義の証明の代替ではない。

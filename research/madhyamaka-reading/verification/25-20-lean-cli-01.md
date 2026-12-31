# 25.20 — Lean CLI 検査（第400回）

- 実行日: 2026-12-31 23時 JST の定期回
- [検査ソース](https://github.com/itakura-hidetoshi/KuuOS/blob/9a67b9bf08a4fa6f570e5c7ff631ca062ce79ee3/research/madhyamaka-reading/lean/Ch25V20.lean)
- source commit `9a67b9bf08a4fa6f570e5c7ff631ca062ce79ee3`, blob `5232a8f45a15d254a2e9e5e44c131be45883e29c`, SHA-256 `6ed060f4ed7b548d625f499b598eb4055473265f032f75eabc2b83ae1bf73e48`。固定commitから読戻し完全一致。
- Lean 4.30.0-rc2, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。公式アーカイブSHA-256照合成功。コア import Lean。実行 `lean -DwarningAsError=true Ch25V20.lean`、exit 0。
- 44定理（41公理依存なし、1 propext、2 propext/Quot.sound）、禁止公理なし。初回境界射影型推論エラーを型注釈で修正。独立講評に基づき型値証拠経路と三者共同反例を追加し、有限述語Decidable合成失敗を定義展開で修復。最終全件成功。
```text
"4.30.0-rc2"
'Madhyamaka.Ch25V20.global_implies_local' does not depend on any axioms
'Madhyamaka.Ch25V20.common_witness' does not depend on any axioms
'Madhyamaka.Ch25V20.common_witness_iff' does not depend on any axioms
'Madhyamaka.Ch25V20.no_fill_iff' does not depend on any axioms
'Madhyamaka.Ch25V20.fill_mono' does not depend on any axioms
'Madhyamaka.Ch25V20.comp_mono' does not depend on any axioms
'Madhyamaka.Ch25V20.comp_assoc' does not depend on any axioms
'Madhyamaka.Ch25V20.unique_iff_exists_atMostOne' does not depend on any axioms
'Madhyamaka.Ch25V20.two_witnesses_not_unique' does not depend on any axioms
'Madhyamaka.Ch25V20.empty_atMostOne' does not depend on any axioms
'Madhyamaka.Ch25V20.empty_not_unique' does not depend on any axioms
'Madhyamaka.Ch25V20.unique_refines_if_nonempty' does not depend on any axioms
'Madhyamaka.Ch25V20.unique_implies_all_same' does not depend on any axioms
'Madhyamaka.Ch25V20.restriction_subset' does not depend on any axioms
'Madhyamaka.Ch25V20.restriction_incompatible' does not depend on any axioms
'Madhyamaka.Ch25V20.restriction_atMostOne' does not depend on any axioms
'Madhyamaka.Ch25V20.restriction_unique' does not depend on any axioms
'Madhyamaka.Ch25V20.separation_iff_all_fibers' does not depend on any axioms
'Madhyamaka.Ch25V20.refinement_pair' does not depend on any axioms
'Madhyamaka.Ch25V20.local_but_no_fill' does not depend on any axioms
'Madhyamaka.Ch25V20.compatible_unique' does not depend on any axioms
'Madhyamaka.Ch25V20.same_boundary_two_fillings' does not depend on any axioms
'Madhyamaka.Ch25V20.same_boundary_not_unique' does not depend on any axioms
'Madhyamaka.Ch25V20.probe_false_unique' does not depend on any axioms
'Madhyamaka.Ch25V20.probe_true_unique' does not depend on any axioms
'Madhyamaka.Ch25V20.inconsistent_probe' does not depend on any axioms
'Madhyamaka.Ch25V20.boundary_same_middle_diff' does not depend on any axioms
'Madhyamaka.Ch25V20.boundary_middle_complete' does not depend on any axioms
'Madhyamaka.Ch25V20.boundary_not_injective' does not depend on any axioms
'Madhyamaka.Ch25V20.joined_implies_local' does not depend on any axioms
'Madhyamaka.Ch25V20.join_iff_overlap' does not depend on any axioms
'Madhyamaka.Ch25V20.join_weak_probe_not_actual' does not depend on any axioms
'Madhyamaka.Ch25V20.join_refinement' does not depend on any axioms
'Madhyamaka.Ch25V20.join_refinement_reflects' does not depend on any axioms
'Madhyamaka.Ch25V20.witness_unique_unit' does not depend on any axioms
'Madhyamaka.Ch25V20.evidence_middle_equal' does not depend on any axioms
'Madhyamaka.Ch25V20.evidence_paths_distinct' does not depend on any axioms
'Madhyamaka.Ch25V20.projection_loses_evidence' does not depend on any axioms
'Madhyamaka.Ch25V20.reconstruct_if_each_proof_unique' does not depend on any axioms
'Madhyamaka.Ch25V20.evidence_implies_prop_composite' does not depend on any axioms
'Madhyamaka.Ch25V20.prop_composite_iff_nonempty_path' does not depend on any axioms
'Madhyamaka.Ch25V20.pairwise_nonempty' depends on axioms: [propext]
'Madhyamaka.Ch25V20.no_triple_fill' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V20.actual_pairwise_not_global' depends on axioms: [propext, Quot.sound]
EXIT=0
5232a8f45a15d254a2e9e5e44c131be45883e29c
6ed060f4ed7b548d625f499b598eb4055473265f032f75eabc2b83ae1bf73e48  Ch25V20.lean
```

独立有限JS：4要素上の全部分集合16、順序対256。交差空81・一意108・複数67。両非空225、うち交差空50。順序三つ組4096、全二者交差非空1827、三者交差非空1695、二者整合だが三者空132。数学的定理の代替ではない。

# 25.19 — Lean CLI 独立検査（第399回）

- 実行日時: 2026-12-31 22時台 JST
- [検査したソース](https://github.com/itakura-hidetoshi/KuuOS/blob/256bc879c096839153f49add5826b5233fa71555/research/madhyamaka-reading/lean/Ch25V19.lean)
- source commit: `256bc879c096839153f49add5826b5233fa71555`, Git blob: `7f54046dee1320e1ecba68dd41bde493ad5f460d`, SHA-256: `8ae6843c124f644f70944a4030975c8c157c4a6afdf44332bd63e77a9ae557c6`。固定commitからの内容読戻し一致。
- Lean 4.30.0-rc2, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。公式配布アーカイブSHA-256照合成功。コア `import Lean`。 `lean -DwarningAsError=true Ch25V19.lean`、終了0。
- 42 theorem、35公理依存なし、4 propext、1 Classical.choice、1 Quot.sound、1標準3公理。禁止公理なし。初回はコアにない Function.Bijective と未使用変数で失敗、単射・全射の明示と束縛名修正後に再実行。独立講評に応じて明示証人・非単射でも可逆な例・二値全射での反例を追加し、最終全件検査成功。
- 出力：

```text
"4.30.0-rc2"
'Madhyamaka.Ch25V19.covers_iff_image' does not depend on any axioms
'Madhyamaka.Ch25V19.sameImage_iff_mutual' depends on axioms: [propext]
'Madhyamaka.Ch25V19.sameImage_refl' does not depend on any axioms
'Madhyamaka.Ch25V19.sameImage_symm' does not depend on any axioms
'Madhyamaka.Ch25V19.sameImage_trans' does not depend on any axioms
'Madhyamaka.Ch25V19.covers_trans' does not depend on any axioms
'Madhyamaka.Ch25V19.map_implies_covers' does not depend on any axioms
'Madhyamaka.Ch25V19.choose_preserves' depends on axioms: [Classical.choice]
'Madhyamaka.Ch25V19.maps_unique' depends on axioms: [Quot.sound]
'Madhyamaka.Ch25V19.map_injective' does not depend on any axioms
'Madhyamaka.Ch25V19.map_surjective' does not depend on any axioms
'Madhyamaka.Ch25V19.map_composite' does not depend on any axioms
'Madhyamaka.Ch25V19.inverse_left' does not depend on any axioms
'Madhyamaka.Ch25V19.inverse_right' does not depend on any axioms
'Madhyamaka.Ch25V19.unique_bijective_map' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V19.bijective_preserves_image' depends on axioms: [propext]
'Madhyamaka.Ch25V19.unequal_fiber_same_image' does not depend on any axioms
'Madhyamaka.Ch25V19.no_injective_BA' does not depend on any axioms
'Madhyamaka.Ch25V19.no_surjective_AB' does not depend on any axioms
'Madhyamaka.Ch25V19.preserving_maps_both_directions' does not depend on any axioms
'Madhyamaka.Ch25V19.collapse_not_inverse' does not depend on any axioms
'Madhyamaka.Ch25V19.tag_refl' does not depend on any axioms
'Madhyamaka.Ch25V19.tag_symm' does not depend on any axioms
'Madhyamaka.Ch25V19.tag_trans' does not depend on any axioms
'Madhyamaka.Ch25V19.tags_related' does not depend on any axioms
'Madhyamaka.Ch25V19.tags_distinct' does not depend on any axioms
'Madhyamaka.Ch25V19.two_steps' does not depend on any axioms
'Madhyamaka.Ch25V19.same_before' does not depend on any axioms
'Madhyamaka.Ch25V19.different_after' does not depend on any axioms
'Madhyamaka.Ch25V19.identity_map_not_intertwining' does not depend on any axioms
'Madhyamaka.Ch25V19.intertwining_preserves_comparison' does not depend on any axioms
'Madhyamaka.Ch25V19.same_image_different_eligibility' does not depend on any axioms
'Madhyamaka.Ch25V19.refined_same_implies_coarse' depends on axioms: [propext]
'Madhyamaka.Ch25V19.refined_distinguishes' does not depend on any axioms
'Madhyamaka.Ch25V19.witness_map_preserves' does not depend on any axioms
'Madhyamaka.Ch25V19.witness_inverse' does not depend on any axioms
'Madhyamaka.Ch25V19.same_image_injective_unnecessary' does not depend on any axioms
'Madhyamaka.Ch25V19.two_values_same_image' does not depend on any axioms
'Madhyamaka.Ch25V19.large_fiber_distinct' does not depend on any axioms
'Madhyamaka.Ch25V19.no_injective_preserving_large' does not depend on any axioms
'Madhyamaka.Ch25V19.no_surjective_preserving_small' does not depend on any axioms
'Madhyamaka.Ch25V19.same_image_transfers_observable_predicate' depends on axioms: [propext]
EXIT=0
7f54046dee1320e1ecba68dd41bde493ad5f460d
8ae6843c124f644f70944a4030975c8c157c4a6afdf44332bd63e77a9ae557c6  Ch25V19.lean
```

別途有限総当たり（JS、Lean証明とは独立）：状態数0〜4、二値観測の写像を全列挙（31×31=961組）。像一致517、相互被覆517、差0。像一致のうち繊維濃度一致99、両写像単射7。像一致のみでは観測保存全単射を保証しない。有限数は一般定理の証明の代替ではない。

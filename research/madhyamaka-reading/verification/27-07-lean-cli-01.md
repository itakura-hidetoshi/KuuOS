# 27.7 実 Lean CLI 検査 01

- 日時: 2027-01-01 19時台 JST
- Lean: 4.30.0-rc2 (3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc), 公式アーカイブ SHA-256 照合成功。
- コマンド: `lean -DwarningAsError=true Ch27V07.lean`
- 対象: [source](https://github.com/itakura-hidetoshi/KuuOS/blob/718f6d11088c79454ce1232b3d22d913ac830e47/research/madhyamaka-reading/lean/Ch27V07.lean) / commit 718f6d11088c79454ce1232b3d22d913ac830e47 / blob 92bc94beebf1ce8a1797245a6d4a1e2b19d15799 / SHA-256 a8bec9511d28ac82925e9d23f6db071d187a476ecf000665ed16f040fead4558
- 終了コード 0、40定理。39公理なし、1標準3公理、追加公理なし。sorry/admit/native_decide なし。
- 対象ソース読戻し一致。Mathlib 全体や実空OSのビルド、独立CI、実装認証ではない。

```text
"4.30.0-rc2"
'Madhyamaka.Ch27V07.exists_pull_forward' does not depend on any axioms
'Madhyamaka.Ch27V07.exists_pull_backward' does not depend on any axioms
'Madhyamaka.Ch27V07.exists_pull_iff' does not depend on any axioms
'Madhyamaka.Ch27V07.forall_pull_backward' does not depend on any axioms
'Madhyamaka.Ch27V07.forall_pull_forward' does not depend on any axioms
'Madhyamaka.Ch27V07.forall_pull_iff' does not depend on any axioms
'Madhyamaka.Ch27V07.no_witness_pull_iff' does not depend on any axioms
'Madhyamaka.Ch27V07.coverage_from_exists' does not depend on any axioms
'Madhyamaka.Ch27V07.coverage_from_forall' does not depend on any axioms
'Madhyamaka.Ch27V07.visible_fibers' does not depend on any axioms
'Madhyamaka.Ch27V07.fibers_visible' does not depend on any axioms
'Madhyamaka.Ch27V07.visible_iff_fibers' does not depend on any axioms
'Madhyamaka.Ch27V07.visible_unique_on_image' does not depend on any axioms
'Madhyamaka.Ch27V07.visible_unique_covered' does not depend on any axioms
'Madhyamaka.Ch27V07.restricted_mono' does not depend on any axioms
'Madhyamaka.Ch27V07.restricted_exists_iff' does not depend on any axioms
'Madhyamaka.Ch27V07.restricted_forall_iff' does not depend on any axioms
'Madhyamaka.Ch27V07.restricted_intersection_oneway' does not depend on any axioms
'Madhyamaka.Ch27V07.restricted_intersection_common_of_inj' does not depend on any axioms
'Madhyamaka.Ch27V07.complete_negative' does not depend on any axioms
'Madhyamaka.Ch27V07.sound_positive' does not depend on any axioms
'Madhyamaka.Ch27V07.negative_implies_complete_classical' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V07.detection_equivalent' does not depend on any axioms
'Madhyamaka.Ch27V07.scoped_negative' does not depend on any axioms
'Madhyamaka.Ch27V07.family_negative' does not depend on any axioms
'Madhyamaka.Ch27V07.partial_family_negative' does not depend on any axioms
'Madhyamaka.Ch27V07.unit_covers' does not depend on any axioms
'Madhyamaka.Ch27V07.bool_covers' does not depend on any axioms
'Madhyamaka.Ch27V07.same_observable_exists' does not depend on any axioms
'Madhyamaka.Ch27V07.same_observable_forall' does not depend on any axioms
'Madhyamaka.Ch27V07.hidden_exists' does not depend on any axioms
'Madhyamaka.Ch27V07.absent_not_exists' does not depend on any axioms
'Madhyamaka.Ch27V07.hidden_not_visible' does not depend on any axioms
'Madhyamaka.Ch27V07.no_uniform_existence_classifier' does not depend on any axioms
'Madhyamaka.Ch27V07.no_left_inverse_p1' does not depend on any axioms
'Madhyamaka.Ch27V07.separate_lifts_not_common' does not depend on any axioms
'Madhyamaka.Ch27V07.restricted_coverage_failure' does not depend on any axioms
'Madhyamaka.Ch27V07.incomplete_sound_negative' does not depend on any axioms
'Madhyamaka.Ch27V07.complete_unsound' does not depend on any axioms
'Madhyamaka.Ch27V07.untested_positive' does not depend on any axioms
EXIT=0
92bc94beebf1ce8a1797245a6d4a1e2b19d15799
a8bec9511d28ac82925e9d23f6db071d187a476ecf000665ed16f040fead4558  Ch27V07.lean
```

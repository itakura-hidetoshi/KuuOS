# 25.23 Lean CLI 01（第403回）

- 状態: passed_lean_cli
- Lean 4.30.0-rc2, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc
- 公式配布 tar.zst SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功。
- 実行: `lean -DwarningAsError=true Ch25V23.lean` (import Lean)
- 初回は定義を展開しない decide と定数関数の簡約不足で失敗。展開・明示的な型と式・実際に別の直積時系列を導入し再実行。
- 最終終了コード 0、51定理、40公理なし、4 propext、4 propext/Quot.sound、3標準三公理。禁止公理なし。GitHub固定コミット読戻し一致。
- source commit e8538016bac85e71196593ec223c99565f9782b6, blob 205dd30b9da1810d03e0547392f5ae2c89e54ece, SHA256 84efec7987e190b8c10c84295054bd51526fddddac330813dfb91a95778d3408
- 証明対象は合成模型のみ。本番運用、mathlib全体、独立CIを検査したものではない。

実出力:
```text
"4.30.0-rc2"
'Madhyamaka.Ch25V23.pair_iff' does not depend on any axioms
'Madhyamaka.Ch25V23.id_not_attr' does not depend on any axioms
'Madhyamaka.Ch25V23.attr_not_id' does not depend on any axioms
'Madhyamaka.Ch25V23.neither_pair' does not depend on any axioms
'Madhyamaka.Ch25V23.both_pair' does not depend on any axioms
'Madhyamaka.Ch25V23.attr_functional' does not depend on any axioms
'Madhyamaka.Ch25V23.same_id_refl' does not depend on any axioms
'Madhyamaka.Ch25V23.same_id_symm' does not depend on any axioms
'Madhyamaka.Ch25V23.same_id_trans' does not depend on any axioms
'Madhyamaka.Ch25V23.injective_reidentify' does not depend on any axioms
'Madhyamaka.Ch25V23.collision' does not depend on any axioms
'Madhyamaka.Ch25V23.collision_not_injective' does not depend on any axioms
'Madhyamaka.Ch25V23.injective_comp' does not depend on any axioms
'Madhyamaka.Ch25V23.obs_refl' does not depend on any axioms
'Madhyamaka.Ch25V23.obs_symm' does not depend on any axioms
'Madhyamaka.Ch25V23.obs_trans' does not depend on any axioms
'Madhyamaka.Ch25V23.obs_reflect_iff' does not depend on any axioms
'Madhyamaka.Ch25V23.obs_nonidentity' does not depend on any axioms
'Madhyamaka.Ch25V23.near_refl' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V23.near_symm' does not depend on any axioms
'Madhyamaka.Ch25V23.near_not_transitive' does not depend on any axioms
'Madhyamaka.Ch25V23.constant_window' does not depend on any axioms
'Madhyamaka.Ch25V23.later_window' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V23.later_not_constant' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V23.finite_window_no_go' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V23.all_windows_constant' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V23.stable_id_changing_attr' does not depend on any axioms
'Madhyamaka.Ch25V23.stable_attr_changing_id' does not depend on any axioms
'Madhyamaka.Ch25V23.rotated_each_injective' depends on axioms: [propext]
'Madhyamaka.Ch25V23.label_same_different_object' does not depend on any axioms
'Madhyamaka.Ch25V23.label_change_same_object' does not depend on any axioms
'Madhyamaka.Ch25V23.stable_injective_reidentify' does not depend on any axioms
'Madhyamaka.Ch25V23.equal_local_time_not_equal_physical' does not depend on any axioms
'Madhyamaka.Ch25V23.same_phys_not_same_local' does not depend on any axioms
'Madhyamaka.Ch25V23.aligned_clock_reflect' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V23.identity_inj_bool' does not depend on any axioms
'Madhyamaka.Ch25V23.not_inj_bool' depends on axioms: [propext]
'Madhyamaka.Ch25V23.identity_surj_bool' does not depend on any axioms
'Madhyamaka.Ch25V23.not_surj_bool' does not depend on any axioms
'Madhyamaka.Ch25V23.local_bij_not_coherent' depends on axioms: [propext]
'Madhyamaka.Ch25V23.coherent_reidentify' does not depend on any axioms
'Madhyamaka.Ch25V23.partial_reidentify' does not depend on any axioms
'Madhyamaka.Ch25V23.partial_vacuous' does not depend on any axioms
'Madhyamaka.Ch25V23.partial_not_global' depends on axioms: [propext]
'Madhyamaka.Ch25V23.refinement_preserves' does not depend on any axioms
'Madhyamaka.Ch25V23.refinement_retains_injectivity' does not depend on any axioms
'Madhyamaka.Ch25V23.refinement_can_split' does not depend on any axioms
'Madhyamaka.Ch25V23.equal_coarsening_not_equal_refined' does not depend on any axioms
'Madhyamaka.Ch25V23.ineligible_neither' does not depend on any axioms
'Madhyamaka.Ch25V23.cojudgment_not_both' does not depend on any axioms
'Madhyamaka.Ch25V23.eligible_exhaustive' depends on axioms: [propext, Classical.choice, Quot.sound]
EXIT=0
205dd30b9da1810d03e0547392f5ae2c89e54ece
84efec7987e190b8c10c84295054bd51526fddddac330813dfb91a95778d3408  Ch25V23.lean
```

# 第398回 中論25.18 Lean CLI実検査

- 2026-12-31 21:00 JST回。Lean 4.30.0-rc2 x86_64 Linux、公式archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 一致、Lean commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。
- 初版55定理の一件でreflexivity明示が必要と判明し修正。観測生成・文脈・有限座標の追加12定理。最終 `lean -DwarningAsError=true Ch25V18.lean` exit0、無警告、67定理。
- source commit: c7074502b383b5e8b2a3ec219d4d9620d020297c
- source blob: c1e460e361a3c3a11151d20cb58e09e3c1109828
- source SHA256: e4ef1930b3e984a0dd14d0856b01f2bd2a4999bc4195f005f70f4a8312b658ed
- 実行ファイルと取得したソースcommit同一。公理内訳 {"none":46,"Quot.sound":9,"propext":8,"propext,Classical.choice,Quot.sound":3,"propext,Quot.sound":1}。標準3公理のみ、新規公理・sorryAx・native_decideなし。
- 別経路論理批評済み。原典校合・Lean認証は本回で実施。

```text
"4.30.0-rc2"
'Madhyamaka.Ch25V18.obs_refl' does not depend on any axioms
'Madhyamaka.Ch25V18.obs_symm' does not depend on any axioms
'Madhyamaka.Ch25V18.obs_trans' does not depend on any axioms
'Madhyamaka.Ch25V18.identity_implies_observed' does not depend on any axioms
'Madhyamaka.Ch25V18.separating_means_identity' does not depend on any axioms
'Madhyamaka.Ch25V18.any_step_stable_if_separating' does not depend on any axioms
'Madhyamaka.Ch25V18.stable_id' does not depend on any axioms
'Madhyamaka.Ch25V18.stable_comp' does not depend on any axioms
'Madhyamaka.Ch25V18.stable_constant' does not depend on any axioms
'Madhyamaka.Ch25V18.stable_required_for_observed_update' does not depend on any axioms
'Madhyamaka.Ch25V18.unstable_no_observed_update' does not depend on any axioms
'Madhyamaka.Ch25V18.qread_mk' does not depend on any axioms
'Madhyamaka.Ch25V18.qstep_mk' depends on axioms: [Quot.sound]
'Madhyamaka.Ch25V18.quotient_eq_iff' depends on axioms: [Quot.sound]
'Madhyamaka.Ch25V18.stable_has_descent' depends on axioms: [Quot.sound]
'Madhyamaka.Ch25V18.descent_implies_stable' depends on axioms: [Quot.sound]
'Madhyamaka.Ch25V18.descent_iff_stable' depends on axioms: [Quot.sound]
'Madhyamaka.Ch25V18.descent_unique' depends on axioms: [Quot.sound]
'Madhyamaka.Ch25V18.joint_eq_iff' does not depend on any axioms
'Madhyamaka.Ch25V18.refinement_preserves_old_observation' does not depend on any axioms
'Madhyamaka.Ch25V18.extra_separates_fibers_iff' does not depend on any axioms
'Madhyamaka.Ch25V18.duplicate_probe_no_refinement' depends on axioms: [propext]
'Madhyamaka.Ch25V18.behavior_refl' does not depend on any axioms
'Madhyamaka.Ch25V18.behavior_symm' does not depend on any axioms
'Madhyamaka.Ch25V18.behavior_trans' does not depend on any axioms
'Madhyamaka.Ch25V18.behavior_implies_present' does not depend on any axioms
'Madhyamaka.Ch25V18.behavior_preserved' does not depend on any axioms
'Madhyamaka.Ch25V18.relation_preserved_under_run' does not depend on any axioms
'Madhyamaka.Ch25V18.behavior_maximal' does not depend on any axioms
'Madhyamaka.Ch25V18.present_behavior_iff_if_stable' does not depend on any axioms
'Madhyamaka.Ch25V18.one_action_distinction' does not depend on any axioms
'Madhyamaka.Ch25V18.behavior_mono' does not depend on any axioms
'Madhyamaka.Ch25V18.present_alias' does not depend on any axioms
'Madhyamaka.Ch25V18.hidden_diff' depends on axioms: [propext]
'Madhyamaka.Ch25V18.present_not_identity' does not depend on any axioms
'Madhyamaka.Ch25V18.present_not_separating' does not depend on any axioms
'Madhyamaka.Ch25V18.both_probes_separating' does not depend on any axioms
'Madhyamaka.Ch25V18.reveal_involutive' does not depend on any axioms
'Madhyamaka.Ch25V18.reveal_not_stable' does not depend on any axioms
'Madhyamaka.Ch25V18.reveal_no_descent' depends on axioms: [Quot.sound]
'Madhyamaka.Ch25V18.erase_stable' does not depend on any axioms
'Madhyamaka.Ch25V18.erase_has_descent' depends on axioms: [Quot.sound]
'Madhyamaka.Ch25V18.erase_not_injective' does not depend on any axioms
'Madhyamaka.Ch25V18.reveal_full_descent' depends on axioms: [Quot.sound]
'Madhyamaka.Ch25V18.noop_all_behavior_alias' does not depend on any axioms
'Madhyamaka.Ch25V18.reveal_behavior_diff' depends on axioms: [propext]
'Madhyamaka.Ch25V18.behavior_reveal_separating' does not depend on any axioms
'Madhyamaka.Ch25V18.first_equal' does not depend on any axioms
'Madhyamaka.Ch25V18.one_step_equal' does not depend on any axioms
'Madhyamaka.Ch25V18.two_step_diff' depends on axioms: [propext]
'Madhyamaka.Ch25V18.rotate_three' does not depend on any axioms
'Madhyamaka.Ch25V18.depth_two_complete' does not depend on any axioms
'Madhyamaka.Ch25V18.triple_behavior_separating' does not depend on any axioms
'Madhyamaka.Ch25V18.one_step_tests_not_complete' does not depend on any axioms
'Madhyamaka.Ch25V18.no_one_step_predictor_of_two_step' depends on axioms: [propext]
'Madhyamaka.Ch25V18.generated_probe_separates' does not depend on any axioms
'Madhyamaka.Ch25V18.strict_refinement_iff' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V18.unstable_iff_new_probe' does not depend on any axioms
'Madhyamaka.Ch25V18.new_probe_reveal' depends on axioms: [propext]
'Madhyamaka.Ch25V18.context_eq_implies_base' does not depend on any axioms
'Madhyamaka.Ch25V18.context_separation' does not depend on any axioms
'Madhyamaka.Ch25V18.behavior_not_all_contexts' does not depend on any axioms
'Madhyamaka.Ch25V18.all_contexts_not_behavior' depends on axioms: [propext]
'Madhyamaka.Ch25V18.mem_lt_bound' depends on axioms: [propext]
'Madhyamaka.Ch25V18.finite_probes_alias' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V18.outside_probe_diff' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V18.finite_coordinates_not_separating' depends on axioms: [propext, Classical.choice, Quot.sound]
EXIT=0
c1e460e361a3c3a11151d20cb58e09e3c1109828
e4ef1930b3e984a0dd14d0856b01f2bd2a4999bc4195f005f70f4a8312b658ed  Ch25V18.lean
```

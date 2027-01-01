# 27.4 Lean CLI 実行証拠（第417回）
- Lean 4.30.0-rc2 release, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。公式アーカイブSHA-256照合OK。
- `lean -DwarningAsError=true Ch27V04.lean`
- source commit `e7053c434c8d01dcd1c849bd06fee59cf9c63f9f`、blob `bce6b4aa4f9e147e6afa75ada69f0de751b82f04`、SHA-256 `5a5fb725444fdd2911b17a173754fecbf3b500db07010d4909169926b6fa6169`。固定commit読み戻し内容一致。
- 初回のdecide対象の未展開、未使用仮引数、自由変数を含むdecideを修復し最終ファイルを再実行。EXIT=0。
- 47定理、公理集計 {"none":39,"Classical.choice":3,"Quot.sound":1,"propext":3,"propext+Classical.choice+Quot.sound":1}、標準公理のみ。禁止依存なし。
```text
"4.30.0-rc2"
'Madhyamaka.Ch27V04.reconstruction_sound' does not depend on any axioms
'Madhyamaka.Ch27V04.reconstruction_complete' depends on axioms: [Classical.choice]
'Madhyamaka.Ch27V04.reconstruction_iff' depends on axioms: [Classical.choice]
'Madhyamaka.Ch27V04.reconstruction_unique' depends on axioms: [Quot.sound]
'Madhyamaka.Ch27V04.collision_no_reconstruction' does not depend on any axioms
'Madhyamaka.Ch27V04.refine' does not depend on any axioms
'Madhyamaka.Ch27V04.joint_iff' depends on axioms: [propext]
'Madhyamaka.Ch27V04.duplicate_no_gain' depends on axioms: [propext]
'Madhyamaka.Ch27V04.needs_new_separation' depends on axioms: [propext]
'Madhyamaka.Ch27V04.two_worlds_no_reader' does not depend on any axioms
'Madhyamaka.Ch27V04.grounded_candidate' does not depend on any axioms
'Madhyamaka.Ch27V04.accepted_candidate' does not depend on any axioms
'Madhyamaka.Ch27V04.accepted_unique' does not depend on any axioms
'Madhyamaka.Ch27V04.distinct_candidates_hold' does not depend on any axioms
'Madhyamaka.Ch27V04.empty_fiber_no_accept' does not depend on any axioms
'Madhyamaka.Ch27V04.determined_accepts_realized' does not depend on any axioms
'Madhyamaka.Ch27V04.local_acceptance_iff_global' does not depend on any axioms
'Madhyamaka.Ch27V04.injective_relabel' does not depend on any axioms
'Madhyamaka.Ch27V04.relabel_forward' does not depend on any axioms
'Madhyamaka.Ch27V04.reidentification_not_recovered' does not depend on any axioms
'Madhyamaka.Ch27V04.controlled_refutes_condition_only' does not depend on any axioms
'Madhyamaka.Ch27V04.controlled_refutes_reconstruction' does not depend on any axioms
'Madhyamaka.Ch27V04.controlled_not_key_recoverable_from_conditions' does not depend on any axioms
'Madhyamaka.Ch27V04.hidden_key_compatible_with_factoring' does not depend on any axioms
'Madhyamaka.Ch27V04.hidden_key_not_reconstructible' does not depend on any axioms
'Madhyamaka.Ch27V04.constant_result_determined' does not depend on any axioms
'Madhyamaka.Ch27V04.hidden_key_exists_without_effect' does not depend on any axioms
'Madhyamaka.Ch27V04.separate_window_recovers' depends on axioms: [Classical.choice]
'Madhyamaka.Ch27V04.new_window_not_necessarily_recovery' does not depend on any axioms
'Madhyamaka.Ch27V04.witness_controlled' does not depend on any axioms
'Madhyamaka.Ch27V04.same_observation_opposed_labels' does not depend on any axioms
'Madhyamaka.Ch27V04.no_uniform_label_identity' does not depend on any axioms
'Madhyamaka.Ch27V04.relabel_can_destroy_difference' does not depend on any axioms
'Madhyamaka.Ch27V04.confounded_models_agree' does not depend on any axioms
'Madhyamaka.Ch27V04.independent_intervention_separates' does not depend on any axioms
'Madhyamaka.Ch27V04.observed_key_result_change_not_sufficient_for_direct_effect' does not depend on any axioms
'Madhyamaka.Ch27V04.independent_effect_only_under_fixed_nuisance' does not depend on any axioms
'Madhyamaka.Ch27V04.distinct_hidden_candidates' does not depend on any axioms
'Madhyamaka.Ch27V04.hidden_hold' does not depend on any axioms
'Madhyamaka.Ch27V04.two_sources_can_share_same_data' does not depend on any axioms
'Madhyamaka.Ch27V04.complete_iff_reconstructs' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V04.sound_not_required' does not depend on any axioms
'Madhyamaka.Ch27V04.sound_not_sufficient' does not depend on any axioms
'Madhyamaka.Ch27V04.condition_generated_key_blocks_separate_intervention' does not depend on any axioms
'Madhyamaka.Ch27V04.same_condition_local_can_be_known_despite_global_collision' does not depend on any axioms
'Madhyamaka.Ch27V04.no_key_model_same_data' does not depend on any axioms
'Madhyamaka.Ch27V04.no_uniform_key_presence_reader' does not depend on any axioms
EXIT=0
bce6b4aa4f9e147e6afa75ada69f0de751b82f04
5a5fb725444fdd2911b17a173754fecbf3b500db07010d4909169926b6fa6169  Ch27V04.lean

```

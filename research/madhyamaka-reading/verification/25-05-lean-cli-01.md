# 25.5 Lean CLI verification 01

- 第385回、2026-12-31 08:00 JST 定時回。Lean 4.30.0-rc2 commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc.
- source commit: c4fcfe4c04e7847071f8152663fdcc9a48f1c2eb
- source blob: 3454059b8cb5491875b54880e5b087fe003074a3
- source SHA-256: 9378ad8b38575df36661f0a6875c8a8325d991494219b9dd6dbecc0e4acbdd80
- Invocation: lean Ch25V05.lean; exit 0. 初回 step_equiv_bool の状態型不一致、2回目 flip の decidability と keep/dormant の暗黙引数不足を修正。最終ファイルを再実行。
- 57 theorem 宣言、51 公理依存なし、3 propext、3 Quot.sound。sorry/admit/native_decide、新規公理なし。研究ブランチのみ。

```text
"4.30.0-rc2"
'Madhyamaka.Ch25V05.run_nil' does not depend on any axioms
'Madhyamaka.Ch25V05.run_append' does not depend on any axioms
'Madhyamaka.Ch25V05.stable_repeat' does not depend on any axioms
'Madhyamaka.Ch25V05.all_stable_run' does not depend on any axioms
'Madhyamaka.Ch25V05.step_independent_transfer' does not depend on any axioms
'Madhyamaka.Ch25V05.step_independent_same_length' does not depend on any axioms
'Madhyamaka.Ch25V05.independent_init_and_step' does not depend on any axioms
'Madhyamaka.Ch25V05.init_contrast' does not depend on any axioms
'Madhyamaka.Ch25V05.step_contrast' does not depend on any axioms
'Madhyamaka.Ch25V05.init_equiv_bool' does not depend on any axioms
'Madhyamaka.Ch25V05.step_equiv_bool' does not depend on any axioms
'Madhyamaka.Ch25V05.init_true' does not depend on any axioms
'Madhyamaka.Ch25V05.init_false' does not depend on any axioms
'Madhyamaka.Ch25V05.step_true' does not depend on any axioms
'Madhyamaka.Ch25V05.step_false_true' does not depend on any axioms
'Madhyamaka.Ch25V05.zero_absorbing' does not depend on any axioms
'Madhyamaka.Ch25V05.zero_run' does not depend on any axioms
'Madhyamaka.Ch25V05.baseline' does not depend on any axioms
'Madhyamaka.Ch25V05.baseline_all_same' does not depend on any axioms
'Madhyamaka.Ch25V05.init_independence_iff' depends on axioms: [propext]
'Madhyamaka.Ch25V05.step_independence_iff' depends on axioms: [propext]
'Madhyamaka.Ch25V05.latch_generated' does not depend on any axioms
'Madhyamaka.Ch25V05.latch_retained' does not depend on any axioms
'Madhyamaka.Ch25V05.latch_not_initially_present' does not depend on any axioms
'Madhyamaka.Ch25V05.sustain_init_independent' does not depend on any axioms
'Madhyamaka.Ch25V05.sustain_fails' does not depend on any axioms
'Madhyamaka.Ch25V05.sustain_not_step_independent' does not depend on any axioms
'Madhyamaka.Ch25V05.track_both_dependent' depends on axioms: [propext]
'Madhyamaka.Ch25V05.constant_both_independent' does not depend on any axioms
'Madhyamaka.Ch25V05.response_formula' does not depend on any axioms
'Madhyamaka.Ch25V05.response_injective' does not depend on any axioms
'Madhyamaka.Ch25V05.no_factor' does not depend on any axioms
'Madhyamaka.Ch25V05.equal_baseline_trace' depends on axioms: [Quot.sound]
'Madhyamaka.Ch25V05.baseline_no_birth_classifier' depends on axioms: [Quot.sound]
'Madhyamaka.Ch25V05.baseline_no_upkeep_classifier' depends on axioms: [Quot.sound]
'Madhyamaka.Ch25V05.birth_probe_no_upkeep' does not depend on any axioms
'Madhyamaka.Ch25V05.upkeep_probe_no_birth' does not depend on any axioms
'Madhyamaka.Ch25V05.late_probe_not_birth' does not depend on any axioms
'Madhyamaka.Ch25V05.restored_environment_not_restored_state' does not depend on any axioms
'Madhyamaka.Ch25V05.order_can_block_regeneration' does not depend on any axioms
'Madhyamaka.Ch25V05.identical_behavior' does not depend on any axioms
'Madhyamaka.Ch25V05.different_lineage' does not depend on any axioms
'Madhyamaka.Ch25V05.same_all_runs' does not depend on any axioms
'Madhyamaka.Ch25V05.response_no_lineage' does not depend on any axioms
'Madhyamaka.Ch25V05.recorded_lineage_factor' does not depend on any axioms
'Madhyamaka.Ch25V05.blank_lineage_no_classifier' does not depend on any axioms
'Madhyamaka.Ch25V05.flip_independent' does not depend on any axioms
'Madhyamaka.Ch25V05.flip_not_stable' does not depend on any axioms
'Madhyamaka.Ch25V05.hidden_init_dependent' does not depend on any axioms
'Madhyamaka.Ch25V05.plain_init_independent' does not depend on any axioms
'Madhyamaka.Ch25V05.keep_stable' does not depend on any axioms
'Madhyamaka.Ch25V05.hidden_same_visible' does not depend on any axioms
'Madhyamaka.Ch25V05.hidden_different_full' does not depend on any axioms
'Madhyamaka.Ch25V05.dormant_run' does not depend on any axioms
'Madhyamaka.Ch25V05.dormant_not_independent' does not depend on any axioms
'Madhyamaka.Ch25V05.fixed_slice_independent' does not depend on any axioms
'Madhyamaka.Ch25V05.enlarged_not_independent' does not depend on any axioms
EXIT=0
3454059b8cb5491875b54880e5b087fe003074a3
9378ad8b38575df36661f0a6875c8a8325d991494219b9dd6dbecc0e4acbdd80  Ch25V05.lean

```

# 24.35 Lean CLI 実検査

- 2026-12-30 22:00 JST 定時回（第375回）
- Lean 4.30.0-rc2, Linux, release commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc; 配布archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功。
- source commit 860a9cff7a9ebd04b6b7329c257ee3460565e618, blob 0517b834a63b344ae2d82a81f15043af4557c4f4, SHA256 f765969417fcae27730bc6e2df65bbb8f5c6dec18f326fb0417849804f55ec92。
- invocation: `lean Ch24V35.lean`（固定checker絶対/相対パスから起動）。最初は not_not、tactic構文、Decidable型の展開不足で失敗。修復後44定理成功、識別条件と限界5定理追記後49定理、exit 0。source exact readback一致。
- sorry/admit/native_decideなし。全49定理の公理一覧: 37公理なし、3 propext、9 標準3公理のみ。新規公理なし。これは通常Lean CLI検証であり別runner Governanceではない。

```
"4.30.0-rc2"
'Madhyamaka.Ch24V35.chain_no_effect' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V35.effect_has_component' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V35.direct_only_effect' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V35.mediated_only_effect' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V35.direct_free_component' does not depend on any axioms
'Madhyamaka.Ch24V35.constant_med_component' does not depend on any axioms
'Madhyamaka.Ch24V35.med_free_component' does not depend on any axioms
'Madhyamaka.Ch24V35.no_effect_two_frees' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V35.no_effect_constant_med' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V35.direct_free_total_iff_indirect' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V35.med_free_total_iff_direct' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V35.both_components_cancel' depends on axioms: [propext]
'Madhyamaka.Ch24V35.effect_iff_exactly_one' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V35.positive_effect' does not depend on any axioms
'Madhyamaka.Ch24V35.necessary_with_actual_fruit' does not depend on any axioms
'Madhyamaka.Ch24V35.necessary_fruit_effect' does not depend on any axioms
'Madhyamaka.Ch24V35.via_med_direct_free' does not depend on any axioms
'Madhyamaka.Ch24V35.via_direct_med_free' does not depend on any axioms
'Madhyamaka.Ch24V35.via_med_effect' does not depend on any axioms
'Madhyamaka.Ch24V35.via_direct_effect' does not depend on any axioms
'Madhyamaka.Ch24V35.via_med_indirect' does not depend on any axioms
'Madhyamaka.Ch24V35.via_direct_direct' does not depend on any axioms
'Madhyamaka.Ch24V35.via_med_no_direct' does not depend on any axioms
'Madhyamaka.Ch24V35.via_direct_no_indirect' does not depend on any axioms
'Madhyamaka.Ch24V35.cancel_direct' does not depend on any axioms
'Madhyamaka.Ch24V35.cancel_indirect' does not depend on any axioms
'Madhyamaka.Ch24V35.cancel_no_effect' depends on axioms: [propext]
'Madhyamaka.Ch24V35.always_sufficient' does not depend on any axioms
'Madhyamaka.Ch24V35.always_not_necessary' does not depend on any axioms
'Madhyamaka.Ch24V35.never_necessary' does not depend on any axioms
'Madhyamaka.Ch24V35.never_not_sufficient' does not depend on any axioms
'Madhyamaka.Ch24V35.never_no_fruit' does not depend on any axioms
'Madhyamaka.Ch24V35.trace_med_direct' does not depend on any axioms
'Madhyamaka.Ch24V35.trace_cancel_never' does not depend on any axioms
'Madhyamaka.Ch24V35.trace_effect_preserved' does not depend on any axioms
'Madhyamaka.Ch24V35.trace_no_direct_classifier' does not depend on any axioms
'Madhyamaka.Ch24V35.trace_no_indirect_classifier' does not depend on any axioms
'Madhyamaka.Ch24V35.same_actual_different_control' does not depend on any axioms
'Madhyamaka.Ch24V35.cancel_and_never_different_control' does not depend on any axioms
'Madhyamaka.Ch24V35.missing_no_data' does not depend on any axioms
'Madhyamaka.Ch24V35.missing_not_negative' does not depend on any axioms
'Madhyamaka.Ch24V35.permitted_control' does not depend on any axioms
'Madhyamaka.Ch24V35.control_distinguishes' does not depend on any axioms
'Madhyamaka.Ch24V35.denied_control_same' does not depend on any axioms
'Madhyamaka.Ch24V35.trace_plus_control_direct' does not depend on any axioms
'Madhyamaka.Ch24V35.trace_plus_control_indirect' does not depend on any axioms
'Madhyamaka.Ch24V35.no_general_cancellation' does not depend on any axioms
'Madhyamaka.Ch24V35.trace_same_fruit_not_same_model' does not depend on any axioms
'Madhyamaka.Ch24V35.trace_same_no_effect_not_no_mechanism' depends on axioms: [propext]
EXIT=0
0517b834a63b344ae2d82a81f15043af4557c4f4
f765969417fcae27730bc6e2df65bbb8f5c6dec18f326fb0417849804f55ec92  Ch24V35.lean
```

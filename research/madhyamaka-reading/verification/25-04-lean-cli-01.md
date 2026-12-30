# 25.4 Lean CLI verification 01

- 第384回、2026-12-31 07:00 JST 定時回。実行環境 Lean 4.30.0-rc2, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc.
- source commit: f45924c814199a0f90d073fb0d79d2444f4a74c3
- source blob: e5fe6987f1ecbe8a6367fa25f42431c12d5645c1
- source SHA-256: 870143854cbd6ae48f9c8ffc0eb6b663e0bd6bd702a056a4d4beb6272f909751
- Invocation: lean Ch25V04.lean; exit 0. 初回 response_block_factor の自由変数残存で exit 1、Bool両座標を場合分けし修復、第三条件と読み出し反例を追加した最終ファイルで再実行。
- 52 theorem declarations, 43 axiom-free / 9 propext. No sorry/admit/native_decide, no new axiom. Research branch only.

```text
"4.30.0-rc2"
'Madhyamaka.Ch25V04.factor_fiber' depends on axioms: [propext]
'Madhyamaka.Ch25V04.no_factor' depends on axioms: [propext]
'Madhyamaka.Ch25V04.conditioned_not_independent' does not depend on any axioms
'Madhyamaka.Ch25V04.incompatible_attributes' does not depend on any axioms
'Madhyamaka.Ch25V04.constant_predicate_counterexample' does not depend on any axioms
'Madhyamaka.Ch25V04.output_active_iff' does not depend on any axioms
'Madhyamaka.Ch25V04.output_zero_iff' does not depend on any axioms
'Madhyamaka.Ch25V04.absent_zero' does not depend on any axioms
'Madhyamaka.Ch25V04.blocked_zero' does not depend on any axioms
'Madhyamaka.Ch25V04.double_zero' does not depend on any axioms
'Madhyamaka.Ch25V04.live_one' does not depend on any axioms
'Madhyamaka.Ch25V04.passive_no_block_classifier' depends on axioms: [propext]
'Madhyamaka.Ch25V04.passive_no_support_classifier' depends on axioms: [propext]
'Madhyamaka.Ch25V04.remove_preserves_support' does not depend on any axioms
'Madhyamaka.Ch25V04.remove_clears_block' does not depend on any axioms
'Madhyamaka.Ch25V04.add_preserves_block' does not depend on any axioms
'Madhyamaka.Ch25V04.add_sets_support' does not depend on any axioms
'Madhyamaka.Ch25V04.remove_result' does not depend on any axioms
'Madhyamaka.Ch25V04.add_result' does not depend on any axioms
'Madhyamaka.Ch25V04.joint_result' does not depend on any axioms
'Madhyamaka.Ch25V04.interventions_commute' does not depend on any axioms
'Madhyamaka.Ch25V04.remove_recovers_blocked' does not depend on any axioms
'Madhyamaka.Ch25V04.remove_not_recovers_absent' does not depend on any axioms
'Madhyamaka.Ch25V04.add_recovers_absent' does not depend on any axioms
'Madhyamaka.Ch25V04.add_not_recovers_blocked' does not depend on any axioms
'Madhyamaka.Ch25V04.double_both_single_fail' does not depend on any axioms
'Madhyamaka.Ch25V04.response_formula' does not depend on any axioms
'Madhyamaka.Ch25V04.response_injective' does not depend on any axioms
'Madhyamaka.Ch25V04.response_support_factor' does not depend on any axioms
'Madhyamaka.Ch25V04.response_block_factor' does not depend on any axioms
'Madhyamaka.Ch25V04.remove_only_no_block' depends on axioms: [propext]
'Madhyamaka.Ch25V04.add_only_no_support' depends on axioms: [propext]
'Madhyamaka.Ch25V04.joint_only_no_block' depends on axioms: [propext]
'Madhyamaka.Ch25V04.trace_same' does not depend on any axioms
'Madhyamaka.Ch25V04.future_contrast' does not depend on any axioms
'Madhyamaka.Ch25V04.trace_no_classifier' depends on axioms: [propext]
'Madhyamaka.Ch25V04.coupled_clears' does not depend on any axioms
'Madhyamaka.Ch25V04.coupled_zero' does not depend on any axioms
'Madhyamaka.Ch25V04.coupled_not_preserve' does not depend on any axioms
'Madhyamaka.Ch25V04.labelled_removal_not_enough' does not depend on any axioms
'Madhyamaka.Ch25V04.guard_matches' does not depend on any axioms
'Madhyamaka.Ch25V04.same_at_absent' does not depend on any axioms
'Madhyamaka.Ch25V04.alternative_differs_at_blocked' does not depend on any axioms
'Madhyamaka.Ch25V04.blank_sound' does not depend on any axioms
'Madhyamaka.Ch25V04.blank_not_complete' does not depend on any axioms
'Madhyamaka.Ch25V04.missing_not_zero' does not depend on any axioms
'Madhyamaka.Ch25V04.sound_complete_read' does not depend on any axioms
'Madhyamaka.Ch25V04.third_condition_mask' does not depend on any axioms
'Madhyamaka.Ch25V04.third_condition_present' does not depend on any axioms
'Madhyamaka.Ch25V04.third_condition_noninjective' depends on axioms: [propext]
'Madhyamaka.Ch25V04.stuck_complete' does not depend on any axioms
'Madhyamaka.Ch25V04.stuck_not_sound' does not depend on any axioms
EXIT=0
e5fe6987f1ecbe8a6367fa25f42431c12d5645c1
870143854cbd6ae48f9c8ffc0eb6b663e0bd6bd702a056a4d4beb6272f909751  Ch25V04.lean

```

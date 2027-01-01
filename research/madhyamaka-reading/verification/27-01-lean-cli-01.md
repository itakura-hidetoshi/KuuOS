# 第414回 27.1 Lean CLI実検査

- source commit: 16a13ec6729685cab58717b4ea87fbf511c01f24
- source blob: 7a265131e6a735922e0b8a5366540f7715c1adf5
- SHA-256: c8e7692bfc45d7ecbe637c464051131d5bb682316ca76e9b2dc65227823779af
- Lean 4.30.0-rc2 (3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc)
- 公式配布アーカイブ SHA-256照合成功。
- invocation: `lean -DwarningAsError=true Ch27V01.lean`
- 初回rewriteのβ簡約前の形による失敗を congrArg に修正、完全再検査。
- final exit: 0; 34定理（29公理なし、2 propext、3 propext+Classical.choice+Quot.sound）。新規公理・sorry・admit・native_decideなし。
- 別経路講評：reviewed_alternate（通常教育チャットへの投稿とは区別）。
- source commitから内容・blob一致を再取得確認。

```text
"4.30.0-rc2"
'Madhyamaka.Ch27V01.factor_implies_constant' depends on axioms: [propext]
'Madhyamaka.Ch27V01.constant_implies_factor' does not depend on any axioms
'Madhyamaka.Ch27V01.factor_iff_constant' depends on axioms: [propext]
'Madhyamaka.Ch27V01.certain_possible_of_realized' does not depend on any axioms
'Madhyamaka.Ch27V01.realized_of_possible' does not depend on any axioms
'Madhyamaka.Ch27V01.positive_excludes_negative_certainty' does not depend on any axioms
'Madhyamaka.Ch27V01.negative_excludes_positive_certainty' does not depend on any axioms
'Madhyamaka.Ch27V01.ambiguity_excludes_both' does not depend on any axioms
'Madhyamaka.Ch27V01.constant_excludes_ambiguity' does not depend on any axioms
'Madhyamaka.Ch27V01.no_ambiguity_implies_constant' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V01.constant_iff_no_ambiguity' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V01.missing_both_vacuous' does not depend on any axioms
'Madhyamaka.Ch27V01.realized_not_both_certain' does not depend on any axioms
'Madhyamaka.Ch27V01.ambiguity_forces_hold' does not depend on any axioms
'Madhyamaka.Ch27V01.refine_constant' does not depend on any axioms
'Madhyamaka.Ch27V01.pair_refines_left' does not depend on any axioms
'Madhyamaka.Ch27V01.pair_refines_right' does not depend on any axioms
'Madhyamaka.Ch27V01.refinement_trans' does not depend on any axioms
'Madhyamaka.Ch27V01.duplicate_window_no_gain' does not depend on any axioms
'Madhyamaka.Ch27V01.duplicate_window_constant_iff' does not depend on any axioms
'Madhyamaka.Ch27V01.joint_constant_of_separation' does not depend on any axioms
'Madhyamaka.Ch27V01.downstream_no_recovery' does not depend on any axioms
'Madhyamaka.Ch27V01.downstream_factor_implies_upstream_factor' does not depend on any axioms
'Madhyamaka.Ch27V01.left_inverse_requires_injective' does not depend on any axioms
'Madhyamaka.Ch27V01.no_left_inverse_of_collision' does not depend on any axioms
'Madhyamaka.Ch27V01.observable_invariance_not_identity' does not depend on any axioms
'Madhyamaka.Ch27V01.continuity_with_change' does not depend on any axioms
'Madhyamaka.Ch27V01.incompatible_past_no_total_classifier' does not depend on any axioms
'Madhyamaka.Ch27V01.record_collision_but_independent_archive' does not depend on any axioms
'Madhyamaka.Ch27V01.current_record_not_past_truth' does not depend on any axioms
'Madhyamaka.Ch27V01.missing_is_not_negative_evidence' does not depend on any axioms
'Madhyamaka.Ch27V01.joint_windows_not_single' does not depend on any axioms
'Madhyamaka.Ch27V01.factor_unique_on_realized' does not depend on any axioms
'Madhyamaka.Ch27V01.pair_separation_iff' depends on axioms: [propext, Classical.choice, Quot.sound]
EXIT=0
7a265131e6a735922e0b8a5366540f7715c1adf5
c8e7692bfc45d7ecbe637c464051131d5bb682316ca76e9b2dc65227823779af  Ch27V01.lean
```

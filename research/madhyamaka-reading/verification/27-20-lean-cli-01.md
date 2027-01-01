# 27.20 実Lean検査（第433回）
2027-01-02 08:00 JST 回。公式 Lean v4.30.0-rc2 (3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc)、アーカイブ SHA-256 照合成功。
- source commit: 1af6532e97097d3c09b5a0cf4a2ae4c2cbc74aac
- blob: 9615348c42c976728b2619ffe4007dbc3915fb99
- SHA-256: 3fd02e8330744bb64aabae8f71f7d8f395fba7500e87c6efd7365feb3e87a3ab
- invocation: lean -DwarningAsError=true Ch27V20.lean
- exit: 0; 45定理、{"none":37,"propext+Classical.choice+Quot.sound":1,"propext":7}。新規公理・sorry・native_decide なし。
- 補助 JS 合成有限モデル：{"checks":2241,"fail":0,"hidden":4,"calfalse":4,"calhide":4,"missing":432,"classCounts":[2,2,2,2,1],"globalFail":912}。別 runner や本体統合の認証ではない。
```text
"4.30.0-rc2"
'Madhyamaka.Ch27V20.present_some' does not depend on any axioms
'Madhyamaka.Ch27V20.absent_not_present' does not depend on any axioms
'Madhyamaka.Ch27V20.stable_present_eq' does not depend on any axioms
'Madhyamaka.Ch27V20.stable_present_left' does not depend on any axioms
'Madhyamaka.Ch27V20.stable_present_right' does not depend on any axioms
'Madhyamaka.Ch27V20.change_left' does not depend on any axioms
'Madhyamaka.Ch27V20.change_right' does not depend on any axioms
'Madhyamaka.Ch27V20.change_ne' does not depend on any axioms
'Madhyamaka.Ch27V20.stable_excludes_change' does not depend on any axioms
'Madhyamaka.Ch27V20.change_excludes_loss' does not depend on any axioms
'Madhyamaka.Ch27V20.change_excludes_birth' does not depend on any axioms
'Madhyamaka.Ch27V20.birth_ne' does not depend on any axioms
'Madhyamaka.Ch27V20.loss_ne' does not depend on any axioms
'Madhyamaka.Ch27V20.birth_reverse_loss' does not depend on any axioms
'Madhyamaka.Ch27V20.birth_excludes_loss' does not depend on any axioms
'Madhyamaka.Ch27V20.absent_equal_not_stable_present' does not depend on any axioms
'Madhyamaka.Ch27V20.change_iff_present_ne' does not depend on any axioms
'Madhyamaka.Ch27V20.change_not_complement' does not depend on any axioms
'Madhyamaka.Ch27V20.classified' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V20.missing_any' does not depend on any axioms
'Madhyamaka.Ch27V20.observed_absent' does not depend on any axioms
'Madhyamaka.Ch27V20.missing_ne_absent' depends on axioms: [propext]
'Madhyamaka.Ch27V20.complete_not_missing' depends on axioms: [propext]
'Madhyamaka.Ch27V20.complete_preserves_present' does not depend on any axioms
'Madhyamaka.Ch27V20.observed_missing_not_loss' does not depend on any axioms
'Madhyamaka.Ch27V20.complete_same_state_same_read' does not depend on any axioms
'Madhyamaka.Ch27V20.complete_read_diff_state_diff' does not depend on any axioms
'Madhyamaka.Ch27V20.complete_injective' depends on axioms: [propext]
'Madhyamaka.Ch27V20.complete_faithful_diff' depends on axioms: [propext]
'Madhyamaka.Ch27V20.hidden_change' does not depend on any axioms
'Madhyamaka.Ch27V20.changed_calibration' depends on axioms: [propext]
'Madhyamaka.Ch27V20.changed_calibration_hides_change' does not depend on any axioms
'Madhyamaka.Ch27V20.calibration_injective' depends on axioms: [propext]
'Madhyamaka.Ch27V20.compare_after_bridge' depends on axioms: [propext]
'Madhyamaka.Ch27V20.known_absence_not_change' does not depend on any axioms
'Madhyamaka.Ch27V20.restriction_stable' does not depend on any axioms
'Madhyamaka.Ch27V20.overlap_glue' does not depend on any axioms
'Madhyamaka.Ch27V20.finite_window_counterexample' does not depend on any axioms
'Madhyamaka.Ch27V20.empty_window_vacuity' does not depend on any axioms
'Madhyamaka.Ch27V20.related_change_requires_relation' does not depend on any axioms
'Madhyamaka.Ch27V20.unrelated_difference_no_comparison' does not depend on any axioms
'Madhyamaka.Ch27V20.nontransitive_correspondence' does not depend on any axioms
'Madhyamaka.Ch27V20.composition_requires_bridge' does not depend on any axioms
'Madhyamaka.Ch27V20.equal_endpoints_can_change' does not depend on any axioms
'Madhyamaka.Ch27V20.absent_endpoints_can_have_presence' does not depend on any axioms
EXIT=0
9615348c42c976728b2619ffe4007dbc3915fb99
3fd02e8330744bb64aabae8f71f7d8f395fba7500e87c6efd7365feb3e87a3ab  Ch27V20.lean

```

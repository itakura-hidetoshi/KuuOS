# 27.23 実Lean検査（第436回）
2027-01-02 11:00 JST回。公式 Lean 4.30.0-rc2 (3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc)、配布アーカイブ SHA-256 照合成功。
- source commit: e3e5c4caaa8db5bb1a09386a1e38dcc2f3f64c39
- blob: 69f404105082125c191445dc5e57a8f3452ccd61
- SHA-256: 995e9a9526b61dcdbf22ce73fe3c2b201629aa26e035abc5fcfd7cfb69aac99a
- invocation: lean -DwarningAsError=true Ch27V23.lean
- exit: 0; 49定理、{"none":45,"propext+Classical.choice+Quot.sound":1,"propext":3}。新規公理・sorry・native_decide なし。
- 補助 JS：3値の先痕跡、2値外条件、3値出力の全関数を列挙 {"checks":32077,"fail":0,"maps":729,"independent":9,"contextMasked":936,"butFor":648,"valueDiff":1296,"noDepBirthButBorn":648,"equalAcrossRemoved":972,"activeTraceSame":2916,"positiveViewDiff":1944}。本番実装・因果同定の実証ではない。
```text
"4.30.0-rc2"
'Madhyamaka.Ch27V23.born_not_absent' does not depend on any axioms
'Madhyamaka.Ch27V23.absent_not_born' does not depend on any axioms
'Madhyamaka.Ch27V23.born_or_absent' does not depend on any axioms
'Madhyamaka.Ch27V23.born_absent_diff' does not depend on any axioms
'Madhyamaka.Ch27V23.butFor_born' does not depend on any axioms
'Madhyamaka.Ch27V23.butFor_diff' does not depend on any axioms
'Madhyamaka.Ch27V23.value_change_diff' does not depend on any axioms
'Madhyamaka.Ch27V23.value_change_both_born' does not depend on any axioms
'Madhyamaka.Ch27V23.value_change_not_existence_change' does not depend on any axioms
'Madhyamaka.Ch27V23.no_diff_transfer_birth' does not depend on any axioms
'Madhyamaka.Ch27V23.independent_no_diff' does not depend on any axioms
'Madhyamaka.Ch27V23.independent_no_butFor' does not depend on any axioms
'Madhyamaka.Ch27V23.no_diff_all_independent' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V23.copy_butFor' does not depend on any axioms
'Madhyamaka.Ch27V23.copy_value_change' does not depend on any axioms
'Madhyamaka.Ch27V23.external_independent' does not depend on any axioms
'Madhyamaka.Ch27V23.external_birth_no_old' does not depend on any axioms
'Madhyamaka.Ch27V23.external_birth_no_butFor' does not depend on any axioms
'Madhyamaka.Ch27V23.no_later_at_all' does not depend on any axioms
'Madhyamaka.Ch27V23.old_present_no_later' does not depend on any axioms
'Madhyamaka.Ch27V23.old_alone_not_enough' does not depend on any axioms
'Madhyamaka.Ch27V23.external_alone_not_enough' does not depend on any axioms
'Madhyamaka.Ch27V23.joint_gen' does not depend on any axioms
'Madhyamaka.Ch27V23.overdetermination' does not depend on any axioms
'Madhyamaka.Ch27V23.other_context_exposes_effect' does not depend on any axioms
'Madhyamaka.Ch27V23.no_effect_here_not_globally_independent' does not depend on any axioms
'Madhyamaka.Ch27V23.two_alternatives_single_removal_no_loss' does not depend on any axioms
'Madhyamaka.Ch27V23.vanished_trace_can_survive' does not depend on any axioms
'Madhyamaka.Ch27V23.vanishing_not_erasure' does not depend on any axioms
'Madhyamaka.Ch27V23.vanished_after_vanish' does not depend on any axioms
'Madhyamaka.Ch27V23.outcome_unchanged_under_vanish' does not depend on any axioms
'Madhyamaka.Ch27V23.trace_removal_not_same_as_vanish' does not depend on any axioms
'Madhyamaka.Ch27V23.vanished_no_birth_possible' does not depend on any axioms
'Madhyamaka.Ch27V23.existing_no_birth_possible' depends on axioms: [propext]
'Madhyamaka.Ch27V23.existing_birth_possible' depends on axioms: [propext]
'Madhyamaka.Ch27V23.same_birth_different_dependency' does not depend on any axioms
'Madhyamaka.Ch27V23.same_observed_outcome_different_absent_state' does not depend on any axioms
'Madhyamaka.Ch27V23.later_exists_without_link' does not depend on any axioms
'Madhyamaka.Ch27V23.link_witness_implies_later' does not depend on any axioms
'Madhyamaka.Ch27V23.no_data_not_observed_absent' depends on axioms: [propext]
'Madhyamaka.Ch27V23.missing_compatible_with_both' does not depend on any axioms
'Madhyamaka.Ch27V23.no_birth_implies_no_dependent_birth' does not depend on any axioms
'Madhyamaka.Ch27V23.no_dependent_birth_with_birth' does not depend on any axioms
'Madhyamaka.Ch27V23.dependent_birth_with_same_existence' does not depend on any axioms
'Madhyamaka.Ch27V23.observed_absence_different_from_dependence_absence' does not depend on any axioms
'Madhyamaka.Ch27V23.globally_dependent_not_monotone' does not depend on any axioms
'Madhyamaka.Ch27V23.local_terminal_other_series' does not depend on any axioms
'Madhyamaka.Ch27V23.no_link_from_terminal' does not depend on any axioms
'Madhyamaka.Ch27V23.finite_later_without_unbounded_series' does not depend on any axioms
EXIT=0
69f404105082125c191445dc5e57a8f3452ccd61
995e9a9526b61dcdbf22ce73fe3c2b201629aa26e035abc5fcfd7cfb69aac99a  Ch27V23.lean

```

# 25.7 Lean CLI 実検査

2026-12-31 JST、Lean 4.30.0-rc2 (commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc)。固定リリース archive SHA-256 照合成功。
対象 commit 80706de556d197270358ee107b75cbae6d0e60de、blob ce212065aba59ac6c865f0959b9543dd800bac1c、SHA-256 cc82d80c06b33f1b5b01d6be6fa54aaa9a3da452bfbf1578a591d72589530183。GitHub readback と検査入力の完全一致。直接 Lean、exit 0、58 定理（55 公理なし、1 propext、2 propext/Quot.sound）。sorry/admit/native_decide、新規公理なし。独立 CI・mathlib・本番実装の認証ではない。

```text
"4.30.0-rc2"
'Madhyamaka.Ch25V07.ceased_absent' does not depend on any axioms
'Madhyamaka.Ch25V07.never_absent' does not depend on any axioms
'Madhyamaka.Ch25V07.absent_cases' does not depend on any axioms
'Madhyamaka.Ch25V07.cases_absent' does not depend on any axioms
'Madhyamaka.Ch25V07.absent_iff' does not depend on any axioms
'Madhyamaka.Ch25V07.histories_exclusive' does not depend on any axioms
'Madhyamaka.Ch25V07.stable_ceased' does not depend on any axioms
'Madhyamaka.Ch25V07.relapse_ceased' does not depend on any axioms
'Madhyamaka.Ch25V07.ceased_cases' does not depend on any axioms
'Madhyamaka.Ch25V07.stable_relapse_exclusive' does not depend on any axioms
'Madhyamaka.Ch25V07.lost_ceased' does not depend on any axioms
'Madhyamaka.Ch25V07.never_neveryet' does not depend on any axioms
'Madhyamaka.Ch25V07.never_not_ceased' does not depend on any axioms
'Madhyamaka.Ch25V07.lost_never_same_now' does not depend on any axioms
'Madhyamaka.Ch25V07.lost_never_distinct' does not depend on any axioms
'Madhyamaka.Ch25V07.lost_stable' does not depend on any axioms
'Madhyamaka.Ch25V07.returns_relapse' does not depend on any axioms
'Madhyamaka.Ch25V07.returns_not_stable' does not depend on any axioms
'Madhyamaka.Ch25V07.same_two_times' does not depend on any axioms
'Madhyamaka.Ch25V07.no_now_classifier' does not depend on any axioms
'Madhyamaka.Ch25V07.no_two_time_stability_classifier' does not depend on any axioms
'Madhyamaka.Ch25V07.missing_compatible' does not depend on any axioms
'Madhyamaka.Ch25V07.actual_compatible' does not depend on any axioms
'Madhyamaka.Ch25V07.reported_value' does not depend on any axioms
'Madhyamaka.Ch25V07.report_absent' does not depend on any axioms
'Madhyamaka.Ch25V07.report_present' does not depend on any axioms
'Madhyamaka.Ch25V07.missing_not_sure_absent' does not depend on any axioms
'Madhyamaka.Ch25V07.missing_possible_absent' does not depend on any axioms
'Madhyamaka.Ch25V07.missing_possible_present' does not depend on any axioms
'Madhyamaka.Ch25V07.sure_absence_report' does not depend on any axioms
'Madhyamaka.Ch25V07.false_report_not_sure_ceased' does not depend on any axioms
'Madhyamaka.Ch25V07.false_report_possible_ceased' does not depend on any axioms
'Madhyamaka.Ch25V07.false_report_possible_never' does not depend on any axioms
'Madhyamaka.Ch25V07.sure_sound' does not depend on any axioms
'Madhyamaka.Ch25V07.sure_negative_sound' does not depend on any axioms
'Madhyamaka.Ch25V07.sure_negative_excludes_possible' does not depend on any axioms
'Madhyamaka.Ch25V07.not_possible_sure_negative' does not depend on any axioms
'Madhyamaka.Ch25V07.sure_negative_iff' does not depend on any axioms
'Madhyamaka.Ch25V07.nonempty_excludes_double_sure' does not depend on any axioms
'Madhyamaka.Ch25V07.empty_sure_both' does not depend on any axioms
'Madhyamaka.Ch25V07.refine_sure' does not depend on any axioms
'Madhyamaka.Ch25V07.refine_possible' does not depend on any axioms
'Madhyamaka.Ch25V07.partial_not_sure_not_negative' does not depend on any axioms
'Madhyamaka.Ch25V07.positive_negative_exclusive' does not depend on any axioms
'Madhyamaka.Ch25V07.invalid_neither' does not depend on any axioms
'Madhyamaka.Ch25V07.valid_not_positive_negative' does not depend on any axioms
'Madhyamaka.Ch25V07.negative_not_positive' does not depend on any axioms
'Madhyamaka.Ch25V07.negative_needs_domain' does not depend on any axioms
'Madhyamaka.Ch25V07.not_positive_without_negative' does not depend on any axioms
'Madhyamaka.Ch25V07.no_unconditional_complement' does not depend on any axioms
'Madhyamaka.Ch25V07.accomplishment_stable' does not depend on any axioms
'Madhyamaka.Ch25V07.stable_without_action' does not depend on any axioms
'Madhyamaka.Ch25V07.stable_with_action' does not depend on any axioms
'Madhyamaka.Ch25V07.action_without_achievement' does not depend on any axioms
'Madhyamaka.Ch25V07.no_history_only_accomplishment' does not depend on any axioms
'Madhyamaka.Ch25V07.finite_agreement' depends on axioms: [propext]
'Madhyamaka.Ch25V07.later_difference' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V07.finite_no_global_agreement' depends on axioms: [propext, Quot.sound]
EXIT=0
ce212065aba59ac6c865f0959b9543dd800bac1c
cc82d80c06b33f1b5b01d6be6fa54aaa9a3da452bfbf1578a591d72589530183  Ch25V07.lean
```

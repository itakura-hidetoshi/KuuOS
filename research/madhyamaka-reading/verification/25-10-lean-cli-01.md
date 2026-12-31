# 25.10 Lean CLI 実検査
2026-12-31 JST、固定Lean 4.30.0-rc2 (3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc)、公式リリースarchive SHA256照合成功。commit c142f0f3cfb08cf016d9692aa300168561afa828、blob 99e5f5746f11b533b0561dc14ca6cc42ab3abaf4、SHA256 35c516fbad57c32eeae7e6965aa6fb835b0e3e1a9a7ba0c0a8d0382b2dd431a4。直接Lean exit0、52定理 (51公理依存なし、1 propext)、sorry/admit/native_decide、新規公理なし。GitHub readback 完全一致。独立CI認証や本番実装の検査ではない。

```text
"4.30.0-rc2"
'Madhyamaka.Ch25V10.release_actual' does not depend on any axioms
'Madhyamaka.Ch25V10.release_detached' does not depend on any axioms
'Madhyamaka.Ch25V10.release_idem' does not depend on any axioms
'Madhyamaka.Ch25V10.detached_release_eq' does not depend on any axioms
'Madhyamaka.Ch25V10.release_eq_iff' does not depend on any axioms
'Madhyamaka.Ch25V10.detached_true' does not depend on any axioms
'Madhyamaka.Ch25V10.detached_false' does not depend on any axioms
'Madhyamaka.Ch25V10.both_true' does not depend on any axioms
'Madhyamaka.Ch25V10.both_false' does not depend on any axioms
'Madhyamaka.Ch25V10.detached_not_both' does not depend on any axioms
'Madhyamaka.Ch25V10.no_detachment_truth' does not depend on any axioms
'Madhyamaka.Ch25V10.no_detachment_positive' does not depend on any axioms
'Madhyamaka.Ch25V10.desire_pair_not_classifier' does not depend on any axioms
'Madhyamaka.Ch25V10.none_sound' does not depend on any axioms
'Madhyamaka.Ch25V10.exact_sound' does not depend on any axioms
'Madhyamaka.Ch25V10.evidence_release' does not depend on any axioms
'Madhyamaka.Ch25V10.sound_release' does not depend on any axioms
'Madhyamaka.Ch25V10.evidence_same_observation' does not depend on any axioms
'Madhyamaka.Ch25V10.hold_none' does not depend on any axioms
'Madhyamaka.Ch25V10.yes_some' does not depend on any axioms
'Madhyamaka.Ch25V10.no_some' does not depend on any axioms
'Madhyamaka.Ch25V10.judge_yes_iff' does not depend on any axioms
'Madhyamaka.Ch25V10.judge_no_iff' does not depend on any axioms
'Madhyamaka.Ch25V10.judge_hold_iff' does not depend on any axioms
'Madhyamaka.Ch25V10.judge_sound' does not depend on any axioms
'Madhyamaka.Ch25V10.correct_not_complete' does not depend on any axioms
'Madhyamaka.Ch25V10.exact_judge_not_hold' does not depend on any axioms
'Madhyamaka.Ch25V10.detached_still_judges_true' does not depend on any axioms
'Madhyamaka.Ch25V10.detached_still_judges_false' does not depend on any axioms
'Madhyamaka.Ch25V10.false_report_not_correct' does not depend on any axioms
'Madhyamaka.Ch25V10.same_truth_distinct_desire' does not depend on any axioms
'Madhyamaka.Ch25V10.desire_false_positive' does not depend on any axioms
'Madhyamaka.Ch25V10.desire_false_negative' does not depend on any axioms
'Madhyamaka.Ch25V10.desire_after_release' does not depend on any axioms
'Madhyamaka.Ch25V10.desire_not_evidence' does not depend on any axioms
'Madhyamaka.Ch25V10.valid_observation_overrides_want' does not depend on any axioms
'Madhyamaka.Ch25V10.act_hold' depends on axioms: [propext]
'Madhyamaka.Ch25V10.act_yes_abstain' does not depend on any axioms
'Madhyamaka.Ch25V10.act_no_abstain' does not depend on any axioms
'Madhyamaka.Ch25V10.act_unauthorized' does not depend on any axioms
'Madhyamaka.Ch25V10.act_unfeasible' does not depend on any axioms
'Madhyamaka.Ch25V10.act_yes_execute' does not depend on any axioms
'Madhyamaka.Ch25V10.act_no_execute' does not depend on any axioms
'Madhyamaka.Ch25V10.act_exec_iff' does not depend on any axioms
'Madhyamaka.Ch25V10.execution_needs_authority' does not depend on any axioms
'Madhyamaka.Ch25V10.execution_needs_feasible' does not depend on any axioms
'Madhyamaka.Ch25V10.cannot_execute_hold' does not depend on any axioms
'Madhyamaka.Ch25V10.abstain_not_blocked' does not depend on any axioms
'Madhyamaka.Ch25V10.blocked_not_uncertain' does not depend on any axioms
'Madhyamaka.Ch25V10.detached_evidence_action' does not depend on any axioms
'Madhyamaka.Ch25V10.authorized_no_decision' does not depend on any axioms
'Madhyamaka.Ch25V10.correct_judgment_not_authorized' does not depend on any axioms
EXIT=0
99e5f5746f11b533b0561dc14ca6cc42ab3abaf4
35c516fbad57c32eeae7e6965aa6fb835b0e3e1a9a7ba0c0a8d0382b2dd431a4  Ch25V10.lean
```

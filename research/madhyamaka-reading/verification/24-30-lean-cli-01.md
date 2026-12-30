# 24.30 実Lean CLI検査（2026-12-30 JST）

- 原本: commit `bf4e7e014b7f39c79c17527c973f88f8443b0d38`、blob `ca0947f28f440f6c7fc793f2eaa0a2cbfe5a4a65`、SHA-256 `ceb8043cda938867021232160e2cf4fca7ee02d10d80f6de1477556b813962c6`
- Lean v4.30.0-rc2、公式 Linux archive SHA-256 `5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86`
- 実行: `lean Ch24V30.lean`、exit 0、59定理。初稿47・修正56・最終59すべてexit 0。新規公理/sorry/admit/native_decideなし。標準公理のみ。独立CI・Lean MCPは今回未実行。ローカルCLIの記録。
- 批評は別経路ChatGPT。実行証拠は下記CLI。リポジトリ本番・main変更なし。

```text
"4.30.0-rc2"
'Madhyamaka.Ch24V30.no_truth_no_dharma' does not depend on any axioms
'Madhyamaka.Ch24V30.no_two_no_buddha' does not depend on any axioms
'Madhyamaka.Ch24V30.no_truth_no_sangha' does not depend on any axioms
'Madhyamaka.Ch24V30.weak_necessity' does not depend on any axioms
'Madhyamaka.Ch24V30.strong_implies_weak' does not depend on any axioms
'Madhyamaka.Ch24V30.strong_dharma' does not depend on any axioms
'Madhyamaka.Ch24V30.strong_sangha' does not depend on any axioms
'Madhyamaka.Ch24V30.strong_truth' does not depend on any axioms
'Madhyamaka.Ch24V30.strong_loss_truth' does not depend on any axioms
'Madhyamaka.Ch24V30.strong_loss_sangha' does not depend on any axioms
'Madhyamaka.Ch24V30.negative_bridge_classical' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V30.weak_allows_sangha_only' does not depend on any axioms
'Madhyamaka.Ch24V30.weak_allows_dharma_only' does not depend on any axioms
'Madhyamaka.Ch24V30.weak_not_strong' does not depend on any axioms
'Madhyamaka.Ch24V30.both_not_sufficient' does not depend on any axioms
'Madhyamaka.Ch24V30.truth_not_dharma' does not depend on any axioms
'Madhyamaka.Ch24V30.bridge_essential' does not depend on any axioms
'Madhyamaka.Ch24V30.complete_each' does not depend on any axioms
'Madhyamaka.Ch24V30.missing_one_not_complete' does not depend on any axioms
'Madhyamaka.Ch24V30.missing_truth_no_dharma' does not depend on any axioms
'Madhyamaka.Ch24V30.incomplete_has_missing' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V30.absence_not_all_absent' depends on axioms: [propext]
'Madhyamaka.Ch24V30.sound_report' does not depend on any axioms
'Madhyamaka.Ch24V30.absence_no_sound_report' does not depend on any axioms
'Madhyamaka.Ch24V30.no_valid_not_no_person' does not depend on any axioms
'Madhyamaka.Ch24V30.valid_without_report' does not depend on any axioms
'Madhyamaka.Ch24V30.report_without_valid_not_sound' does not depend on any axioms
'Madhyamaka.Ch24V30.qualification_not_permission' does not depend on any axioms
'Madhyamaka.Ch24V30.permission_needs_both' does not depend on any axioms
'Madhyamaka.Ch24V30.missing_not_absent' does not depend on any axioms
'Madhyamaka.Ch24V30.observed_false_absent' does not depend on any axioms
'Madhyamaka.Ch24V30.known_absence_sound' does not depend on any axioms
'Madhyamaka.Ch24V30.joint_each' does not depend on any axioms
'Madhyamaka.Ch24V30.each_not_joint' does not depend on any axioms
'Madhyamaka.Ch24V30.some_buddha_joint' does not depend on any axioms
'Madhyamaka.Ch24V30.joint_without_buddha' does not depend on any axioms
'Madhyamaka.Ch24V30.current_truth_needed' does not depend on any axioms
'Madhyamaka.Ch24V30.past_not_current' does not depend on any axioms
'Madhyamaka.Ch24V30.historical_bridge_not_current' does not depend on any axioms
'Madhyamaka.Ch24V30.truth_grounded_iff' does not depend on any axioms
'Madhyamaka.Ch24V30.sangha_grounded_iff' does not depend on any axioms
'Madhyamaka.Ch24V30.dharma_grounded_iff' does not depend on any axioms
'Madhyamaka.Ch24V30.buddha_grounded_iff' does not depend on any axioms
'Madhyamaka.Ch24V30.no_root_truth_no_grounded_buddha' does not depend on any axioms
'Madhyamaka.Ch24V30.no_root_sangha_no_grounded_buddha' does not depend on any axioms
'Madhyamaka.Ch24V30.root_support_monotone' does not depend on any axioms
'Madhyamaka.Ch24V30.mere_labels_not_grounded' does not depend on any axioms
'Madhyamaka.Ch24V30.weak_to_negative' does not depend on any axioms
'Madhyamaka.Ch24V30.negative_chain' does not depend on any axioms
'Madhyamaka.Ch24V30.negative_double_neg' does not depend on any axioms
'Madhyamaka.Ch24V30.double_neg_negative' does not depend on any axioms
'Madhyamaka.Ch24V30.named_but_not_qualified' does not depend on any axioms
'Madhyamaka.Ch24V30.local_bridge_not_global' does not depend on any axioms
'Madhyamaka.Ch24V30.unsupported_cycle_no_derivation' does not depend on any axioms
'Madhyamaka.Ch24V30.cycle_true_valuation' does not depend on any axioms
'Madhyamaka.Ch24V30.cycle_false_valuation' does not depend on any axioms
'Madhyamaka.Ch24V30.negative_only_chain' does not depend on any axioms
'Madhyamaka.Ch24V30.dharma_negative_double_neg' does not depend on any axioms
'Madhyamaka.Ch24V30.dharma_positive_classical' depends on axioms: [propext, Classical.choice, Quot.sound]
EXIT=0
ca0947f28f440f6c7fc793f2eaa0a2cbfe5a4a65
ceb8043cda938867021232160e2cf4fca7ee02d10d80f6de1477556b813962c6  Ch24V30.lean
```

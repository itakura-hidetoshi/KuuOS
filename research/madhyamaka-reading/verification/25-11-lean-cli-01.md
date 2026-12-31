# 第391回 25.11 直接Lean検査

- Lean 4.30.0-rc2, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc, release archive SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 確認。
- invocation: lean Ch25V11.lean; exit 0; warning 0; 50定理、40公理依存なし、10 propextのみ。sorry/admit/native_decide/新規公理なし。
- 最初の検査は6箇所の Decidable 合成失敗。有限具体例に simp で定義展開を明示し、未使用simp引数を除去、再実行成功。命題内容変更なし。
- source commit: 509cac7a3dc25bb606fc0688bb537dfedd4d83ad
- source blob: f48b121cd8c3226ad6e223f6e37d07de3469e6c7
- source sha256: 8d2b3cd23315de4a208132407bb7cc624f8f621e3b57ddd3d75ec30cc241d9b3
- GitHub commitから取得したソースと実行ソース完全一致。

## 実出力
```
"4.30.0-rc2"
'Madhyamaka.Ch25V11.opposed_symm' does not depend on any axioms
'Madhyamaka.Ch25V11.complement_opposed' does not depend on any axioms
'Madhyamaka.Ch25V11.joint_separate' does not depend on any axioms
'Madhyamaka.Ch25V11.opposed_no_joint' does not depend on any axioms
'Madhyamaka.Ch25V11.no_joint_opposed' does not depend on any axioms
'Madhyamaka.Ch25V11.opposed_iff_no_joint' does not depend on any axioms
'Madhyamaka.Ch25V11.complement_no_joint' does not depend on any axioms
'Madhyamaka.Ch25V11.separation_witness_distinct' does not depend on any axioms
'Madhyamaka.Ch25V11.separate_complements' does not depend on any axioms
'Madhyamaka.Ch25V11.complement_bool_no_joint' depends on axioms: [propext]
'Madhyamaka.Ch25V11.separate_not_sufficient' depends on axioms: [propext]
'Madhyamaka.Ch25V11.joint_distinct_attributes' does not depend on any axioms
'Madhyamaka.Ch25V11.no_blanket_opposition' does not depend on any axioms
'Madhyamaka.Ch25V11.opposed_not_cover' does not depend on any axioms
'Madhyamaka.Ch25V11.cover_not_opposed' does not depend on any axioms
'Madhyamaka.Ch25V11.joint_under_identification' does not depend on any axioms
'Madhyamaka.Ch25V11.gain_loss_opposed' does not depend on any axioms
'Madhyamaka.Ch25V11.gain_changes' does not depend on any axioms
'Madhyamaka.Ch25V11.loss_changes' does not depend on any axioms
'Madhyamaka.Ch25V11.cycle_endpoints' does not depend on any axioms
'Madhyamaka.Ch25V11.cycle_nonconstant' does not depend on any axioms
'Madhyamaka.Ch25V11.cycle_not_single_loss' does not depend on any axioms
'Madhyamaka.Ch25V11.cycle_not_single_gain' does not depend on any axioms
'Madhyamaka.Ch25V11.cycle_without_goal' depends on axioms: [propext]
'Madhyamaka.Ch25V11.cycle_with_goal' depends on axioms: [propext]
'Madhyamaka.Ch25V11.goal_without_cycle' depends on axioms: [propext]
'Madhyamaka.Ch25V11.same_trace_goal_diverges' depends on axioms: [propext]
'Madhyamaka.Ch25V11.no_trace_classifier' depends on axioms: [propext]
'Madhyamaka.Ch25V11.clashes_symm' does not depend on any axioms
'Madhyamaka.Ch25V11.same_index_reports_agree' does not depend on any axioms
'Madhyamaka.Ch25V11.sound_no_clash' does not depend on any axioms
'Madhyamaka.Ch25V11.clash_not_both_sound' does not depend on any axioms
'Madhyamaka.Ch25V11.clash_not_identify_error' depends on axioms: [propext]
'Madhyamaka.Ch25V11.diff_scope_both_sound' depends on axioms: [propext]
'Madhyamaka.Ch25V11.identical_reports_same_soundness' does not depend on any axioms
'Madhyamaka.Ch25V11.agreement_can_be_wrong' depends on axioms: [propext]
'Madhyamaka.Ch25V11.no_soundness_from_clash_label' does not depend on any axioms
'Madhyamaka.Ch25V11.compatible_none' does not depend on any axioms
'Madhyamaka.Ch25V11.compatible_exact' does not depend on any axioms
'Madhyamaka.Ch25V11.common_symm' does not depend on any axioms
'Madhyamaka.Ch25V11.compatible_some_iff' does not depend on any axioms
'Madhyamaka.Ch25V11.common_some_some' does not depend on any axioms
'Madhyamaka.Ch25V11.common_none_left' does not depend on any axioms
'Madhyamaka.Ch25V11.common_none_right' does not depend on any axioms
'Madhyamaka.Ch25V11.incompatible_opposite' does not depend on any axioms
'Madhyamaka.Ch25V11.missing_not_conflict' does not depend on any axioms
'Madhyamaka.Ch25V11.common_not_unique' does not depend on any axioms
'Madhyamaka.Ch25V11.exact_common_unique' does not depend on any axioms
'Madhyamaka.Ch25V11.compatible_joint_sound' does not depend on any axioms
'Madhyamaka.Ch25V11.compatible_individually_not_joint' does not depend on any axioms
EXIT=0
f48b121cd8c3226ad6e223f6e37d07de3469e6c7
8d2b3cd23315de4a208132407bb7cc624f8f621e3b57ddd3d75ec30cc241d9b3  Ch25V11.lean
```

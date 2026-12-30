# 24.33 — Lean CLI 検証 01

2026-12-30 JST、第373回。研究ブランチのみ。
- Lean: 4.30.0-rc2 (commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc, Linux x86_64 Release)
- 公式 archive SHA-256 照合成功: 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86
- 検査対象: [Ch24V33.lean](../lean/Ch24V33.lean)
- ソース commit: 4588005b4d35924f66f5cd6da70925202cd9c61c
- Git blob: 38f67d695805ffc06cce5bfe9e20765734fd6e77
- SHA-256: 68b5ceb92793ceed015f2c0a03661c5cebb52ebad47e828ee255e03c19cdf453
- invocation: Lean CLI Ch24V33.lean
- 45定理初稿 exit 0 (未使用変数警告2)、対照識別8追加の53定理 exit 0 (未使用変数警告1)、警告修正後 exit 0。観測健全性と実行権限の区別を追加し、定理名と反例を精密化。最終63定理 exit 0、公理なし59、propextのみ1、標準3公理3。sorry/admit/native_decide・新規公理なし。GitHubソース同一性確認済み。
- 指定遷移系および観測模型での形式定理。自性・罪福・倫理そのものの定理ではない。別runner独立認証、main統合、本番変更なし。

## 最終 CLI 出力

```text
"4.30.0-rc2"
'Madhyamaka.Ch24V33.fixed_no_generation' does not depend on any axioms
'Madhyamaka.Ch24V33.fixed_no_destruction' does not depend on any axioms
'Madhyamaka.Ch24V33.generated_refutes_fixed' does not depend on any axioms
'Madhyamaka.Ch24V33.destroyed_refutes_fixed' does not depend on any axioms
'Madhyamaka.Ch24V33.fixed_iff_no_gain_loss' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V33.gain_not_keep' does not depend on any axioms
'Madhyamaka.Ch24V33.loss_not_gain' does not depend on any axioms
'Madhyamaka.Ch24V33.keep_not_loss' does not depend on any axioms
'Madhyamaka.Ch24V33.absence_not_gain' does not depend on any axioms
'Madhyamaka.Ch24V33.gain_requires_different_state' does not depend on any axioms
'Madhyamaka.Ch24V33.loss_requires_different_state' does not depend on any axioms
'Madhyamaka.Ch24V33.four_cases' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V33.fixed_but_changes_state' does not depend on any axioms
'Madhyamaka.Ch24V33.fixed_but_action_exists' does not depend on any axioms
'Madhyamaka.Ch24V33.contrast_different_outcomes' does not depend on any axioms
'Madhyamaka.Ch24V33.contrast_distinct_actions' does not depend on any axioms
'Madhyamaka.Ch24V33.production_gain' does not depend on any axioms
'Madhyamaka.Ch24V33.maintenance_keep' does not depend on any axioms
'Madhyamaka.Ch24V33.maintenance_no_gain' does not depend on any axioms
'Madhyamaka.Ch24V33.production_not_maintenance' does not depend on any axioms
'Madhyamaka.Ch24V33.contrast_partition' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V33.contrast_refutes_global_fixed' does not depend on any axioms
'Madhyamaka.Ch24V33.maintenance_example' does not depend on any axioms
'Madhyamaka.Ch24V33.creation_example' does not depend on any axioms
'Madhyamaka.Ch24V33.gain_without_positive_contrast' does not depend on any axioms
'Madhyamaka.Ch24V33.same_action_nondeterministic_contrast' does not depend on any axioms
'Madhyamaka.Ch24V33.authorized_outcome' does not depend on any axioms
'Madhyamaka.Ch24V33.contrast_not_permission' does not depend on any axioms
'Madhyamaka.Ch24V33.missing_not_false' does not depend on any axioms
'Madhyamaka.Ch24V33.missing_not_true' does not depend on any axioms
'Madhyamaka.Ch24V33.negative_not_missing' does not depend on any axioms
'Madhyamaka.Ch24V33.positive_not_negative' does not depend on any axioms
'Madhyamaka.Ch24V33.missing_compatible_both' does not depend on any axioms
'Madhyamaka.Ch24V33.observed_false_excludes_true' does not depend on any axioms
'Madhyamaka.Ch24V33.same_endpoints_distinct_event' does not depend on any axioms
'Madhyamaka.Ch24V33.endpoints_no_attribution_decoder' does not depend on any axioms
'Madhyamaka.Ch24V33.same_event_changed_label' does not depend on any axioms
'Madhyamaka.Ch24V33.equal_label_not_equal_event' does not depend on any axioms
'Madhyamaka.Ch24V33.no_contrast_if_all_outcomes_same' does not depend on any axioms
'Madhyamaka.Ch24V33.robust_contrast' does not depend on any axioms
'Madhyamaka.Ch24V33.robust_distinct_actions' does not depend on any axioms
'Madhyamaka.Ch24V33.robust_requires_nonempty_actual' does not depend on any axioms
'Madhyamaka.Ch24V33.robust_requires_nonempty_baseline' does not depend on any axioms
'Madhyamaka.Ch24V33.deterministic_contrast_robust' does not depend on any axioms
'Madhyamaka.Ch24V33.possible_contrast_not_robust' does not depend on any axioms
'Madhyamaka.Ch24V33.actual_observations_equal' does not depend on any axioms
'Madhyamaka.Ch24V33.table_deterministic' does not depend on any axioms
'Madhyamaka.Ch24V33.spontaneous_deterministic' does not depend on any axioms
'Madhyamaka.Ch24V33.same_actual_different_counterfactual' does not depend on any axioms
'Madhyamaka.Ch24V33.actual_reading_same' does not depend on any axioms
'Madhyamaka.Ch24V33.counterfactual_different' does not depend on any axioms
'Madhyamaka.Ch24V33.no_actual_decoder' does not depend on any axioms
'Madhyamaka.Ch24V33.baseline_separates' does not depend on any axioms
'Madhyamaka.Ch24V33.sound_observed_gain' does not depend on any axioms
'Madhyamaka.Ch24V33.sound_observed_keep' does not depend on any axioms
'Madhyamaka.Ch24V33.all_missing_sound' does not depend on any axioms
'Madhyamaka.Ch24V33.no_true_reading_without_sound' does not depend on any axioms
'Madhyamaka.Ch24V33.missing_before_compatible_gain' depends on axioms: [propext]
'Madhyamaka.Ch24V33.missing_before_compatible_keep' does not depend on any axioms
'Madhyamaka.Ch24V33.executed_not_allowed' does not depend on any axioms
'Madhyamaka.Ch24V33.allowed_not_executed' does not depend on any axioms
'Madhyamaka.Ch24V33.receipt_requires_both' does not depend on any axioms
'Madhyamaka.Ch24V33.execution_with_same_endpoint' does not depend on any axioms
EXIT=0
38f67d695805ffc06cce5bfe9e20765734fd6e77
68b5ceb92793ceed015f2c0a03661c5cebb52ebad47e828ee255e03c19cdf453  Ch24V33.lean
```

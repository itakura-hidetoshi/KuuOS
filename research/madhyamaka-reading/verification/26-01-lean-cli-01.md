# 26.1 Lean CLI 01（第405回）

- 状態: passed_lean_cli
- Lean 4.30.0-rc2, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc
- 公式配布 tar.zst SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功。
- 実行: `lean -DwarningAsError=true Ch26V01.lean` (import Lean)
- 終了コード 0、51定理、50公理なし、1標準三公理。禁止公理なし。GitHub固定コミット読戻し一致。
- source commit abb37301de29252e50189c85c3704b39778322ec, blob 09b649220565841fe9011afb47045787ef474f05, SHA256 e511d44420f038e11dda5e8776e2290e6fadbecd626ddae28392b4befecd3464
- 合成模型のみ。本番・mathlib全体・別runner CIを検査したものではない。

実出力:
```text
"4.30.0-rc2"
'Madhyamaka.Ch26V01.collision_no_joint' does not depend on any axioms
'Madhyamaka.Ch26V01.accurate_requires_injective' does not depend on any axioms
'Madhyamaka.Ch26V01.full_obs_bad_est' does not depend on any axioms
'Madhyamaka.Ch26V01.accurate_identity' does not depend on any axioms
'Madhyamaka.Ch26V01.nonempty_obs_can_collide' does not depend on any axioms
'Madhyamaka.Ch26V01.missing_not_error' does not depend on any axioms
'Madhyamaka.Ch26V01.missing_not_correct' does not depend on any axioms
'Madhyamaka.Ch26V01.error_not_missing' does not depend on any axioms
'Madhyamaka.Ch26V01.correct_not_error' does not depend on any axioms
'Madhyamaka.Ch26V01.error_not_correct' does not depend on any axioms
'Madhyamaka.Ch26V01.missing_error_correct_exhaustive' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch26V01.same_observation_history_difference' does not depend on any axioms
'Madhyamaka.Ch26V01.extra_observation_retains' does not depend on any axioms
'Madhyamaka.Ch26V01.separating_extra_repairs' does not depend on any axioms
'Madhyamaka.Ch26V01.wrong_iff' does not depend on any axioms
'Madhyamaka.Ch26V01.correct_no_wrong' does not depend on any axioms
'Madhyamaka.Ch26V01.no_feasible_stops_form' does not depend on any axioms
'Madhyamaka.Ch26V01.independent_goal_activity' does not depend on any axioms
'Madhyamaka.Ch26V01.correct_still_ordinary' does not depend on any axioms
'Madhyamaka.Ch26V01.correct_habit_persists' does not depend on any axioms
'Madhyamaka.Ch26V01.scoped_correct_stops' does not depend on any axioms
'Madhyamaka.Ch26V01.scoped_ordinary_continues' does not depend on any axioms
'Madhyamaka.Ch26V01.wrong_not_enough_goal' does not depend on any axioms
'Madhyamaka.Ch26V01.wrong_not_enough_feasibility' does not depend on any axioms
'Madhyamaka.Ch26V01.necessary_form_exact' does not depend on any axioms
'Madhyamaka.Ch26V01.form_when_wrong_goal' does not depend on any axioms
'Madhyamaka.Ch26V01.wrong_removal_effect' does not depend on any axioms
'Madhyamaka.Ch26V01.belief_change_held_by_habit' does not depend on any axioms
'Madhyamaka.Ch26V01.same_belief_diff_goal' does not depend on any axioms
'Madhyamaka.Ch26V01.same_belief_diff_feasibility' does not depend on any axioms
'Madhyamaka.Ch26V01.same_belief_diff_habit' does not depend on any axioms
'Madhyamaka.Ch26V01.same_action_same_outcome' does not depend on any axioms
'Madhyamaka.Ch26V01.different_outcome_requires_action_change' does not depend on any axioms
'Madhyamaka.Ch26V01.action_change_sufficient_if_separating' does not depend on any axioms
'Madhyamaka.Ch26V01.action_change_not_outcome' does not depend on any axioms
'Madhyamaka.Ch26V01.same_action_different_external' does not depend on any axioms
'Madhyamaka.Ch26V01.same_action_different_world' does not depend on any axioms
'Madhyamaka.Ch26V01.observation_change_not_policy' does not depend on any axioms
'Madhyamaka.Ch26V01.first_formation' does not depend on any axioms
'Madhyamaka.Ch26V01.first_latches' does not depend on any axioms
'Madhyamaka.Ch26V01.corrected_state_still_formed' does not depend on any axioms
'Madhyamaka.Ch26V01.direct_reset_stops_with_correct_belief' does not depend on any axioms
'Madhyamaka.Ch26V01.latch_persists_after_no_action' does not depend on any axioms
'Madhyamaka.Ch26V01.correction_is_not_habit_reset' does not depend on any axioms
'Madhyamaka.Ch26V01.gate_cessation' does not depend on any axioms
'Madhyamaka.Ch26V01.gate_not_sufficient' does not depend on any axioms
'Madhyamaka.Ch26V01.alt_contributes' does not depend on any axioms
'Madhyamaka.Ch26V01.alt_removal_not_sufficient' does not depend on any axioms
'Madhyamaka.Ch26V01.alt_joint_removal' does not depend on any axioms
'Madhyamaka.Ch26V01.cessation_exact_for_gate' does not depend on any axioms
'Madhyamaka.Ch26V01.cessation_exact_for_alt' does not depend on any axioms
EXIT=0
09b649220565841fe9011afb47045787ef474f05
e511d44420f038e11dda5e8776e2290e6fadbecd626ddae28392b4befecd3464  Ch26V01.lean
```

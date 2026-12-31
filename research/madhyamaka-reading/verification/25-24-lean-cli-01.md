# 25.24 Lean CLI 01（第404回）

- 状態: passed_lean_cli
- Lean 4.30.0-rc2, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc
- 公式配布 tar.zst SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功。
- 実行: `lean -DwarningAsError=true Ch25V24.lean` (import Lean)
- 初回は toy の射影を展開せず decide を実行した6定理に型検査失敗。明示展開して再実行および確認実行。
- 最終終了コード 0、52定理、49公理なし、2 Classical.choice のみ、1 propext のみ。禁止公理なし。GitHub固定コミット読戻し一致。
- source commit a2a8d7797f0757f79cb598c9934b61b6c985ff94, blob 91c00cbb3ee1393f46926102fc8a840501098e9f, SHA256 4ac6d7c6702365b10f282bc42a1c0266a92cea07293328b22a41ea25c439d373
- 証明対象は合成模型のみ。本番、mathlib全体、別runner CIを検査したものではない。

実出力:
```text
"4.30.0-rc2"
'Madhyamaka.Ch25V24.fixed_local' does not depend on any axioms
'Madhyamaka.Ch25V24.policy_local' does not depend on any axioms
'Madhyamaka.Ch25V24.fixed_policy' does not depend on any axioms
'Madhyamaka.Ch25V24.local_policy_classical' depends on axioms: [Classical.choice]
'Madhyamaka.Ch25V24.context_changes_meaning' does not depend on any axioms
'Madhyamaka.Ch25V24.context_adaptive' does not depend on any axioms
'Madhyamaka.Ch25V24.context_local' does not depend on any axioms
'Madhyamaka.Ch25V24.context_no_fixed' does not depend on any axioms
'Madhyamaka.Ch25V24.success_iff_match' does not depend on any axioms
'Madhyamaka.Ch25V24.observation_policy_is_policy' does not depend on any axioms
'Madhyamaka.Ch25V24.fixed_observation_policy' does not depend on any axioms
'Madhyamaka.Ch25V24.hidden_collision_no_policy' does not depend on any axioms
'Madhyamaka.Ch25V24.hidden_context_no_policy' does not depend on any axioms
'Madhyamaka.Ch25V24.visible_context_policy' does not depend on any axioms
'Madhyamaka.Ch25V24.policy_refinement' does not depend on any axioms
'Madhyamaka.Ch25V24.policy_fibre_condition' depends on axioms: [Classical.choice]
'Madhyamaka.Ch25V24.empty_obs_fibre' does not depend on any axioms
'Madhyamaka.Ch25V24.empty_context_local' does not depend on any axioms
'Madhyamaka.Ch25V24.empty_context_no_fixed' does not depend on any axioms
'Madhyamaka.Ch25V24.empty_context_policy' does not depend on any axioms
'Madhyamaka.Ch25V24.empty_context_nonempty_obs_no_policy' does not depend on any axioms
'Madhyamaka.Ch25V24.verified_requires_sent' does not depend on any axioms
'Madhyamaka.Ch25V24.verified_requires_receipt' does not depend on any axioms
'Madhyamaka.Ch25V24.verified_requires_decoding' does not depend on any axioms
'Madhyamaka.Ch25V24.verified_requires_perm' does not depend on any axioms
'Madhyamaka.Ch25V24.permission_not_send' does not depend on any axioms
'Madhyamaka.Ch25V24.send_not_receive' does not depend on any axioms
'Madhyamaka.Ch25V24.receive_not_decode' does not depend on any axioms
'Madhyamaka.Ch25V24.transmission_not_goal' does not depend on any axioms
'Madhyamaka.Ch25V24.intended_not_goal' does not depend on any axioms
'Madhyamaka.Ch25V24.goal_not_intended' does not depend on any axioms
'Madhyamaka.Ch25V24.silent_observation_updates' does not depend on any axioms
'Madhyamaka.Ch25V24.silence_alone_no_update' does not depend on any axioms
'Madhyamaka.Ch25V24.silence_does_not_force_success' does not depend on any axioms
'Madhyamaka.Ch25V24.speech_can_fail' does not depend on any axioms
'Madhyamaka.Ch25V24.same_outcome_different_input' does not depend on any axioms
'Madhyamaka.Ch25V24.absent_ne_nodata' does not depend on any axioms
'Madhyamaka.Ch25V24.missing_unobserved' does not depend on any axioms
'Madhyamaka.Ch25V24.complete_absent' does not depend on any axioms
'Madhyamaka.Ch25V24.complete_present' does not depend on any axioms
'Madhyamaka.Ch25V24.absent_requires_complete' depends on axioms: [propext]
'Madhyamaka.Ch25V24.nodata_ambiguous' does not depend on any axioms
'Madhyamaka.Ch25V24.benefit_success' does not depend on any axioms
'Madhyamaka.Ch25V24.success_not_benefit' does not depend on any axioms
'Madhyamaka.Ch25V24.observed_success_ambiguous' does not depend on any axioms
'Madhyamaka.Ch25V24.observed_failure_ambiguous' does not depend on any axioms
'Madhyamaka.Ch25V24.withdrawn_absent' does not depend on any axioms
'Madhyamaka.Ch25V24.unrelated_root_preserved' does not depend on any axioms
'Madhyamaka.Ch25V24.withdraw_preserves_only_live' does not depend on any axioms
'Madhyamaka.Ch25V24.alternative_root_survives' does not depend on any axioms
'Madhyamaka.Ch25V24.unique_root_retracted' does not depend on any axioms
'Madhyamaka.Ch25V24.supported_iff_independent' does not depend on any axioms
EXIT=0
91c00cbb3ee1393f46926102fc8a840501098e9f
4ac6d7c6702365b10f282bc42a1c0266a92cea07293328b22a41ea25c439d373  Ch25V24.lean
```

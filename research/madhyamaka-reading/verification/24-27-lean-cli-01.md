# 24.27 実 Lean CLI 検査 01

- 2026-12-30 JST
- Lean 4.30.0-rc2 (commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc, x86_64-linux)
- 公式アーカイブ SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 一致
- 実行: `lean Ch24V27.lean`、終了0。
- [ソース固定コミット](https://github.com/itakura-hidetoshi/KuuOS/blob/1599b3ff61ae661f9db7084f6f25998c1899ab4a/research/madhyamaka-reading/lean/Ch24V27.lean)
- blob a183181843c332b50a105d9fceb843ffbed44e5f
- SHA-256 3233291b8aa8b1a34509d4f726ed0d6a9246ad71133073bf0b887c0f56540141
- 初回35定理は Decidable 合成失敗（exit 1）、履歴と強到達追加後は win_zero 推論失敗（exit 1）。最終版44定理すべて実検査成功。途中の sorryAx は失敗時の補完であり最終公理監査にはない。
- 公理なし39、propextのみ2、propext/Quot.sound 1、標準3公理2。新規公理・sorry・admit・native_decide なし。
- CI・別runner・本番統合は未実行。本研究専用ブランチへ追記のみ。
- 代替経路のChatGPT講評取得済み（定性的）。独立形式認証ではない。

```text
"4.30.0-rc2"
'Madhyamaka.Ch24V27.no_gain_path' does not depend on any axioms
'Madhyamaka.Ch24V27.no_gain_iff_paths' does not depend on any axioms
'Madhyamaka.Ch24V27.no_gain_no_new' does not depend on any axioms
'Madhyamaka.Ch24V27.fixed_no_gain' does not depend on any axioms
'Madhyamaka.Ch24V27.no_gain_and' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V27.no_gain_or' does not depend on any axioms
'Madhyamaka.Ch24V27.none_retained' does not depend on any axioms
'Madhyamaka.Ch24V27.all_acts_no_gain' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V27.fruit_needs_bridge' does not depend on any axioms
'Madhyamaka.Ch24V27.fruit_path_block' does not depend on any axioms
'Madhyamaka.Ch24V27.independent_fruit_freeze' does not depend on any axioms
'Madhyamaka.Ch24V27.joint_implies_individual' does not depend on any axioms
'Madhyamaka.Ch24V27.fork_left' does not depend on any axioms
'Madhyamaka.Ch24V27.fork_right' does not depend on any axioms
'Madhyamaka.Ch24V27.fork_no_joint' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V27.fixed_seeing' does not depend on any axioms
'Madhyamaka.Ch24V27.cut_can_grow' does not depend on any axioms
'Madhyamaka.Ch24V27.seeing_not_enough' does not depend on any axioms
'Madhyamaka.Ch24V27.absent_acts' does not depend on any axioms
'Madhyamaka.Ch24V27.fruits_not_excluded_without_bridge' depends on axioms: [propext]
'Madhyamaka.Ch24V27.recognition_not_cut' does not depend on any axioms
'Madhyamaka.Ch24V27.cut_not_cessation' does not depend on any axioms
'Madhyamaka.Ch24V27.training_not_fruit' does not depend on any axioms
'Madhyamaka.Ch24V27.label_not_fruit' does not depend on any axioms
'Madhyamaka.Ch24V27.cessation_not_recognized' does not depend on any axioms
'Madhyamaka.Ch24V27.observed_stop_not_stable' does not depend on any axioms
'Madhyamaka.Ch24V27.common_worldwise' does not depend on any axioms
'Madhyamaka.Ch24V27.empty_not_common' does not depend on any axioms
'Madhyamaka.Ch24V27.each_world_permitted' does not depend on any axioms
'Madhyamaka.Ch24V27.no_common_action' does not depend on any axioms
'Madhyamaka.Ch24V27.after_discriminator' does not depend on any axioms
'Madhyamaka.Ch24V27.same_observation_no_policy' does not depend on any axioms
'Madhyamaka.Ch24V27.common_refine' does not depend on any axioms
'Madhyamaka.Ch24V27.authority_separate' does not depend on any axioms
'Madhyamaka.Ch24V27.common_not_authorized' does not depend on any axioms
'Madhyamaka.Ch24V27.reach_trans' does not depend on any axioms
'Madhyamaka.Ch24V27.prior_no_gain' does not depend on any axioms
'Madhyamaka.Ch24V27.historical_fruit_block' does not depend on any axioms
'Madhyamaka.Ch24V27.prior_not_current' does not depend on any axioms
'Madhyamaka.Ch24V27.prior_reachable' does not depend on any axioms
'Madhyamaka.Ch24V27.win_zero' does not depend on any axioms
'Madhyamaka.Ch24V27.win_has_possible_path' does not depend on any axioms
'Madhyamaka.Ch24V27.risky_possible' does not depend on any axioms
'Madhyamaka.Ch24V27.risky_not_strong' depends on axioms: [propext]
EXIT=0
a183181843c332b50a105d9fceb843ffbed44e5f
3233291b8aa8b1a34509d4f726ed0d6a9246ad71133073bf0b887c0f56540141  Ch24V27.lean
```

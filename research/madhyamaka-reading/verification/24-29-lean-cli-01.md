# 24.29 実Lean CLI検査01
- 2026-12-30 JST
- Lean v4.30.0-rc2 commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc
- 公式archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 一致
- `lean Ch24V29.lean` exit0
- [固定ソース](https://github.com/itakura-hidetoshi/KuuOS/blob/817fcba0ac6d5c4eedab41332007cac2dc0df232/research/madhyamaka-reading/lean/Ch24V29.lean)
- blob 1af73156a2d4caa4d5695640f1e8b15ea7240f30, SHA256 c9b5b0fb72af7543ad95a9db3896c6ef1be8692313be030b093bab46cc46b7b9
- 初版37定理成功、unused variable警告1。追加後47定理で移送の前提適用漏れexit1、修正・lint対応後47定理exit0。公理なし44、Classical.choiceのみ1、propextのみ2。新規公理・sorry/admit/native_decideなし。失敗時のsorryAxは最終版に含まない。
- 独立講評取得、定性的。CI・別runner・本番統合なし、専用研究ブランチ追記。

```text
"4.30.0-rc2"
'Madhyamaka.Ch24V29.actual_absent_no_attained' does not depend on any axioms
'Madhyamaka.Ch24V29.possible_absent_no_actual' does not depend on any axioms
'Madhyamaka.Ch24V29.possible_absent_no_toward' does not depend on any axioms
'Madhyamaka.Ch24V29.role_cases' does not depend on any axioms
'Madhyamaka.Ch24V29.any_role_iff' does not depend on any axioms
'Madhyamaka.Ch24V29.no_roles_no_community' does not depend on any axioms
'Madhyamaka.Ch24V29.no_fruit_no_roles' does not depend on any axioms
'Madhyamaka.Ch24V29.no_fruit_no_community' does not depend on any axioms
'Madhyamaka.Ch24V29.coverage_has_any' does not depend on any axioms
'Madhyamaka.Ch24V29.assign_coverage' does not depend on any axioms
'Madhyamaka.Ch24V29.coverage_assignment' depends on axioms: [Classical.choice]
'Madhyamaka.Ch24V29.distinct_coverage' does not depend on any axioms
'Madhyamaka.Ch24V29.approach_sound' does not depend on any axioms
'Madhyamaka.Ch24V29.absent_actual_with_toward' does not depend on any axioms
'Madhyamaka.Ch24V29.toward_not_attainment' does not depend on any axioms
'Madhyamaka.Ch24V29.no_possible_without_bridge' does not depend on any axioms
'Madhyamaka.Ch24V29.toward_bridge_fails' does not depend on any axioms
'Madhyamaka.Ch24V29.label_not_qualification' does not depend on any axioms
'Madhyamaka.Ch24V29.unsupported_no_role' does not depend on any axioms
'Madhyamaka.Ch24V29.community_bridge_required' does not depend on any axioms
'Madhyamaka.Ch24V29.one_actor_covers_eight' does not depend on any axioms
'Madhyamaka.Ch24V29.eight_coverage_not_community' does not depend on any axioms
'Madhyamaka.Ch24V29.eight_roles_not_eight_distinct' depends on axioms: [propext]
'Madhyamaka.Ch24V29.two_persons_cover' does not depend on any axioms
'Madhyamaka.Ch24V29.two_persons_no_distinct' does not depend on any axioms
'Madhyamaka.Ch24V29.joint_coverage' does not depend on any axioms
'Madhyamaka.Ch24V29.individual_not_joint' does not depend on any axioms
'Madhyamaka.Ch24V29.no_gain_existing_role' does not depend on any axioms
'Madhyamaka.Ch24V29.each_role_some_world' does not depend on any axioms
'Madhyamaka.Ch24V29.no_joint_world' does not depend on any axioms
'Madhyamaka.Ch24V29.joint_world_each_role' does not depend on any axioms
'Madhyamaka.Ch24V29.candidate_goal_nonempty' does not depend on any axioms
'Madhyamaka.Ch24V29.goal_empty_no_candidate' does not depend on any axioms
'Madhyamaka.Ch24V29.candidate_not_current' does not depend on any axioms
'Madhyamaka.Ch24V29.nonempty_goal_not_candidate' does not depend on any axioms
'Madhyamaka.Ch24V29.role_needs_authority' does not depend on any axioms
'Madhyamaka.Ch24V29.role_not_authority' depends on axioms: [propext]
'Madhyamaka.Ch24V29.sound_report_valid_role' does not depend on any axioms
'Madhyamaka.Ch24V29.no_roles_no_sound_reports' does not depend on any axioms
'Madhyamaka.Ch24V29.imaginary_report_unsound' does not depend on any axioms
'Madhyamaka.Ch24V29.shared_unique_actor_obstruction' does not depend on any axioms
'Madhyamaka.Ch24V29.role_transport_coverage' does not depend on any axioms
'Madhyamaka.Ch24V29.role_transport_distinct' does not depend on any axioms
'Madhyamaka.Ch24V29.split_distinct' does not depend on any axioms
'Madhyamaka.Ch24V29.merged_transport' does not depend on any axioms
'Madhyamaka.Ch24V29.merged_covers' does not depend on any axioms
'Madhyamaka.Ch24V29.merged_not_distinct' does not depend on any axioms
EXIT=0
1af73156a2d4caa4d5695640f1e8b15ea7240f30
c9b5b0fb72af7543ad95a9db3896c6ef1be8692313be030b093bab46cc46b7b9  Ch24V29.lean
```

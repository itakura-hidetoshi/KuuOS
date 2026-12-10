# 06.03 Lean Web 検査

- 2026-12-10 JST、公式 [Lean Web](https://live.lean-lang.org/) の Latest Mathlib / Lean v4.37.0-rc2。
- 対象 [Ch06V03SimultaneousSupport.lean](../lean/Ch06V03SimultaneousSupport.lean)。エディタ読み戻しと一致、UTF-8・最終 LF 込み 78 行／3,116 bytes。
- SHA-256: `649fe9193910612b4d2f7b94ffcba769d2e0558c7970a694f29279047de63cb1`。Git blob: `d271d79749068c28aabf74dc8528a49b81ce32fb`。
- EOF `MathlibDemo.lean:79:0`。All Messages は情報8、警告0、エラー0。次の8定理それぞれの `#print axioms` は公理依存なし。
  - `Ch06V03.no_strict_production_at_same_time`
  - `Ch06V03.roles_depend_within_joint_event`
  - `Ch06V03.reciprocal_requirement_does_not_make_roles_exist`
  - `Ch06V03.same_time_and_joint_roles_are_compatible`
  - `Ch06V03.no_pairwise_edge_does_not_exclude_shared_input`
  - `Ch06V03.mere_birth_does_not_entail_persistence`
  - `Ch06V03.permanence_blocks_release_if_release_requires_cessation`
  - `Ch06V03.no_pair_to_permanence_without_additional_rule`
- 合成模型の検査のみ。OS終了コード・独立CIは取得せず、本文解釈や実際の因果は検証対象外。

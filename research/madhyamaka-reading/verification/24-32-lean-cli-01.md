# 24.32 — Lean CLI 検証 01

2026-12-30 JST、第372回。研究ブランチのみ。

- Lean: 4.30.0-rc2 (commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc, x86_64 Linux Release)
- 公式配布 archive SHA-256 照合成功: 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86
- 検査対象: [Ch24V32.lean](../lean/Ch24V32.lean)
- ソース commit: 3eaf29ee20df6e70348541e5f0a5931fd06ca798
- Git blob: 2d77c2534d09038b75ded469cd50eee58c088c41
- SHA-256: cef9a4e91611b99b679e41044079a057183d9ef2ca434b5e2686e0bac5611ee8
- invocation: Lean CLI Ch24V32.lean
- 初稿31定理: 型推論と decidability の3箇所で失敗。述語明示、定義展開により31定理成功。
- 新規境界脱出4定理追加時の初稿は Core で未対応の by_contra により失敗。Classical.byContradiction 明示に修正。
- 最終 exit 0、35定理。公理なし31、propext 2、propext/Quot.sound 1、標準3公理 1。sorry/admit/native_decide・追加公理なし。GitHubソースの同一性確認済み。
- これは自性・仏性の教義の証明ではなく、有限到達関係・目標述語・行動許可の指定模型での定理。別runner独立認証、main統合、実運用変更なし。

## 最終 CLI 出力

```text
"4.30.0-rc2"
'Madhyamaka.Ch24V32.reach_trans' does not depend on any axioms
'Madhyamaka.Ch24V32.closed_reach' does not depend on any axioms
'Madhyamaka.Ch24V32.nonqualification_no_reach' does not depend on any axioms
'Madhyamaka.Ch24V32.fixed_no_gain' does not depend on any axioms
'Madhyamaka.Ch24V32.actual_gain_refutes_fixed' does not depend on any axioms
'Madhyamaka.Ch24V32.no_possible_iff_reachable_nonqualification' does not depend on any axioms
'Madhyamaka.Ch24V32.reachable_closed' does not depend on any axioms
'Madhyamaka.Ch24V32.obstacle_iff' does not depend on any axioms
'Madhyamaka.Ch24V32.reach_mono' does not depend on any axioms
'Madhyamaka.Ch24V32.possible_mono' does not depend on any axioms
'Madhyamaka.Ch24V32.obstruction_survives_extension' does not depend on any axioms
'Madhyamaka.Ch24V32.repair_crosses_obstacle' does not depend on any axioms
'Madhyamaka.Ch24V32.repair_witness' does not depend on any axioms
'Madhyamaka.Ch24V32.goal_change_not_transition' does not depend on any axioms
'Madhyamaka.Ch24V32.authorized_physical' does not depend on any axioms
'Madhyamaka.Ch24V32.authorized_possible_physical' does not depend on any axioms
'Madhyamaka.Ch24V32.effort_reach' does not depend on any axioms
'Madhyamaka.Ch24V32.effort_under_barrier' does not depend on any axioms
'Madhyamaka.Ch24V32.repeated_effort' does not depend on any axioms
'Madhyamaka.Ch24V32.win_possible' does not depend on any axioms
'Madhyamaka.Ch24V32.persistent_selfloop_no_win' depends on axioms: [propext]
'Madhyamaka.Ch24V32.initial_nonqualification' does not depend on any axioms
'Madhyamaka.Ch24V32.old_no_gain' does not depend on any axioms
'Madhyamaka.Ch24V32.new_gain' does not depend on any axioms
'Madhyamaka.Ch24V32.extension_preserves_old' does not depend on any axioms
'Madhyamaka.Ch24V32.no_fixed_essential_nonqualification' does not depend on any axioms
'Madhyamaka.Ch24V32.arbitrary_effort_without_gain' does not depend on any axioms
'Madhyamaka.Ch24V32.possible_but_no_guarantee' depends on axioms: [propext]
'Madhyamaka.Ch24V32.physical_not_authorized' does not depend on any axioms
'Madhyamaka.Ch24V32.local_no_global_invariance' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V32.changed_evaluation_no_old_gain' does not depend on any axioms
'Madhyamaka.Ch24V32.old_reach_if_no_new_exit' does not depend on any axioms
'Madhyamaka.Ch24V32.new_goal_requires_new_exit' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V32.new_exit_not_old_edge' does not depend on any axioms
'Madhyamaka.Ch24V32.no_gain_on_restricted_support' does not depend on any axioms
EXIT=0
2d77c2534d09038b75ded469cd50eee58c088c41
cef9a4e91611b99b679e41044079a057183d9ef2ca434b5e2686e0bac5611ee8  Ch24V32.lean
```

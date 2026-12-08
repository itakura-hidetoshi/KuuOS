# 02.08 実Lean検査記録

- 実施日：2026-12-08 JST。対象：[Ch02V08CaseCoverage.lean](../lean/Ch02V08CaseCoverage.lean)、78行・2714バイト。
- [Lean Web](https://live.lean-lang.org/) の `Latest Mathlib with Lean v4.37.0-rc2`。専用エディタから全文を再コピーして投入ソースと一致。SHA-256 `d8f6f09b7da5087b27ed3076927d2d00b68fc1dee08be16c0060719ae755312f`、Git blob `7845f4eb1eee62172b8efeb8dc25d27955c76d7d`。
- Infoview の All Messages：情報診断8件、警告0、エラー0。次の8定理の `#print axioms` がいずれも公理に依存しないと表示した。

- `Ch02V08.no_candidate_of_covered_branches`
- `Ch02V08.exclusive_cover_allows_candidate`
- `Ch02V08.branch_exclusions_need_coverage`
- `Ch02V08.ordinary_role_not_globally_excluded`
- `Ch02V08.role_not_transportable`
- `Ch02V08.unknown_agrees_with_both_truth_values`
- `Ch02V08.unknown_does_not_force_false`
- `Ch02V08.unknown_does_not_force_true`

ローカルLeanの終了コード、別runner CI、既存KuuOSの固定ツールチェーンでの検証は取得していない。対象は合成命題であり、偈の解釈や実在する運動の判定は認証していない。

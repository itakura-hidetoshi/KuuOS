# 10.08 — Lean Web 単体検査 01

[最終ソース](../lean/Ch10V08MutualConstraint.lean)をエディタから再コピーして照合。UTF-8、2,429 B、LF 79、Git blob `a54cdbf78cd33358003bbe9bcdcf7bbc045e641b`、SHA-256 `2088ef724f0514a49f7db4c008a216a200dbf8918a730775a38a887593080090`。Latest Mathlib / Lean `v4.37.0-rc2`。観測：`Lean Web MathlibDemo.lean EOF 80:0; All Messages 10 info, 0 warning, 0 error`。

以下10定理で公理依存なしを個別に観測した。
- `Ch10V08MutualConstraint.joint_commit`
- `Ch10V08MutualConstraint.no_commit_without_external_enable`
- `Ch10V08MutualConstraint.commit_cannot_end_in_a_half_state`
- `Ch10V08MutualConstraint.mutual_iff_equal`
- `Ch10V08MutualConstraint.both_active`
- `Ch10V08MutualConstraint.both_inactive`
- `Ch10V08MutualConstraint.no_strict_mutual_rank`
- `Ch10V08MutualConstraint.mutual_does_not_force_activation`
- `Ch10V08MutualConstraint.one_way_rank_does_not_reverse`
- `Ch10V08MutualConstraint.consistent_without_mutual_prior_rank`

初回の7定理版も EOF 60:0、情報7、警告・エラー0、公理依存なしを観測。初回入力のSHA-256は `f7d199f2744016d3250dea61e8644e012ac945bfdc89810493f1ca901e6b9452`。講評に従って共同確定規則を足し、上記最終バイトを再検査した。講評中の別のサンプルコードは対象外。CLI終了値、CI、別runner、正本固定Leanの結果ではない。原典の証明ではなく、相互含意、順位、別に定義した遷移を区別する合成模型。

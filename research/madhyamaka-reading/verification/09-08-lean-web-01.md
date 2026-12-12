# 09.08-lean-web-01 — Lean Web 単体検査

- 日付：2026-12-13 JST。対象：[合成Lean本文](../lean/Ch09V08RoleAndRoute.lean)。講評後の版。
- [Lean Web](https://live.lean-lang.org/) の版選択：Latest Mathlib with Lean v4.37.0-rc2。単一エディタ `MathlibDemo.lean` に入力し、末尾 127:0 で All Messages を確認。
- 最終結果：11 info、0 warning、0 error。指定11宣言の `#print axioms` は全て依存公理なし（`sorryAx` なし）。初稿の型診断は、補助述語の展開を明示し、経路の条件を有限の真偽表にして解消。ここに記録するのは最終本文のみの結果。
- エディタから全選択で再取得し投入本文と一致。UTF-8 5,674 B、LF 126、末尾改行あり。Git blob `0c7e72cd032d9eed8148b43982d3fe012c0d11e9`、SHA-256 `1b84a953c93261fc8bd27ff53ff3deade8c8d802b46cc69e31d78636d928b0bc`。
- 独立CI、CLI終了コード、リポジトリ全体の型検査は未取得。注釈解釈や知覚理論の正しさの認証ではない。

## 公理診断した宣言（全て空集合）

- `Madhyamaka.Ch09V08.same_bearer_different_local_roles`
- `Madhyamaka.Ch09V08.role_bridge_conflicts_with_local_negative`
- `Madhyamaka.Ch09V08.route_bridge_conflicts_with_local_negative`
- `Madhyamaka.Ch09V08.unchanged_person_can_lack_cross_route`
- `Madhyamaka.Ch09V08.pure_route_change_already_breaks_the_bridge`
- `Madhyamaka.Ch09V08.same_bearer_does_not_determine_candidate_precedence`
- `Madhyamaka.Ch09V08.same_observations_do_not_decide_independence_even_when_prior`
- `Madhyamaka.Ch09V08.remembered_role_does_not_assert_current_action`
- `Madhyamaka.Ch09V08.prior_independence_does_not_grant_route_freedom`
- `Madhyamaka.Ch09V08.nonubiquitous_stationary_bearer_can_relate_to_both_routes`
- `Madhyamaka.Ch09V08.missing_route_observation_is_not_documented_failure`

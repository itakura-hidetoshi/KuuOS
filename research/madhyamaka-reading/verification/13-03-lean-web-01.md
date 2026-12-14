# 13.03 — Lean Web 単体検査

2026-12-15 JST。Lean Web MathlibDemo.lean EOF 33:0; All Messages 4 info, 0 warning, 0 error。Lean v4.37.0-rc2。

- ソース：[`lean/Ch13V3ChangeAndGround.lean`](../lean/Ch13V3ChangeAndGround.lean)（1140 bytes、Git blob `5c5721292ece87650ffdfbbcbf73c7540dd84170`）。
- SHA-256：`41b67bba33e3275544d794c14b404edf737ab863c62619965926df5a1aa349a7`。エディタからコピーした全文と投入文字列の一致を確認。
- `#print axioms`：`change_refutes_constant_factor`、`change_coexists_with_same_label`、`distinct_states_may_look_the_same`、`constant_state_with_changing_context` の4件すべてに公理依存なしと表示。
- Web IDEでの単体検査。終了コード、正本固定環境での再実行、独立CI、公理監査の独立再現は未取得。『中論』の証明ではない。

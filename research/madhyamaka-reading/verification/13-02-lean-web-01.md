# 13.02 — Lean Web 単体検査

2026-12-15 JST。Lean Web MathlibDemo.lean EOF 34:0; All Messages 3 info, 0 warning, 0 error。Lean v4.37.0-rc2。

- ソース：[`lean/Ch13V2DeceptionScope.lean`](../lean/Ch13V2DeceptionScope.lean)（1040 bytes、Git blob `eed9bf766f8f0e89c2a0b55752447432c2d7af82`）。
- SHA-256：`b47089ba0bc4785134db3f091bf1a8621f2b092cced533a319d2377df68a19c5`。エディタからコピーした全文と投入文字列の一致を確認。
- `#print axioms` の実表示：
  - `appearance_only_has_no_own_ground`：`propext`, `Classical.choice`
  - `absence_of_own_ground_does_not_determine_appearance`：`propext`, `Classical.choice`
  - `appearance_without_ground_excludes_intrinsic`：`propext`, `Classical.choice`
- Web IDEの診断であり、プロセス終了コード、正本固定環境での実行、CI、公理依存の独立認証は未取得。『中論』の命題の証明ではない。

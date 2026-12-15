# 14.03 Lean 単体検査 01

2026-12-15 JST。Lean Web / Latest Mathlib / Lean v4.37.0-rc2。初版4件に公理依存なし。講評後、観測値・別異性・実際の成立を分け、最終版を再検査。入力全体のコピーと候補文字列が一致し、All Messages は情報5・警告0・エラー0。CLIの終了コードは取得していない。

- [最終ソース](../lean/Ch14V3Difference.lean) 1564 bytes、Git blob `aa2f8bca71535916b082a2baabe6ec9e29b328c9`、SHA-256 `b924f904b9c534a76fefb45c03ed8f14eb7e8c574cb609282085d0f46527f55c`。
- `#print axioms` 全5件：`no_join_without_distinction`、`distinction_not_sufficient`、`one_readout_two_outcomes`、`same_label_can_be_admissible`、`admissible_not_necessarily_occurred` はすべて公理依存なし。
- 原典の哲学的主張の証明でも、空OSの実行環境の検証でもない。

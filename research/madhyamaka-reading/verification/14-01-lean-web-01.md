# 14.01 Lean 単体検査 01

2026-12-15 JST。Lean Web の Latest Mathlib / Lean v4.37.0-rc2。編集中の全入力をコピーして提出候補の文字列と一致を確認。All Messages は情報 4、警告 0、エラー 0。ブラウザによる検査のため CLI 終了コードは取得していない。

- ソース：[Ch14V1Contact.lean](../lean/Ch14V1Contact.lean)、1394 bytes、Git blob `73fc6d137a2670972ddfac23ed15e8893ebfe135`、SHA-256 `137784ebce8945497a1f75869377d6a9a3f3a3d63b0746b6fa0d13fcef0975eb`。
- `#print axioms`：`three_pairs`、`no_shared_context`、`triple_gives_pairs`、`no_shared_context_not_no_report` の全4件が `[propext, Classical.choice]`。新規公理・sorry 不使用。
- 合成模型の単体検査のみ。原典の解釈・実運用の検証ではない。

# 07.26 Lean Web 単体検査

- 検査日：2026-12-12 JST。
- 対象：[Ch07V26ScopedGrounding.lean](../lean/Ch07V26ScopedGrounding.lean)。UTF-8 2992 bytes、LF 91個、末尾改行あり。
- SHA-256：`71b658f7ca149660598f47a522f6990c6dbaa05d377363257012a50386788da4`。Git blob：`9da37cbced8fb1d8e551414953118f73eb9adca4`。
- 実行面：[Lean Web](https://live.lean-lang.org/)、Latest Mathlib、Lean v4.37.0-rc2。エディターからコピーしたテキストと掲載入力は同一。EOF 92:0、情報7、警告0、エラー0。CLI終了コードは未取得。
- `ranked_no_infinite_chain` と `endless_distinct_reference_chain` の依存は `propext`、`Classical.choice`、`Quot.sound`。残る5件は公理なし。最終版は `sorryAx` なし。二項循環例の初回の型推論エラーは、順位と両端を明示して修正した。
- 講評者の別コード、原典の哲学的命題、KuuOS固定ツールチェーン、CIは今回の検証対象外。

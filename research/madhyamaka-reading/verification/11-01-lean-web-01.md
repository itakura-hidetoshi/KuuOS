# 11.01 Lean Web単体検査

- [Ch11V1Ends.lean](../lean/Ch11V1Ends.lean)、2026-12-14 JST、Lean Web Latest Mathlib / Lean v4.37.0-rc2。
- エディタから再取得した文字列が検査入力に一致。UTF-8 1281 B、LF 44、Git blob `37df83e6e51b5994c600f8b47c5de75bc735eb06`、SHA-256 `53d16bec05f5e33b6f340f87cf791b09a72023865a67d00582130a4f44888227`。
- EOF `MathlibDemo.lean:45:0`、All Messages 情報5、警告0、エラー0。最終出力に sorryAx なし。

| 宣言（Ch11V1Ends） | #print axioms |
| --- | --- |
| sameOnLaterWindow | propext |
| fromZeroHasFirst | propext |
| allHasNoFirst | propext, Classical.choice, Quot.sound |
| untilZeroHasNoFirst | propext, Classical.choice, Quot.sound |
| untilZeroHasLast | propext |

ブラウザ観測のためプロセス終了コードは未取得。独立CIやプロジェクト全体の検証、原典の哲学的命題の証明ではない。

# 10.15 Lean Web単体検査

- 対象：[Ch10V15Transfer.lean](../lean/Ch10V15Transfer.lean)
- 2026-12-14 JST、Lean Web Latest Mathlib / Lean v4.37.0-rc2。
- ブラウザのエディタから再取得した検査入力を文字列で照合。UTF-8 1719 B、LF 52、Git blob `0300d56d5eddcc8a161987dd8490bfe801473400`、SHA-256 `219bf7a355bf9040ee7d78d27cb4ed0ba53aeac7e871c08ca2b140f26d332ab1`。
- EOF `MathlibDemo.lean:53:0`、All Messages 情報4、警告0、エラー0。最終入力の出力に sorryAx なし。

| 宣言（Ch10V15Transfer） | #print axioms |
| --- | --- |
| coveredRefutation | なし |
| allRefutation | なし |
| partialCanLeaveWitness | propext, Classical.choice |
| partialCannotExtend | propext, Classical.choice |

ブラウザ観測なのでプロセス終了コードを採取していない。独立CI・固定プロジェクト全体の認証ではなく合成模型の単体検査。

# 01.03　実Leanでの単体検査

- 実行環境：[公式 Lean Web](https://live.lean-lang.org/) の選択表示 Latest Mathlib with Lean v4.37.0-rc2。KuuOS固定版への接続、リポジトリ統合ビルド、CI、公的署名は未実施。Web画面にプロセス終了コードはない。
- R1のSHA-256：`e776fe79d7dee57874c768aa285a771eee911c0fb4e3929ad424b9db6a128a6c`。69:29 と 72:46 に `Option.noConfusion` の application type mismatch（宇宙レベル推論）。二つのエラーは `covered_but_missing_input` に限られ、その公理表示にはエラー回復の `sorryAx` が含まれた。候補ソースに `sorry` はない。
- R2：二つの等式について左辺を `(none : Option Nat)` と明示してから `cases` で矛盾を除去。定理の命題、入力、分類規則は変更なし。Leanエディタの全選択・コピーで提出文字列と一致。SHA-256 `8156d9a94ff224d3dbad64c7ab81bfc988324c8f91b9f5ba588ef8b22f68fd1b`、Git blob `bf84877e9f7fc10762a739fb5f89f2b200062ecc`。
- R2診断は情報5（下表の `#print axioms`）、エラー0、警告0。読解への講評は別に受領したが、公理一覧は対話の結果ではなく Lean Web の診断表示。

| 定理 | 観測した使用公理 |
| --- | --- |
| `classification` | `propext`, `Classical.choice` |
| `matched_time_suffices` | なし |
| `fired_requires_presence` | なし |
| `classification_and_presence_do_not_suffice` | `propext`, `Classical.choice` |
| `covered_but_missing_input` | `propext`, `Classical.choice` |

R2の検査は指定された有限構成の命題だけを対象とする。異なる時刻の資料をつなぐ一般則、仏教文献の解釈、本番の証拠接続は未認証。

# 01.01 Lean 4 単体型検査（2026-12-07 JST）

- 入力：コミット `8c869dd7fdabe886f1c86fe42461284751ca8689` の [Ch01V01ProjectionBarrier.lean](../lean/Ch01V01ProjectionBarrier.lean)、blob `81fc528560294f4a11a70ab79d80c1d8115a4fe7`。
- 取得UTF-8の SHA-256：`4b5c127b896d375b8be8ffe2f88842166f10f2bcf09122b6b3f2764bb3169885`。全文を公式 [Lean Web](https://live.lean-lang.org/) に入力し、エディターから全文をコピーし直して入力文字列との差分なしを確認。
- 選択された実行環境：Latest Mathlib with Lean v4.37.0-rc2。Infoview の All Messages は情報2件、エラー・警告0件。ファイル終端まで解析。署名・プロセス終了コードは提供されない。
- 25行：`projection_barrier` does not depend on any axioms。
- 26行：`observation_only_not_sufficient` does not depend on any axioms。
- `locally_warranted` も同一ファイルで型検査。個別の公理出力はなし。
- 位置づけ：Standalone Lean Web による型検査。KuuOS固定版・Lake統合・別runner・CIの認証ではない。『中論』の解釈の正否も対象外。

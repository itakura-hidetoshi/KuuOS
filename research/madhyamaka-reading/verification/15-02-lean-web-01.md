# 15.02 Lean Web 単体検査記録

2026-12-15 JST。Lean Web の Latest Mathlib with Lean v4.37.0-rc2、MathlibDemo.lean で処理。端末の終了コード・GitHub CI は観測していない。

初回入力（982 bytes、SHA-256 `5b84e834c7b050a32fba95e5fc92512266b99336331747d2747118bed58758c4`）は、定義を包んだ仮定への直接 rewrite が二箇所で失敗し、四つの公理表示には sorryAx が出た。これは失敗観測であり認証対象ではない。各連言の必要な成分を先に取り出し、その等式だけを書き換えた。命題・模型・証人は変更していない。

最終入力は全選択コピーで投稿前ソースと完全一致。1014 bytes、Git blob `8be472a7696457945092a748fa47d273dad36432`、SHA-256 `7b63d8499f320ad4fbd47e231be5545a624e2d3aacf47c4094af8a02e64e0492`。All Messages は情報四件、警告・エラーなし。

- `MMK15V2.madeFails`: 公理依存なし。
- `MMK15V2.dependenceFails`: 公理依存なし。
- `MMK15V2.stableUseDoesNotSuffice`: 公理依存なし。
- `MMK15V2.unmadeDoesNotSuffice`: 公理依存なし。

対象は独立した合成テストのみ。原典の命題や実運用について証明していない。

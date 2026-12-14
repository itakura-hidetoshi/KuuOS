# 12.04 Lean Web 単体検査

- 2026-12-14 JST。Lean v4.37.0-rc2、Lean Web。KuuOSの固定ツールチェーンやCIとは別の単体検査。
- [入力](../lean/Ch12V4SeparateWitness.lean)：1079 UTF-8 bytes、32 LF。エディタから全選択で再取得し提出原稿と一致。
- Git blob `943486a39c7e0ddcf2eab888413702a5edaa86c8`、SHA-256 `c7537cab19d3bbaa56904d8cf1787789cfcf641327a12c2e2f2d87f310342c29`。
- `MathlibDemo.lean:33:0`、All Messages: 情報3件、警告・エラーなし。CLI終了コードは取得していない。
- `#print axioms`：`noStrongWithoutSeparate` はなし。 `contextualAttributionWithoutStrong` と `positiveControl` はそれぞれ `[propext]`。追加公理宣言・sorryなし。
- 別の記録に同じ識別子があることは形而上学的な独立性を保証しない。本模型は有限データの論理関係だけを検査した。

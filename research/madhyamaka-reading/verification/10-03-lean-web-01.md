# 第136回・Lean Web 単体型検査

- 実行日：2026-12-13 JST。
- [掲載ソース](../lean/Ch10V03ExtinctionCoverage.lean)を Lean Web（Latest Mathlib with Lean v4.37.0-rc2）の仮想ファイル MathlibDemo.lean で型検査。エディタから取得した全テキストが入力と一致。
- UTF-8 2015 bytes、LF 52、EOF 53:0。SHA-256 `2753d9039a05267d084c25a6b304756921cf53635bbccfaf712a239ca97dfd76`、Git blob SHA-1 `e2facfddabd082ab13fc1140e03c4cce15394939`。
- All Messages は情報6件、警告0件、エラー0件。次の6宣言の `#print axioms` は全て依存なし。

- `Ch10V03.preserveWhenCovered`
- `Ch10V03.emptyReportMayMiss`
- `Ch10V03.fuelFreeMayExtinguish`
- `Ch10V03.differenceNotIndependence`
- `Ch10V03.noObjectNoPairedRole`
- `Ch10V03.carrierWithoutPairedRole`

終了コードはUIに表示されない。掲載ソースの単体検査であり、講評中の別候補、空OS本体の固定Lean、GitHub CI、原典の哲学または現実の消火を認証するものではない。

# 第137回・Lean Web 単体型検査

- 2026-12-13 JST、[掲載ソース](../lean/Ch10V04ObservationAndAgency.lean)を Lean Web（Latest Mathlib with Lean v4.37.0-rc2）で検査した。仮想ファイル MathlibDemo.lean のエディタから全テキストを取得し、入力と同一であることを確認。
- UTF-8 1877 bytes、LF 49、EOF 50:0、SHA-256 `479dad47227d83fc995530979099dc0befcac5745f1d189dccf395281bd0563f`、Git blob SHA-1 `0377197e4bb3cc72a117e6b49addf7aa7ebee6ad`。
- All Messages は情報6、警告0、エラー0。次の `#print axioms` は依存なし。

- `Ch10V04.sameReportDifferentAgent`
- `Ch10V04.sameReportNoAssignedAgent`
- `Ch10V04.labelNeedNotTrackCapacity`
- `Ch10V04.identifyWithBridge`
- `Ch10V04.unobservedWithoutCoverage`
- `Ch10V04.absentWithCoverage`

終了コードは表示されない。本ファイルの単体検査であり、講評中の別コード、空OS本体の固定Lean、GitHub CI・原典の哲学・実測の検査ではない。

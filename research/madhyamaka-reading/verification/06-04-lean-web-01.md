# 06.04 — Lean Web 検査記録 01

- 観測日：2026-12-10 JST
- 方式：[Lean Web](https://live.lean-lang.org/) の Latest Mathlib、Lean v4.37.0-rc2。入力後エディターから再コピーし、検査対象の全文と一致を確認。
- 対象：[Lean ソース](../lean/Ch06V04IdentityDifferenceAndLink.lean)、UTF-8 1659 バイト／LF 45、Git blob `fd1166fd70b92904d557f56d4ce6612e4e801b4b`、SHA-256 `801bcf4f4a43d71d16cce261b9b2119238b3cee065ffd5c2ccd83553a6b75005`。
- 観測結果：末尾 46:0。展開した All Messages は以下の情報6件、エラー・警告なし。

- `Madhyamaka.Ch06V04.no_join_on_identity`: does not depend on any axioms
- `Madhyamaka.Ch06V04.self_relation_example`: does not depend on any axioms
- `Madhyamaka.Ch06V04.distinct_before_without_link`: does not depend on any axioms
- `Madhyamaka.Ch06V04.distinct_after_with_link`: does not depend on any axioms
- `Madhyamaka.Ch06V04.scoped_counterexample`: does not depend on any axioms
- `Madhyamaka.Ch06V04.outside_scope_does_not_refute`: does not depend on any axioms

ブラウザ上の Lean 診断の観測であり、CLI の終了コード、独立CI、KuuOS固定ツールチェーンでの結果は取得していない。『中論』の正しさの証明ではない。

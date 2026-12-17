# 17.18 Lean Web 検査 01

- 2026-12-17 JST、Lean Web v4.37.0、エディタの All Messages と `#print axioms` による合成模型の単体検査。
- 初回の講評反映版に真偽条件の書き換えエラー1件。条件の射影を先に取り出す形に修正。最終版は情報11件、エラー・警告0件。エディタからのコピーと提出バイトは同一。
- 対象： [Ch17V18.lean](../lean/Ch17V18.lean)、3,661 bytes、SHA-256 `c9568eb360b7a320ce31cc3eb264684d59466183e38e28afcfd1cfc6e9c64b55`、Git blob `4d8c980bd3a530554327e0ea85ad9afd06085fca`。
- プロセス終了コード、CI、独立runner、署名付き受領書は取得していない。仏教教理・翻訳・運用の認証ではない。

| 定理 | 観測した公理 |
|---|---|
| `missing_condition_blocks` | なし |
| `spend_blocks_same_effect` | `propext`, `Quot.sound` |
| `missing_report_compatible_with_settled` | なし |
| `id_local_tracking_allows_duplicate` | なし |
| `scopes_disjoint` | なし |
| `transition_keeps_scope` | なし |
| `display_survives` | なし |
| `settled_no_step` | なし |
| `no_second_step` | なし |
| `same_display_different_eligibility` | なし |
| `alternative_allows_repeat` | なし |

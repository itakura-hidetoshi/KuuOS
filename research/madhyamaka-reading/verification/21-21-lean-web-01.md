# 21.21 — Lean Web 検査 01

- 2026-12-20 JST。Lean Web / MathlibDemo.lean / All Messages、Latest Mathlib with Lean v4.38.0-rc2。
- [検査対象](../lean/Ch21V21.lean) はエディタ読戻しと投入内容が一致。2543 UTF-8 bytes、Git blob `3179752bb95a07a702b3f19fd5e871fbc14b88ae`、SHA-256 `e0622ea417f21fc571300e7b61ff1ce1733e3b5ed3467cacf9e9fb85e7a67e9f`。
- 暫定稿の omega と simp による枝証明は標準公理への依存が出た。枝を直接処理する証明に変更し、命題を維持して最終稿を再検査した。以下7件の公理依存なし。CLI終了コードと独立CIは取得していない。

- `MMK.Ch21V21.noTransferToBroaderClass`
- `MMK.Ch21V21.missingCover_in_model`
- `MMK.Ch21V21.covered_refuted`
- `MMK.Ch21V21.uncovered_survivor`
- `MMK.Ch21V21.cover_does_not_require_disjoint`
- `MMK.Ch21V21.continuity_without_token_identity`
- `MMK.Ch21V21.scoped_exclusion_allows_unclassified_link`

合成模型のみ。原典・哲学・本番の継承動作を検証したのではない。

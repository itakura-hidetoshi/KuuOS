# MMK 20.17 Lean Web単体検査

- 2026-12-19 JST。[対象ソース](../lean/Ch20V17.lean)・[読解](../readings/20-17.md)
- [Lean Web](https://live.lean-lang.org/) v4.38.0-rc1、MathlibDemo.lean、All Messages。最終入力を再取得して完全一致。情報8件、エラー・警告なし。
- UTF-8 1,965 bytes。SHA-256 `15de9d4648de7f7a0f8c91d03ed8978f957b5f710a994b30b493ba5fcb155bc6`、Git blob `2c4ec6298065a31e40fb0bfd50eee2d32c9fc821`。
- 初稿の自然数等式の否定は後者関数の単射を明示して修正。整数例は直接の順序補題に置換し、最終版の公理依存は以下。CLI終了コード・独立CIは未取得。

- `MMK.Ch20V17.halfLineNoBirth`: propext
- `MMK.Ch20V17.halfLineCeases`: 公理依存なし
- `MMK.Ch20V17.stableExcludesChanges`: 公理依存なし
- `MMK.Ch20V17.absenceOfBirthBlocksLossOnlyWithBridge`: 公理依存なし
- `MMK.Ch20V17.earlierBirth`: 公理依存なし
- `MMK.Ch20V17.priorAndLoss`: 公理依存なし
- `MMK.Ch20V17.noBirthAtLossBoundary`: 公理依存なし
- `MMK.Ch20V17.noRecordedBirthYetLoss`: 公理依存なし

合成模型の検査であり、原典の証明ではない。

# 15.03 Lean Web 単体検査記録

2026-12-15 JST、Lean Web の Latest Mathlib with Lean v4.37.0-rc2、MathlibDemo.lean。端末終了コード・CIは観測していない。

- 初版：862 bytes、Git blob `fa762e55e07a1bf2adaf03c356508e8112988ea7`、SHA-256 `31fbc8c867d117d2d0bbdf053af8a8bde09e61e1e662dceeea5cd5330c200796`。全選択コピーで入力一致、情報3件・エラーと警告なし。noTransferOfGround、localAbsenceNotEnough、ordinaryRelianceCanRemain は公理依存なし。
- 修正版：二項関係を明示した根拠判断と、無関係な候補の反例を追加。ordinaryRelianceCanRemain は因果を示さないので ordinaryRelationCanRemain へ改名。1685 bytes、Git blob `d3e53c6e92a46f6c753a5285d85c77d4128d6feb`、SHA-256 `7e0fdaee4796a46acf500ce9766c436b2196888cc367cb554aea47944a4d7720`。全選択コピーで入力一致、情報5件・エラーと警告なし。

- `MMK15V3.noTransferOfGround`: 公理依存なし。
- `MMK15V3.localAbsenceNotEnough`: 公理依存なし。
- `MMK15V3.ordinaryRelationCanRemain`: 公理依存なし。
- `MMK15V3.noRelatedOtherGround`: 公理依存なし。
- `MMK15V3.unrelatedGroundDoesNotCount`: 公理依存なし。

合成模型の観測であり原典や因果作用の証明ではない。

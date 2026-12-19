# MMK 20.16 Lean Web単体検査

- 日付：2026-12-19 JST
- 対象：[Ch20V16.lean](../lean/Ch20V16.lean)・[読解](../readings/20-16.md)
- 環境：[Lean Web](https://live.lean-lang.org/)（Latest Mathlib with Lean v4.38.0-rc1、MathlibDemo.lean、All Messages）
- 最終入力を全選択で再取得し一致。情報9件、エラー・警告なし。初稿の簡約では2定理に標準公理 propext の依存が出たため、ブール等式の合同と場合分けに変更。最終版では公理依存なし。
- UTF-8 2,727 bytes。SHA-256 `2f6aa0ff12e3e9f163ab7313c62a1e47604b245ca5c6292dc6c07ed4500f10f5`、Git blob `a1db649b9b596afc30c4a88eea586eb6b5c2728f`。
- CLI終了コード、リポジトリCI・独立認証は取得していない。

- `MMK.Ch20V16.equalAbsenceDifferentOutcome`: 公理依存なし
- `MMK.Ch20V16.capacityIsNotActivation`: 公理依存なし
- `MMK.Ch20V16.existingOtherDoesNotBlock`: 公理依存なし
- `MMK.Ch20V16.samePriorBlocksNovelty`: 公理依存なし
- `MMK.Ch20V16.blockedUnderBridge`: 公理依存なし
- `MMK.Ch20V16.absenceDoesNotSupplyBridge`: 公理依存なし
- `MMK.Ch20V16.absentInsideCanExistElsewhere`: 公理依存なし
- `MMK.Ch20V16.equalContainmentDoesNotFixPrior`: 公理依存なし
- `MMK.Ch20V16.matchingPriorStillNeedsTarget`: 公理依存なし

原典または実際の因果的能力の証明ではない。

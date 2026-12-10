# 05.05 Lean Web検査記録

- 2026-12-10 JST。[対象](../lean/Ch05V05ScopeCoverage.lean)はUTF-8・最終LF込み124行・4,614 bytes。
- SHA-256: `5efbb7703122fda964c672b03c24334eb8f878d005a93d21bbc29eb23f1c9f76`。Git blob: `6a8bc3efa5006d2e8e58556fe8de8c8b6d4e0384`。
- Lean Web（Latest Mathlib, Lean v4.37.0-rc2）、エディタからコピーし入力全文の一致を確認。文末125:0、All Messagesは情報14件、警告0件、エラー0件。CLI終了コードは未取得。Lake、独立CI、本番接続は未実行。
- 初稿10項目に、離相と網羅、二重否定、未観測と反証の分離の3項目と、講評に基づく記述上の網羅と成立上の網羅を分けた反例1項目を追加し、最終版全体を再検査。

- `onlyCoveredDomainIsExcluded`：公理依存なし。
- `absentEveryPairExcludesBothRoles`：公理依存なし。
- `noRoleWithoutCoverStillAllowsDomain`：公理依存なし。
- `missingOneRoleDoesNotRemoveAnEndpoint`：公理依存なし。
- `oneFailedPairIsNotAnExcludedRole`：公理依存なし。
- `falseScopeDoesNotExcludeCoveredTrueScope`：公理依存なし。
- `swappingRoleLabelsUsesConverse`：公理依存なし。
- `exchangeDoesNotGiveReverseEdge`：公理依存なし。
- `twoSignsDoNotReverseCause`：公理依存なし。
- `causalEdgeAloneDoesNotSpecifyARecordedSign`：公理依存なし。
- `coveredDoesNotMeanEveryRole`：公理依存なし。
- `noDetachedGivesDoubleNegatedRole`：公理依存なし。
- `sameMissingReportDifferentRole`：公理依存なし。
- `descriptiveCoverageDoesNotGiveConstitutiveCoverage`：公理依存なし。

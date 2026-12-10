# 06.01 Lean Web検査記録

- 2026-12-10 JST。[対象](../lean/Ch06V01BearerAndEpisode.lean)は UTF-8・最終LF込み103行・4,158 bytes。
- SHA-256: `9a9180dbb8938a340df5ee8b4708ad01f99fabb869fd61a6264215f917ac0de9`。Git blob: `1dd15331c84d4f8db7bbb29119386e26a5e3c65f`。
- Lean Web（Latest Mathlib、Lean v4.37.0-rc2）。エディタから入力全文を取り出し、一致を確認。文末104:0、All Messagesは情報18、警告0、エラー0。別途シェルで同一コードのハッシュ・行数・長さを照合。CLI終了コードは未取得、Lake・独立CI・本番接続は未実行。
- 15件の初稿に、人物と出来事の二つの添字、同じ出来事番号では人物が一致しない反例、条件からの役割構成を追加。共時に関する定理は含まず、形式模型に過去からの実際の因果関係や仏教の教説を証明させない。

- `roleRequiresEpisode`：公理依存なし。
- `noSameRoleWithoutEpisode`：公理依存なし。
- `personAndCapacityDoNotEstablishEpisode`：公理依存なし。
- `capacityAndEpisodeCanCoexist`：公理依存なし。
- `absentNowDoesNotExcludeLaterRole`：公理依存なし。
- `oldRoleDoesNotEntailFreshEpisode`：公理依存なし。
- `oldRoleCanSupportButNotSuffice`：公理依存なし。
- `oldRoleAndCueCanBeUsed`：公理依存なし。
- `prerequisitesAloneCanBothBeAbsent`：公理依存なし。
- `prerequisitesAloneCanBothBePresent`：公理依存なし。
- `noEventUnderExplicitPriorGate`：公理依存なし。
- `absentPriorRoleCanPermitNew`：公理依存なし。
- `roleSupportAlreadyIncludesEpisode`：公理依存なし。
- `sameIndexTransportsEvidence`：公理依存なし。
- `similarNameDoesNotIdentifyEpisode`：公理依存なし。
- `matchingPersonAndEpisodeTransportRole`：公理依存なし。
- `sameEpisodeIndexDoesNotIdentifyPerson`：公理依存なし。
- `roleFromPersonAndEpisode`：公理依存なし。

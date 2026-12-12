# 08.03 単体型検査 — 2026-12-12 JST

- 初回は予約語 `local` を `cases` の枝名として使い構文エラー。構成子を `primary` に変更して解消。講評後、作者と業の別個の網羅性を明示する二定理を追加し、最終ソースで再検査した。
- 状態：`passed_lean_web`。[Lean Web](https://live.lean-lang.org/)、Latest Mathlib with Lean v4.37.0-rc2、`MathlibDemo.lean` EOF 64:0。All Messages 7件はいずれも情報、警告0・エラー0。CLI、終了コード、独立CIはなし。
- 公理依存なし：`withoutLocalStillSupported`、`neitherListedRoute`、`listingNotEnough`、`closedLocalRequiresLink`、`unlistedCanBeSupported`、`closedClaimsOnlyWithOwnEvidence`、`actorAndWorkEvidenceCanDiffer`。
- 投入ソースとエディタ全選択・コピーが完全一致。UTF-8 2,284バイト、LF 63、SHA-256 `efdfafcfda33701451df8a9bb154bba65db205b06b48fcc30a49dae9915ef502`、Git blob `5cc92dfee37ef8587829531b3e3a762d672203d4`。
- [対象](../lean/Ch08V03IndependentActivation.lean)。閉じた模型の裏付けだけを検査。現実の因果、原典の翻訳・哲学的解釈、本番の実行を証明しない。

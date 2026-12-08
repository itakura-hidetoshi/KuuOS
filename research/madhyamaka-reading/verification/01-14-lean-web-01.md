# 01.14 — Lean Web 検査記録

2026-12-08（JST）。[Lean Web](https://live.lean-lang.org/) の表示 Latest Mathlib with Lean v4.37.0-rc2。各版のエディターから全文をコピーし再照合し、Infoview の All Messages を確認した。独立runner・KuuOS固定版・GitHub CI・ローカルCLIは未実行。Git実行コミットと終了コードは観測しておらず、台帳は null。

| 版 | SHA-256 | Git blob（同一本文から算出） | 診断 |
|---|---|---|---|
| R1 | `024cf392f955013c3366507884edd9a1b0c336b3e0284aedaf8d5b3214568d47` | `777338af40a83663b097fad5d8352685e4291348` | info 5、警告0、エラー0、全定理の公理依存なし |
| R2 | `a6b3beb0f39fe0a2fa2269ab7763cdcaf21b098025b37130c5c7c78a8c545db6` | `6ebaca5d0a641386bd4b40fab7f6cc0f0511d779` | info 8、警告0、エラー0、全定理の公理依存なし |
| R3 | `22df8b4211783e6b9e8e49a4bd9f1b2decfc5aa2ac80d29952c7e5e3a5fac7fd` | `6ba2013640dd438187746badf4f8376671874af0` | info 10、警告0、エラー0、全定理の公理依存なし |

R1 は照合枠の内外・保留の区別。R2 は不生起と分類枠を独立に記録した反例と、制限補集合の等式を追加。R3 は講評に従い、経路の網羅性を明示した含意と、網羅性なしでの反例を別立てで追加した。R3から `/-- A separate logical bridge` で始まる行から `#print axioms noOccurrenceDoesNotDetermineRole` の直前までを除くとR2。R2から `/-- Observational outcome` で始まる行から `#print axioms neitherRoleOutside` の直前までを除くとR1。

R3の公理表示：`denyOccurrenceIfCovered`、`doubleDenialAloneInsufficient`、`noOccurrenceDoesNotDetermineRole`、`noOutcomeOnlyClassifier`、`scopedNegativeIsRestrictedComplement`、`neitherRoleOutside`、`complementStillTrueOutside`、`partitionInside`、`missingScopeIsNotOutside`、`outsideIsNotNegative` はいずれも does not depend on any axioms。

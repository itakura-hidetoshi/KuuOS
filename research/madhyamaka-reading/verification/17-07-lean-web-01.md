# 17.07 Lean Web 単体検査

- 2026-12-16 JSTの定期回。[Lean Web](https://live.lean-lang.org/) の Latest Mathlib with Lean v4.37.0、MathlibDemo.lean。最終エディタ本文をコピーし投入文字列と照合。
- 対象 2,028 UTF-8 bytes。SHA-256 `752b336b4877a55af7d06d68e957195b535cd107c4d95266d70044c9deb58490`、Git blob `becca1f552bea585ea979a2eaf5e3a0ce1a32721`。
- All Messages：情報7、警告0、エラー0。CLI終了コードなし。
- 公理依存なし：

- `Ch17V07.candidateNeedsOrigin`
- `Ch17V07.originNotSufficient`
- `Ch17V07.sameKindDifferentOrigin`
- `Ch17V07.sourceNeedNotPersist`
- `Ch17V07.missingRecordDoesNotEraseOrigin`
- `Ch17V07.recordedOriginNeedsValidation`
- `Ch17V07.candidateMayRemainUnobserved`

合成模型の単体検査。経典、実因果、本番稼働、正本CIを認証するものではない。

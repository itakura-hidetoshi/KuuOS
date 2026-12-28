# 23.12 実Lean CLI 検査 01

2026-12-28 JST。公式Lean v4.30.0-rc2 commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。official Linux archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功。
- source commit f51bafccd92b2cbccc59dde8f9aee94f43e798fa
- Git blob 399dc573dba9113e9b61bdd67fc2d5b1127a504b
- SHA256 be7d9f9e1e84e37707da8501fd64a6dffb4f6a4c790bcc56fabc8b0ab9d9c7d0
- invocation lean Ch23V12.lean; exit 0、34定理（17無公理、17 propext）。新規公理・sorry/admit/native_decideなし、CI/Lean MCP/独立runner未実施。
- 初回 exit1 blob f6aa8700f1785c7b96928fe0f981c55e3d7c2731, SHA256 56b17e59445403806d82214ffc32ca26ccf59ef7f4de9f0cc18d96e07e6612b6。Bool補題名と残存条件のsimp不足・cut展開順を修復。第2試行 exit1 blob b83010c3c71d5ee231de6b5c7413fb705e779a39, SHA256 11d27d3a3bfda9edddceccd836ef7d44e26e0a5467bec512603db351d4d0b0dc。構造体フィールドを直接casesした枝で残存ゴールが残ったため構造体を分解してからBool全枝を検査。自動sorryAxが出た試行は不合格。最終出力のみ採用。

```text
"4.30.0-rc2"
'Ch23V12.noEventWithoutNecessary' does not depend on any axioms
'Ch23V12.necessityNotSufficiency' does not depend on any axioms
'Ch23V12.nonIntrinsicNotAbsent' does not depend on any axioms
'Ch23V12.driveIff' depends on axioms: [propext]
'Ch23V12.driveNeedsCue' depends on axioms: [propext]
'Ch23V12.noCueNoDrive' depends on axioms: [propext]
'Ch23V12.responseNecessary' depends on axioms: [propext]
'Ch23V12.cueNotSufficient' does not depend on any axioms
'Ch23V12.externalNotNecessary' does not depend on any axioms
'Ch23V12.externalRemovalNotEnough' does not depend on any axioms
'Ch23V12.noDriveStillResidual' does not depend on any axioms
'Ch23V12.afterIff' depends on axioms: [propext]
'Ch23V12.stopIff' depends on axioms: [propext]
'Ch23V12.noDriveStopIff' depends on axioms: [propext]
'Ch23V12.twoBlocksSuffice' depends on axioms: [propext]
'Ch23V12.onsetIff' depends on axioms: [propext]
'Ch23V12.noDriveNoOnset' depends on axioms: [propext]
'Ch23V12.driveCanOccurWithoutOnset' does not depend on any axioms
'Ch23V12.externalCutPreservesOther' does not depend on any axioms
'Ch23V12.cueCutNoDrive' depends on axioms: [propext]
'Ch23V12.cueCutResidual' depends on axioms: [propext]
'Ch23V12.allCutStops' depends on axioms: [propext]
'Ch23V12.oneChannelCut' depends on axioms: [propext]
'Ch23V12.noFavorableDoesNotExcludeUnfavorable' does not depend on any axioms
'Ch23V12.missingDiffersFromAbsence' does not depend on any axioms
'Ch23V12.sameMissingDifferentCue' does not depend on any axioms
'Ch23V12.sameReceiptDifferentDrive' does not depend on any axioms
'Ch23V12.noDriveDecoder' does not depend on any axioms
'Ch23V12.interventionSeparates' does not depend on any axioms
'Ch23V12.recoveryWithControlledCut' depends on axioms: [propext]
'Ch23V12.uncontrolledCutConfounds' does not depend on any axioms
'Ch23V12.bothChannelsPossible' does not depend on any axioms
'Ch23V12.persistsWithoutNewDrive' depends on axioms: [propext]
'Ch23V12.eventuallyStopsWhenHoldClosed' depends on axioms: [propext]
EXIT=0
399dc573dba9113e9b61bdd67fc2d5b1127a504b
be7d9f9e1e84e37707da8501fd64a6dffb4f6a4c790bcc56fabc8b0ab9d9c7d0  Ch23V12.lean
```

独立JavaScript有限モデル（全32状態・1024組、上記証明の独立アナログ）:
```json
{
  "states": 32,
  "drive": 12,
  "residual": 8,
  "after": 17,
  "onset": 6,
  "noDriveResidual": 5,
  "externalCutDrive": 8,
  "cueCutResidual": 8,
  "sameReceiptDifferentDrive": 56,
  "controlledSeparates": 42,
  "uncontrolledSame": 56,
  "pairs": {
    "0,0": 225,
    "0,1": 255,
    "1,0": 255,
    "1,1": 289
  },
  "mismatch": 0
}
```

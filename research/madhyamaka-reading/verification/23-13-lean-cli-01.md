# 23.13 実Lean CLI 検査 01

2026-12-28 JST。公式Lean v4.30.0-rc2 commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。Linux archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功。
- source commit 3b967253790f8c8b72f0f24bf69c429e2db13c12
- Git blob 50a7710d1ee16d17bc7dccabc7a86ce2aa085bf5
- SHA256 1ddfe33e4efdb373b9ff79699170edb9604beeac2cf7e7fb4394baea669e1b95
- invocation lean Ch23V13.lean; exit 0、33定理（17無公理、2 propext、14 propext/Quot.sound）。新規公理・sorry/admit/native_decideなし。CI/Lean MCP/別runner未実施。
- 初回 exit1 blob 09921d38581345ad6fc4947422d2ab08e8b12746, SHA256 1fb3f18809b410fed0a29c202ff58c9ed153842f46c2d71b808348cc91f34168。予約語 prefix を定義名に使ったためパーサエラー、windowに改名後再実行。初回は合格に含めない。

```text
"4.30.0-rc2"
'Ch23V13.constantNoChange' does not depend on any axioms
'Ch23V13.changedNotConstant' does not depend on any axioms
'Ch23V13.noChangeConstant' depends on axioms: [propext]
'Ch23V13.constantStable' does not depend on any axioms
'Ch23V13.stableShorter' does not depend on any axioms
'Ch23V13.stillConstant' does not depend on any axioms
'Ch23V13.delayedStable' depends on axioms: [propext, Quot.sound]
'Ch23V13.delayedChanges' depends on axioms: [propext, Quot.sound]
'Ch23V13.boundedStabilityNotPermanence' depends on axioms: [propext, Quot.sound]
'Ch23V13.prefixDelayedSame' depends on axioms: [propext, Quot.sound]
'Ch23V13.prefixNoGlobalDecoder' depends on axioms: [propext, Quot.sound]
'Ch23V13.prefixNextSeparates' depends on axioms: [propext, Quot.sound]
'Ch23V13.prefixMissingNotNegative' depends on axioms: [propext, Quot.sound]
'Ch23V13.prefixSoundChange' depends on axioms: [propext]
'Ch23V13.stableAndChangeOutside' depends on axioms: [propext, Quot.sound]
'Ch23V13.observedDiffImpliesActualDiff' does not depend on any axioms
'Ch23V13.observedEqWithInjectivity' does not depend on any axioms
'Ch23V13.coarseObservationHidesChange' depends on axioms: [propext, Quot.sound]
'Ch23V13.changingFrameFalseChange' does not depend on any axioms
'Ch23V13.frameHidesActualChange' depends on axioms: [propext, Quot.sound]
'Ch23V13.switchingTargetsNotSameTrajectory' does not depend on any axioms
'Ch23V13.errorRequiresScope' does not depend on any axioms
'Ch23V13.missingScopeNoError' does not depend on any axioms
'Ch23V13.changedWithoutAssertionNotError' does not depend on any axioms
'Ch23V13.scopedClaimRefuted' does not depend on any axioms
'Ch23V13.noErrorDoesNotCertifyConstant' depends on axioms: [propext, Quot.sound]
'Ch23V13.noFixedPredicateDoesNotExcludeChange' depends on axioms: [propext, Quot.sound]
'Ch23V13.stableIffPairwise' does not depend on any axioms
'Ch23V13.fullCoverageSufficient' does not depend on any axioms
'Ch23V13.worldDependentAtOne' does not depend on any axioms
'Ch23V13.noWorldFreeTrajectory' does not depend on any axioms
'Ch23V13.localStabilityAndChange' depends on axioms: [propext, Quot.sound]
'Ch23V13.noContextIndependentPermanence' depends on axioms: [propext, Quot.sound]
```

独立JavaScript有限モデル:
```json
{
  "traces": 256,
  "constant": 2,
  "changed": 254,
  "windowChecks": 2048,
  "windows": [
    {
      "N": 0,
      "classes": 2,
      "ambiguous": 2,
      "crossPairs": 254
    },
    {
      "N": 1,
      "classes": 4,
      "ambiguous": 2,
      "crossPairs": 126
    },
    {
      "N": 2,
      "classes": 8,
      "ambiguous": 2,
      "crossPairs": 62
    },
    {
      "N": 3,
      "classes": 16,
      "ambiguous": 2,
      "crossPairs": 30
    },
    {
      "N": 4,
      "classes": 32,
      "ambiguous": 2,
      "crossPairs": 14
    },
    {
      "N": 5,
      "classes": 64,
      "ambiguous": 2,
      "crossPairs": 6
    },
    {
      "N": 6,
      "classes": 128,
      "ambiguous": 2,
      "crossPairs": 2
    },
    {
      "N": 7,
      "classes": 256,
      "ambiguous": 0,
      "crossPairs": 0
    }
  ],
  "framePairs": 65536,
  "frameFalse": 508,
  "frameHidden": 508,
  "mismatch": 0
}
```

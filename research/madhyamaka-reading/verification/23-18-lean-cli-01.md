# 23.18 Lean CLI 実検査証拠

2026-12-29 JST。公式 Lean v4.30.0-rc2 Linux x86_64 binary commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。公式アーカイブ SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合 OK。
実行 lean Ch23V18.lean。source commit 60e34b7ed8302c9d3cd448a4c450700706f68ada、Git blob 87e0b336b4739711916b2407e7ba6c884ac16e90、SHA-256 a312e27ed9d1da4cbe2599a3fc47a6863922a2f7812981347f7b1c6ad09b82d3。コミットから読戻し一致。
初回 exit1: compareMissing に残った自由変数のため decide 失敗（回復時sorryAx表示）。Option場合分け後simp [compare] に修正し再実行 exit0、警告なし。40定理、公理なし13、propextのみ22、propext/Quot.sound 5。新規公理・sorry/admit/native_decideなし。独立runner/CI/main統合なし。

```text
"4.30.0-rc2"
'Madhyamaka.Ch23V18.partition' does not depend on any axioms
'Madhyamaka.Ch23V18.mixedNotUniform' depends on axioms: [propext]
'Madhyamaka.Ch23V18.mixedNotNoChange' does not depend on any axioms
'Madhyamaka.Ch23V18.mixedNotAlwaysChange' does not depend on any axioms
'Madhyamaka.Ch23V18.sameSnapshotDifferentProcess' does not depend on any axioms
'Madhyamaka.Ch23V18.noSnapshotDecoder' does not depend on any axioms
'Madhyamaka.Ch23V18.directSkipMixed' does not depend on any axioms
'Madhyamaka.Ch23V18.singleStepForcesMiddle' depends on axioms: [propext]
'Madhyamaka.Ch23V18.twoRoutesDifferentMiddle' does not depend on any axioms
'Madhyamaka.Ch23V18.noEndpointDecoder' does not depend on any axioms
'Madhyamaka.Ch23V18.validImpliesOrdered' depends on axioms: [propext]
'Madhyamaka.Ch23V18.validImpliesSameFrame' depends on axioms: [propext]
'Madhyamaka.Ch23V18.validImpliesStepBound' depends on axioms: [propext]
'Madhyamaka.Ch23V18.blockedChange' depends on axioms: [propext]
'Madhyamaka.Ch23V18.observedChangeNotEligible' does not depend on any axioms
'Madhyamaka.Ch23V18.glueOrdered' depends on axioms: [propext]
'Madhyamaka.Ch23V18.glueRequiresMiddle' does not depend on any axioms
'Madhyamaka.Ch23V18.glueSameFrame' depends on axioms: [propext]
'Madhyamaka.Ch23V18.sameValueNotSameMiddle' does not depend on any axioms
'Madhyamaka.Ch23V18.sameEndpointsDifferentLinkHistory' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch23V18.glueWithoutSupportFails' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch23V18.reverseNotValid' depends on axioms: [propext]
'Madhyamaka.Ch23V18.compareMissing' depends on axioms: [propext]
'Madhyamaka.Ch23V18.compareChangedIff' depends on axioms: [propext]
'Madhyamaka.Ch23V18.compareSameIff' depends on axioms: [propext]
'Madhyamaka.Ch23V18.soundKnownChanged' depends on axioms: [propext]
'Madhyamaka.Ch23V18.frameChangeNotComparable' depends on axioms: [propext]
'Madhyamaka.Ch23V18.timeFailureNotComparable' depends on axioms: [propext]
'Madhyamaka.Ch23V18.differentValueSameFrame' depends on axioms: [propext]
'Madhyamaka.Ch23V18.comparisonNotPathCertificate' depends on axioms: [propext]
'Madhyamaka.Ch23V18.hiddenIntermediateNoChange' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch23V18.partialQueryNotDenial' depends on axioms: [propext]
'Madhyamaka.Ch23V18.evidenceReobserve' depends on axioms: [propext]
'Madhyamaka.Ch23V18.notStaticThirdValue' does not depend on any axioms
'Madhyamaka.Ch23V18.noMixedStaysEmpty' does not depend on any axioms
'Madhyamaka.Ch23V18.finitePathNeedsMixed' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch23V18.matchingSnapshotNotMatchingHistory' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch23V18.unverifiedNotAccepted' depends on axioms: [propext]
'Madhyamaka.Ch23V18.assessedChangedSound' depends on axioms: [propext]
'Madhyamaka.Ch23V18.labelAloneNotSound' depends on axioms: [propext]
EXIT=0
87e0b336b4739711916b2407e7ba6c884ac16e90
a312e27ed9d1da4cbe2599a3fc47a6863922a2f7812981347f7b1c6ad09b82d3  Ch23V18.lean
```

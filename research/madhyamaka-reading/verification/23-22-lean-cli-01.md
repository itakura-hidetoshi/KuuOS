# 23.22 実Lean CLI検査 01

- 日時：2026-12-29 07:00 JST
- Lean v4.30.0-rc2 (x86_64-unknown-linux-gnu, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc, Release)
- 公式配布 tar.zst SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86（照合OK）
- [固定ソース](https://github.com/itakura-hidetoshi/KuuOS/blob/2ff49fe5a236d2e62f4093c5bf59b471b2514272/research/madhyamaka-reading/lean/Ch23V22.lean)
- source commit 2ff49fe5a236d2e62f4093c5bf59b471b2514272
- Git blob 87c8118b2db4f349e4b2296bed1502d29e25ec7b
- SHA-256 537529891fcb020aad98bde8d07e3422e874eb97bb2ecfb6631d30890b3d1c6b
- invocation: lean Ch23V22.lean（公式バイナリ、import Lean）
- exit0、47定理、{"none":27,"propext,Quot.sound":7,"propext":12,"propext,Classical.choice,Quot.sound":1}。禁止公理0。sorry/admit/native_decide/新規公理なし。初回コンパイル成功。
- CI・Sandbox・mathlib・Lean MCPは今回未実行。
- 独立JS有限列挙：{"values":3,"caseMismatch":0,"restrictCases":6,"reportCases":6,"complementTables":9,"domains":18,"complementMismatch":0,"ambientExtra":6,"localPairCases":54,"localPairsNotGlobal":36,"glueCases":324,"glueMismatch":0,"reasonCases":6,"forgottenReasonCollisionPairs":12}

## 実出力
```
"4.30.0-rc2"
'Madhyamaka.Ch23V22.negNone' does not depend on any axioms
'Madhyamaka.Ch23V22.negTrue' does not depend on any axioms
'Madhyamaka.Ch23V22.negFalse' does not depend on any axioms
'Madhyamaka.Ch23V22.negInvolution' does not depend on any axioms
'Madhyamaka.Ch23V22.negDefinedIff' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch23V22.definedIffPosOrNeg' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch23V22.posNegDisjoint' does not depend on any axioms
'Madhyamaka.Ch23V22.negPositiveIff' depends on axioms: [propext]
'Madhyamaka.Ch23V22.negNegativeIff' depends on axioms: [propext]
'Madhyamaka.Ch23V22.notPosNotNeg' depends on axioms: [propext]
'Madhyamaka.Ch23V22.notPositiveNotNegative' depends on axioms: [propext]
'Madhyamaka.Ch23V22.negativeIffDefinedNotPositive' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch23V22.definedExcludedMiddle' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch23V22.notDefinedNoPositiveEither' depends on axioms: [propext]
'Madhyamaka.Ch23V22.ordinaryNegation' does not depend on any axioms
'Madhyamaka.Ch23V22.ordinaryExcludedMiddle' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch23V22.relativeComplement' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch23V22.sameDomainForOpposite' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch23V22.ambientComplementTooLarge' depends on axioms: [propext]
'Madhyamaka.Ch23V22.negativeSupportDoesNotMeanOutside' does not depend on any axioms
'Madhyamaka.Ch23V22.restrictNegCommute' does not depend on any axioms
'Madhyamaka.Ch23V22.eraseDoesNotCertifyOpposite' depends on axioms: [propext]
'Madhyamaka.Ch23V22.eraseDoesNotCertifyOriginal' depends on axioms: [propext]
'Madhyamaka.Ch23V22.reenableCanHaveEither' does not depend on any axioms
'Madhyamaka.Ch23V22.noErasureDecoder' does not depend on any axioms
'Madhyamaka.Ch23V22.observedNegCommutes' does not depend on any axioms
'Madhyamaka.Ch23V22.unknownDistinctFromOutside' does not depend on any axioms
'Madhyamaka.Ch23V22.outsideNotNegative' does not depend on any axioms
'Madhyamaka.Ch23V22.unknownNotNegative' does not depend on any axioms
'Madhyamaka.Ch23V22.visibleOutside' does not depend on any axioms
'Madhyamaka.Ch23V22.visibleFalse' does not depend on any axioms
'Madhyamaka.Ch23V22.hiddenOutsideAndFalse' does not depend on any axioms
'Madhyamaka.Ch23V22.noHiddenDomainDecoder' does not depend on any axioms
'Madhyamaka.Ch23V22.notIndependentIfComplement' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch23V22.independentOppositeCanBeDefined' does not depend on any axioms
'Madhyamaka.Ch23V22.independentPredicatesMayBothTrue' does not depend on any axioms
'Madhyamaka.Ch23V22.oppositeRestricts' does not depend on any axioms
'Madhyamaka.Ch23V22.oppositeGlues' does not depend on any axioms
'Madhyamaka.Ch23V22.localOppositeNotUniversal' does not depend on any axioms
'Madhyamaka.Ch23V22.leftTagAbsentNotRightTagPresent' does not depend on any axioms
'Madhyamaka.Ch23V22.leftTagAbsentNotRightTagAbsent' does not depend on any axioms
'Madhyamaka.Ch23V22.meaningfulEmptyExtension' does not depend on any axioms
'Madhyamaka.Ch23V22.neitherIndependentAntonym' does not depend on any axioms
'Madhyamaka.Ch23V22.preserveReasons' depends on axioms: [propext]
'Madhyamaka.Ch23V22.forgetReasonCommutes' depends on axioms: [propext]
'Madhyamaka.Ch23V22.detailedInvolutive' depends on axioms: [propext]
'Madhyamaka.Ch23V22.noReasonDecoder' depends on axioms: [propext]
EXIT=0
87c8118b2db4f349e4b2296bed1502d29e25ec7b
537529891fcb020aad98bde8d07e3422e874eb97bb2ecfb6631d30890b3d1c6b  Ch23V22.lean
```

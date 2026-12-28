# 23.14 Lean CLI 実検査証拠

2026-12-28 JST。公式 Lean v4.30.0-rc2 Linux x86_64、binary commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。公式アーカイブ SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合 OK。
実行: `lean Ch23V14.lean`。ソース commit eb92eee329504e2e4642d31fc335b75cf00d1a89、Git blob fa243912191762df183da0b8d329ad76f2e3a5b8、SHA-256 a6597ad209996031fde857d5fac45252034791e5976c57af117add552c1f0f7b。コミットからの読戻しは実検査ソースと一致。
初回は Holds の Decidable 自動合成が5定理で失敗（exit1、エラー回復による sorryAx 表示）。具体反例は定義展開 simp に変更、方策フラグと LocalSound を追加。2回目 exit0、unused simp 引数の警告2箇所を除去し、最終版を再実行。最終版は31定理、7定理は公理なし、残りpropextのみ。新規公理・sorry/admit/native_decide なし。CI・独立runner・main統合は実施していない。

最終実行 stdout（exit0）:
```text
"4.30.0-rc2"
'Madhyamaka.Ch23V14.outsideIff' depends on axioms: [propext]
'Madhyamaka.Ch23V14.unknownIff' depends on axioms: [propext]
'Madhyamaka.Ch23V14.verifiedTrueIff' depends on axioms: [propext]
'Madhyamaka.Ch23V14.verifiedFalseIff' depends on axioms: [propext]
'Madhyamaka.Ch23V14.trueSound' depends on axioms: [propext]
'Madhyamaka.Ch23V14.falseSound' depends on axioms: [propext]
'Madhyamaka.Ch23V14.truthExclusive' depends on axioms: [propext]
'Madhyamaka.Ch23V14.fixedScopeExhaustive' depends on axioms: [propext]
'Madhyamaka.Ch23V14.fullyObservedComplete' depends on axioms: [propext]
'Madhyamaka.Ch23V14.oppositeVerified' depends on axioms: [propext]
'Madhyamaka.Ch23V14.bothOutside' depends on axioms: [propext]
'Madhyamaka.Ch23V14.bothUnknown' depends on axioms: [propext]
'Madhyamaka.Ch23V14.unknownNotOutside' depends on axioms: [propext]
'Madhyamaka.Ch23V14.noRefutationNotCertification' depends on axioms: [propext]
'Madhyamaka.Ch23V14.actualTruthNotCertification' depends on axioms: [propext]
'Madhyamaka.Ch23V14.unsoundObservationCounterexample' depends on axioms: [propext]
'Madhyamaka.Ch23V14.sameVisibleDifferentTruth' depends on axioms: [propext]
'Madhyamaka.Ch23V14.noTruthDecoder' does not depend on any axioms
'Madhyamaka.Ch23V14.outsideNotEvidenceOfConstancy' depends on axioms: [propext]
'Madhyamaka.Ch23V14.contextTransferCounterexample' depends on axioms: [propext]
'Madhyamaka.Ch23V14.transferWithConditions' does not depend on any axioms
'Madhyamaka.Ch23V14.transferCertification' depends on axioms: [propext]
'Madhyamaka.Ch23V14.factoredVerdict' depends on axioms: [propext]
'Madhyamaka.Ch23V14.noUniformTruthAcrossContexts' does not depend on any axioms
'Madhyamaka.Ch23V14.applicableUnknownHasTruth' depends on axioms: [propext]
'Madhyamaka.Ch23V14.receiptIgnoresPolicy' does not depend on any axioms
'Madhyamaka.Ch23V14.correctButUnrestricted' does not depend on any axioms
'Madhyamaka.Ch23V14.unknownButUnrestricted' does not depend on any axioms
'Madhyamaka.Ch23V14.noPolicyDecoder' does not depend on any axioms
'Madhyamaka.Ch23V14.localTrueSound' depends on axioms: [propext]
'Madhyamaka.Ch23V14.localFalseSound' depends on axioms: [propext]
EXIT=0
fa243912191762df183da0b8d329ad76f2e3a5b8
a6597ad209996031fde857d5fac45252034791e5976c57af117add552c1f0f7b  Ch23V14.lean
```

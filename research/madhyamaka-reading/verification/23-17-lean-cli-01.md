# 23.17 Lean CLI 実検査証拠

2026-12-29 JST。公式 Lean v4.30.0-rc2 Linux x86_64 binary commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。公式アーカイブ SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合 OK。
実行 lean Ch23V17.lean。source commit 656e62174d9b5fe0ec6a299723178aa3f42aa605、Git blob aa29f61d26e07a0f230d8871c44b1fdbadaa3ec2、SHA-256 622857ec8df662c288e70a4ca0ce8f88cdf32a9e0a83c2d027e59a31ccc012e6。コミットから読戻し一致。
初回 exit1: noClearIff の Bool/Prop 括弧の change 不一致、noEventsUnchanged の by_contra 未利用可（回復時sorryAx表示）。定義展開及びBool場合分けで修復、exit0。その後講評を受け内部状態・吸収条件・強度・区間履歴6定理追加して再実行、最終 exit0 警告なし。37定理、公理なし19、propextのみ17、propext/Quot.sound 1。新規公理・sorry/admit/native_decideなし。独立runner/CI/main統合なし。

```text
"4.30.0-rc2"
'Madhyamaka.Ch23V17.onsetIff' depends on axioms: [propext]
'Madhyamaka.Ch23V17.persistsIff' depends on axioms: [propext]
'Madhyamaka.Ch23V17.clearedIff' depends on axioms: [propext]
'Madhyamaka.Ch23V17.postDecompose' depends on axioms: [propext]
'Madhyamaka.Ch23V17.preDecompose' depends on axioms: [propext]
'Madhyamaka.Ch23V17.onsetNotAlready' depends on axioms: [propext]
'Madhyamaka.Ch23V17.persistNotNew' depends on axioms: [propext]
'Madhyamaka.Ch23V17.onsetClearDisjoint' depends on axioms: [propext]
'Madhyamaka.Ch23V17.changeIff' depends on axioms: [propext]
'Madhyamaka.Ch23V17.noOnsetIff' depends on axioms: [propext]
'Madhyamaka.Ch23V17.noClearIff' depends on axioms: [propext]
'Madhyamaka.Ch23V17.unchangedNoEvents' depends on axioms: [propext]
'Madhyamaka.Ch23V17.noEventsUnchanged' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch23V17.absentMayBecome' does not depend on any axioms
'Madhyamaka.Ch23V17.alreadyMayGainDifferent' does not depend on any axioms
'Madhyamaka.Ch23V17.sameSummaryDifferentOnset' does not depend on any axioms
'Madhyamaka.Ch23V17.sameCountDifferentOnset' does not depend on any axioms
'Madhyamaka.Ch23V17.noSummaryDecoder' does not depend on any axioms
'Madhyamaka.Ch23V17.fixedLawNoChange' depends on axioms: [propext]
'Madhyamaka.Ch23V17.fixedPointNoOnset' depends on axioms: [propext]
'Madhyamaka.Ch23V17.fixedInputCanChange' does not depend on any axioms
'Madhyamaka.Ch23V17.changedInputCanCauseOnset' does not depend on any axioms
'Madhyamaka.Ch23V17.differentInputNotSufficient' does not depend on any axioms
'Madhyamaka.Ch23V17.relapseAfterClear' does not depend on any axioms
'Madhyamaka.Ch23V17.endpointHistoryHidden' does not depend on any axioms
'Madhyamaka.Ch23V17.frameChangeApparentOnset' does not depend on any axioms
'Madhyamaka.Ch23V17.coarseFrameHidesOnset' does not depend on any axioms
'Madhyamaka.Ch23V17.confirmedOnsetSound' depends on axioms: [propext]
'Madhyamaka.Ch23V17.fullOnsetComplete' depends on axioms: [propext]
'Madhyamaka.Ch23V17.missingNotNegative' depends on axioms: [propext]
'Madhyamaka.Ch23V17.noMaskedOnsetDecoder' does not depend on any axioms
'Madhyamaka.Ch23V17.sameCurrentDifferentFuture' does not depend on any axioms
'Madhyamaka.Ch23V17.absorbingConditional' does not depend on any axioms
'Madhyamaka.Ch23V17.equalErrorNotEqualInternal' does not depend on any axioms
'Madhyamaka.Ch23V17.samePresenceDifferentIntensity' does not depend on any axioms
'Madhyamaka.Ch23V17.hiddenIntervalOnset' does not depend on any axioms
'Madhyamaka.Ch23V17.noEndpointHistoryDecoder' does not depend on any axioms
EXIT=0
aa29f61d26e07a0f230d8871c44b1fdbadaa3ec2
622857ec8df662c288e70a4ca0ce8f88cdf32a9e0a83c2d027e59a31ccc012e6  Ch23V17.lean
```

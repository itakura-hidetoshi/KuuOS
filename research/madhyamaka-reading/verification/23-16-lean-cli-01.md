# 23.16 Lean CLI 実検査証拠

2026-12-29 JST。公式 Lean v4.30.0-rc2 Linux x86_64 binary commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。公式アーカイブ SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合 OK。
実行 lean Ch23V16.lean、source commit 8448e2e97e62678618da173095df93c9d239f27f、Git blob daf5f01c65bc887042bfce6b503cb47b90239645、SHA-256 cdf3e0fde09b9d5b970a3071fc81e170d367c1363374cfdba3865c4d82a03ca8。コミットから読戻し一致。
初回 exit1: correctIff の等号対称性、knownCorrectHasRelevantEvidence/knownWrongHasRelevantEvidence の simp_all が no progress（回復時 sorryAx 表示）。eq_comm と有限場合分けで修正、再実行 exit0、警告なし。最終40定理、公理なし19、propextのみ16、propext/Quot.sound 5。新規公理・sorry/admit/native_decideなし。独立runner/CI/main統合なし。

```text
"4.30.0-rc2"
'Madhyamaka.Ch23V16.fullEvidence' does not depend on any axioms
'Madhyamaka.Ch23V16.actualNotUnknown' depends on axioms: [propext]
'Madhyamaka.Ch23V16.maskedSound' depends on axioms: [propext]
'Madhyamaka.Ch23V16.actorMissing' depends on axioms: [propext]
'Madhyamaka.Ch23V16.knownOtherActor' depends on axioms: [propext]
'Madhyamaka.Ch23V16.knownNoAction' depends on axioms: [propext]
'Madhyamaka.Ch23V16.knownNoCriterion' depends on axioms: [propext]
'Madhyamaka.Ch23V16.correctIff' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch23V16.incorrectIff' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch23V16.actualNoActIff' depends on axioms: [propext]
'Madhyamaka.Ch23V16.actualNoCriterionIff' depends on axioms: [propext]
'Madhyamaka.Ch23V16.noActCriterionExists' does not depend on any axioms
'Madhyamaka.Ch23V16.noActNotWrong' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch23V16.noActNotCorrect' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch23V16.sameActorOppositeVerdicts' does not depend on any axioms
'Madhyamaka.Ch23V16.sameActDifferentCriterion' does not depend on any axioms
'Madhyamaka.Ch23V16.sameCriterionDifferentAct' does not depend on any axioms
'Madhyamaka.Ch23V16.observedAbsentVersusMissing' does not depend on any axioms
'Madhyamaka.Ch23V16.hiddenActionDifferentActual' does not depend on any axioms
'Madhyamaka.Ch23V16.hiddenCriterionDifferentActual' does not depend on any axioms
'Madhyamaka.Ch23V16.hiddenActorDifferentActual' does not depend on any axioms
'Madhyamaka.Ch23V16.noDecoderFromHiddenAction' does not depend on any axioms
'Madhyamaka.Ch23V16.noDecoderFromHiddenCriterion' does not depend on any axioms
'Madhyamaka.Ch23V16.noDecoderFromHiddenActor' does not depend on any axioms
'Madhyamaka.Ch23V16.knownCorrectHasRelevantEvidence' depends on axioms: [propext]
'Madhyamaka.Ch23V16.knownWrongHasRelevantEvidence' depends on axioms: [propext]
'Madhyamaka.Ch23V16.refinementPreservesDefinite' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch23V16.knownOtherNoOtherFieldsNeeded' does not depend on any axioms
'Madhyamaka.Ch23V16.criterionChangeNoTransfer' does not depend on any axioms
'Madhyamaka.Ch23V16.scopeTransfer' depends on axioms: [propext]
'Madhyamaka.Ch23V16.actorTagNoVerdict' does not depend on any axioms
'Madhyamaka.Ch23V16.noUniformPersonLabel' depends on axioms: [propext]
'Madhyamaka.Ch23V16.correctNotPermanent' depends on axioms: [propext]
'Madhyamaka.Ch23V16.negativeReceiptNotCorrect' does not depend on any axioms
'Madhyamaka.Ch23V16.wrongScope' depends on axioms: [propext]
'Madhyamaka.Ch23V16.correctScope' depends on axioms: [propext]
'Madhyamaka.Ch23V16.distinctEpisodeCounterexample' does not depend on any axioms
'Madhyamaka.Ch23V16.noEventButWrongBelief' depends on axioms: [propext]
'Madhyamaka.Ch23V16.sameVerdictDifferentEvidence' does not depend on any axioms
'Madhyamaka.Ch23V16.noMaskDecoder' does not depend on any axioms
EXIT=0
daf5f01c65bc887042bfce6b503cb47b90239645
cdf3e0fde09b9d5b970a3071fc81e170d367c1363374cfdba3865c4d82a03ca8  Ch23V16.lean
```

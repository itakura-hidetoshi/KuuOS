# 23.15 Lean CLI 実検査証拠

2026-12-29 JST。公式 Lean v4.30.0-rc2 Linux x86_64 (binary commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc)、公式アーカイブ SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 一致。
実行 `lean Ch23V15.lean`。ソースcommit c851950cc1e07a5e044c4b34f3910bbd8bc75006、Git blob b503aef7c4ff4e0b2cd30351d040182b8784ab9e、SHA-256 d3ed1e3fb8711cf9afb71f540613b27768fec31c1f8705ea28d4c65af6a7c669。コミットから読戻し一致。
初回の実行は actorCompletion の代入後変数、instrumentWithWorld の括弧、realizedImpliesEnabled のBool補題利用でエラー（exit1、回復時sorryAx表示）。変数と括弧を修正し、simpで論理積を分解して再検査。最終 exit0、警告なし。全34定理: 公理なし16、propextのみ16、propext/Quot.sound 2。新規公理・sorry/admit/native_decideなし。独立runner/CI/main統合なし。

```text
"4.30.0-rc2"
'Madhyamaka.Ch23V15.actorCompletion' depends on axioms: [propext]
'Madhyamaka.Ch23V15.actorMarginal' depends on axioms: [propext]
'Madhyamaka.Ch23V15.objectMarginal' does not depend on any axioms
'Madhyamaka.Ch23V15.instrumentMarginal' does not depend on any axioms
'Madhyamaka.Ch23V15.modeMarginal' does not depend on any axioms
'Madhyamaka.Ch23V15.disjointWorlds' does not depend on any axioms
'Madhyamaka.Ch23V15.worldExhaustive' depends on axioms: [propext]
'Madhyamaka.Ch23V15.differentWorlds' depends on axioms: [propext]
'Madhyamaka.Ch23V15.meanRecordAlways' does not depend on any axioms
'Madhyamaka.Ch23V15.noInstrumentFromMarginal' does not depend on any axioms
'Madhyamaka.Ch23V15.instrumentWithWorld' depends on axioms: [propext]
'Madhyamaka.Ch23V15.occurrenceConditions' depends on axioms: [propext]
'Madhyamaka.Ch23V15.removeActor' depends on axioms: [propext]
'Madhyamaka.Ch23V15.removeObject' depends on axioms: [propext]
'Madhyamaka.Ch23V15.removeInstrument' depends on axioms: [propext]
'Madhyamaka.Ch23V15.noAttempt' depends on axioms: [propext]
'Madhyamaka.Ch23V15.allPresentNotCompatible' does not depend on any axioms
'Madhyamaka.Ch23V15.readyCompatible' depends on axioms: [propext]
'Madhyamaka.Ch23V15.occurrenceNotActorAlone' does not depend on any axioms
'Madhyamaka.Ch23V15.missingReport' does not depend on any axioms
'Madhyamaka.Ch23V15.observedReport' depends on axioms: [propext]
'Madhyamaka.Ch23V15.missingCanHideOccurrence' does not depend on any axioms
'Madhyamaka.Ch23V15.noOccurrenceDecoder' does not depend on any axioms
'Madhyamaka.Ch23V15.sameReportDifferentRoles' does not depend on any axioms
'Madhyamaka.Ch23V15.noHistoryDecoder' does not depend on any axioms
'Madhyamaka.Ch23V15.conditionalTransport' does not depend on any axioms
'Madhyamaka.Ch23V15.fullEvidenceSufficient' depends on axioms: [propext]
'Madhyamaka.Ch23V15.identityDoesNotEstablishOccurrence' does not depend on any axioms
'Madhyamaka.Ch23V15.allTripleMarginals' depends on axioms: [propext]
'Madhyamaka.Ch23V15.equalMarginalViews' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch23V15.noWorldDecoder' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch23V15.realizedImpliesEnabled' depends on axioms: [propext]
'Madhyamaka.Ch23V15.enabledNotRealized' does not depend on any axioms
'Madhyamaka.Ch23V15.postconditionNecessary' depends on axioms: [propext]
EXIT=0
b503aef7c4ff4e0b2cd30351d040182b8784ab9e
d3ed1e3fb8711cf9afb71f540613b27768fec31c1f8705ea28d4c65af6a7c669  Ch23V15.lean
```

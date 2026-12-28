# 第324回・23.9 実Lean検査

- 2026-12-28 JST
- 固定公式 Lean v4.30.0-rc2 Linux archive sha256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86（実照合 OK）
- Lean 4.30.0-rc2, x86_64-unknown-linux-gnu, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc, Release.
- Source commit 2b747bd157e6e13d2b20b93e3389cf5f1a905d3f blob 97e12208bfb221b28a261070428f49c9813d317c SHA256 23dce51d0f3bfa78be01869d587126faecc9fde4034aa77ff9605aa549e835f8
- Command: lean Ch23V09.lean (fixed official CLI), exit 0. 初回18定理成功、講評後に5追加、全23定理 exit 0。20公理なし、2 propextのみ、1 propext/Classical.choice/Quot.sound。新規公理・sorry/admit/native_decideなし。CI、main、Lean MCP独立認証は未実施。

```text
"4.30.0-rc2"
'Madhyamaka.Ch23V09.evaluationFactors' does not depend on any axioms
'Madhyamaka.Ch23V09.fiberCriterion' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch23V09.fixedContextSameAppraisal' does not depend on any axioms
'Madhyamaka.Ch23V09.sameAppearanceDifferentValue' does not depend on any axioms
'Madhyamaka.Ch23V09.sameAppearanceDifferentApplicability' does not depend on any axioms
'Madhyamaka.Ch23V09.unknownNotNegative' does not depend on any axioms
'Madhyamaka.Ch23V09.appearanceOnlyNoFactor' does not depend on any axioms
'Madhyamaka.Ch23V09.criterionWithoutApplicabilityNoFactor' does not depend on any axioms
'Madhyamaka.Ch23V09.invalidPrimaryStillTrue' does not depend on any axioms
'Madhyamaka.Ch23V09.trueWithoutAnyGround' does not depend on any axioms
'Madhyamaka.Ch23V09.acceptedMayBeFalse' does not depend on any axioms
'Madhyamaka.Ch23V09.favorableNotTruth' does not depend on any axioms
'Madhyamaka.Ch23V09.unfavorableNotFalsehood' does not depend on any axioms
'Madhyamaka.Ch23V09.necessaryBridge' does not depend on any axioms
'Madhyamaka.Ch23V09.invalidGroundNotGenerallyFalse' does not depend on any axioms
'Madhyamaka.Ch23V09.verifiedRequiresTruth' depends on axioms: [propext]
'Madhyamaka.Ch23V09.noGroundNoVerification' depends on axioms: [propext]
'Madhyamaka.Ch23V09.truthDoesNotDetermineAppraisal' does not depend on any axioms
'Madhyamaka.Ch23V09.denyingAntecedentCounterexample' does not depend on any axioms
'Madhyamaka.Ch23V09.factorUniqueOnImage' does not depend on any axioms
'Madhyamaka.Ch23V09.outsideImageNotDetermined' does not depend on any axioms
'Madhyamaka.Ch23V09.enrichedAppraisalDoesNotDetermineTruth' does not depend on any axioms
'Madhyamaka.Ch23V09.unknownNotConfirmedInapplicable' does not depend on any axioms
EXIT=0
97e12208bfb221b28a261070428f49c9813d317c
23dce51d0f3bfa78be01869d587126faecc9fde4034aa77ff9605aa549e835f8  Ch23V09.lean

```

# 23.11 実Lean CLI 検査 01

2026-12-28 JST。公式Lean v4.30.0-rc2、commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。
- 公式linux archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功。
- source commit d802e7719fe5307853f7eabe94c1de18ad3a03b6
- Git blob 63cde2fbf45f77ca47ca97d77f3019c2bd08ea06
- SHA256 6948f08087d6baeff9f9bdd3cea0b634b0fee8ef4c4e9337e351a26b2a24e6a5
- invocation: lean Ch23V11.lean; exit 0。29定理、公理内訳 {"propext":4,"propext,Quot.sound":4,"propext,Classical.choice,Quot.sound":3,"none":18}。sorry/admit/native_decide/新規公理なし。CI、別runner、Lean MCPは未実施。
- 初回exit1、blob 0a0f8eecb6e9807bd5e2c21af53323eda3c80d33、SHA256 b7ec3b7ba0c9ca9fb241dce2090275c81530cd3a8e84d04c60277ca540a105c6。gapFactor の t+(-t)=0 を明示、transferIncreasing の dependent Decidable rewrite を simp only へ修正。自動 sorryAx が出た初回は不合格。以下は合格出力のみ、後半は独立Python有限モデル。

```text
"4.30.0-rc2"
'Ch23V11.lowIff' depends on axioms: [propext]
'Ch23V11.highIff' depends on axioms: [propext, Quot.sound]
'Ch23V11.tieIff' depends on axioms: [propext, Quot.sound]
'Ch23V11.exclusive' depends on axioms: [propext, Quot.sound]
'Ch23V11.neitherStrictIff' depends on axioms: [propext, Classical.choice, Quot.sound]
'Ch23V11.translation' depends on axioms: [propext, Classical.choice, Quot.sound]
'Ch23V11.gapFactor' depends on axioms: [propext, Classical.choice, Quot.sound]
'Ch23V11.gapNotCoordinates' does not depend on any axioms
'Ch23V11.classifySameDifferentGaps' does not depend on any axioms
'Ch23V11.fixedTargetReversal' does not depend on any axioms
'Ch23V11.fixedStandardReversal' does not depend on any axioms
'Ch23V11.noGlobalTargetLabel' does not depend on any axioms
'Ch23V11.fixedStandardLabel' does not depend on any axioms
'Ch23V11.reuseAtTargetIff' depends on axioms: [propext, Quot.sound]
'Ch23V11.transferIncreasing' depends on axioms: [propext]
'Ch23V11.missingNotTie' does not depend on any axioms
'Ch23V11.missingCompatibleWithBoth' does not depend on any axioms
'Ch23V11.identicalReports' does not depend on any axioms
'Ch23V11.changedConditionNotIdentified' does not depend on any axioms
'Ch23V11.noCauseDecoder' does not depend on any axioms
'Ch23V11.sameReportWithTargetChange' does not depend on any axioms
'Ch23V11.recoverTargetChange' does not depend on any axioms
'Ch23V11.extraTargetObservationsSeparate' does not depend on any axioms
'Ch23V11.restorePresent' does not depend on any axioms
'Ch23V11.restoreNotHistory' does not depend on any axioms
'Ch23V11.nonSurjectiveStandardChange' depends on axioms: [propext]
'Ch23V11.scopeDistinctions' does not depend on any axioms
'Ch23V11.knownOnlyWithScope' depends on axioms: [propext]
'Ch23V11.noScopeDecoder' does not depend on any axioms
frames 25 {0: 5, -1: 10, 1: 10} translation+gap checks 125 reuse checks 125
changes 625 target-only 100 standard-only 100 identical reports cross-cause ordered pairs 1400 report classes 9
same report despite target change 160
scope records 100 {'missing': 50, 'outside': 25, 0: 5, -1: 10, 1: 10}
mismatch 0
```

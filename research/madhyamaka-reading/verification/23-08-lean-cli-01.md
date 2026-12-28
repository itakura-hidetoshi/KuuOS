# 第323回・23.8 実Lean検査

- 2026-12-28 JST
- 固定公式 Lean v4.30.0-rc2 Linux archive sha256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86、ダウンロード照合 OK。
- Binary: Lean 4.30.0-rc2, x86_64-unknown-linux-gnu, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc, Release.
- Source commit 063ebdc2353f1120d733d6546eace29138cf68ef; blob 6ee7c08f4d815b40c7d3acffc1d46aec874a66d0; sha256 df6ee8e960dcca74f8bcadedeae845c3c889ce7d9ce7f524b786799449b4b786.
- Command: lean Ch23V08.lean (official fixed CLI), exit 0. 最初19定理、講評後に5定理追加し最終24定理再検査・exit0、15公理なし、9 propext。新規公理、sorry/admit/native_decide なし。CI、main、Lean MCP独立認証なし。

```text
"4.30.0-rc2"
'Madhyamaka.Ch23V08.appearanceNeedsSupport' depends on axioms: [propext]
'Madhyamaka.Ch23V08.receiptNeedsAppearance' depends on axioms: [propext]
'Madhyamaka.Ch23V08.noSupportNoAppearance' depends on axioms: [propext]
'Madhyamaka.Ch23V08.noAlternatePositiveImpliesReferent' depends on axioms: [propext]
'Madhyamaka.Ch23V08.idealProbePresent' depends on axioms: [propext]
'Madhyamaka.Ch23V08.idealProbeAbsent' depends on axioms: [propext]
'Madhyamaka.Ch23V08.idealProbeUnknown' depends on axioms: [propext]
'Madhyamaka.Ch23V08.samePositiveDifferentReferents' does not depend on any axioms
'Madhyamaka.Ch23V08.appearanceWithoutReferentWithSupport' does not depend on any axioms
'Madhyamaka.Ch23V08.existingReferentNotSufficient' does not depend on any axioms
'Madhyamaka.Ch23V08.appearanceNotReceipt' does not depend on any axioms
'Madhyamaka.Ch23V08.unknownCompatibleWithBoth' does not depend on any axioms
'Madhyamaka.Ch23V08.idealProbeSeparates' does not depend on any axioms
'Madhyamaka.Ch23V08.receiptCannotRecoverReferent' does not depend on any axioms
'Madhyamaka.Ch23V08.observationWithoutProbeCannotRecoverReferent' does not depend on any axioms
'Madhyamaka.Ch23V08.selectiveClosureSeparates' does not depend on any axioms
'Madhyamaka.Ch23V08.exactClosure' depends on axioms: [propext]
'Madhyamaka.Ch23V08.closureNonidentifyingWhenWindowClosed' does not depend on any axioms
'Madhyamaka.Ch23V08.conditionalAppearanceCompatibleWithReferent' does not depend on any axioms
'Madhyamaka.Ch23V08.jointObservationNoDecoder' does not depend on any axioms
'Madhyamaka.Ch23V08.recoveryAfterClosure' depends on axioms: [propext]
'Madhyamaka.Ch23V08.idealProbePreservesPhysicalRoute' does not depend on any axioms
'Madhyamaka.Ch23V08.closurePreservesOtherConditions' does not depend on any axioms
'Madhyamaka.Ch23V08.noninjectiveButFactorable' does not depend on any axioms
EXIT=0
6ee7c08f4d815b40c7d3acffc1d46aec874a66d0
df6ee8e960dcca74f8bcadedeae845c3c889ce7d9ce7f524b786799449b4b786  Ch23V08.lean

```

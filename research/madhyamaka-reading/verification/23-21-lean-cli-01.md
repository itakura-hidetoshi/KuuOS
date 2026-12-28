# 23.21 実Lean CLI検査 01

- 日時：2026-12-29 06:00 JST
- Lean v4.30.0-rc2 (x86_64-unknown-linux-gnu, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc, Release)
- 公式 tar.zst SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86（照合OK）
- [固定ソース](https://github.com/itakura-hidetoshi/KuuOS/blob/4358ea7a452d74c10ac5ce0606fd7197aaecc778/research/madhyamaka-reading/lean/Ch23V21.lean)
- source commit 4358ea7a452d74c10ac5ce0606fd7197aaecc778
- Git blob 4690a3e86970c747c91bd28e07284b9ac17ba2b2
- SHA-256 4070b4bcc5f6762381801dbc9610228766162a793e441eac5c5d525d98ec33d4
- invocation: lean Ch23V21.lean（公式バイナリ、import Lean）
- 最終exit0、40定理、公理なし33、propextのみ7、禁止公理0。著者によるsorry/admit/native_decide/新規公理なし。
- 初回exit1：Lean予約語 scoped を定義名に用い構文エラーと派生失敗。inScopeへ改名し第二回exit0。初回の一時sorryAxは最終認証対象外。
- CI・Sandbox・mathlib・Lean MCPは今回未実行。
- 独立JS有限列挙：{"cases":24,"noTarget":12,"outside":6,"noJudgment":2,"correct":2,"incorrect":2,"evidenceCases":48,"unknown":42,"verified":6,"nonIncorrectNotCorrect":20,"bundleCases":4096,"allCorrect":1,"oneCorrectNotAll":1694,"recordCases":64,"correctUnsupported":4,"mismatch":0,"receiptCases":16,"receiptMatches":4,"tagCases":2}

## 実出力
```
"4.30.0-rc2"
'Madhyamaka.Ch23V21.presentApplicableTruth' does not depend on any axioms
'Madhyamaka.Ch23V21.trueAffirmationCorrect' does not depend on any axioms
'Madhyamaka.Ch23V21.falseAffirmationIncorrect' does not depend on any axioms
'Madhyamaka.Ch23V21.trueDenialIncorrect' does not depend on any axioms
'Madhyamaka.Ch23V21.falseDenialCorrect' does not depend on any axioms
'Madhyamaka.Ch23V21.noClaimNotIncorrect' does not depend on any axioms
'Madhyamaka.Ch23V21.noClaimNotCorrect' does not depend on any axioms
'Madhyamaka.Ch23V21.correctIffScopedTruth' does not depend on any axioms
'Madhyamaka.Ch23V21.incorrectIffOppositeTruth' does not depend on any axioms
'Madhyamaka.Ch23V21.falseNotAbsent' does not depend on any axioms
'Madhyamaka.Ch23V21.missingTruthBothLatentValues' does not depend on any axioms
'Madhyamaka.Ch23V21.inapplicableNotFalse' does not depend on any axioms
'Madhyamaka.Ch23V21.nonIncorrectNotCorrect' does not depend on any axioms
'Madhyamaka.Ch23V21.notIncorrectAffirmationNotTruthy' does not depend on any axioms
'Madhyamaka.Ch23V21.eligibleNonIncorrectCorrect' depends on axioms: [propext]
'Madhyamaka.Ch23V21.noObservation' does not depend on any axioms
'Madhyamaka.Ch23V21.observedEvidenceSound' depends on axioms: [propext]
'Madhyamaka.Ch23V21.verifiedCorrect' does not depend on any axioms
'Madhyamaka.Ch23V21.verifiedIncorrectOpposite' does not depend on any axioms
'Madhyamaka.Ch23V21.unknownBoth' does not depend on any axioms
'Madhyamaka.Ch23V21.unsupportedCanBeCorrect' does not depend on any axioms
'Madhyamaka.Ch23V21.unsupportedCanBeIncorrect' does not depend on any axioms
'Madhyamaka.Ch23V21.noEvidenceDecoder' does not depend on any axioms
'Madhyamaka.Ch23V21.supportImpliesCorrect' does not depend on any axioms
'Madhyamaka.Ch23V21.sameConclusionDifferentSupport' depends on axioms: [propext]
'Madhyamaka.Ch23V21.sameConclusionDifferentHistory' does not depend on any axioms
'Madhyamaka.Ch23V21.noSupportFromVerdict' depends on axioms: [propext]
'Madhyamaka.Ch23V21.localNotGlobal' does not depend on any axioms
'Madhyamaka.Ch23V21.localNotGlobalNegative' does not depend on any axioms
'Madhyamaka.Ch23V21.contextComparison' does not depend on any axioms
'Madhyamaka.Ch23V21.scopeChangeNeedsPremise' does not depend on any axioms
'Madhyamaka.Ch23V21.fourCorrectIff' does not depend on any axioms
'Madhyamaka.Ch23V21.oneCorrectNotFour' depends on axioms: [propext]
'Madhyamaka.Ch23V21.incompatible' does not depend on any axioms
'Madhyamaka.Ch23V21.conditionalAloneNotDenial' does not depend on any axioms
'Madhyamaka.Ch23V21.sameAssessmentDifferentTag' does not depend on any axioms
'Madhyamaka.Ch23V21.noTagDecoder' does not depend on any axioms
'Madhyamaka.Ch23V21.receiptScopeMismatch' depends on axioms: [propext]
'Madhyamaka.Ch23V21.receiptCriterionMismatch' depends on axioms: [propext]
'Madhyamaka.Ch23V21.receiptTransfer' does not depend on any axioms
EXIT=0
4690a3e86970c747c91bd28e07284b9ac17ba2b2
4070b4bcc5f6762381801dbc9610228766162a793e441eac5c5d525d98ec33d4  Ch23V21.lean
```

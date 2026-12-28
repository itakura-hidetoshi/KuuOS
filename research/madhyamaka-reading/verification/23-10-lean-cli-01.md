# 23.10 実Lean CLI 検査 01

2026-12-28 JST。公開研究ブランチのみ。CI・独立runner・Lean MCPは実施せず、公式CLIで単体検査。
- Lean v4.30.0-rc2 commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc
- 公式linux archive SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功
- source commit 9c82645f6b065eda39ebadb6f9a9c4c6388cdf58
- git blob 3423a4014871d57ebb96f700416708ae06022a93
- source SHA-256 d71a550387d1a57ced93887d877bb057ba236951691071bda1e9a12ca5811984
- invocation: lean Ch23V10.lean; exit 0
- 初回exit 1（blob 2d6082ab25c6abfddd94dd37229de05e82762c5f、SHA256 16db6df5d39bf0cf9404566fac394a943744ac7eeea6d1508cab80786e05d0af）。cmpEqual の split が既に非等式となった枝を分岐しようとした。converseDoesNotReverseCausation の Decidable 合成失敗。比較分岐を明示し、定義展開後 decide に修復。初回エラーの自動 sorryAx は合格証拠に含めない。最終28定理、24無公理、1 propext、3 propext/Quot.sound。新規公理・sorry/admit/native_decide なし。
- 合格出力と独立Python有限検査：

```text
"4.30.0-rc2"
'Ch23V10.noUnaryReduction' does not depend on any axioms
'Ch23V10.partnerFixed' does not depend on any axioms
'Ch23V10.asymmetricRoles' does not depend on any axioms
'Ch23V10.middleHasBothRoles' does not depend on any axioms
'Ch23V10.noExclusiveUnaryRoles' does not depend on any axioms
'Ch23V10.mutualImplicationDoesNotForceNeither' does not depend on any axioms
'Ch23V10.mutualImplicationDoesNotForceEither' does not depend on any axioms
'Ch23V10.noIndependentWitnessTransfer' does not depend on any axioms
'Ch23V10.swapTwice' does not depend on any axioms
'Ch23V10.cmpSwap' depends on axioms: [propext, Quot.sound]
'Ch23V10.cmpEqual' depends on axioms: [propext, Quot.sound]
'Ch23V10.middleValueChanges' does not depend on any axioms
'Ch23V10.noUnaryComparator' does not depend on any axioms
'Ch23V10.lePairTrans' does not depend on any axioms
'Ch23V10.lePairAntisymm' does not depend on any axioms
'Ch23V10.pairSwap' depends on axioms: [propext]
'Ch23V10.pairTie' depends on axioms: [propext, Quot.sound]
'Ch23V10.incomparabilityWitness' does not depend on any axioms
'Ch23V10.unobservedNotIncomparable' does not depend on any axioms
'Ch23V10.sameMissingDifferentRelations' does not depend on any axioms
'Ch23V10.observedTieDistinctFromMissing' does not depend on any axioms
'Ch23V10.noDecoderOfMissing' does not depend on any axioms
'Ch23V10.observedRecovers' does not depend on any axioms
'Ch23V10.designationConverse' does not depend on any axioms
'Ch23V10.converseDoesNotReverseCausation' does not depend on any axioms
'Ch23V10.unaryFactorIff' does not depend on any axioms
'Ch23V10.sameMetricDifferentObjects' does not depend on any axioms
'Ch23V10.notLessDoesNotImplyGreater' does not depend on any axioms
pairs 81 {'tie': 9, 'low': 27, 'high': 27, 'incomparable': 18} transitivity tests 729
same object distinct comparison ordered triples 402
same missing receipt distinct comparison ordered pairs 4698
all Boolean relations on 3 objects: 512, factorable 8 mismatch 0
```

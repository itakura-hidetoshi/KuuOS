# MMK 23.4 — Lean CLI 検査 01

2026-12-28 JST。実行：公式 Lean v4.30.0-rc2 (commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc, x86_64 Linux)。公式配布アーカイブ SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功。ソース追加コミット dfbc05fe0d1fc678d340ef9ba357e9dfc18bb781。実ソース Git blob 4782331afb4396102d5def5a1ad75170ba2b7eb7、SHA-256 3a29b28af71e954b02aa846c59559b18507ecd81282daa194ffab63a1501ade5。

コマンド: lean Ch23V04.lean（公式配布の実行ファイル、設定変更なし）
初稿12定理も終了0。別経路講評後に通常帰属・共通条件の証人を明示化し、共生モデルと発生・帰属4組の実現を追加して再検査。最終14定理、警告・エラーなし、終了0。sorry/admit・新規公理・native_decide なし。独立教育講評96/100は形式化候補への講評であり、Lean認証ではない。別runner・CI・main統合は実施していない。

```text
"4.30.0-rc2"
'Madhyamaka.Ch23V04.intrinsicNeedsEstablishedBearer' does not depend on any axioms
'Madhyamaka.Ch23V04.noBearerBlocksAttributedOccurrence' does not depend on any axioms
'Madhyamaka.Ch23V04.conventionalBelongingWithoutFixed' does not depend on any axioms
'Madhyamaka.Ch23V04.occurrenceWithoutBelonging' does not depend on any axioms
'Madhyamaka.Ch23V04.belongingWithoutOccurrence' does not depend on any axioms
'Madhyamaka.Ch23V04.localUniqueBearer' does not depend on any axioms
'Madhyamaka.Ch23V04.noConstantBearer' does not depend on any axioms
'Madhyamaka.Ch23V04.varyingBearerWithTransport' does not depend on any axioms
'Madhyamaka.Ch23V04.sharedConditionNotUniqueBearer' does not depend on any axioms
'Madhyamaka.Ch23V04.missingReceiptDifferentAttribution' does not depend on any axioms
'Madhyamaka.Ch23V04.positiveReceiptSound' depends on axioms: [propext]
'Madhyamaka.Ch23V04.negativeReceiptSound' depends on axioms: [propext]
'Madhyamaka.Ch23V04.coEmergenceWithoutPriorBearer' does not depend on any axioms
'Madhyamaka.Ch23V04.allOccurrenceAttributionStates' does not depend on any axioms
EXIT=0
4782331afb4396102d5def5a1ad75170ba2b7eb7
3a29b28af71e954b02aa846c59559b18507ecd81282daa194ffab63a1501ade5  Ch23V04.lean
```

有限列挙（Leanとは別の合成例）：発生・帰属・観測の3 Boolから8状態、64順序対。欠測かつ同一発生で異なる帰属4順序対。正・負受領各2、受領不一致0、発生帰属4組。現実の心的過程、仏教の形而上学、真正な降下障害、KuuOSの実行系についての証明ではない。

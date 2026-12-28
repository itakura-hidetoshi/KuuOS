# 23.19 実Lean CLI検査 01

- 日時：2026-12-29 04:00 JST
- Lean v4.30.0-rc2 (x86_64-unknown-linux-gnu, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc, Release)
- 公式配布 tar.zst SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86（今回照合OK）。
- [固定ソース](https://github.com/itakura-hidetoshi/KuuOS/blob/f89c83747e2b493bf5796b53fe0b9fd883839854/research/madhyamaka-reading/lean/Ch23V19.lean)
- source commit f89c83747e2b493bf5796b53fe0b9fd883839854
- Git blob a701f2543eacb45b0222e0c2184e9efb23a5c155
- SHA-256 5f0874bdb81001a1b23c798cd7fbe83873b1c05466f09b2edc4b939ebf4f97a7
- invocation: lean Ch23V19.lean（公式バイナリ、import Lean）。
- 最終終了コード0、41定理、公理なし20、propextのみ21、禁止公理0。著者による sorry/admit/native_decide/新規公理なし。
- 初回 exit1: 定義を展開せず decide して Decidable 合成失敗。明示 simp に修正。第二回 exit1: presentCases の decide 残存と unused simp 警告。第三回修正後 exit0。失敗時の一時 sorryAx は最終認証対象外。
- CI・Sandbox・mathlib・Lean MCP 今回未実行。
- 独立JS有限列挙（人工モデルのみ）：{"transitions":16,"onset":1,"persist":8,"noOnsetPresent":8,"localNegative":15,"masked":32,"unknown":16,"negative":15,"positive":1,"subsets":512,"validNegativeSets":384,"merges":81920,"properNegativeWithOutsideCounterexample":128,"relations":16,"emptyDesignationsNonemptyPersons":1,"mismatches":0}。

## 実出力
```
"4.30.0-rc2"
'Madhyamaka.Ch23V19.onsetPresent' does not depend on any axioms
'Madhyamaka.Ch23V19.onsetNotPreviouslyPresent' does not depend on any axioms
'Madhyamaka.Ch23V19.persistentNotOnset' does not depend on any axioms
'Madhyamaka.Ch23V19.noOnsetNotNoPresent' depends on axioms: [propext]
'Madhyamaka.Ch23V19.absentNotCleared' depends on axioms: [propext]
'Madhyamaka.Ch23V19.absentCouldBeCleared' depends on axioms: [propext]
'Madhyamaka.Ch23V19.noOnsetCases' depends on axioms: [propext]
'Madhyamaka.Ch23V19.presentCases' depends on axioms: [propext]
'Madhyamaka.Ch23V19.generationIff' depends on axioms: [propext]
'Madhyamaka.Ch23V19.noTriggerNoGeneration' depends on axioms: [propext]
'Madhyamaka.Ch23V19.noRecipientNoGeneration' depends on axioms: [propext]
'Madhyamaka.Ch23V19.noPermissionNoGeneration' depends on axioms: [propext]
'Madhyamaka.Ch23V19.persistenceWithoutGeneration' depends on axioms: [propext]
'Madhyamaka.Ch23V19.localFailure' depends on axioms: [propext]
'Madhyamaka.Ch23V19.changedConditions' depends on axioms: [propext]
'Madhyamaka.Ch23V19.localNotUniversal' depends on axioms: [propext]
'Madhyamaka.Ch23V19.restrictNegative' does not depend on any axioms
'Madhyamaka.Ch23V19.mergeNegative' does not depend on any axioms
'Madhyamaka.Ch23V19.coveredNegative' does not depend on any axioms
'Madhyamaka.Ch23V19.incompleteCoverageCounterexample' depends on axioms: [propext]
'Madhyamaka.Ch23V19.observeSound' depends on axioms: [propext]
'Madhyamaka.Ch23V19.falseNegativeNotSound' depends on axioms: [propext]
'Madhyamaka.Ch23V19.falsePositiveNotSound' depends on axioms: [propext]
'Madhyamaka.Ch23V19.observedNegative' does not depend on any axioms
'Madhyamaka.Ch23V19.observedPositive' does not depend on any axioms
'Madhyamaka.Ch23V19.missingBoth' depends on axioms: [propext]
'Madhyamaka.Ch23V19.missingNotNegative' does not depend on any axioms
'Madhyamaka.Ch23V19.noUnknownDecoder' does not depend on any axioms
'Madhyamaka.Ch23V19.reobserveBoth' does not depend on any axioms
'Madhyamaka.Ch23V19.noEpisodeNoDesignation' does not depend on any axioms
'Madhyamaka.Ch23V19.designationWitness' does not depend on any axioms
'Madhyamaka.Ch23V19.noAttributionNotNoPerson' does not depend on any axioms
'Madhyamaka.Ch23V19.designationNotEveryContext' depends on axioms: [propext]
'Madhyamaka.Ch23V19.differentContextDifferentAttribution' depends on axioms: [propext]
'Madhyamaka.Ch23V19.noGlobalAttributionDecoder' depends on axioms: [propext]
'Madhyamaka.Ch23V19.emptyCoverage' does not depend on any axioms
'Madhyamaka.Ch23V19.noWitnessEmptyCoverage' does not depend on any axioms
'Madhyamaka.Ch23V19.nonemptyCoverageWitness' does not depend on any axioms
'Madhyamaka.Ch23V19.noScopedEpisode' does not depend on any axioms
'Madhyamaka.Ch23V19.scopedDesignationWitness' does not depend on any axioms
'Madhyamaka.Ch23V19.scopeCannotBeErased' does not depend on any axioms
EXIT=0
a701f2543eacb45b0222e0c2184e9efb23a5c155
5f0874bdb81001a1b23c798cd7fbe83873b1c05466f09b2edc4b939ebf4f97a7  Ch23V19.lean
```

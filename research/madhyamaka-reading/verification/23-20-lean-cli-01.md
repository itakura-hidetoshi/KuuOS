# 23.20 実Lean CLI検査 01

- 日時：2026-12-29 05:04 JST
- Lean v4.30.0-rc2 (x86_64-unknown-linux-gnu, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc, Release)
- 公式tar.zst SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86（照合OK）
- [固定ソース](https://github.com/itakura-hidetoshi/KuuOS/blob/3d2bda1905db2e1d469445fddd84e0ca8125c3d3/research/madhyamaka-reading/lean/Ch23V20.lean)
- source commit 3d2bda1905db2e1d469445fddd84e0ca8125c3d3
- Git blob 47de195181007ca90d28278be41268e6e75b7b06
- SHA-256 85d56b6b7c0c01dfa8d185fea16af3d50305c42db470ff369d09bd5684968e22
- invocation: lean Ch23V20.lean（公式バイナリ、import Lean）
- 終了0、43定理、{"none":20,"propext":21,"Quot.sound":2}、禁止公理0。sorry/admit/native_decide/新規公理なし。初回コンパイル成功。
- CI・Sandbox・mathlib・Lean MCP 今回未実行。
- 独立JS有限列挙（人工モデルのみ）：{"tables":16,"firstOnly":4,"secondOnly":4,"both":2,"neither":10,"diagonalClasses":4,"diagonalAmbiguous":4,"diagPairs":64,"diagPairsDifferent":48,"fullTableWorlds":32,"fullTableAmbiguous":16,"maskChecks":128,"unknown":64,"visible":64,"reframeChecks":64,"mismatch":0,"localXEffect":16,"localYEffect":16,"pairCases":128,"availablePairs":32,"blockedPairs":96,"effectChecks":32}。

## 実出力
```
"4.30.0-rc2"
'Madhyamaka.Ch23V20.firstOnlyNoEffectY' does not depend on any axioms
'Madhyamaka.Ch23V20.secondOnlyNoEffectX' does not depend on any axioms
'Madhyamaka.Ch23V20.firstOnlyIff' does not depend on any axioms
'Madhyamaka.Ch23V20.secondOnlyIff' does not depend on any axioms
'Madhyamaka.Ch23V20.constantBoth' does not depend on any axioms
'Madhyamaka.Ch23V20.bothConstant' does not depend on any axioms
'Madhyamaka.Ch23V20.jointFirstEffect' depends on axioms: [propext]
'Madhyamaka.Ch23V20.jointSecondEffect' depends on axioms: [propext]
'Madhyamaka.Ch23V20.noFirstAlone' depends on axioms: [propext]
'Madhyamaka.Ch23V20.noSecondAlone' depends on axioms: [propext]
'Madhyamaka.Ch23V20.jointOccurs' does not depend on any axioms
'Madhyamaka.Ch23V20.conjunctAbsentWhenEitherMissing' depends on axioms: [propext]
'Madhyamaka.Ch23V20.jointNoEffectInBlockedContext' depends on axioms: [propext]
'Madhyamaka.Ch23V20.orNoEffectAtTrue' depends on axioms: [propext]
'Madhyamaka.Ch23V20.orEffectsAtFalse' depends on axioms: [propext]
'Madhyamaka.Ch23V20.parityEffects' depends on axioms: [propext]
'Madhyamaka.Ch23V20.parityDirectionChanges' does not depend on any axioms
'Madhyamaka.Ch23V20.sameDiagonal' does not depend on any axioms
'Madhyamaka.Ch23V20.differentOffDiagonal' does not depend on any axioms
'Madhyamaka.Ch23V20.noDiagonalDecoder' depends on axioms: [Quot.sound]
'Madhyamaka.Ch23V20.firstSecondSameDiagonal' does not depend on any axioms
'Madhyamaka.Ch23V20.firstSecondDifferentIntervention' depends on axioms: [propext]
'Madhyamaka.Ch23V20.tableReconstructs' does not depend on any axioms
'Madhyamaka.Ch23V20.tableRoundtrip' does not depend on any axioms
'Madhyamaka.Ch23V20.tableIdentifiesResponse' depends on axioms: [Quot.sound]
'Madhyamaka.Ch23V20.sameTableDifferentWorld' does not depend on any axioms
'Madhyamaka.Ch23V20.noWorldDecoder' does not depend on any axioms
'Madhyamaka.Ch23V20.missingBothValues' does not depend on any axioms
'Madhyamaka.Ch23V20.missingNotFalse' depends on axioms: [propext]
'Madhyamaka.Ch23V20.visibleSound' depends on axioms: [propext]
'Madhyamaka.Ch23V20.reframeInvolution' does not depend on any axioms
'Madhyamaka.Ch23V20.parityBecomesFirst' does not depend on any axioms
'Madhyamaka.Ch23V20.firstFactorAfterReframe' does not depend on any axioms
'Madhyamaka.Ch23V20.parityNotFirstFactor' depends on axioms: [propext]
'Madhyamaka.Ch23V20.parityNotSecondFactor' depends on axioms: [propext]
'Madhyamaka.Ch23V20.localEffectNotTransported' depends on axioms: [propext]
'Madhyamaka.Ch23V20.transferEffect' depends on axioms: [propext]
'Madhyamaka.Ch23V20.sameCurrentOutputDifferentEffects' depends on axioms: [propext]
'Madhyamaka.Ch23V20.orNotFirstFactor' depends on axioms: [propext]
'Madhyamaka.Ch23V20.orNotSecondFactor' depends on axioms: [propext]
'Madhyamaka.Ch23V20.gatedMissing' does not depend on any axioms
'Madhyamaka.Ch23V20.fullPairSound' depends on axioms: [propext]
'Madhyamaka.Ch23V20.availablePairDetectsEffect' depends on axioms: [propext]
EXIT=0
47de195181007ca90d28278be41268e6e75b7b06
85d56b6b7c0c01dfa8d185fea16af3d50305c42db470ff369d09bd5684968e22  Ch23V20.lean
```

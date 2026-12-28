# MMK 23.5 — Lean CLI 検査 01

2026-12-28 JST。公式 Lean v4.30.0-rc2 (commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc, x86_64 Linux)。配布アーカイブSHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功。ソース commit 7d2ccd8b274ebe5bda71c9659d04407689cd52a2、Git blob b9183b7be9c640a13ff048c1ea1098180ee07fc6、SHA256 fd8d0c780f17d93bb7dee889c9f7d7e978fa3b378ca61a3fc87845625073cafb。

コマンド: lean Ch23V05.lean（公式配布実行ファイル、環境設定変更なし）。
初稿13定理: 終了1。noCoverageCounterexample の複数タクティク行の構文と型不一致、予約語 mutual を定義名にしたことによる構文エラー。コンパイラの回復用 sorryAx が1件出たため採用せず。明示的な excluded 証人・mutualEquations への改名で修復、13定理終了0。その後別経路講評に従い6定理を追加、最終実行は終了0。最終19定理、13公理なし、6 propext、警告・エラーなし、sorry/admit、新規公理、native_decide なし。CI・別runner・main統合未実施。

```text
"4.30.0-rc2"
'Madhyamaka.Ch23V05.fiveExcluded' does not depend on any axioms
'Madhyamaka.Ch23V05.establishedBlockedWithCoverage' does not depend on any axioms
'Madhyamaka.Ch23V05.twoDirectionsNeedCoverage' does not depend on any axioms
'Madhyamaka.Ch23V05.noCoverageCounterexample' does not depend on any axioms
'Madhyamaka.Ch23V05.forwardCoverageNotBackward' does not depend on any axioms
'Madhyamaka.Ch23V05.differentYetDependent' does not depend on any axioms
'Madhyamaka.Ch23V05.reverseInterchangesContainment' does not depend on any axioms
'Madhyamaka.Ch23V05.ownershipNotReciprocal' does not depend on any axioms
'Madhyamaka.Ch23V05.noConditionUnique' depends on axioms: [propext]
'Madhyamaka.Ch23V05.withConditionTwoSolutions' depends on axioms: [propext]
'Madhyamaka.Ch23V05.sameConditionNotUnique' does not depend on any axioms
'Madhyamaka.Ch23V05.cycleNeedNotExist' depends on axioms: [propext]
'Madhyamaka.Ch23V05.sameObservationsDifferentIntervention' does not depend on any axioms
'Madhyamaka.Ch23V05.concreteNoCoverage' does not depend on any axioms
'Madhyamaka.Ch23V05.sameObjectTwoRoles' does not depend on any axioms
'Madhyamaka.Ch23V05.relationConditionSensitive' depends on axioms: [propext]
'Madhyamaka.Ch23V05.fixedPointsDoNotGuaranteeConvergence' does not depend on any axioms
'Madhyamaka.Ch23V05.bilateralInterventionIdentifies' depends on axioms: [propext]
'Madhyamaka.Ch23V05.oneDirectionInsufficient' depends on axioms: [propext]
EXIT=0
b9183b7be9c640a13ff048c1ea1098180ee07fc6
fd8d0c780f17d93bb7dee889c9f7d7e978fa3b378ca61a3fc87845625073cafb  Ch23V05.lean
```

独立合成列挙: 五枝真偽×成立64、被覆63、被覆欠損1、全枝否定かつ被覆かつ成立0。相互方程式4状態×2外部条件、解1/2、否定循環4状態解0。3モデル×2外生条件、各2方向反転介入の署名3種。同期2周期と一方向の識別不能は上記Leanで検査済み。94/100は別経路講評点でありLean認証率ではない。形式化は古典の論証の条件と限界を切り出した現代的合成モデルであり、真正なサイト降下・心理過程・無自性一般の証明ではない。

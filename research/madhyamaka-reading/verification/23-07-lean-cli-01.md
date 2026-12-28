# 第322回 23.7 実Lean検査

- 日付: 2026-12-28 JST
- 公式 Lean 4.30.0-rc2 Linux release SHA256: 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86（実ダウンロード照合 OK）
- Binary: Lean 4.30.0-rc2, x86_64-unknown-linux-gnu, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc, Release
- Source commit: 4fd48186fb75ed0b7dcff1f4180eb33ca63c9ec9
- Git blob: 5a726112ac1343a4dbbffcdd7770aa473176a9f7
- SHA256: ecf9a250cc32022c8a29abf6eb6177fce3478e7107ddde31cdd6dc3b98f0f898
- Command: lean Ch23V07.lean（公式固定バイナリ）。exit 0.
- 26定理（19公理なし、7 propext）。著者による sorry/admit/native_decide/new axiom なし。初回は Bool.and_eq_true.mp が存在せず2件エラー、Leanのエラー回復により sorryAx が一時出力されたため不採用（exit 1）；simp で修復し21定理 exit 0。別経路講評95点の改善を反映して5定理追加、再実行 exit 0。以下は採用版の実出力。CI、main統合、Lean MCP独立認証は未実施。

```text
"4.30.0-rc2"
'Madhyamaka.Ch23V07.objectRoundTrip' does not depend on any axioms
'Madhyamaka.Ch23V07.facultyRoundTrip' does not depend on any axioms
'Madhyamaka.Ch23V07.matchingInjective' does not depend on any axioms
'Madhyamaka.Ch23V07.composedNeed' does not depend on any axioms
'Madhyamaka.Ch23V07.necessaryNotSufficient' does not depend on any axioms
'Madhyamaka.Ch23V07.contactNeedsMatch' depends on axioms: [propext]
'Madhyamaka.Ch23V07.contactNeedsAvailable' depends on axioms: [propext]
'Madhyamaka.Ch23V07.receiptNeedsContact' depends on axioms: [propext]
'Madhyamaka.Ch23V07.distortionNeedsContact' depends on axioms: [propext]
'Madhyamaka.Ch23V07.reactionNeedsDistortionWithoutAlternate' depends on axioms: [propext]
'Madhyamaka.Ch23V07.reactionNeedsObjectWithoutAlternate' depends on axioms: [propext]
'Madhyamaka.Ch23V07.availableNotSufficientForContact' does not depend on any axioms
'Madhyamaka.Ch23V07.matchingNotSufficientForContact' does not depend on any axioms
'Madhyamaka.Ch23V07.contactNotSufficientForReceipt' does not depend on any axioms
'Madhyamaka.Ch23V07.noReceiptYetDistortion' does not depend on any axioms
'Madhyamaka.Ch23V07.sameContactReceiptDifferentProjection' does not depend on any axioms
'Madhyamaka.Ch23V07.sameDistortionDifferentReaction' does not depend on any axioms
'Madhyamaka.Ch23V07.alternateWithoutObject' does not depend on any axioms
'Madhyamaka.Ch23V07.mentalObjectContact' does not depend on any axioms
'Madhyamaka.Ch23V07.exactLocalResponse' depends on axioms: [propext]
'Madhyamaka.Ch23V07.receiptDoesNotDetermineReaction' does not depend on any axioms
'Madhyamaka.Ch23V07.sameKindDifferentIndividuals' does not depend on any axioms
'Madhyamaka.Ch23V07.sameValueDifferentReference' does not depend on any axioms
'Madhyamaka.Ch23V07.contextWitnessBlocksFactor' does not depend on any axioms
'Madhyamaka.Ch23V07.unknownDistinct' does not depend on any axioms
'Madhyamaka.Ch23V07.sameIndividualContextFactorFails' does not depend on any axioms
EXIT=0
5a726112ac1343a4dbbffcdd7770aa473176a9f7
ecf9a250cc32022c8a29abf6eb6177fce3478e7107ddde31cdd6dc3b98f0f898  Ch23V07.lean

```

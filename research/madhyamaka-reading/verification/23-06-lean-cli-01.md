# MMK 23.6 — Lean CLI 検査 01

2026-12-28 JST。公式 Lean v4.30.0-rc2 (commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc, x86_64 Linux)、配布アーカイブ SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功。source commit 9e9996e2c052a517f45b71eb1e5f36e8b251049c、Git blob 46ab634426dbf865e94fec8966b54c868750296c、SHA256 991cac04fab7cef23affa037abf1c3a495a7a90e241271ba5b04e50dc67e4c28。

コマンド: lean Ch23V06.lean（公式実行ファイル、環境設定変更なし）。初稿15定理すべて終了0。別経路講評後に局所支持原因、依存の排他条件、関係ない原因の反例、規則反転による反応変化の必要十分条件、同一記録異反応を追加。最終20定理、17公理なし・3 propext、終了0、警告・エラーなし。sorry/admit、新規公理、native_decide なし。CI・別runner・main統合未実施。96/100は独立講評点。

```text
"4.30.0-rc2"
'Madhyamaka.Ch23V06.intrinsicEffectBlocked' does not depend on any axioms
'Madhyamaka.Ch23V06.noOrdinaryCauseBlocksEffect' does not depend on any axioms
'Madhyamaka.Ch23V06.intrinsicBridgeNotAutomatic' does not depend on any axioms
'Madhyamaka.Ch23V06.ordinaryEfficacyWithoutIntrinsicCause' does not depend on any axioms
'Madhyamaka.Ch23V06.sameInputDifferentAppraisal' does not depend on any axioms
'Madhyamaka.Ch23V06.falseContentActualDistortionAndReaction' does not depend on any axioms
'Madhyamaka.Ch23V06.distortionNotSufficient' does not depend on any axioms
'Madhyamaka.Ch23V06.distortionNotNecessaryWithAlternate' does not depend on any axioms
'Madhyamaka.Ch23V06.distortionNecessaryWithoutAlternate' depends on axioms: [propext]
'Madhyamaka.Ch23V06.sufficientWithEnabling' depends on axioms: [propext]
'Madhyamaka.Ch23V06.revisionReversesAppraisal' does not depend on any axioms
'Madhyamaka.Ch23V06.selectiveRevisionChangesReaction' does not depend on any axioms
'Madhyamaka.Ch23V06.correctionDoesNotRemoveAlternate' does not depend on any axioms
'Madhyamaka.Ch23V06.missingReceiptDoesNotExcludeDistortion' does not depend on any axioms
'Madhyamaka.Ch23V06.changingObservationLeavesReaction' does not depend on any axioms
'Madhyamaka.Ch23V06.localizedIntrinsicEffectBlocked' does not depend on any axioms
'Madhyamaka.Ch23V06.dependentEffectNotIntrinsic' does not depend on any axioms
'Madhyamaka.Ch23V06.unrelatedIntrinsicCauseDoesNotPreventLocalConclusion' does not depend on any axioms
'Madhyamaka.Ch23V06.revisionEffectExactlyWhenEnabledNoAlternate' depends on axioms: [propext]
'Madhyamaka.Ch23V06.equalReceiptDifferentReaction' does not depend on any axioms
EXIT=0
46ab634426dbf865e94fec8966b54c868750296c
991cac04fab7cef23affa037abf1c3a495a7a90e241271ba5b04e50dc67e4c28  Ch23V06.lean
```

独立合成列挙: 64状態、規則反転で反応変化16（消失8、生起8）、別経路による残存16、欠測かつ誤りと反応12、必要十分条件不一致0、同受領・刺激・規則で異反応240順序対。定理は明示した条件付きモデルのみ、実際の仏教・心理・空OS本番・一般的因果移送の認証ではない。

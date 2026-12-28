# 23.3 固定Lean CLI実検査

2026-12-28 JST。再接続時には以前展開した実行ファイルを観測できず、公式配布を一時作業領域に再取得。公式資産SHA-256との一致を確認してから展開した Lean v4.30.0-rc2 を使用。既存環境設定、main、CIの変更なし。

- [公式配布](https://github.com/leanprover/lean4/releases/tag/v4.30.0-rc2) SHA-256 `5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86`
- Lean commit `3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc`
- 実行対象 source commit `df584324f1a8a019de9240d12d498f9813fa5597`、blob `32a5f19225365c9e99235d1241b9152f2d173a97`
- SHA-256 `daa990ec880bb969863ac2eb2387e33ecf6ae7c1b9476dec67f1f895d9487b24`
- `lean Ch23V03.lean` 最終終了コード0、11定理（標準公理propextのみ1件、依存公理なし10件）、エラー・警告なし、sorry・新規公理・native_decideなし。
- 初回実検査は exit 1：unseenNegativeStillEstablishable の山括弧内 tactic の構文で2エラー、同宣言にコンパイラのエラー回復による sorryAx。両方の矛盾除去を Bool.noConfusion に置換し、同じ固定版で再実行した最終証明の依存公理から sorryAx 消失。初回を成功扱いしない。
- 別経路講評（候補8定理、暫定92点）を受け、ログの健全性と未取得を区別する3定理を追加。通常教育チャットではない。
- 別runner・CIなし。指定された論理模型のみ検査し、自性・煩悩・帰属の全哲学的主張を証明したわけではない。

## 最終実出力

```text
Lean (version 4.30.0-rc2, x86_64-unknown-linux-gnu, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc, Release)
32a5f19225365c9e99235d1241b9152f2d173a97
daa990ec880bb969863ac2eb2387e33ecf6ae7c1b9476dec67f1f895d9487b24  Ch23V03.lean
"4.30.0-rc2"
'Madhyamaka.Ch23V03.transferWithBridges' does not depend on any axioms
'Madhyamaka.Ch23V03.positiveBridgeAloneInsufficient' does not depend on any axioms
'Madhyamaka.Ch23V03.negativeBridgeAloneInsufficient' does not depend on any axioms
'Madhyamaka.Ch23V03.occurrenceWithoutSelfCertificates' does not depend on any axioms
'Madhyamaka.Ch23V03.attributionWithoutSelfCertificates' does not depend on any axioms
'Madhyamaka.Ch23V03.sameReportDifferentAttribution' depends on axioms: [propext]
'Madhyamaka.Ch23V03.sameCertificateStateDifferentOccurrence' does not depend on any axioms
'Madhyamaka.Ch23V03.bothEstablishmentsMayFail' does not depend on any axioms
'Madhyamaka.Ch23V03.unseenPositiveStillEstablishable' does not depend on any axioms
'Madhyamaka.Ch23V03.unseenNegativeStillEstablishable' does not depend on any axioms
'Madhyamaka.Ch23V03.negativeReceiptNeedsSoundness' does not depend on any axioms
```

# 23.2 固定Lean CLI実検査

2026-12-28 JST。前回の共有保存先は再接続時に観測できなかった。公式配布 Lean v4.30.0-rc2 を一時作業領域に取得し、既知の公式資産SHA-256と一致した後に展開・実行。既存環境設定やmain・CIは変更していない。

- [公式配布](https://github.com/leanprover/lean4/releases/tag/v4.30.0-rc2) SHA-256 `5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86`
- Lean commit `3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc`
- source commit `a300cd8309fbacabb7ea6bc387cdc3e4638561b4`
- source blob `6f5194a2ff9abcd3c1dc0351e9ac10b41942d5b1`
- source SHA-256 `f6e242909b25ff9879eb645656b5ba288a678c74fbe3a97776096478ff17bf90`
- 実行 `lean Ch23V02.lean`、終了コード0、最終10定理すべて依存公理なし、エラー・警告なし（初回は定数関数の未使用引数警告のみ、匿名引数に修正して再実行）。sorry・新規公理・native_decideなし。
- 別経路講評は8定理候補に対し暫定94点。講評を受けて任意モデルの統制対と潜在値反例の2定理を追加。通常教育チャットへの提出ではない。
- 別runner認証・CIなし。有限模型と論理的含意の検証であって、煩悩の全機構や仏教の自性否定そのものの証明ではない。

## 実出力

```text
Lean (version 4.30.0-rc2, x86_64-unknown-linux-gnu, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc, Release)
6f5194a2ff9abcd3c1dc0351e9ac10b41942d5b1
f6e242909b25ff9879eb645656b5ba288a678c74fbe3a97776096478ff17bf90  Ch23V02.lean
"4.30.0-rc2"
'Madhyamaka.Ch23V02.sensitivityRefutesInvariance' does not depend on any axioms
'Madhyamaka.Ch23V02.selectiveIntervention' does not depend on any axioms
'Madhyamaka.Ch23V02.presentWithoutInvariant' does not depend on any axioms
'Madhyamaka.Ch23V02.appraisalNotSufficient' does not depend on any axioms
'Madhyamaka.Ch23V02.equalReportDifferentArising' does not depend on any axioms
'Madhyamaka.Ch23V02.differentReportSameArising' does not depend on any axioms
'Madhyamaka.Ch23V02.restrictedInvariantNotGlobal' does not depend on any axioms
'Madhyamaka.Ch23V02.noSensitivityDoesNotIdentifyMechanism' does not depend on any axioms
'Madhyamaka.Ch23V02.controlledContrastRefutesInvariant' does not depend on any axioms
'Madhyamaka.Ch23V02.invariantLatentNotExcluded' does not depend on any axioms
```

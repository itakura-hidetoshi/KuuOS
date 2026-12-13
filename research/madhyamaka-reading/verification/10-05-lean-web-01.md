# 10.05-lean-web-01：実Lean単体検査

- 対象：[Ch10V05ReachAndContinuance.lean](../lean/Ch10V05ReachAndContinuance.lean)、UTF-8 3,043 B、LF 91、Git blob `162662c7abb305660eda1c258bce4d8bcf2e5c50`、SHA-256 `0c1ac95dac1f58d96ce28ed72acef0382247a7f30aba661fd57fbf84f5581a6f`。
- 2026-12-13 JST、Lean Web の Lean v4.37.0-rc2。最終エディタからコピーし、入力バイト列と一致。EOF MathlibDemo.lean:92:0、All Messages は情報9・エラー0・警告0。CLI終了コードは非該当。
- 初稿の Bool の真の分岐で等式の目標が既に反射律に簡約されていたため、`exact h` を `rfl` に修正。以下は反例を増補した最終稿の再検査結果。初稿のエラーは合格に数えない。

`#print axioms`（すべて名前空間 `Ch10V05ReachAndContinuance`）：

- `samplesMayMissLoss`: 公理依存なし
- `notRequiredStillUsable`: 公理依存なし
- `litReadingsMayHideReplacement`: 公理依存なし
- `noBurnOfNoReach`: 公理依存なし
- `noScopedLossOfNoReach`: 公理依存なし
- `litAtEveryStep`: 公理依存なし
- `noLossWithoutInitialLight`: 公理依存なし
- `noReachStillMayGoOut`: 公理依存なし
- `distinctMayReach`: 公理依存なし

合成例の型検査であり、この偈の証明、現実の燃焼過程、空OS本体の認証、CI実行ではない。

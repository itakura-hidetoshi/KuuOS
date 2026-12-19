# MMK 20.15 Lean Web単体検査

- 日付：2026-12-19 JST
- 対象：[Ch20V15.lean](../lean/Ch20V15.lean)、[読解](../readings/20-15.md)
- 環境：[Lean Web](https://live.lean-lang.org/)（Latest Mathlib with Lean v4.38.0-rc1、MathlibDemo.lean、All Messages）
- 検査：入力を全選択で再取得し完全一致。最終メッセージは情報11件、エラーと警告なし。
- UTF-8 2,695 bytes。SHA-256 `c0feaa9da99bc7e0ada3a57f11e6e28025e3a20148fcb71ea268436adbdc549e`、Git blob `497b891b838f0067944ab6ba18c15632d82fa4a9`。
- ブラウザ検査であり、CLIの終了コード、リポジトリCI、独立認証は取得していない。

- `MMK.Ch20V15.noFreshByPriorMeeting`: 公理依存なし
- `MMK.Ch20V15.noFreshWithoutMeeting`: 公理依存なし
- `MMK.Ch20V15.noFreshWithPrior`: 公理依存なし
- `MMK.Ch20V15.jointlyEnabled`: 公理依存なし
- `MMK.Ch20V15.freshFruit`: 公理依存なし
- `MMK.Ch20V15.noCoPresence`: 公理依存なし
- `MMK.Ch20V15.lossOfEitherInput`: 公理依存なし
- `MMK.Ch20V15.firstFruitWithBoundaryMeeting`: 公理依存なし
- `MMK.Ch20V15.boundaryMeetingNotPrior`: 公理依存なし
- `MMK.Ch20V15.unknownNotNegative`: 公理依存なし
- `MMK.Ch20V15.onlyCheckedNegative`: 公理依存なし

検査対象は与えた仮定の帰結および合成例だけであり、原典の主張全体、因果理論、実運用を認証するものではない。

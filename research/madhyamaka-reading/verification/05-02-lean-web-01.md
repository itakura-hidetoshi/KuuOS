# 05-02｜Lean Web 検査記録
- 日付：2026-12-10 JST。対象：[Ch05V02UnmarkedBearer.lean](../lean/Ch05V02UnmarkedBearer.lean)。
- 実行：Lean Web、Latest Mathlib、Lean v4.37.0-rc2。エディタ貼付後の全選択コピーとの一致を確認。
- 最終診断：MathlibDemo.lean EOF 147:0。All Messages＝情報13件、警告・エラー0件。初回の追加分未反映と予約語 `exists` を修正し、全入力で再検査。プロセス終了コード・独立CI・実運用検査なし。
- 入力：UTF-8 5,791バイト、146 LF行。SHA-256 `bc916e6da08b17de6a7f0ce050d64aaff30bc3b053abbccc1ae0e55098541b60`。Git blob `cdae50fc1598dce1875bad094fe668b3aa685562`。
- 13宣言の `#print axioms` はいずれも公理依存なし。

- `Madhyamaka.Ch05V02.markedFromCoverage`
- `Madhyamaka.Ch05V02.excludesUnmarked`
- `Madhyamaka.Ch05V02.noCoverageCountermodel`
- `Madhyamaka.Ch05V02.noBridgeCountermodel`
- `Madhyamaka.Ch05V02.oneMarkMissing`
- `Madhyamaka.Ch05V02.identicalLogsDifferentMarks`
- `Madhyamaka.Ch05V02.noBearerNoApplication`
- `Madhyamaka.Ch05V02.earlyAbsenceDoesNotSettleLate`
- `Madhyamaka.Ch05V02.noLateApplicationWithEarlierBridge`
- `Madhyamaka.Ch05V02.bothStayWithinCoverage`
- `Madhyamaka.Ch05V02.sameActualDifferentDependence`
- `Madhyamaka.Ch05V02.markedViaTwoAxes`
- `Madhyamaka.Ch05V02.missingAxisBridgeCountermodel`

証明範囲は明示的な条件命題と合成反例のみ。

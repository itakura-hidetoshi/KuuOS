# 05-03｜Lean Web 検査記録
- 日付：2026-12-10 JST。対象：[Ch05V03IndexedApplication.lean](../lean/Ch05V03IndexedApplication.lean)。
- 実行：Lean Web、Latest Mathlib、Lean v4.37.0-rc2。入力後の全選択コピーと照合。
- 途中診断：観測の一括パターンで一定理に propext・Classical.choice が表示され、続く Bool.rec 版でコード生成エラーを観測。分岐を単一Boolごとの完全な場合分けに修正し、添削反映時の変数名と構成子の衝突警告も解消した。
- 最終：MathlibDemo.lean EOF 125:0、情報15件、警告・エラー0件。終了コード・独立CI・実運用検査はなし。
- 入力：UTF-8 4,845バイト、124 LF行。SHA-256 `0b3174b147c0f8c4c3297d3644cf82690177c55201e0804ee8867bb657c211c6`。Git blob `ed934b4c8dab78cd13af00fd8f3e01f6c1a38969`。
- 次の15宣言の `#print axioms` はいずれも公理依存なし。

- `Madhyamaka.Ch05V03.establishedNotFresh`
- `Madhyamaka.Ch05V03.confirmedNotNecessarilyFresh`
- `Madhyamaka.Ch05V03.hasMarkAndAddsAnother`
- `Madhyamaka.Ch05V03.otherMarkBlockedOnlyUnderGivenConditions`
- `Madhyamaka.Ch05V03.exclusivityAllowsReplacement`
- `Madhyamaka.Ch05V03.noThirdOutsideComplement`
- `Madhyamaka.Ch05V03.missingNotNegative`
- `Madhyamaka.Ch05V03.noFreshWithoutLaterBearer`
- `Madhyamaka.Ch05V03.firstMarkAndLaterBearerCompatible`
- `Madhyamaka.Ch05V03.exclusionFromBranches`
- `Madhyamaka.Ch05V03.coverageAloneDoesNotBlock`
- `Madhyamaka.Ch05V03.noRecordNotNegative`
- `Madhyamaka.Ch05V03.conflictNotNoData`
- `Madhyamaka.Ch05V03.indexedExclusion`
- `Madhyamaka.Ch05V03.specificPriorAbsenceCanHaveTrigger`

証明範囲は明示的な条件命題と合成反例のみ。

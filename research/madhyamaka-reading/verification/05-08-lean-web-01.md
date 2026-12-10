# 05.08 Lean Web検査記録

- 2026-12-10 JST。[対象](../lean/Ch05V08ObservationWithoutFixation.lean)はUTF-8、最終LF込み129行、5,217 bytes。
- SHA-256: `4891cb9e013bb8a9e677c2d36e4096c805499ae9228056a05175347a58f38c71`。Git blob: `77e910d44b7bde9d1150286aa97c3555f51a6b98`。
- Lean Web（Latest Mathlib、Lean v4.37.0-rc2）。エディタから本文を戻し、文末130:0、All Messagesは情報19件、警告・エラー0件、以下の公理出力19件を確認。シェルでは同じ内容のハッシュと長さを照合。CLIの終了コードは取得していない。Lake、独立CI、実運用への接続は今回行っていない。
- 初稿の自然数の反例で後者関数の単射性を明示せず型不一致が出た。単射性を用いた直接証明に直し、時系列の向きに独立の根拠を要求する反例と限定的な判断の利用を加え、全体を再検査した。

- `arisingUndercutsNever`：公理依存なし。
- `cessationUndercutsAlways`：公理依存なし。
- `phasesMustDiffer`：公理依存なし。
- `twoTimesDoNotSetATrajectory`：公理依存なし。
- `verifyWithBridge`：公理依存なし。
- `observedWithoutTruthBridge`：公理依存なし。
- `notObservedAllowsBoth`：公理依存なし。
- `releasePreservesRecordAndScopedJudgment`：公理依存なし。
- `suspendIsNotDenial`：公理依存なし。
- `sameRecordCanHaveDifferentJudgments`：公理依存なし。
- `holdDoesNotEstablishOpposite`：公理依存なし。
- `observationCanRemainWithoutFixation`：公理依存なし。
- `earlierVindicationDoesNotSetNewScope`：公理依存なし。
- `noFixationDoesNotValidateTheMethod`：公理依存なし。
- `scopedUseWithoutFixation`：公理依存なし。
- `validatedStatementDoesNotGiveAuthority`：公理依存なし。
- `releasingDoesNotForceCounterView`：公理依存なし。
- `phasePolarityAloneDoesNotOrderTimes`：公理依存なし。
- `orderedArisingPreservesLocalEvidence`：公理依存なし。

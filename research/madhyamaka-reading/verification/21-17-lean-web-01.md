# 21-17-lean-web-01｜合成Lean検査

- 2026-12-20 JST、Lean Web の Latest Mathlib with Lean v4.38.0-rc2、MathlibDemo.lean / All Messages。
- 初稿6定理の検査後、講評を受けて残存・停止・恒久終了・再開条件を追加。中間稿では構造体の値の二箇所でフィールド数の不一致を検出し修正した。最終版は情報11件、エラー・警告なし。
- 3541 UTF-8 bytes、SHA-256 `903649f1a3a769888b697651445d835636995535570c026d5898409b0b5c292f`、Git blob `1da15e8c7f2dc62e13ac2aa953b6792a54e449f9`。
- `#print axioms` で11定理すべてが公理に依存しないことを確認：`laterAbsenceConflictsWithPersistence`、`stoppingDoesNotUndoPast`、`fixedStopOppositeArchive`、`noArchiveDoesNotUndoEvent`、`pastArchiveDoesNotGrantCurrentAbility`、`unobservedStopCanMaskBothStates`、`stoppingCompatibleWithExisting`、`stoppedDoesNotSetAbility`、`pausedDoesNotDetermineRestartPermission`、`stoppedCanEndOrPause`、`restartWitnessAfterPause`。
- ブラウザ型検査であり終了コードの採取、独立CI、本番処理はない。原典・涅槃・実世界の因果を数学的に認証しない。

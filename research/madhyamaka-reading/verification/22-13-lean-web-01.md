# 22.13 Lean Web 単体検査

- 2026-12-21 JST。Lean Web v4.38.0-rc2、MathlibDemo.lean、All Messages。
- 追試後にエディタを読戻し UTF-8 3,060 bytes、blob `eae9010a17886667e3ba4e5872b56b02a66a422e`、SHA-256 `da1339fa849167294ad2f272aa7e3dc69264cdd72367bafee059512f72ae4c3b` を照合。
- 診断9件、全て公理依存なし。表示された最終診断にエラー・警告なし。
- 宣言：`ordinaryClosure`、`closureDoesNotRequireFixation`、`sameEndingAndClaimDifferentHistory`、`mismatchedScopeDoesNotClose`、`fixationDoesNotForceLaterClaim`、`ethicalAndLiberativeEffectsSeparate`、`closurePreservesPossibleHistoryAndEffects`、`absenceClaimIsNotAnnihilation`、`bridgeYieldsAttributedClaim`。
- CLI終了コード、リポジトリ全体のビルド、独立CI、哲学的主張の証明は対象外。

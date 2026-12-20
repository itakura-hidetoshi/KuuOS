# 22.12 Lean Web 単体検査

- 2026-12-21 JST。Lean Web v4.38.0-rc2、MathlibDemo.lean、All Messages。
- 講評後のエディタ読戻し UTF-8 3,132 bytes、blob `86212d17c53f0ff88ec0da9174b569970075468a`、SHA-256 `76b8714807fa76aa2fa12110f701b8b62c3dcb345405b6a6995bb2bc76710a4c`。
- 10件の公理診断のみ。全宣言が公理依存なし。最終出力にエラー・警告なし。
- 宣言：`failedScopeNotRefutation`、`missingScopeDoesNotAdmitRefutation`、`sameEvidenceDifferentScope`、`refutationRequiresEvidence`、`oneFamilyDoesNotDecideAnother`、`allArmsOutside`、`assertingOutsideNotContentNegation`、`pendingKeepsConditionalEvidence`、`applicableWithoutClaimEvidence`、`validAnswerRequiresScope`。
- ブラウザ単体検査のみ。CLI終了コード、正本全体のビルド、独立CI、哲学的主張の証明は対象外。

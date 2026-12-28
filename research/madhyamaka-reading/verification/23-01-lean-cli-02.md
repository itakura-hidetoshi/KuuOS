# 23.1 固定Lean CLI実検査
　
2026-12-28 JST。前の not_run 記録を保持したまま、公式配布 Lean 4.30.0-rc2（Linux x86_64）で同一ソースを検査。GitHub公式リリースの資産SHA-256とダウンロード実物が一致したことを確認後、展開した実行ファイルで実行した。システム設定、正本main、CIは変更していない。

- [公式配布](https://github.com/leanprover/lean4/releases/tag/v4.30.0-rc2) SHA-256: `5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86`
- Lean: 4.30.0-rc2、commit `3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc`、Release
- 実行対象: [Ch23V01.lean](../lean/Ch23V01.lean)
- source commit: `f5b9489e5d65af822b04ad3dc1db49da586641d8`
- source blob: `8f1ea789ca98fa2004e01013a3b594ba8301c309`
- source SHA-256: `ccc1192e682a80c3ed19fba3bffdde6f5e2486121a7d523ee5f843e28b09cd01`
- 実行: `lean Ch23V01.lean`、終了コード 0、エラー・警告なし。
- 公理監査: 6定理中5件に標準公理 propext、1件は依存公理なし。sorryAx・新規公理なし。
- 独立runner・固定CIは未実施。数学模型の証明であり、仏教的主張全体の認証ではない。

## 実出力
```text
"4.30.0-rc2"
'Madhyamaka.Ch23V01.requiresConditions' depends on axioms: [propext]
'Madhyamaka.Ch23V01.sameSoundDifferentArising' depends on axioms: [propext]
'Madhyamaka.Ch23V01.necessaryNotSufficient' depends on axioms: [propext]
'Madhyamaka.Ch23V01.missingReportNotAbsence' depends on axioms: [propext]
'Madhyamaka.Ch23V01.reportNotArising' depends on axioms: [propext]
'Madhyamaka.Ch23V01.observedConditionNotIndependent' does not depend on any axioms
```

# 17.06 Lean Web 単体検査

- 日付：2026-12-16 JST。対象：[Ch17V06.lean](../lean/Ch17V06.lean)。
- 方法：[Lean Web](https://live.lean-lang.org/) の Latest Mathlib with Lean v4.37.0、MathlibDemo.lean にソースを貼付。最終テキストをエディタからコピーして投入文字列と完全一致を照合。
- 2,143 UTF-8 bytes、SHA-256 `e856512723fb274e4970f5df91765761a57dcafb515bbe627f6d2975e1bc60a9`、Git blob `bfd099f0dc956d0c845da231beec01ed4fa6996e`。
- All Messages：情報 7、警告 0、エラー 0。ブラウザ検査のためCLI終了コードなし。最終結果のみ採用し、初稿の診断は合格に数えない。
- 対象宣言（各 0 公理）：

- `Ch17V06.noDirect_withoutOriginal`
- `Ch17V06.absentOriginal_withLineage`
- `Ch17V06.absentOriginal_withoutLineage`
- `Ch17V06.lineageWithoutPresentMediator`
- `Ch17V06.mediatorWithoutLink`
- `Ch17V06.eligibleWithoutObservedOutcome`
- `Ch17V06.finiteNotPermanent`

この検査は合成模型の最終版のみ。経文の内容や現実の因果、KuuOSのCIまたは本番稼働を認証しない。

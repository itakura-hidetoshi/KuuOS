# 08.06 単体検査 01

- 2026-12-12 JST。[Lean Web](https://live.lean-lang.org/) の MathlibDemo、Latest Mathlib with Lean v4.37.0-rc2。ブラウザで最終ファイル全文を貼り付け、EOF 96:0、All Messages の全10件を取得。警告0、エラー0。
- [対象ソース](../lean/Ch08V06ScopedPath.lean) をエディタからコピーして入力との完全一致を確認。UTF-8 3611 バイト、LF 95、SHA-256 `92a8f8ae534ec86f120f805c02487cac593cc879396789536f690f1322ac18cb`、Git blob `d4a47c4f2f85a3cf37d3bc8016ab440952a67984`。
- 公理検査：以下の10宣言についてすべて公理依存なし。

- `MMK0806.noEffectiveUnderBridges`
- `MMK0806.partialContributionWithoutReachability`
- `MMK0806.trialWithoutEffectiveRoute`
- `MMK0806.noRouteAtGoal`
- `MMK0806.noScopedUse`
- `MMK0806.coveringScopeNoUse`
- `MMK0806.otherGoalCanRetainRoute`
- `MMK0806.unobservedRoutePossible`
- `MMK0806.unsuccessfulTrialCanHaveRoute`
- `MMK0806.outcomeNeedNotBelongToPath`

CLI の終了コード・CI・プロジェクトビルドは取得していない。原典の解釈や外部の事実・効果を認証する検査ではない。

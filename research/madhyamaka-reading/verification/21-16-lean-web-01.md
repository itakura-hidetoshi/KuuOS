# 21-16-lean-web-01｜合成Lean検査

- 2026-12-20 JST。Lean Web の Latest Mathlib with Lean v4.38.0-rc2、MathlibDemo.lean の All Messages を確認。
- 初稿では四箇所で Decidable 合成に失敗。述語を unfold し、現在能力・観測とモデル内の成立を分ける講評を反映して再検査した。最終版は情報メッセージ9件、エラー・警告なし。
- 2729 UTF-8 bytes。SHA-256: `b1e20c4a6761763e6edd44f02b48952d1b0428e49ce638f67b2c677ca699de57`。Git blob: `d5414a9d74db4861ee88cb2df81dcb1355746c2a`。
- `#print axioms`で次の9定理がいずれも公理に依存しないことを確認：`returnDoesNotSupplyLink`、`pastLinkAndCurrentAbilitySeparate`、`noReturnObservationSameForBothStates`、`noEdgeObservationSameForBothStates`、`witnessCanSurviveNonreturn`、`orderAndNonreturnDoNotSupplyLink`、`sameVisibleShapeOppositeLink`、`nonreturnExcludesLinkWithBridge`、`modeledDistinctionCompatibleWithLink`。
- ブラウザ検査であり終了コードの採取、独立CI、KuuOS本番実行は行っていない。哲学的主張または現実の因果を認証しない。

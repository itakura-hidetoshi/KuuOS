# 第135回・Lean Web 単体型検査

- 日付：2026-12-13 JST。
- 検査先：Lean Web の表示 `Latest Mathlib with Lean v4.37.0-rc2`。
- 対象：[Ch10V02BoundedInvariance.lean](../lean/Ch10V02BoundedInvariance.lean)。仮想ファイル `MathlibDemo.lean`。EOF 71:0。エディタから読み戻した全テキストを最終入力と照合した。
- 入力：UTF-8 2,690 bytes、LF 70。SHA-256 `b01adf70ccdebb9a9b314f3585dc6406123debd90a4875a8968385a503de81d7`、Git blob SHA-1 `dc50fbd315afe452081a72adee6108bb98135738`。
- 結果：All Messages は情報9件、警告0件、エラー0件。`#print axioms` で次の9宣言が公理に依存しないと表示された。プロセス終了コードはUIに表示されない。

- `Ch10V02.fuelIndependentNotConstant`
- `Ch10V02.fuelIndependenceNotAlwaysLit`
- `Ch10V02.pathPreservesState`
- `Ch10V02.litOnReachable`
- `Ch10V02.notGlobalWithoutReachability`
- `Ch10V02.loggedWithoutEffect`
- `Ch10V02.effectWithoutLog`
- `Ch10V02.litWithoutActiveTarget`
- `Ch10V02.noTargetNoTargetedBurn`

初回は `MakesDifference` の `Decidable` インスタンスを `decide` が合成できず1エラー。明示的に真偽値の等式から矛盾を示す証明へ修正した。上記は修正後の結果のみ。対話中の別コードの検査ではなく、掲載ソースの検査。空OS本体の固定Lean・GitHub CI・原典の哲学的主張・現実の燃焼や因果の検証ではない。

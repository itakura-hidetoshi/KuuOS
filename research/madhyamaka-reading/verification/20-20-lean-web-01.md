# 20.20 Lean Web 単体検査

- 2026-12-19 JST。[Ch20V20.lean](../lean/Ch20V20.lean) を Lean Web の Latest Mathlib with Lean v4.38.0-rc1、MathlibDemo.lean で検査。講評後に改稿し、エディタから取得したソースと照合。
- UTF-8 2112 bytes、SHA-256 `dddb2eb7119406e8b4e7b361a96e1e07f6dcb40684afc65b1f1d4d7268895dbc`、Git blob `49f63db002dd458fabf6c2f8e973a9209858307f`。
- All Messages は情報7件、エラー0件、警告0件。公理集合は次の各宣言で空：`sameBlocksUnderNoSelf`、`noDependenceErasesDistinction`、`differenceNeedsBridge`、`distinctContributes`、`twoDistinctInputsCanDiffer`、`differenceAloneDoesNotErase`、`contributionWithoutNecessity`。
- CLI終了コードは取得していない。正本の固定環境や統合CIの認証ではない。

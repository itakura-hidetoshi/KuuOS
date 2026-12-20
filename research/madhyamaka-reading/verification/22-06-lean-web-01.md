# 22.6：Lean Web 実検査

2026-12-20 JST、Lean Web v4.38.0-rc2、MathlibDemo.lean / All Messages。最終稿はエディタから読み戻した 2921 バイトと一致。途中の構造体欄不足で発生した診断は修正し、最終稿でエラー・sorryAx なし。CLI終了コードとCIは未観測。

- [検査ソース](../lean/Ch22V06.lean)
- Git blob: `e3faf0b6a44ab4bd54300dc884db097da0da2a96`
- SHA-256: `d331e51e62bb3acedb99b33dfb06a7e7ce9ac00efbe9213b1a826d435a0382cc`

| 宣言 | 公理 |
|---|---|
| `noScopedAcquisition` | なし |
| `sameScopeHasEarlierWitness` | なし |
| `otherContextDoesNotTransfer` | なし |
| `simultaneousIsNotEarlier` | なし |
| `receiptNotEffect` | なし |
| `noClaimWithoutPrior` | なし |
| `newRole` | なし |
| `conditionNotMissing` | なし |
| `supportNotSufficient` | なし |
| `observedActNoBridge` | なし |
| `missingObservationNotNegation` | なし |

11宣言の有限合成検査。原典の哲学や本番機能は認証しない。

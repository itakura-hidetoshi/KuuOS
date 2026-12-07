# 01.08 Lean Web 検査記録

合成例のみ。Lean Web の選択表示は `Latest Mathlib with Lean v4.37.0-rc2`。両回とも、入力後にエディタから全量コピーし、投入文字列と一致した。メッセージ一覧に下記の公理表示を観測し、エラー・警告は表示されなかった。ローカルCLI、固定版 KuuOS ビルド、独立CI、実MCP、実行時認証の記録ではない。

| 版 | info / warning / error | 源の SHA-256 | Git blob |
| --- | --- | --- | --- |
| R1 | 4 / 0 / 0 | `c0bcd1c9bf4e8774eaafb0708d038541594e6e6024c4d1ea2034b6af5c9acaa3` | `6b67fba2f6f474577dd8556f99e19cf3e8595071`（計算値） |
| R2 | 5 / 0 / 0 | `52970fb91748904a5867e9b1ef7b63d0fee2c88542bc6fc64ee4266375b3bc11` | `88f1dfce48a4e6697141179f6bb3700cea2f8fc1` |

- R1 の `sameHistoryDifferentRead`、`stoppedWithSuccess`、`receiptWithoutPayload`、`noObserverOnlyClassifier` はすべて公理依存なし。
- R2 は R1 の宣言を保ち、受け手側の準備を別入力とする `canRead` と `samePayloadNotEnough`、その公理表示を追加した。5定理すべて公理依存なし。
- [正式掲載コード](../lean/Ch01V08SuccessorCondition.lean) は R2。R1 はそこから追加の定義・定理・公理表示のみを取り除いた版。CLI終了コード・実行元Gitコミットは観測していない。

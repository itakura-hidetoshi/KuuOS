# 11.06 合成模型の型検査

- [対象ソース](../lean/Ch11V6OrderCases.lean)：UTF-8、1136 bytes、43 LF。エディターからコピーした本文が入力と一致。
- Git blob `25c7c7c13875e35c38d5ee7d534e799948e91b51`、SHA-256 `dc07ef1d4a965f52b0a3f8feebede6e2cb118f2bc4829d8b072e1c9893399b72`。
- [Lean Web](https://live.lean-lang.org/) v4.37.0-rc2、MathlibDemo.lean、EOF 44:0。最終観測は情報3、警告0、エラー0。
- allCasesRefuted と orderSurvivesRejection に公理依存なし。noSupportIsNotRefutation は propext、Classical.choice に依存。最終観測の定理に sorryAx なし。
- 初稿は報告時刻の比較に Decidable が合成できなかった。自然数の比較を明示して解消した。CLI終了コード、固定環境CIは未観測。教理の証明ではない。

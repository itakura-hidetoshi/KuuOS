# 12.09: Lean Web単体検査

2026-12-14 JST、Lean Webの表示 v4.37.0-rc2。MathlibDemo.lean に[対象](../lean/Ch12V9JointGrounding.lean)を貼り付け、EOF 26:0、All Messagesに情報3件・警告0・エラー0を確認。実行したエディタの全文をコピーして候補と一致、UTF-8/LF 806 bytes。Git blob 3648db15c27602ce4ed995a26a55974076e404d3、SHA-256 cc96391c20f0b06580af0f6ef3d67c3b81dc92585f95b58ddb1195a02c998a45。

3件の #print axioms は jointAsTwo_blocked、cooperation_not_two_solo、missing_record_does_not_entail_no_source のいずれも依存公理なし。CLI終了コード、リポジトリ全体、固定CI、原典・哲学の真偽は検査範囲外。

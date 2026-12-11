# 07.32 単体Lean検査

- 実行：Lean Web、Latest Mathlib、Lean v4.37.0-rc2。CLI終了コードなし。
- EOF `MathlibDemo.lean:46:0`、All Messages は情報5件、警告0件、エラー0件。
- 編集器からコピーした最終ソースと入力が完全一致。1,756 UTF-8バイト、LF 45。
- SHA-256 `aafe10b4783fd8483ff81d5a083b8a2f809ac395af01f60960fb28eca7c7ebba`、Git blob `3c97fd0eaeea53f086d83b4319eb9df007c3a1de`。
- 初回は `HasRecordedEnd` を展開せず `decide` を適用した4箇所で `Decidable` を合成できなかった。対象の定義を明示的に展開して再検査した。
- `#print axioms`：2定理（`same_final_snapshot_distinct_histories`、`even_matching_endpoints_do_not_fix_the_record`）は `propext`、`Classical.choice`、`Quot.sound`。残り3定理は公理依存なし。最終結果に `sorryAx` なし。
- 証明対象は合成リスト模型。原典の哲学的内容、外部の終了作用、記録の完全性は検査対象外。

# 14.06 Lean Web 単体検査

- 2026-12-15 13時台 JST の定時読解。対象：[Ch14V6Independence.lean](../lean/Ch14V6Independence.lean)。Lean Web の Latest Mathlib with Lean v4.37.0-rc2、MathlibDemo.lean。CLI終了コードなし。
- 初稿で `Option.noConfusion h` の型不一致1件。回復途上の宣言に `sorryAx` が表示され、その出力は認証に使わない。`nomatch h` で修正後に2定理が公理非依存。講評を受け、欠落と観測済み否定を区別する構成と定理を追記し再検査した。
- 最終版：情報3、警告0、エラー0。全3件の `#print axioms` に公理依存なし。エディタから取り出した全文と投入した最終版の完全一致を確認。
- 1,340 bytes、Git blob `852903d39e297b48267e3197f901af5ee89f402e`、SHA-256 `c0c784a4695227dc97e5caae20e4dfe021718fe8ce1b46660cc226fca42d12fc`。

合成模型内の検査であり、偈の解釈や実世界の比較の成立を認証しない。

# 07.20 Lean Web 検査

2026-12-11 JST。[検査入力](../lean/Ch07V20ScopedRegress.lean) を Lean Web の Latest Mathlib（Lean v4.37.0-rc2）で実行。エディタからコピーし直したテキストは入力と一致。UTF-8 2063 bytes、LF 71、EOF 72:0。All Messages は情報8件、警告0件、エラー0件。CLI終了コード・独立CI・空OS正本の固定環境での再実行は未観測。

- 入力 SHA-256: `39230c0f6772cb36e5ab013ef0ee9c61ac4965091b80fdbe1631ae73df979948`
- Git blob SHA-1: `c9290fbd4d7915e97b8f480e2e0cece9c8011f67`
- 公理依存なし（6件）：`covered_transfer`、`toggle_total`、`toggle_returns`、`advance_total`、`advance_chain`、`local_not_global`。
- `ranked_no_total`、`advance_distinct` はそれぞれ `propext`、`Classical.choice`、`Quot.sound` の3件。新規公理および `sorryAx` なし。

講評の提案を受けて修正した上記入力の検査であり、講評に提示されたコードそのものの検査ではない。対象は合成説明関係のみ。

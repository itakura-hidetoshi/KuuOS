# 梵21.8 合成Lean検査（2026-12-20 JST）

講評を受領し、完了した履歴に条件を限定。進行中・別対象・循環参照の反例を追加し再検査した。

- 実行：Lean Web / Latest Mathlib with Lean v4.38.0-rc2 / MathlibDemo.lean / All Messages
- 結果：情報出力7件、下記すべて公理非依存。エラー・警告なし。
- 実行したバイト列：3329 bytes、Git blob `698a0da3f26bad18f1380335ffc33d9b6ee0c116`、SHA-256 `56824e1c585dd7467a685823869d0a54caf886138c3c4862ae1826055b3e43e3`。編集欄から読み戻し完全一致。
- CLI終了コード・対象リポジトリのCIなし。合成模型の単体検査であり、中論自体や本番系の認証ではない。

- `Madhyamaka.Ch21V08.ongoing_needs_no_realized_end`
- `Madhyamaka.Ch21V08.separate_roles_cannot_be_pooled`
- `Madhyamaka.Ch21V08.circular_links_not_execution`
- `Madhyamaka.Ch21V08.role_iff_both_marks`
- `Madhyamaka.Ch21V08.mutual_without_instance`
- `Madhyamaka.Ch21V08.mutual_with_separated_marks`
- `Madhyamaka.Ch21V08.witness_yields_marks`

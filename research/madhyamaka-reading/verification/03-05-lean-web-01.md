# 第44回 合成模型の検査

- 対象：[Ch03V05Attribution.lean](../lean/Ch03V05Attribution.lean)、UTF-8 2,106 bytes（末尾 LF を含む）。
- Git blob: `40e161fb67f32125f0f8d8ac250009b66bd3d5f5`
- SHA-256: `1182554ed6ee2e41363a6f6bfc417e5d6aa8f28dbbfcc7d21af7fee780177b2f`
- 実行：Lean Web; Latest Mathlib; EOF 61:0; All Messages 5 info, 0 warning, 0 error。エディタへ入力した文字列を選択コピーで照合し、末尾位置と全メッセージを観測。ブラウザ検査のためプロセス終了コードは取得していない。

`#print axioms` で以下の全5定理が公理に依存しないことを確認した。

- `Madhyamaka.Ch03V05.no_occurrence_no_local_role`
- `Madhyamaka.Ch03V05.shared_occurrence_two_attributions`
- `Madhyamaka.Ch03V05.model_role_does_not_cross_channels`
- `Madhyamaka.Ch03V05.model_capability_without_local_role`
- `Madhyamaka.Ch03V05.model_two_distinct_labels_one_occurrence`

外部CI、空OSの固定 Lean での再実行、本番観測は行っていない。典籍解釈および世界での感覚機構の証明ではない。

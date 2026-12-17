# 17.22 Lean単体検査

2026-12-17 JST。Lean Web（Latest Mathlib with Lean v4.37.0）のブラウザエディタに公開可能な合成ソースを入れ、講評反映後の全診断を確認。エディタからコピーした内容は入力と一致。

- 対象: `lean/Ch17V22.lean`、UTF-8、2,370 bytes。
- SHA-256: `f474f998e55a9d6849f6b55675f6170e09f6ea1f5666aac8806d6b75d21f5a8a`。
- Git blob: `fece354c7f7ebf784b34962176662ae2df3c5a29`。
- 診断: `#print axioms` の情報10件、エラー・警告なし。
  - `stable_not_generated`: なし。
  - `generated_not_stable`: なし。
  - `generation_then_stability`: なし。
  - `same_after_different_generation`: なし。
  - `after_absent_not_generated`: なし。
  - `constant_trace_no_generation`: なし。
  - `constant_not_presence`: なし。
  - `persistent_with_new_effect`: なし。
  - `finite_orders_allow_later_change`: `propext`。
  - `missing_before_not_witness`: なし。
- プロセス終了コード、独立CI、正本環境でのビルドは未観測・未実施。合成モデルの検査に限る。

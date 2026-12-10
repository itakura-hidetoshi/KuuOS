# 06.10 Lean Web 検査記録

- 2026-12-11 JST。Lean Web; Latest Mathlib; EOF 96:0; All Messages 10 info, 0 warning, 0 error（v4.37.0-rc2）。10定理の `#print axioms` は全て依存公理なし。
- 入力：UTF-8 3815 bytes / LF 95。エディタ再コピー一致。
- SHA-256 `7b936701b18be639a28d00476d3d8cab0f9e1bc9df16e5ce279e877a342458f6`、Git blob `8ad94ee9ed7ece0fc1a308809373ac6ac1647efe`。
- 初回は添字固定後の分岐で余分な変数を束縛してエラー3件。修正後8定理を検査し、さらに網羅性の2定理を加えた[最終稿](../lean/Ch06V10ModesAndConditions.lean)を再検査。初回のエラーを最終結果に混ぜない。
- 内訳：
  - `noIndependentExplanation`：依存公理なし。
  - `simultaneousYetBothExplanationsFail`：依存公理なし。
  - `nonSimultaneousYetBothExplanationsFail`：依存公理なし。
  - `absentSupportFails`：依存公理なし。
  - `sameTimingDifferentEstablishment`：依存公理なし。
  - `transferExclusion`：依存公理なし。
  - `sameTimingDoesNotTransferExclusion`：依存公理なし。
  - `noUnjustifiedReflection`：依存公理なし。
  - `coverageWouldBlockEstablishment`：依存公理なし。
  - `coverageFailsInModel`：依存公理なし。
- ブラウザ表示を確認した記録。OS終了コード・独立CIはなし。原典の哲学的妥当性や現実の成立を証明しない。

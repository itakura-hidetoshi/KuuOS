# 02.13 — Lean Web 実検査

- ファイル：[`Ch02V13OnsetGrounding.lean`](../lean/Ch02V13OnsetGrounding.lean)（60行、2,183 bytes、UTF-8/LF）。
- SHA-256：`40862df2ff7f5b280437108094ddb40be3bdf7d972a41665194adebd26b3a866`。Git blob：`a4c34ae96970cbd80eb31016e98ebe4b6e218020`。
- 2026-12-09 JST、[Lean Web](https://live.lean-lang.org/) Latest Mathlib / Lean v4.37.0-rc2。エディタへ貼り付け、コピーし直した全文が入力と一致することを確認。再取得したエディタ入力と保存候補の SHA-256 が一致した。
- R1：`decide` で `Decidable (¬ goneExample 1)` を合成できず、1エラー。影響した `conventional_trace` の公理表示に `sorryAx` が出た。対象命題を `change ¬ (2 ≤ 1)` で明示してから再検査。R1 は合格に含めない。
- R2：All Messages の表示は情報4件、エラー・警告なし。以下の全定理について `#print axioms` は公理依存なし。
  - `no_label_before_first`
  - `no_prior_either_label`
  - `no_strictly_prior_requirement_at_first`
  - `conventional_trace`
- ブラウザ検査のため CLI 終了コード・独立CI・`.olean` は取得していない。本文解釈、因果性、現実の運動・実行を検証したものではない。

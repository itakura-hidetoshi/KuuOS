# 02.14 — Lean Web 実検査

- [検査対象](../lean/Ch02V14ClassificationScope.lean)：65行、2,063 bytes（UTF-8/LF）。SHA-256 `7c39fe75efffedd4b8d45342e161eb1310293fa322c95b46289354a4d440f0c5`、Git blob `0c886b3910591d7b9c671271ad4257899272112c`。
- 2026-12-09 JST、[Lean Web](https://live.lean-lang.org/) Latest Mathlib / Lean v4.37.0-rc2。エディタからコピーし直した全文は検査入力に一致し、保存候補とSHA-256が一致。
- R1 は5件の診断がすべて公理情報。2定理に `propext` と `Classical.choice` が表示されたため、二引数のパターン照合を、同じ仕様で発の根拠だけに対する場合分けに整理して再検査した。R1 の公理結果をR2に流用していない。
- R2 の All Messages は情報5件、エラー・警告なし。すべての `#print axioms` は公理依存なし。
  - `no_onset_of_no_report`
  - `same_negative_observation_different_onset`
  - `missing_anchor_blocks_route_label`
  - `route_label_loss_not_subject_loss`
  - `a_different_plan_label_needs_no_onset`
- R3（掲載版）は整数時刻の追加定理を含み、情報6件、エラー・警告なし。上記5件は再び公理依存なし。`movement_without_least_moving_time` は `propext`、`Classical.choice`、`Quot.sound` に依存。
- CLI 終了コード、独立CI、`.olean` は未取得。観測の完全性や語義を現実について認証したものではない。

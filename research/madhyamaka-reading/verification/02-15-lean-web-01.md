# 02.15 — Lean Web 実検査

- [検査対象](../lean/Ch02V15CessationHistory.lean)：48行、1,675 bytes（UTF-8/LF）。SHA-256 `6ba822cec003fd5aaa449b1de5f90018dd87c09cfd6c1dad990f84af5460f208`、Git blob `d610ef856f343dac0fefdaec856950121b746fba`。
- 2026-12-09 JST、[Lean Web](https://live.lean-lang.org/) Latest Mathlib / Lean v4.37.0-rc2。エディタからコピーし直した全文は入力と一致し、保存候補のSHA-256とも一致。
- All Messages は情報5件、エラー・警告なし。各 `#print axioms` は公理依存なし。
  - `ceased_requires_prior_motion`
  - `moving_excludes_cessation_at_same_sample`
  - `prior_motion_makes_now_still_iff_ceased`
  - `same_now_opposite_cessation`
  - `no_now_only_cessation_classifier`
- CLI 終了コード、独立CI、`.olean` は未取得。二時点の合成模型であり、観測が正しいこと、連続時間での停止点や仏教的な「住」を検証したものではない。

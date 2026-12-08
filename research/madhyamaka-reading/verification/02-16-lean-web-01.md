# 02.16 — Lean Web 実検査

- [検査対象](../lean/Ch02V16ScopedRoles.lean)：65行、2,331 bytes（UTF-8/LF）。SHA-256 `0b5ff6a21468bdc58c108f03674e6a26b64cd53b2e538fc731038932c704a8a6`、Git blob `28e74293834f940a0300d6881f68ea100a2532c6`。
- 2026-12-09 JST、[Lean Web](https://live.lean-lang.org/) Latest Mathlib / Lean v4.37.0-rc2。エディタからコピーし直した全文が入力と一致し、保存候補のSHA-256とも一致。
- R1 は初期5定理を検査した。講評で挙がった行程参加の反例と、局所の去を根拠とする役割の含意をR2に追加して全件を再検査。
- R2の All Messages は情報7件、エラー・警告なし。各 `#print axioms` は公理依存なし。
  - `no_same_reading_gait_and_rest`
  - `opposite_reports_same_scope_refute_agreement`
  - `same_person_same_trip_role_changes`
  - `successive_roles_not_same_scope`
  - `no_person_only_gait_classifier`
  - `participation_remains_during_rest`
  - `a_motion_grounded_role_excludes_rest`
- CLI 終了コード、独立CI、`.olean` は未取得。実際の観測機器や歴史的な同一性、本文の哲学的主張を検証したものではない。

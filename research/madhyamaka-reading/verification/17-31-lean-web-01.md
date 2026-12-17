# MMK 17.31 — Lean Web 単体検査 01

2026-12-17 JST。講評反映後、Lean Webの Latest Mathlib with Lean v4.37.0 で本文をエディタに投入し、MathlibDemo.lean の All Messages を確認。情報11件、エラー・警告の表示なし。CLI終了コード・独立CIは取得していない。入力後に全選択コピーし、投入した文字列に一致することを確認。

- 対象：[Ch17V31.lean](../lean/Ch17V31.lean)
- UTF-8: 3919 bytes
- Git blob: `59e158d1f71ed2d3626746b7ea822f0f04ff402f`
- SHA-256: `db065d8b68d0f372aacb3c7afa6b375fbd743b75220988164331d36158080679`

| 宣言（名前空間 MMK1731） | #print axioms |
|---|---|
| `two_roles_one_witness` | なし |
| `cut_removes_via` | なし |
| `cut_reach_iff_direct` | なし |
| `same_reach_different_paths` | なし |
| `middle_needed_in_via_only` | なし |
| `middle_not_necessary_in_dual` | なし |
| `unmatched_middle_does_not_glue` | propext, Classical.choice |
| `same_history_and_actual_role` | なし |
| `different_current_dependence` | なし |
| `same_observation_different_attribution` | なし |
| `via_without_attribution_record` | なし |

中間不一致の初稿では propext が観測され、Bool判別への書換え後の最終版では標準の propext と Classical.choice が観測された。検査範囲は合成模型の宣言のみ。

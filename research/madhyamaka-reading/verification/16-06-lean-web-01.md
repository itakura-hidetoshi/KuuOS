# 16.06 — Lean Web 単体検査

2026-12-16 JST。Latest Mathlib with Lean v4.37.0、MathlibDemo.lean。講評反映後の実コードを型検査。

- 2056 bytes、SHA-256 `3132d67d840a93d99e327400ca4d25cbd27bd033c39ab926d9a61e468bb4ceed`、Git blob `526a8f73c59af3de10d9f24e3b87b03f2d6010e4`。
- All Messages は info 8、警告 0、エラー 0。CLI終了コードは未取得。GitHub CI未実行。
- `#print axioms` で公理依存なし：`different_constraints_can_differ`、`matching_ends_do_not_show_continuity`、`transition_without_cause_evidence`、`no_same_time_binding`、`distinct_times_allow_binding`、`same_endpoint_allows_two_histories`、`missing_does_not_resolve_state`、`observed_absence_excludes_presence`。

対象は合成記録と命題の含意に限定される。

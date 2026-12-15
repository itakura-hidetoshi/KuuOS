# 16.05 — Lean Web 単体検査

2026-12-16 JST。Lean Web Latest Mathlib with Lean v4.37.0、MathlibDemo.lean で講評反映後の最終版を検査した。

- 2780 bytes、SHA-256 `434977843dd4f1b6d205b67c80ad60ee2de5f42b7778e96f796397d49750e068`、Git blob `169ebaec2d6a5091c2aa981bdfe2f75620dfb042`。
- All Messages は info 9、警告 0、エラー 0。CLI終了コードは未取得、GitHub CI未実行。
- `#print axioms` で公理依存なし：`linked_but_wrong_constraint`、`same_constraint_but_changed_criterion`、`local_release_allows_other_constraint`、`local_release_allows_recurrence`、`aligned_case`、`equal_display_does_not_supply_link`、`linked_change_without_same_id`、`same_id_without_link`、`certify_via_explicit_bridge`。

合成記録上の判定のみ。現実の因果帰属や縛解の哲学的成立は対象外。

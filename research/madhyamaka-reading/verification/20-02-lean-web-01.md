# 20.2 Lean Web 単体検査
- 2026-12-18 JST。Lean Web の Latest Mathlib / Lean v4.38.0-rc1、MathlibDemo.lean、All Messages。
- [検査したソース](../lean/Ch20V02.lean) の最終エディター読戻し：2,919 bytes、SHA-256 `0b8c45f0d0c2f6b03606a6c8f230f53f1b12b1553af77c55e239e32f2d8484e2`、Git blob `9d91577a5da8a4f7091f1ea08c978f5498702c43`。
- 最終出力にエラー・警告なし。対象の `#print axioms` 10件すべて公理依存なし。CLI終了コード・プロジェクトCI・独立runnerの実測ではない。
- 検査範囲は合成模型のみ。講評側の提案コードそのもの、原典、史実、因果的帰属は検査対象外。

- `Madhyamaka.Ch20V02.compatibility_without_possibility`
- `Madhyamaka.Ch20V02.two_branches_same_claim`
- `Madhyamaka.Ch20V02.seed_absent_yet_produced`
- `Madhyamaka.Ch20V02.no_capacity_blocks_this_route`
- `Madhyamaka.Ch20V02.sand_absent_and_blocked`
- `Madhyamaka.Ch20V02.capacity_without_run`
- `Madhyamaka.Ch20V02.appearance_without_this_production`
- `Madhyamaka.Ch20V02.assembly_absence_not_prior_absence`
- `Madhyamaka.Ch20V02.blocked_route_does_not_block_another`
- `Madhyamaka.Ch20V02.no_absence_to_incapacity_rule`

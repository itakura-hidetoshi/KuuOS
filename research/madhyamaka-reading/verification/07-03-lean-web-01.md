# 07.03 — Lean Web 検査 01

- 日付: 2026-12-11 JST
- 対象: [Ch07V03RegressAndGround.lean](../lean/Ch07V03RegressAndGround.lean)
- 環境: https://live.lean-lang.org/ の Latest Mathlib、Lean v4.37.0-rc2。
- 観測: EOF 129:0、All Messages の info 13、warning 0、error 0。全定理の `#print axioms` は公理依存なし。ブラウザエディタから検査後の全文を読み戻し、入力と一致。最終本文は LF 128 行、4,784 UTF-8 bytes。
- Source Git blob: `7077cbdd27a2e7e69f0f2cbe5fa8924e936144ca`
- Source SHA-256: `79f8be4ab39ea97e25d4c84d74d70136a7c72fd302b351c0227855a9aceaa049`

- `Madhyamaka.Ch07V03.all_nodes_have_a_dependency`: `[]`
- `Madhyamaka.Ch07V03.dependency_irreflexive`: `[]`
- `Madhyamaka.Ch07V03.no_accessible_start`: `[]`
- `Madhyamaka.Ch07V03.dependency_not_well_founded`: `[]`
- `Madhyamaka.Ch07V03.finite_from_seed`: `[]`
- `Madhyamaka.Ch07V03.no_later_only_derivation`: `[]`
- `Madhyamaka.Ch07V03.no_finite_budget`: `[]`
- `Madhyamaka.Ch07V03.ground_can_discharge_predecessor`: `[]`
- `Madhyamaka.Ch07V03.marks_without_conditionedness`: `[]`
- `Madhyamaka.Ch07V03.both_constant_assignments_satisfy_local_equation`: `[]`
- `Madhyamaka.Ch07V03.two_cycle_changes_then_returns`: `[]`
- `Madhyamaka.Ch07V03.with_ground_has_budget`: `[]`
- `Madhyamaka.Ch07V03.grounded_budget_is_sound`: `[]`

独立CI・CLI終了コード・成果物のバイナリ照合なし。合成模型のみで、根本偈や歴史的解釈の正しさの証明ではない。

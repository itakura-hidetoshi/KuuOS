# 07.05 — Lean Web 検査 01

- 2026-12-11 JST。[検査対象](../lean/Ch07V05GroundedAgency.lean)。
- https://live.lean-lang.org/ の Latest Mathlib / Lean v4.37.0-rc2。EOF 107:0、All Messages の info 11、警告・エラー 0、公理依存なし。検査後のエディタの全文が一致（3,895 UTF-8 bytes、LF 106 行）。
- Source Git blob: `cfeec698c46060989389058452b83c124399510b`
- Source SHA-256: `cbc98b78dfe543edc43e934aecae11fb3b1c96364e04e4ae98df1efbaf1a95c8`

- `Madhyamaka.Ch07V05.existing_derivative_not_enough`: `[]`
- `Madhyamaka.Ch07V05.no_first_step`: `[]`
- `Madhyamaka.Ch07V05.stays_initial`: `[]`
- `Madhyamaka.Ch07V05.no_started_trace`: `[]`
- `Madhyamaka.Ch07V05.joint_is_available_when_grounded`: `[]`
- `Madhyamaka.Ch07V05.joint_needs_its_own_condition`: `[]`
- `Madhyamaka.Ch07V05.unknown_fits_both`: `[]`
- `Madhyamaka.Ch07V05.confirmed_negative_blocks_role`: `[]`
- `Madhyamaka.Ch07V05.joint_can_coexist_with_no_sequential_start`: `[]`
- `Madhyamaka.Ch07V05.later_license_does_not_supply_earlier_guard`: `[]`
- `Madhyamaka.Ch07V05.can_encode_step_from_licensed`: `[]`

中間版は既に固定されている依存添字を場合分けに二重に束縛し、エラー6件とその影響先の sorryAx が出た。余分な束縛を除去し、追加2定理を含めて最終版を再検査した。独立CI・CLI終了コード・バイナリ照合なし。検査は合成模型のみ。

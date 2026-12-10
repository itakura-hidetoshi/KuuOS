# 07.04 — Lean Web 検査 01

- 日付: 2026-12-11 JST
- 対象: [Ch07V04FiniteCycleAndJointGround.lean](../lean/Ch07V04FiniteCycleAndJointGround.lean)
- 環境: https://live.lean-lang.org/ の Latest Mathlib、Lean v4.37.0-rc2。
- 最終観測: EOF 146:0、All Messages info 15、warning 0、error 0。全定理の公理依存なし。検査後の本文をエディタから読み戻し、入力と一致。5,410 UTF-8 bytes、LF 145 行。
- Source Git blob: `e0067de97e8950564a0f797def0587b3403c21e2`
- Source SHA-256: `76fc56ad33898cb0169a1d90a31ae2802481ff6802a1dceb09b74661222f89a2`

- `Madhyamaka.Ch07V04.opposite_role`: `[]`
- `Madhyamaka.Ch07V04.returns_after_two`: `[]`
- `Madhyamaka.Ch07V04.both_assignments_compatible`: `[]`
- `Madhyamaka.Ch07V04.no_strict_time_assignment`: `[]`
- `Madhyamaka.Ch07V04.no_finite_circular_derivation`: `[]`
- `Madhyamaka.Ch07V04.joint_suffices`: `[]`
- `Madhyamaka.Ch07V04.grounded_requires_joint`: `[]`
- `Madhyamaka.Ch07V04.compat_does_not_supply_joint`: `[]`
- `Madhyamaka.Ch07V04.presence_does_not_fix_generation`: `[]`
- `Madhyamaka.Ch07V04.declared_basic_excludes_self`: `[]`
- `Madhyamaka.Ch07V04.declared_arising_of_arising_only_basic`: `[]`
- `Madhyamaka.Ch07V04.declared_range_asymmetric`: `[]`
- `Madhyamaka.Ch07V04.each_named_role_has_a_declared_source`: `[]`
- `Madhyamaka.Ch07V04.necessary_joint_keeps_false_model`: `[]`
- `Madhyamaka.Ch07V04.direct_joint_forces_truth`: `[]`

中間版の作用範囲を定義した Prop 値関数では3定理の公理出力に propext と Classical.choice が現れた。帰納的な宣言関係へ置き換え、最終版を再検査した。講評側の未検査候補と本記録の実検査済み版は別。独立CI、CLI終了コード、生成バイナリは未取得。

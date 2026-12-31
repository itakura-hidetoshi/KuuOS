# 25.21 — Lean CLI 検査（第401回）

- 2027-01-01 00:00 JST 定期回。[検査ソース](https://github.com/itakura-hidetoshi/KuuOS/blob/a22384628ec9f39368adddfab25d35b5f0ce5de5/research/madhyamaka-reading/lean/Ch25V21.lean)
- source commit `a22384628ec9f39368adddfab25d35b5f0ce5de5`, blob `fdef2d569f631c8958a43d4eb6fc6d275bd44d4e`, SHA-256 `4a5ddd6d172e387cbb636717ebcb286c45973cd1e025fad25b81f7f25cde6c68`。固定commitから内容完全一致。
- Lean 4.30.0-rc2 commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc、公式アーカイブSHA-256確認済み、import Lean。 `lean -DwarningAsError=true Ch25V21.lean`、終了0。
- 63定理、12公理なし、13 propext、35 propext+Quot.sound、3標準3公理。禁止公理なし。初回コアで使用できない by_contra を Classical.byContradiction と整数順序補題に修正。講評を受けて非再発遷移・量化順序・両尾連続・有限窓同時実現障害を追加し最終全件検査成功。
```text
"4.30.0-rc2"
'Madhyamaka.Ch25V21.always_future' depends on axioms: [propext]
'Madhyamaka.Ch25V21.always_past' depends on axioms: [propext]
'Madhyamaka.Ch25V21.eventual_future' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.future_mono' does not depend on any axioms
'Madhyamaka.Ch25V21.past_mono' does not depend on any axioms
'Madhyamaka.Ch25V21.beyond_not_future' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.before_not_past' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.not_future_iff_bound' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V21.not_past_iff_bound' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V21.shift_future' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.shift_past' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.shift_always' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.shift_window' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.window_refl' does not depend on any axioms
'Madhyamaka.Ch25V21.window_symm' does not depend on any axioms
'Madhyamaka.Ch25V21.window_trans' does not depend on any axioms
'Madhyamaka.Ch25V21.window_restrict' depends on axioms: [propext]
'Madhyamaka.Ch25V21.window_empty' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V21.all_windows_pointwise' depends on axioms: [propext]
'Madhyamaka.Ch25V21.all_windows_future' depends on axioms: [propext]
'Madhyamaka.Ch25V21.all_windows_past' depends on axioms: [propext]
'Madhyamaka.Ch25V21.finite_window_agrees' does not depend on any axioms
'Madhyamaka.Ch25V21.finite_beyond' depends on axioms: [propext]
'Madhyamaka.Ch25V21.finite_before' depends on axioms: [propext]
'Madhyamaka.Ch25V21.finite_not_future' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.finite_not_past' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.full_always' does not depend on any axioms
'Madhyamaka.Ch25V21.full_future' depends on axioms: [propext]
'Madhyamaka.Ch25V21.full_past' depends on axioms: [propext]
'Madhyamaka.Ch25V21.window_not_future_identifying' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.window_not_past_identifying' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.forward_ray_future' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.forward_ray_not_past' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.backward_ray_past' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.backward_ray_not_future' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.forward_ray_window' does not depend on any axioms
'Madhyamaka.Ch25V21.backward_ray_window' does not depend on any axioms
'Madhyamaka.Ch25V21.punctured_future' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.punctured_past' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.punctured_not_always' does not depend on any axioms
'Madhyamaka.Ch25V21.punctured_eventual' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.even_future' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.even_past' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.even_not_eventual' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.no_finite_window_classifier' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.closed_world_bound' depends on axioms: [propext]
'Madhyamaka.Ch25V21.actual_end_requires_attainment' depends on axioms: [propext]
'Madhyamaka.Ch25V21.loose_bound_not_attained' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.past_eventual_unbounded' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.punctured_past_eventual' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.two_tails_not_always' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.even_not_past_eventual' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.actual_negative_refutes_always' does not depend on any axioms
'Madhyamaka.Ch25V21.presence_not_constancy' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.every_time_some_object' does not depend on any axioms
'Madhyamaka.Ch25V21.no_single_object_all_times' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.fixed_window_shift_changes' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.all_finite_windows_local_bounded' depends on axioms: [propext]
'Madhyamaka.Ch25V21.no_single_bounded_all_windows' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.propagate_absence' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.irreversible_bound' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.irreversible_last' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V21.reversible_gap_counterexample' depends on axioms: [propext, Quot.sound]
EXIT=0
fdef2d569f631c8958a43d4eb6fc6d275bd44d4e
4a5ddd6d172e387cbb636717ebcb286c45973cd1e025fad25b81f7f25cde6c68  Ch25V21.lean
```

独立有限JS：9時点二値履歴512、中央5時点の同じ観測32群、全32群で両端の4組が可能。非再発則に従う10履歴、則成立かつ再発0。少なくとも1回欠測ではなく非存在がある511履歴のうち502で後に再出現。有限列挙は無限時刻の証明の代替ではない。

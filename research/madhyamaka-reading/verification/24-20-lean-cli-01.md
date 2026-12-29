# 24.20 / 第360回 Lean CLI 検証
 
- 検査対象コミット: dd4cf910e6d5c73e1f7c921b5e4e4c17086c08bf
- blob: 9cb1d40c5974011ffdc12a6ed70d76a33715e270
- SHA-256: 06f97efc15150e656ee7adecaab59bef5a99a8a61ce72e9495364777ab8401c1
- Lean 4.30.0-rc2 x86_64 Linux release commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc、公式 archive SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合OK。
- 失敗履歴: 48定理候補、Flip の Decidable 推論不能3箇所、exit 1、blob bd74e201eab7e32beec3bcfb281e93aae9eefff6。失敗時の sorryAx 表示は未採用。Flip を展開して修復、講評後15定理追加。
- 最終 invocation: lean Ch24V20.lean（上記固定版） exit 0。63定理、34公理なし、29 propextのみ。sorry/admit/native_decide/新公理宣言なし。CI・別runnerは実行していない。
- 実出力:
```
"4.30.0-rc2"
'Madhyamaka.Ch24V20.birth_change' depends on axioms: [propext]
'Madhyamaka.Ch24V20.death_change' depends on axioms: [propext]
'Madhyamaka.Ch24V20.change_directions' does not depend on any axioms
'Madhyamaka.Ch24V20.change_iff' depends on axioms: [propext]
'Madhyamaka.Ch24V20.inv_no_change' does not depend on any axioms
'Madhyamaka.Ch24V20.no_change_inv' depends on axioms: [propext]
'Madhyamaka.Ch24V20.invariant_iff_no_birth_death' depends on axioms: [propext]
'Madhyamaka.Ch24V20.path_inv' does not depend on any axioms
'Madhyamaka.Ch24V20.path_inv_iff' does not depend on any axioms
'Madhyamaka.Ch24V20.path_death' depends on axioms: [propext]
'Madhyamaka.Ch24V20.path_birth' depends on axioms: [propext]
'Madhyamaka.Ch24V20.path_birth_iff' depends on axioms: [propext]
'Madhyamaka.Ch24V20.path_death_iff' depends on axioms: [propext]
'Madhyamaka.Ch24V20.relief_death' depends on axioms: [propext]
'Madhyamaka.Ch24V20.fixed_no_relief' depends on axioms: [propext]
'Madhyamaka.Ch24V20.four_bridges' depends on axioms: [propext]
'Madhyamaka.Ch24V20.four_all_impossible' depends on axioms: [propext]
'Madhyamaka.Ch24V20.grow_birth' does not depend on any axioms
'Madhyamaka.Ch24V20.grow_no_death' depends on axioms: [propext]
'Madhyamaka.Ch24V20.drop_death' does not depend on any axioms
'Madhyamaka.Ch24V20.drop_no_birth' depends on axioms: [propext]
'Madhyamaka.Ch24V20.no_step_invariant' does not depend on any axioms
'Madhyamaka.Ch24V20.no_step_nonconstant' does not depend on any axioms
'Madhyamaka.Ch24V20.flip_birth' depends on axioms: [propext]
'Madhyamaka.Ch24V20.flip_death' depends on axioms: [propext]
'Madhyamaka.Ch24V20.flip_relief' depends on axioms: [propext]
'Madhyamaka.Ch24V20.grow_no_relief' depends on axioms: [propext]
'Madhyamaka.Ch24V20.change_not_enough_for_death' depends on axioms: [propext]
'Madhyamaka.Ch24V20.change_not_enough_for_birth' depends on axioms: [propext]
'Madhyamaka.Ch24V20.first_fixed' does not depend on any axioms
'Madhyamaka.Ch24V20.second_changes' does not depend on any axioms
'Madhyamaka.Ch24V20.first_fixed_not_whole_state' does not depend on any axioms
'Madhyamaka.Ch24V20.bridge_not_automatic' does not depend on any axioms
'Madhyamaka.Ch24V20.isolated_birth' does not depend on any axioms
'Madhyamaka.Ch24V20.isolated_death' does not depend on any axioms
'Madhyamaka.Ch24V20.isolated_tag' does not depend on any axioms
'Madhyamaka.Ch24V20.isolated_path_no_move' depends on axioms: [propext]
'Madhyamaka.Ch24V20.isolated_no_relief' depends on axioms: [propext]
'Madhyamaka.Ch24V20.both_directions_not_local_relief' depends on axioms: [propext]
'Madhyamaka.Ch24V20.exec_subset' does not depend on any axioms
'Madhyamaka.Ch24V20.invariant_exec' does not depend on any axioms
'Madhyamaka.Ch24V20.executed_death_allowed' does not depend on any axioms
'Madhyamaka.Ch24V20.allowed_death_not_executed' depends on axioms: [propext]
'Madhyamaka.Ch24V20.missing_true' does not depend on any axioms
'Madhyamaka.Ch24V20.missing_false' does not depend on any axioms
'Madhyamaka.Ch24V20.missing_not_negative' does not depend on any axioms
'Madhyamaka.Ch24V20.report_complete' does not depend on any axioms
'Madhyamaka.Ch24V20.missing_no_decoder' does not depend on any axioms
'Madhyamaka.Ch24V20.exec_path_allowed' does not depend on any axioms
'Madhyamaka.Ch24V20.exec_relief_allowed' does not depend on any axioms
'Madhyamaka.Ch24V20.fixed_no_executed_relief' depends on axioms: [propext]
'Madhyamaka.Ch24V20.actual_four_bridges' depends on axioms: [propext]
'Madhyamaka.Ch24V20.separate_observers' depends on axioms: [propext]
'Madhyamaka.Ch24V20.arrival_alone_not_change' does not depend on any axioms
'Madhyamaka.Ch24V20.mixed_scope' does not depend on any axioms
'Madhyamaka.Ch24V20.successor_invariant' does not depend on any axioms
'Madhyamaka.Ch24V20.finite_successor_present' does not depend on any axioms
'Madhyamaka.Ch24V20.adjoined_endpoint_absent' does not depend on any axioms
'Madhyamaka.Ch24V20.no_finite_path_to_adjoined' does not depend on any axioms
'Madhyamaka.Ch24V20.declared_limit_changes' does not depend on any axioms
'Madhyamaka.Ch24V20.adding_terminal_edge_breaks_invariance' does not depend on any axioms
'Madhyamaka.Ch24V20.missing_equal_not_equal_state' does not depend on any axioms
'Madhyamaka.Ch24V20.unobserved_edge_not_certified' depends on axioms: [propext]
9cb1d40c5974011ffdc12a6ed70d76a33715e270
06f97efc15150e656ee7adecaab59bef5a99a8a61ce72e9495364777ab8401c1  Ch24V20.lean

```

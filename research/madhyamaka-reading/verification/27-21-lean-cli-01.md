# 27.21 実Lean検査（第434回）
2027-01-02 09:00 JST 回。公式 Lean 4.30.0-rc2 (3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc)、アーカイブ SHA-256 照合成功。
- source commit: ce7e5f06dd34ac826a87e7db3474c9eaec2b3049
- blob: 1eaf9b19d2e6d66300119522a58c0dfbd477974b
- SHA-256: 1149261cb3a0964d62fa22fe5fa33f528a389f88a4141b3485ab26b63894316b
- invocation: lean -DwarningAsError=true Ch27V21.lean
- exit: 0; 53定理、{"none":40,"propext+Classical.choice+Quot.sound":2,"propext+Quot.sound":10,"propext":1}。新規公理・sorry・native_decide なし。初回の暗黙始点・終点・領域述語推論誤りを引数明示で修正し再検査。
- 補助 JS 合成モデル（1〜3点の全有向グラフ・部分領域と有限窓）：{"checks":128339,"fail":0,"graphs":530,"localEnd":1753,"falseGlobal":968,"closed":1844,"nonemptyNoBridge":5379,"liveWithBridge":2000,"windowPairs":12529}。独立別runner/本体実装認証なし。
```text
"4.30.0-rc2"
'Madhyamaka.Ch27V21.terminal_internal' does not depend on any axioms
'Madhyamaka.Ch27V21.terminal_no_escape' does not depend on any axioms
'Madhyamaka.Ch27V21.internal_escape_not_terminal' does not depend on any axioms
'Madhyamaka.Ch27V21.closed_no_escape' does not depend on any axioms
'Madhyamaka.Ch27V21.closed_internal_terminal' does not depend on any axioms
'Madhyamaka.Ch27V21.internal_no_escape_terminal' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V21.nonterminal_internal_escape' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V21.bridge_source' does not depend on any axioms
'Madhyamaka.Ch27V21.bridge_target' does not depend on any axioms
'Madhyamaka.Ch27V21.closed_disjoint_no_bridge' does not depend on any axioms
'Madhyamaka.Ch27V21.live_no_internal_end' does not depend on any axioms
'Madhyamaka.Ch27V21.empty_live' does not depend on any axioms
'Madhyamaka.Ch27V21.trajectory_step_nonterminal' does not depend on any axioms
'Madhyamaka.Ch27V21.contained_no_internal_end' does not depend on any axioms
'Madhyamaka.Ch27V21.closed_reachable' does not depend on any axioms
'Madhyamaka.Ch27V21.closed_trajectory' does not depend on any axioms
'Madhyamaka.Ch27V21.prefix_end' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V21.prefix_escape' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V21.prefix_not_terminal' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V21.prefix_not_closed' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V21.prefix_bridge' does not depend on any axioms
'Madhyamaka.Ch27V21.capped_terminal' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V21.capped_closed' does not depend on any axioms
'Madhyamaka.Ch27V21.same_prefix' does not depend on any axioms
'Madhyamaka.Ch27V21.finite_observation_not_terminal' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V21.no_bridge_despite_nonempty' does not depend on any axioms
'Madhyamaka.Ch27V21.finite_state_infinite_trajectory' depends on axioms: [propext]
'Madhyamaka.Ch27V21.finite_trajectory_repeats' does not depend on any axioms
'Madhyamaka.Ch27V21.infinite_carrier_closed_singleton' does not depend on any axioms
'Madhyamaka.Ch27V21.singleton_reachable' does not depend on any axioms
'Madhyamaka.Ch27V21.infinite_carrier_unbounded' does not depend on any axioms
'Madhyamaka.Ch27V21.singleton_live' does not depend on any axioms
'Madhyamaka.Ch27V21.old_trajectory' does not depend on any axioms
'Madhyamaka.Ch27V21.old_contained' does not depend on any axioms
'Madhyamaka.Ch27V21.old_live' does not depend on any axioms
'Madhyamaka.Ch27V21.old_to_new' does not depend on any axioms
'Madhyamaka.Ch27V21.new_closed' does not depend on any axioms
'Madhyamaka.Ch27V21.new_to_old_no_bridge' does not depend on any axioms
'Madhyamaka.Ch27V21.continuing_with_new' does not depend on any axioms
'Madhyamaka.Ch27V21.finite_last_terminal' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V21.finite_model_embedding' does not depend on any axioms
'Madhyamaka.Ch27V21.finite_observation_agrees' does not depend on any axioms
'Madhyamaka.Ch27V21.finite_infinite_boundary' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V21.finite_model_no_distinct_extension' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V21.same_state_distinct_times' does not depend on any axioms
'Madhyamaka.Ch27V21.full_nat_trajectory' does not depend on any axioms
'Madhyamaka.Ch27V21.full_nat_no_repeat' does not depend on any axioms
'Madhyamaka.Ch27V21.direct_positive' does not depend on any axioms
'Madhyamaka.Ch27V21.positive_target' does not depend on any axioms
'Madhyamaka.Ch27V21.positive_not_direct' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V21.existing_target_not_positive' does not depend on any axioms
'Madhyamaka.Ch27V21.two_state_alternating' does not depend on any axioms
'Madhyamaka.Ch27V21.infinite_carrier_can_stop' does not depend on any axioms
EXIT=0
1eaf9b19d2e6d66300119522a58c0dfbd477974b
1149261cb3a0964d62fa22fe5fa33f528a389f88a4141b3485ab26b63894316b  Ch27V21.lean

```

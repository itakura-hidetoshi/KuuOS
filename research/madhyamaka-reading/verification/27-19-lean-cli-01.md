# 27.19 独立候補の実Lean検査（第432回）
2027-01-02 07:00 JST 回。公式 Lean 4.30.0-rc2 (3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc)、公式アーカイブ SHA-256 照合成功。
- source commit: cb2e42cdaf783ca2143819e319dd12a0f1cda14c
- blob: 30245ca2f8d9c61d740eabc755c4470e4e7a6ba8
- SHA-256: 1e2f96f4e95b955b03a53225bbd098ee9f9deabf2ce55d6a229012b38adb1cc9
- invocation: lean -DwarningAsError=true Ch27V19.lean
- exit: 0; 46定理、{"none":25,"propext+Classical.choice+Quot.sound":4,"propext":4,"propext+Quot.sound":13}。新規公理・sorry・native_decide なし。初回の透明性と Nat→Int coercion、追加講評反映時の Zigzag constructor binder を修正して再検査。
- 独立 runner や本体連携の認証ではない。core Lean の合成関係模型の証明。
- 補助 JS 全列挙（1～3点の全有向グラフと二値鍵、33個の窓）：{"checks":16878,"fail":0,"graphs":530,"pred":353,"cyc":501,"both":273,"disconn":200,"strict":11}。有限検査は一般証明とは別。
```text
"4.30.0-rc2"
'Madhyamaka.Ch27V19.incoming_no_start' does not depend on any axioms
'Madhyamaka.Ch27V19.outgoing_no_end' does not depend on any axioms
'Madhyamaka.Ch27V19.no_start_incoming' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V19.no_end_outgoing' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V19.start_blocks_incoming' does not depend on any axioms
'Madhyamaka.Ch27V19.end_blocks_outgoing' does not depend on any axioms
'Madhyamaka.Ch27V19.converse_incoming' does not depend on any axioms
'Madhyamaka.Ch27V19.converse_outgoing' does not depend on any axioms
'Madhyamaka.Ch27V19.vacuous_empty' does not depend on any axioms
'Madhyamaka.Ch27V19.no_edges_no_incoming' does not depend on any axioms
'Madhyamaka.Ch27V19.path_preserves' does not depend on any axioms
'Madhyamaka.Ch27V19.connected_key' does not depend on any axioms
'Madhyamaka.Ch27V19.constant_preserved' does not depend on any axioms
'Madhyamaka.Ch27V19.strict_positive' depends on axioms: [propext]
'Madhyamaka.Ch27V19.no_positive_cycle' depends on axioms: [propext]
'Madhyamaka.Ch27V19.strict_not_reflexive' depends on axioms: [propext]
'Madhyamaka.Ch27V19.strict_not_symmetric' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V19.nat_outgoing' does not depend on any axioms
'Madhyamaka.Ch27V19.nat_start' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V19.nat_not_incoming' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V19.reverse_nat_incoming' does not depend on any axioms
'Madhyamaka.Ch27V19.reverse_nat_not_outgoing' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V19.int_incoming' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V19.int_outgoing' does not depend on any axioms
'Madhyamaka.Ch27V19.int_strict' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V19.int_no_cycle' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V19.int_no_fixed_state' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V19.int_no_start' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V19.int_constant_observation' does not depend on any axioms
'Madhyamaka.Ch27V19.int_key_can_change' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V19.int_distinct_states_same_observation' does not depend on any axioms
'Madhyamaka.Ch27V19.flip_incoming' does not depend on any axioms
'Madhyamaka.Ch27V19.flip_outgoing' does not depend on any axioms
'Madhyamaka.Ch27V19.flip_cycle' does not depend on any axioms
'Madhyamaka.Ch27V19.flip_no_strict_time' depends on axioms: [propext]
'Madhyamaka.Ch27V19.disconnected_preserved' does not depend on any axioms
'Madhyamaka.Ch27V19.disconnected_not_constant' does not depend on any axioms
'Madhyamaka.Ch27V19.windows_agree' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V19.window_external_predecessor' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V19.finite_observation_not_global_start' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V19.same_incoming_outgoing_different_cycles' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V19.zigzag_preserves' does not depend on any axioms
'Madhyamaka.Ch27V19.zigzag_global' does not depend on any axioms
'Madhyamaka.Ch27V19.global_key_unique' does not depend on any axioms
'Madhyamaka.Ch27V19.empty_key_not_unique' does not depend on any axioms
'Madhyamaka.Ch27V19.local_window_can_have_start' depends on axioms: [propext, Quot.sound]
EXIT=0
30245ca2f8d9c61d740eabc755c4470e4e7a6ba8
1e2f96f4e95b955b03a53225bbd098ee9f9deabf2ce55d6a229012b38adb1cc9  Ch27V19.lean

```

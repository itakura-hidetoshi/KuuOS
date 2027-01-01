# 第415回 27.2 Lean CLI実検査

- source commit: 213490b8520f25bfa1524d63bd0fd41c17d14256
- source blob: 0d4dde23528ffdf549ab5e2380c0de0c874fc990
- SHA-256: 7e57f0169828a6116f02c47658633ce09ab4128068a62c817905ebcf0ec96539
- Lean 4.30.0-rc2 (3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc)
- 公式配布アーカイブ SHA-256照合成功。
- invocation: `lean -DwarningAsError=true Ch27V02.lean`
- 初回の帰納仮定の引数不足2件と固定指標の帰納法エラー1件を修正。後続の誤依存を解消し、4定理追加後に完全再検査。
- final exit: 0; 50定理（32公理なし、7 propext、11 propext+Quot.sound）。新規公理・sorry・admit・native_decideなし。
- 別経路講評：reviewed_alternate（通常教育チャットへの投稿とは区別）。 source commitから内容・blob一致を再取得確認。

```text
"4.30.0-rc2"
'Madhyamaka.Ch27V02.reach_zero_iff' does not depend on any axioms
'Madhyamaka.Ch27V02.reach_succ_iff' depends on axioms: [propext]
'Madhyamaka.Ch27V02.reach_append' does not depend on any axioms
'Madhyamaka.Ch27V02.reach_split' depends on axioms: [propext]
'Madhyamaka.Ch27V02.reach_monotone' does not depend on any axioms
'Madhyamaka.Ch27V02.possible_monotone' does not depend on any axioms
'Madhyamaka.Ch27V02.necessary_antitone' does not depend on any axioms
'Madhyamaka.Ch27V02.serial_reachable' does not depend on any axioms
'Madhyamaka.Ch27V02.necessary_implies_possible_of_reached' does not depend on any axioms
'Madhyamaka.Ch27V02.necessary_implies_possible_of_serial' does not depend on any axioms
'Madhyamaka.Ch27V02.no_possible_iff_necessary_not' does not depend on any axioms
'Madhyamaka.Ch27V02.opposite_possible_excludes_necessary' does not depend on any axioms
'Madhyamaka.Ch27V02.both_possible_not_contradiction' does not depend on any axioms
'Madhyamaka.Ch27V02.no_reach_both_necessary' does not depend on any axioms
'Madhyamaka.Ch27V02.both_necessary_no_reach' does not depend on any axioms
'Madhyamaka.Ch27V02.terminal_no_successor' depends on axioms: [propext]
'Madhyamaka.Ch27V02.no_successor_terminal' does not depend on any axioms
'Madhyamaka.Ch27V02.reach_invariant' does not depend on any axioms
'Madhyamaka.Ch27V02.invariant_necessary' does not depend on any axioms
'Madhyamaka.Ch27V02.necessary_then_possible' does not depend on any axioms
'Madhyamaka.Ch27V02.necessary_composition' depends on axioms: [propext]
'Madhyamaka.Ch27V02.possible_not_necessary_example' does not depend on any axioms
'Madhyamaka.Ch27V02.restrictive_necessary_not_possible' depends on axioms: [propext]
'Madhyamaka.Ch27V02.bounded_included_infinite' does not depend on any axioms
'Madhyamaka.Ch27V02.bounded_path' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V02.bounded_terminal' does not depend on any axioms
'Madhyamaka.Ch27V02.infinite_not_terminal' does not depend on any axioms
'Madhyamaka.Ch27V02.infinite_endpoint' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V02.bounded_endpoint' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V02.bounded_same_prefix' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V02.bounded_no_longer_path' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V02.infinite_serial' does not depend on any axioms
'Madhyamaka.Ch27V02.prefix_does_not_decide_nontermination' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V02.guarantee_implies_success_possible' does not depend on any axioms
'Madhyamaka.Ch27V02.failed_outcome_excludes_guarantee' does not depend on any axioms
'Madhyamaka.Ch27V02.guarantee_not_from_possible' does not depend on any axioms
'Madhyamaka.Ch27V02.choice_not_all_choices' does not depend on any axioms
'Madhyamaka.Ch27V02.disabled_not_guarantee' does not depend on any axioms
'Madhyamaka.Ch27V02.equal_default_different_intervention' does not depend on any axioms
'Madhyamaka.Ch27V02.transition_and_difference' does not depend on any axioms
'Madhyamaka.Ch27V02.countdown_path' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V02.countdown_arbitrarily_long' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V02.countdown_from_some_bound' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V02.trajectory_reaches' does not depend on any axioms
'Madhyamaka.Ch27V02.countdown_no_infinite_trajectory' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V02.arbitrarily_long_not_infinite' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V02.nonvacuous_not_monotone' depends on axioms: [propext]
'Madhyamaka.Ch27V02.nonvacuous_not_antitone' depends on axioms: [propext]
'Madhyamaka.Ch27V02.terminal_antitone' does not depend on any axioms
'Madhyamaka.Ch27V02.terminal_can_disappear' does not depend on any axioms
EXIT=0
0d4dde23528ffdf549ab5e2380c0de0c874fc990
7e57f0169828a6116f02c47658633ce09ab4128068a62c817905ebcf0ec96539  Ch27V02.lean
```

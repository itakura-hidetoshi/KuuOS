# 27.25 Lean CLI evidence (01)

- Session #438 / 2027-01-02 13:00 JST. Official Lean 4.30.0-rc2 (release archive SHA-256 checked: 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86).
- Invocation: `lean -DwarningAsError=true Ch27V25.lean`.
- Source: [Ch27V25.lean](https://github.com/itakura-hidetoshi/KuuOS/blob/4527f1f6946a277509a74367737bfc04976e99d8/research/madhyamaka-reading/lean/Ch27V25.lean), commit `4527f1f6946a277509a74367737bfc04976e99d8`, git blob `31beafea66cb339762d0ad92ac4b2f4e2032bcaf`, SHA-256 `555b61d60bd8215f7a81a14bcac4f175437f63509d990d9dc3691574fd2d6f86`.
- First check failed: unsolved reflexive goal b≤b in uniform_stop_for_constant; compiler output for failed candidate included sorryAx. Repaired explicitly by Nat.le_refl and simplified exclusion proof using Nat.not_lt_of_ge. Final check exit 0, 61/61 prints matched theorem inventory, no sorry/admit/native_decide/new axioms or sorryAx in final. {"none":25,"propext+Classical.choice+Quot.sound":5,"propext":10,"propext+Quot.sound":21}. No mathlib/runtime proof or deployment.
- Separate JS synthetic exhaustive finite descriptions of natural number subsets: 6-bit prefix and 2-bit periodic tail (256 models, 65,536 ordered pairs). 24,576 mixed bound status, 8,192 pairs of unbounded sets with bounded (not necessarily empty) intersection, 6,561 subset pairs, 512 three-prefix families, 10,201 finite observation/alternative future bound comparisons, 1481274 assertions, 0 failures. Not validation of empirical world.

## Final CLI output

```text
"4.30.0-rc2"
'Madhyamaka.Ch27V25.bounded_not_unbounded' does not depend on any axioms
'Madhyamaka.Ch27V25.unbounded_not_bounded' does not depend on any axioms
'Madhyamaka.Ch27V25.not_bounded_unbounded' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V25.unbounded_iff_not_bounded' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V25.bounded_or_unbounded' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V25.bounded_downward' does not depend on any axioms
'Madhyamaka.Ch27V25.unbounded_upward' does not depend on any axioms
'Madhyamaka.Ch27V25.bounded_union' depends on axioms: [propext]
'Madhyamaka.Ch27V25.bounded_union_iff' depends on axioms: [propext]
'Madhyamaka.Ch27V25.unbounded_union_iff' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V25.bounded_inter_left' does not depend on any axioms
'Madhyamaka.Ch27V25.bounded_inter_right' does not depend on any axioms
'Madhyamaka.Ch27V25.unbounded_inter_implies_both' does not depend on any axioms
'Madhyamaka.Ch27V25.prefix_bounded' does not depend on any axioms
'Madhyamaka.Ch27V25.tail_unbounded' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V25.whole_unbounded' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V25.prefix_tail_partition' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V25.prefix_tail_disjoint' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V25.prefix_tail_both_inhabited' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V25.mixed_parts_whole_unbounded' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V25.mixed_parts_not_both_whole' does not depend on any axioms
'Madhyamaka.Ch27V25.bounded_part_does_not_bound_whole' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V25.unbounded_whole_does_not_make_every_part_unbounded' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V25.even_unbounded' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V25.odd_unbounded' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V25.even_odd_inter_bounded' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V25.unbounded_parts_may_have_bounded_overlap' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V25.uniform_iff_union_bounded' does not depend on any axioms
'Madhyamaka.Ch27V25.uniform_implies_local' does not depend on any axioms
'Madhyamaka.Ch27V25.uniform_cover_bounded' does not depend on any axioms
'Madhyamaka.Ch27V25.local_prefix_windows' does not depend on any axioms
'Madhyamaka.Ch27V25.infinite_prefix_union_unbounded' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V25.local_bounds_not_uniform' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V25.infinite_prefix_cover' does not depend on any axioms
'Madhyamaka.Ch27V25.finite_prefix_window_uniform' does not depend on any axioms
'Madhyamaka.Ch27V25.finite_prefix_windows_miss' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V25.list_union_bounded' depends on axioms: [propext]
'Madhyamaka.Ch27V25.list_bounded_iff' depends on axioms: [propext]
'Madhyamaka.Ch27V25.each_stop_finite' does not depend on any axioms
'Madhyamaka.Ch27V25.uniform_stop_each' does not depend on any axioms
'Madhyamaka.Ch27V25.unbounded_delays_not_uniform' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V25.hidden_long_delay' depends on axioms: [propext]
'Madhyamaka.Ch27V25.finite_seen_stop' does not depend on any axioms
'Madhyamaka.Ch27V25.finite_seen_not_global' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V25.uniform_stop_for_constant' does not depend on any axioms
'Madhyamaka.Ch27V25.mixed_local_not_contradiction' depends on axioms: [propext]
'Madhyamaka.Ch27V25.same_scope_no_contradiction' does not depend on any axioms
'Madhyamaka.Ch27V25.scope_bridge_excludes_pair' does not depend on any axioms
'Madhyamaka.Ch27V25.predicate_bridge_excludes_pair' does not depend on any axioms
'Madhyamaka.Ch27V25.same_key_allows_mixed_scopes' depends on axioms: [propext]
'Madhyamaka.Ch27V25.observation_missing_distinct' does not depend on any axioms
'Madhyamaka.Ch27V25.finite_family_uniform' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V25.finite_family_bounded_union' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V25.finite_cover_bounded' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V25.same_observed_delays' depends on axioms: [propext]
'Madhyamaka.Ch27V25.short_delay_uniform' does not depend on any axioms
'Madhyamaka.Ch27V25.long_delay_not_uniform' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V25.finite_observation_no_uniform_decision' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V25.terminal_state_exists' does not depend on any axioms
'Madhyamaka.Ch27V25.loop_never_terminal' depends on axioms: [propext]
'Madhyamaka.Ch27V25.terminal_not_all_paths_stop' depends on axioms: [propext]
EXIT=0
31beafea66cb339762d0ad92ac4b2f4e2032bcaf
555b61d60bd8215f7a81a14bcac4f175437f63509d990d9dc3691574fd2d6f86  Ch27V25.lean
```

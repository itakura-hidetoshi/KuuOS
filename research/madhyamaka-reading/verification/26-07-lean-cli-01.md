# 26.7 Lean CLI verification 01

- 2027-01-01 10:00 JST scheduled reading #411.
- Source: [Ch26V07.lean](https://github.com/itakura-hidetoshi/KuuOS/blob/50c401a25f4095ca9405bf1dd1cc8fbb22c41ee4/research/madhyamaka-reading/lean/Ch26V07.lean)
- Source commit: `50c401a25f4095ca9405bf1dd1cc8fbb22c41ee4`; Git blob: `c82daf8e6278c88abb5794e19683b13fc709246a`; SHA-256: `ee1d838b9aec99f0797dda7f1041bce9fc90933f70c3656712fb637c04008b1f`.
- Lean 4.30.0-rc2 (3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc); official archive SHA-256 verified.
- Actual `lean -DwarningAsError=true Ch26V07.lean`, exit 0, 47 theorems. Axiom counts: {"none":46,"propext+Quot.sound":1}. No sorry/admit/native_decide/new axioms. Exact committed source readback matches checked text.
- Initial check flagged constructor-like local variable names and missing Decidable instance for a defined predicate; renamed variables and unfolded Selected. Replaced weaker marginal example with actual equal marginal/different joint counts. Final run below. No CI, production changes or main write.

```text
"4.30.0-rc2"
'Madhyamaka.Ch26V07.join_left' does not depend on any axioms
'Madhyamaka.Ch26V07.join_right' does not depend on any axioms
'Madhyamaka.Ch26V07.join_least' does not depend on any axioms
'Madhyamaka.Ch26V07.join_idempotent' does not depend on any axioms
'Madhyamaka.Ch26V07.join_comm' does not depend on any axioms
'Madhyamaka.Ch26V07.join_assoc' does not depend on any axioms
'Madhyamaka.Ch26V07.repeat_report_count' does not depend on any axioms
'Madhyamaka.Ch26V07.same_root_duplicate' does not depend on any axioms
'Madhyamaka.Ch26V07.equal_report_count_different_root' does not depend on any axioms
'Madhyamaka.Ch26V07.factor_fiber' does not depend on any axioms
'Madhyamaka.Ch26V07.collision_blocks' does not depend on any axioms
'Madhyamaka.Ch26V07.count_cannot_identify_shared_source' does not depend on any axioms
'Madhyamaka.Ch26V07.equal_count_different_component' does not depend on any axioms
'Madhyamaka.Ch26V07.count_cannot_identify_first' does not depend on any axioms
'Madhyamaka.Ch26V07.factor_on_section' does not depend on any axioms
'Madhyamaka.Ch26V07.closure_mono' does not depend on any axioms
'Madhyamaka.Ch26V07.closure_least' does not depend on any axioms
'Madhyamaka.Ch26V07.closure_has_root' does not depend on any axioms
'Madhyamaka.Ch26V07.closure_empty' does not depend on any axioms
'Madhyamaka.Ch26V07.closure_union_contains_left' does not depend on any axioms
'Madhyamaka.Ch26V07.closure_union_contains_right' does not depend on any axioms
'Madhyamaka.Ch26V07.left_cannot_derive_b' does not depend on any axioms
'Madhyamaka.Ch26V07.right_cannot_derive_a' does not depend on any axioms
'Madhyamaka.Ch26V07.left_cannot_derive_z' does not depend on any axioms
'Madhyamaka.Ch26V07.right_cannot_derive_z' does not depend on any axioms
'Madhyamaka.Ch26V07.union_derives_z' does not depend on any axioms
'Madhyamaka.Ch26V07.closure_not_distributive' does not depend on any axioms
'Madhyamaka.Ch26V07.selected_agreement' does not depend on any axioms
'Madhyamaka.Ch26V07.disagreement_off_window' does not depend on any axioms
'Madhyamaka.Ch26V07.selected_not_global' does not depend on any axioms
'Madhyamaka.Ch26V07.selected_preserves_both_outcomes' does not depend on any axioms
'Madhyamaka.Ch26V07.restrict_agreement' does not depend on any axioms
'Madhyamaka.Ch26V07.cover_agreement' does not depend on any axioms
'Madhyamaka.Ch26V07.counterexample_needs_new_window' does not depend on any axioms
'Madhyamaka.Ch26V07.pure_interaction_not_additive' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch26V07.same_marginal_different_joint' does not depend on any axioms
'Madhyamaka.Ch26V07.joint_rule_retraction' does not depend on any axioms
'Madhyamaka.Ch26V07.distinct_tags_same_latent' does not depend on any axioms
'Madhyamaka.Ch26V07.pairwise_constraints_individually' does not depend on any axioms
'Madhyamaka.Ch26V07.even_two_constraints_can_hold' does not depend on any axioms
'Madhyamaka.Ch26V07.no_global_assignment' does not depend on any axioms
'Madhyamaka.Ch26V07.refinement_preserves_distinction' does not depend on any axioms
'Madhyamaka.Ch26V07.refinement_selective_not_full' does not depend on any axioms
'Madhyamaka.Ch26V07.selected_size' does not depend on any axioms
'Madhyamaka.Ch26V07.selected_match_count' does not depend on any axioms
'Madhyamaka.Ch26V07.unselected_match_count' does not depend on any axioms
'Madhyamaka.Ch26V07.selected_marginals' does not depend on any axioms
EXIT=0
c82daf8e6278c88abb5794e19683b13fc709246a
ee1d838b9aec99f0797dda7f1041bce9fc90933f70c3656712fb637c04008b1f  Ch26V07.lean
```

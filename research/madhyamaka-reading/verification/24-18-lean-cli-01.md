# MMK 24.18 actual Lean CLI receipt

2026-12-30 JST. Source commit 53d6d285701b218b2e9500e23b12dd30907c848f; blob 2ae49a9288d87e9ac31ec5beb594bb7c00c1b9a0; SHA256 0d4e99c93164b7fffa3458ff94ac31fad608d51e0b752c32ca407acf5eaa1d39.
Official Lean v4.30.0-rc2 commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc; archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 verified. Invocation: lean Ch24V18.lean.
Initial 51-declaration candidate exit0, blob 600366a2beeba04b653c9c87ee316274ed01fc2f, SHA256 12609377f19d239ca808d39170ecc64d37cd81975cb7e4e5b036a1f18f07f5e9. Extended after internal critique by 9 declarations. Final 60 declarations, exit0; 39 none, 15 propext, 5 propext/Quot.sound, 1 propext/Classical.choice/Quot.sound. No sorryAx; no sorry/admit/native_decide. Local CLI only; no CI, canonical/main merge or production activation. Finite enumeration separately: {"worlds":256,"assembled":32,"activeRule":64,"grounded":8,"presentNoName":24,"nameSupportAbsent":192,"queryWithoutObject":224,"observedPresent":16,"observedAbsent":112,"missingPresent":16,"missingAbsent":112,"orderedNameCollisions":16,"orderedAliases":16,"ruleWithdrawalPairs":24,"physicalInterventions":192}.

```text
"4.30.0-rc2"
'Madhyamaka.Ch24V18.witness_refutes_invariant' does not depend on any axioms
'Madhyamaka.Ch24V18.not_invariant_has_witness' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V18.restrict_invariance' does not depend on any axioms
'Madhyamaka.Ch24V18.dependence_extends' does not depend on any axioms
'Madhyamaka.Ch24V18.stable_single_context' does not depend on any axioms
'Madhyamaka.Ch24V18.both_witnesses_exclude_extremes' does not depend on any axioms
'Madhyamaka.Ch24V18.assembled_iff' depends on axioms: [propext]
'Madhyamaka.Ch24V18.missing_wheel_blocks' depends on axioms: [propext]
'Madhyamaka.Ch24V18.missing_frame_blocks' depends on axioms: [propext]
'Madhyamaka.Ch24V18.missing_join_blocks' depends on axioms: [propext]
'Madhyamaka.Ch24V18.assembled_example' does not depend on any axioms
'Madhyamaka.Ch24V18.unassembled_with_parts' does not depend on any axioms
'Madhyamaka.Ch24V18.wheel_dependence' does not depend on any axioms
'Madhyamaka.Ch24V18.frame_dependence' does not depend on any axioms
'Madhyamaka.Ch24V18.join_dependence' does not depend on any axioms
'Madhyamaka.Ch24V18.conditional_neither_extreme' does not depend on any axioms
'Madhyamaka.Ch24V18.parts_present_not_sufficient' does not depend on any axioms
'Madhyamaka.Ch24V18.wheel_masked' depends on axioms: [propext]
'Madhyamaka.Ch24V18.active_iff' depends on axioms: [propext]
'Madhyamaka.Ch24V18.grounded_iff' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V18.grounded_requires_parts' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V18.grounded_requires_rule' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V18.grounded_requires_rule_evidence' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V18.grounded_requires_rule_acceptance' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V18.no_assembly_no_grounding' depends on axioms: [propext]
'Madhyamaka.Ch24V18.inactive_no_grounding' depends on axioms: [propext]
'Madhyamaka.Ch24V18.missing_rule_evidence' depends on axioms: [propext]
'Madhyamaka.Ch24V18.missing_rule_acceptance' depends on axioms: [propext]
'Madhyamaka.Ch24V18.grounds_name' depends on axioms: [propext]
'Madhyamaka.Ch24V18.name_exists' does not depend on any axioms
'Madhyamaka.Ch24V18.conditional_name_change' does not depend on any axioms
'Madhyamaka.Ch24V18.same_name_other_origin' does not depend on any axioms
'Madhyamaka.Ch24V18.name_does_not_identify_world' does not depend on any axioms
'Madhyamaka.Ch24V18.no_origin_decoder' does not depend on any axioms
'Madhyamaka.Ch24V18.raw_word_not_existence' does not depend on any axioms
'Madhyamaka.Ch24V18.supported_rule_not_existence' does not depend on any axioms
'Madhyamaka.Ch24V18.withdrawn_name_not_object' does not depend on any axioms
'Madhyamaka.Ch24V18.acceptance_change_not_object' does not depend on any axioms
'Madhyamaka.Ch24V18.same_word_rule_support_changes' does not depend on any axioms
'Madhyamaka.Ch24V18.same_assembly_rule_support_changes' does not depend on any axioms
'Madhyamaka.Ch24V18.same_rule_assembly_changes' does not depend on any axioms
'Madhyamaka.Ch24V18.hidden_observation' depends on axioms: [propext]
'Madhyamaka.Ch24V18.revealed_observation' depends on axioms: [propext]
'Madhyamaka.Ch24V18.missing_not_nonexistence' does not depend on any axioms
'Madhyamaka.Ch24V18.missing_same_different_world' does not depend on any axioms
'Madhyamaka.Ch24V18.false_observation_not_missing' does not depend on any axioms
'Madhyamaka.Ch24V18.unobserved_but_named' does not depend on any axioms
'Madhyamaka.Ch24V18.observed_but_unnamed' does not depend on any axioms
'Madhyamaka.Ch24V18.qualified_sound' depends on axioms: [propext]
'Madhyamaka.Ch24V18.qualified_distinguishes_origins' does not depend on any axioms
'Madhyamaka.Ch24V18.same_origin_different_names' does not depend on any axioms
'Madhyamaka.Ch24V18.collision_blocks_left_inverse' does not depend on any axioms
'Madhyamaka.Ch24V18.injective_given_left_inverse' does not depend on any axioms
'Madhyamaka.Ch24V18.active_not_independent_validity' does not depend on any axioms
'Madhyamaka.Ch24V18.inactive_not_refutation' does not depend on any axioms
'Madhyamaka.Ch24V18.self_acceptance_not_external_support' does not depend on any axioms
'Madhyamaka.Ch24V18.same_rule_value_different_semantic_criterion' does not depend on any axioms
'Madhyamaka.Ch24V18.qualified_not_full_world_reconstruction' does not depend on any axioms
'Madhyamaka.Ch24V18.qualified_no_world_decoder' does not depend on any axioms
'Madhyamaka.Ch24V18.labels_can_be_injective' depends on axioms: [propext]
EXIT=0
2ae49a9288d87e9ac31ec5beb594bb7c00c1b9a0
0d4e99c93164b7fffa3458ff94ac31fad608d51e0b752c32ca407acf5eaa1d39  Ch24V18.lean
```

# MMK 24.16 actual Lean CLI receipt

2026-12-30 JST. Source: b1e98918fa61899f8ef3e7657787fa121b90fa0c; blob cf6d47360661bc151530c796b6beb37959b95dda. SHA256 d2af71c3d5cfbaab21b0a669bce31893a81a28f6d3f9220cb7cf10f1f2f9ff3e.
Official Lean v4.30.0-rc2, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc, release archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 verified before extraction. Invocation: lean Ch24V16.lean. Initial 44-declaration source rejected (exit 1, blob bcff5991f0adcdfc854bc4aecb10c05bd2198e7b): line111 id branch extra variable, line160 no goals after simp. Corrected and extended by 7 declarations.
Final result 51 declarations, axioms: 44 none, 7 propext, no sorryAx. No sorry/admit/native_decide in source. Local CLI only, CI not run; no main integration. No production activation. Enumeration separate from proof: {"tables":16,"globalConstant":2,"coordBoth":2,"diagonalStable":8,"diagonalStableNonconstant":6,"rowStableNonconstant":6,"fullScopeMismatch":0,"scopes":256,"vacuous":16,"stableNonconstant":114,"independentA":4,"independentB":4,"bothInfluences":10}.

```text
"4.30.0-rc2"
'Madhyamaka.Ch24V16.coordinates_iff_constant' does not depend on any axioms
'Madhyamaka.Ch24V16.influenceA_excludes_independence' does not depend on any axioms
'Madhyamaka.Ch24V16.influenceB_excludes_independence' does not depend on any axioms
'Madhyamaka.Ch24V16.influenceA_excludes_constant' does not depend on any axioms
'Madhyamaka.Ch24V16.influenceB_excludes_constant' does not depend on any axioms
'Madhyamaka.Ch24V16.constant_restrict' does not depend on any axioms
'Madhyamaka.Ch24V16.stable_restrict' does not depend on any axioms
'Madhyamaka.Ch24V16.empty_scope_stable' does not depend on any axioms
'Madhyamaka.Ch24V16.singleton_stable' does not depend on any axioms
'Madhyamaka.Ch24V16.constant_value_given_point' does not depend on any axioms
'Madhyamaka.Ch24V16.xor_diagonal_stable' depends on axioms: [propext]
'Madhyamaka.Ch24V16.xor_influence_a' does not depend on any axioms
'Madhyamaka.Ch24V16.xor_influence_b' does not depend on any axioms
'Madhyamaka.Ch24V16.xor_not_constant' does not depend on any axioms
'Madhyamaka.Ch24V16.xor_joint_flip' does not depend on any axioms
'Madhyamaka.Ch24V16.xor_single_flip' does not depend on any axioms
'Madhyamaka.Ch24V16.diagonal_observation_not_global' depends on axioms: [propext]
'Madhyamaka.Ch24V16.and_masked' depends on axioms: [propext]
'Madhyamaka.Ch24V16.and_exposed' does not depend on any axioms
'Madhyamaka.Ch24V16.and_influence_a' does not depend on any axioms
'Madhyamaka.Ch24V16.and_influence_b' does not depend on any axioms
'Madhyamaka.Ch24V16.or_alternative_left' does not depend on any axioms
'Madhyamaka.Ch24V16.or_alternative_right' does not depend on any axioms
'Madhyamaka.Ch24V16.or_neither_fails' does not depend on any axioms
'Madhyamaka.Ch24V16.or_influence_a' does not depend on any axioms
'Madhyamaka.Ch24V16.or_influence_b' does not depend on any axioms
'Madhyamaka.Ch24V16.or_true_not_unique_conditions' does not depend on any axioms
'Madhyamaka.Ch24V16.edge_invariant_path' does not depend on any axioms
'Madhyamaka.Ch24V16.path_invariant_iff_edge' does not depend on any axioms
'Madhyamaka.Ch24V16.connected_invariant_global' does not depend on any axioms
'Madhyamaka.Ch24V16.no_edges_local_not_global' does not depend on any axioms
'Madhyamaka.Ch24V16.constant_output' does not depend on any axioms
'Madhyamaka.Ch24V16.availability_changes' does not depend on any axioms
'Madhyamaka.Ch24V16.eligible_needs_support' depends on axioms: [propext]
'Madhyamaka.Ch24V16.actual_needs_eligibility' depends on axioms: [propext]
'Madhyamaka.Ch24V16.eligibility_not_execution' does not depend on any axioms
'Madhyamaka.Ch24V16.support_not_authority' does not depend on any axioms
'Madhyamaka.Ch24V16.same_value_different_availability' does not depend on any axioms
'Madhyamaka.Ch24V16.missing_not_false' depends on axioms: [propext]
'Madhyamaka.Ch24V16.no_support_no_observation' depends on axioms: [propext]
'Madhyamaka.Ch24V16.same_present_different_origin' does not depend on any axioms
'Madhyamaka.Ch24V16.no_origin_decoder' does not depend on any axioms
'Madhyamaka.Ch24V16.origin_recoverable_with_history' does not depend on any axioms
'Madhyamaka.Ch24V16.nonconstant_hidden_origin' does not depend on any axioms
'Madhyamaka.Ch24V16.row_edge_exists' does not depend on any axioms
'Madhyamaka.Ch24V16.row_edge_invariant' does not depend on any axioms
'Madhyamaka.Ch24V16.row_path_invariant' does not depend on any axioms
'Madhyamaka.Ch24V16.row_path_not_cross' does not depend on any axioms
'Madhyamaka.Ch24V16.row_output_not_global' does not depend on any axioms
'Madhyamaka.Ch24V16.support_change_not_output_change' does not depend on any axioms
'Madhyamaka.Ch24V16.same_available_different_execution' does not depend on any axioms
EXIT=0
cf6d47360661bc151530c796b6beb37959b95dda
d2af71c3d5cfbaab21b0a669bce31893a81a28f6d3f9220cb7cf10f1f2f9ff3e  Ch24V16.lean
```

# 27.26 Lean CLI evidence (01)

- Session #439 / 2027-01-02 14:00 JST. Official Lean 4.30.0-rc2, release archive SHA-256 checked (5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86).
- Invocation: `lean -DwarningAsError=true Ch27V26.lean`.
- Source: [Ch27V26.lean](https://github.com/itakura-hidetoshi/KuuOS/blob/23580fdf30924607f85d6d38e27f1e0a2ef8b767/research/madhyamaka-reading/lean/Ch27V26.lean), commit `23580fdf30924607f85d6d38e27f1e0a2ef8b767`, blob `f65495293ba6357bce3d3eae6ae9fb56971b9ecb`, SHA-256 `3c2363b2ace15036e844c6500388a5d780372dab83de51e72ab4d8777e5ae762`.
- Initial candidate failed at variable substitution, decidability of opaque live/support predicates, and open key in decide proofs. Second check exposed an unused simp argument and remaining open-key decide. Repaired by explicit contradictory equalities, unfolding concrete predicates, Boolean cases and scoped simp. Independent critique motivated additional single-old, direction and handover theorems. Final exit code 0; 52 printed axiom records, matched all theorem declarations. {"none":37,"propext+Classical.choice+Quot.sound":3,"propext+Quot.sound":1,"propext":11}. No sorry/admit/native_decide/new axioms; no sorryAx in final output. No direct mathlib/production verification.
- Separate finite JS comparison: {"checks":1170,"fail":0,"pairs":64,"mixed":18,"directional":12,"sharedNontrans":30,"noJoint":6,"relationCases":256,"merge":16,"seriesLoss":2,"parallelReplaced":2,"history":256,"endpointActive":144,"gap":63}. In 64 ordered subsets of three components, 18 mixed and 12 mixed in only forward direction; 30 nontransitive sharing triples, six pairwise-but-not-joint triples. 256 cases of 2×2 relation and active subsets, 16 many-to-one witness instances. Among 256 four-frame binary support histories, 144 endpoints active, 63 of those have intermediate parallel-function loss. Synthetic only.

## Final CLI output

```text
"4.30.0-rc2"
'Madhyamaka.Ch27V26.lost_old' does not depend on any axioms
'Madhyamaka.Ch27V26.retained_old' does not depend on any axioms
'Madhyamaka.Ch27V26.retained_new' does not depend on any axioms
'Madhyamaka.Ch27V26.gained_new' does not depend on any axioms
'Madhyamaka.Ch27V26.lost_retained_disjoint' does not depend on any axioms
'Madhyamaka.Ch27V26.lost_gained_disjoint' does not depend on any axioms
'Madhyamaka.Ch27V26.old_partition' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V26.new_partition' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V26.mixed_witness_distinct' does not depend on any axioms
'Madhyamaka.Ch27V26.subsingleton_no_mixed' does not depend on any axioms
'Madhyamaka.Ch27V26.empty_old_no_mixed' does not depend on any axioms
'Madhyamaka.Ch27V26.empty_new_no_mixed' does not depend on any axioms
'Madhyamaka.Ch27V26.unchanged_no_loss' does not depend on any axioms
'Madhyamaka.Ch27V26.unchanged_no_mixed' does not depend on any axioms
'Madhyamaka.Ch27V26.composite_mixed' does not depend on any axioms
'Madhyamaka.Ch27V26.share_iff_retained' does not depend on any axioms
'Madhyamaka.Ch27V26.share_symm' does not depend on any axioms
'Madhyamaka.Ch27V26.fixed_witness_transfer' does not depend on any axioms
'Madhyamaka.Ch27V26.local_share_not_transitive' does not depend on any axioms
'Madhyamaka.Ch27V26.joint_implies_pairwise' does not depend on any axioms
'Madhyamaka.Ch27V26.pairwise_not_joint' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V26.via_lost_disjoint' does not depend on any axioms
'Madhyamaka.Ch27V26.via_old_partition' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V26.via_eq_retained' does not depend on any axioms
'Madhyamaka.Ch27V26.via_empty_no_retention' does not depend on any axioms
'Madhyamaka.Ch27V26.via_composition' does not depend on any axioms
'Madhyamaka.Ch27V26.same_labels_not_correspondence' does not depend on any axioms
'Madhyamaka.Ch27V26.distinct_olds_can_share_new' does not depend on any axioms
'Madhyamaka.Ch27V26.full_to_left_mixed' depends on axioms: [propext]
'Madhyamaka.Ch27V26.unchanged_label_lost_serial' does not depend on any axioms
'Madhyamaka.Ch27V26.retained_part_preserves_parallel' depends on axioms: [propext]
'Madhyamaka.Ch27V26.functionality_not_identity' does not depend on any axioms
'Madhyamaka.Ch27V26.disjoint_support_same_parallel' depends on axioms: [propext]
'Madhyamaka.Ch27V26.all_old_lost_but_parallel' depends on axioms: [propext]
'Madhyamaka.Ch27V26.new_support_not_retain' depends on axioms: [propext]
'Madhyamaka.Ch27V26.no_function_decoder' does not depend on any axioms
'Madhyamaka.Ch27V26.label_function_not_decoder' does not depend on any axioms
'Madhyamaka.Ch27V26.serial_true_requires_both' depends on axioms: [propext]
'Madhyamaka.Ch27V26.parallel_true_requires_some' depends on axioms: [propext]
'Madhyamaka.Ch27V26.no_support_no_parallel' depends on axioms: [propext]
'Madhyamaka.Ch27V26.preserving_both_supports_preserves_serial' depends on axioms: [propext]
'Madhyamaka.Ch27V26.preserving_both_supports_preserves_parallel' depends on axioms: [propext]
'Madhyamaka.Ch27V26.full_support_read_recovers_support' does not depend on any axioms
'Madhyamaka.Ch27V26.key_and_support_read_recovers_carrier' depends on axioms: [propext]
'Madhyamaka.Ch27V26.missing_not_observed_absent' does not depend on any axioms
'Madhyamaka.Ch27V26.single_old_no_mixed' does not depend on any axioms
'Madhyamaka.Ch27V26.mixed_not_symmetric' does not depend on any axioms
'Madhyamaka.Ch27V26.gain_reverse_loss' does not depend on any axioms
'Madhyamaka.Ch27V26.handovers_same_endpoints' does not depend on any axioms
'Madhyamaka.Ch27V26.safe_handover_parallel' does not depend on any axioms
'Madhyamaka.Ch27V26.broken_handover_gap' does not depend on any axioms
'Madhyamaka.Ch27V26.endpoint_preservation_not_continuity' does not depend on any axioms
EXIT=0
f65495293ba6357bce3d3eae6ae9fb56971b9ecb
3c2363b2ace15036e844c6500388a5d780372dab83de51e72ab4d8777e5ae762  Ch27V26.lean
```

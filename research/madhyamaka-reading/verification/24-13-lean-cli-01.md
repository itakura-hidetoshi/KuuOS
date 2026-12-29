# 24.13 実Lean CLI証拠（2026-12-30 JST）
- Source commit 722ba687b3e674fc18b4983bb36590b5a3f74d16
- Blob c9358eba9b694d6d46f38ce0af9c07dfe903f8f8
- SHA-256 fbeac879a5430879b7479cbe78b965ec1b0c1d9c33780c391fd4e241f8433800
- Lean 4.30.0-rc2 official archive SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 verified; Lean commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc.
- Invocation `lean Ch24V13.lean` official binary. First 34 exit 1 (Decidable Fails synthesis, error recovery sorryAx rejected); simp repaired 34 exit 0; 45 exit 0, final 53 exit 0. Final no sorry/admit/native_decide, 29 no axioms, 22 propext only, 2 standard propext/Classical.choice/Quot.sound. CI not run.
```text
"4.30.0-rc2"
'Madhyamaka.Ch24V13.failure_transport' does not depend on any axioms
'Madhyamaka.Ch24V13.failure_transport_family' does not depend on any axioms
'Madhyamaka.Ch24V13.distinguishing_criterion' does not depend on any axioms
'Madhyamaka.Ch24V13.universal_failure_equivalence_implies_agree' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
'Madhyamaka.Ch24V13.dependent_matches' does not depend on any axioms
'Madhyamaka.Ch24V13.nihilist_fails_present' depends on axioms: [propext]
'Madhyamaka.Ch24V13.nihilist_matches_absent' depends on axioms: [propext]
'Madhyamaka.Ch24V13.reified_fails_absent' depends on axioms: [propext]
'Madhyamaka.Ch24V13.reified_matches_present' depends on axioms: [propext]
'Madhyamaka.Ch24V13.attributed_counterexample_not_actual' depends on axioms: [propext]
'Madhyamaka.Ch24V13.one_context_agree_not_global' does not depend on any axioms
'Madhyamaka.Ch24V13.legitimate_actual_criticism' depends on axioms: [propext]
'Madhyamaka.Ch24V13.legitimate_criticism_transfers' depends on axioms: [propext]
'Madhyamaka.Ch24V13.no_claim_decoder_from_single_context' does not depend on any axioms
'Madhyamaka.Ch24V13.derivation_has_seed' does not depend on any axioms
'Madhyamaka.Ch24V13.propagate_seed' does not depend on any axioms
'Madhyamaka.Ch24V13.derivation_iff_seed_path' does not depend on any axioms
'Madhyamaka.Ch24V13.no_seed_no_derivation' does not depend on any axioms
'Madhyamaka.Ch24V13.no_circular_seed' does not depend on any axioms
'Madhyamaka.Ch24V13.monotone_seed' does not depend on any axioms
'Madhyamaka.Ch24V13.derivation_sound_if_model' does not depend on any axioms
'Madhyamaka.Ch24V13.self_edge_does_not_generate' does not depend on any axioms
'Madhyamaka.Ch24V13.self_edge_preserves_existing' does not depend on any axioms
'Madhyamaka.Ch24V13.entry_a' does not depend on any axioms
'Madhyamaka.Ch24V13.entry_b' does not depend on any axioms
'Madhyamaka.Ch24V13.rule_iff_conditions' does not depend on any axioms
'Madhyamaka.Ch24V13.no_evidence_no_rule' depends on axioms: [propext]
'Madhyamaka.Ch24V13.no_context_no_rule' depends on axioms: [propext]
'Madhyamaka.Ch24V13.cycle_with_evidence' does not depend on any axioms
'Madhyamaka.Ch24V13.cycle_without_evidence' depends on axioms: [propext]
'Madhyamaka.Ch24V13.alternative_survives_withdrawal' does not depend on any axioms
'Madhyamaka.Ch24V13.withdrawal_can_change_support' depends on axioms: [propext]
'Madhyamaka.Ch24V13.support_not_truth_without_soundness' does not depend on any axioms
'Madhyamaka.Ch24V13.old_derivation_not_current' depends on axioms: [propext]
'Madhyamaka.Ch24V13.gated_rule_iff' depends on axioms: [propext]
'Madhyamaka.Ch24V13.evidence_persists_when_inference_withdrawn' depends on axioms: [propext]
'Madhyamaka.Ch24V13.gate_open_not_seed' depends on axioms: [propext]
'Madhyamaka.Ch24V13.gate_closed_alternate_not_enough' depends on axioms: [propext]
'Madhyamaka.Ch24V13.unsupported_semantic_rule_example' depends on axioms: [propext]
'Madhyamaka.Ch24V13.missing_not_refutation' does not depend on any axioms
'Madhyamaka.Ch24V13.reported_conflict_not_same_false' does not depend on any axioms
'Madhyamaka.Ch24V13.same_claim_different_criterion' does not depend on any axioms
'Madhyamaka.Ch24V13.same_attribution_different_actual' does not depend on any axioms
'Madhyamaka.Ch24V13.actual_fails_observed_value' does not depend on any axioms
'Madhyamaka.Ch24V13.empty_seed_closed_full_set' does not depend on any axioms
'Madhyamaka.Ch24V13.universal_failure_iff' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V13.fixed_bool_failure_iff' does not depend on any axioms
'Madhyamaka.Ch24V13.fixed_multivalued_failure_not_equality' depends on axioms: [propext]
'Madhyamaka.Ch24V13.bothSupport_sound' does not depend on any axioms
'Madhyamaka.Ch24V13.joint_requires_both' depends on axioms: [propext]
'Madhyamaka.Ch24V13.single_entrance_not_joint' depends on axioms: [propext]
'Madhyamaka.Ch24V13.both_entrances_joint' depends on axioms: [propext]
'Madhyamaka.Ch24V13.joint_depends_on_rule' depends on axioms: [propext]
EXIT=0
c9358eba9b694d6d46f38ce0af9c07dfe903f8f8
fbeac879a5430879b7479cbe78b965ec1b0c1d9c33780c391fd4e241f8433800  Ch24V13.lean
```

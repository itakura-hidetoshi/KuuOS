# MMK 24.19 actual Lean CLI receipt

2026-12-30 JST. Source commit 3f2376e4058a2fee36b68060ac98fec91881f546; blob ca9d9d5a3226bac28d188242432f279ab702156b; SHA256 72a05c61df519446f2a9296139eaae922fe25d10e94774db3bf27e42772ea83d.
Official Lean v4.30.0-rc2 commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc; archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 verified. Invocation: lean Ch24V19.lean.
Initial 44 candidate exit0 with constructor-variable name and unused-variable warnings, blob 52d438101698beaa22bbd3373acb196e44f56048; corrected warnings and improved two statements, extended to 52 exit0 blob e1dc318480e3a869dddcfc1c227975ee717f4881 SHA256 8b7203d444c74878871575c2a752e1115c02a8b35d16a6fc9a65be478d315c91. After substantive internal critique, extended with 5 infinite-domain finite-prefix obstruction lemmas.
Final 57 declarations exit0 (25 none, 31 propext, 1 standard three); no sorryAx, no sorry/admit/native_decide. Local CLI only; CI, canonical/main merge and production activation not performed. Finite enumeration separate: {"tables":512,"allDependent":216,"commonPair":168,"allWithoutCommonPair":48,"sample02Pass":288,"samplePassThirdFails":72,"graphs":4096,"noSeed":512,"noSeedHasSupport":0,"ruleSeedlessReachable":1024,"ruleFromOutside":1024,"ruleCycleNoOutside":256}; fixed points {"cases":4096,"fixedPointTests":32768,"fixedPoints":5639,"nonuniqueCases":1183,"leastNotFixed":0,"leastNotContained":0,"seedlessNonemptyFixed":751,"seedlessNonemptyFixedCases":487}.

```text
"4.30.0-rc2"
'Madhyamaka.Ch24V19.dep_not_inv' does not depend on any axioms
'Madhyamaka.Ch24V19.universal_bridge' does not depend on any axioms
'Madhyamaka.Ch24V19.no_counterexample_in_domain' does not depend on any axioms
'Madhyamaka.Ch24V19.universal_dependence_excludes_invariant' does not depend on any axioms
'Madhyamaka.Ch24V19.no_counterexample_to_universal_classical' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V19.scope_restrict' does not depend on any axioms
'Madhyamaka.Ch24V19.scope_extend_iff' does not depend on any axioms
'Madhyamaka.Ch24V19.finite_cover_transfer' does not depend on any axioms
'Madhyamaka.Ch24V19.common_pair_implies_individual' does not depend on any axioms
'Madhyamaka.Ch24V19.dep_transfer' does not depend on any axioms
'Madhyamaka.Ch24V19.actual_pair_transfer' does not depend on any axioms
'Madhyamaka.Ch24V19.constant_inv' does not depend on any axioms
'Madhyamaka.Ch24V19.constant_not_dep' does not depend on any axioms
'Madhyamaka.Ch24V19.equality_comparison_inv' does not depend on any axioms
'Madhyamaka.Ch24V19.every_item_individual_witness' depends on axioms: [propext]
'Madhyamaka.Ch24V19.any_pair_misses_item' depends on axioms: [propext]
'Madhyamaka.Ch24V19.no_common_pair' depends on axioms: [propext]
'Madhyamaka.Ch24V19.no_uniform_pair_despite_all' depends on axioms: [propext]
'Madhyamaka.Ch24V19.sample_has_witnesses' depends on axioms: [propext]
'Madhyamaka.Ch24V19.rule_omitted' does not depend on any axioms
'Madhyamaka.Ch24V19.unseen_rule_invariant' depends on axioms: [propext]
'Madhyamaka.Ch24V19.sample_not_full' depends on axioms: [propext]
'Madhyamaka.Ch24V19.no_cover_even_all_sample' does not depend on any axioms
'Madhyamaka.Ch24V19.bridge_cannot_be_dropped' does not depend on any axioms
'Madhyamaka.Ch24V19.domain_cover_cannot_be_dropped' depends on axioms: [propext]
'Madhyamaka.Ch24V19.collapse_value_map_refutes_transfer' depends on axioms: [propext]
'Madhyamaka.Ch24V19.edge_restriction_refutes_transfer' depends on axioms: [propext]
'Madhyamaka.Ch24V19.derived_has_seed' does not depend on any axioms
'Madhyamaka.Ch24V19.no_seed_no_derivation' does not depend on any axioms
'Madhyamaka.Ch24V19.derived_sound' does not depend on any axioms
'Madhyamaka.Ch24V19.least_closed' does not depend on any axioms
'Madhyamaka.Ch24V19.derive_mono' does not depend on any axioms
'Madhyamaka.Ch24V19.all_scope_if_covered_by_sound_derivations' does not depend on any axioms
'Madhyamaka.Ch24V19.rule_seed_not_assumed' does not depend on any axioms
'Madhyamaka.Ch24V19.rule_has_self_loop' depends on axioms: [propext]
'Madhyamaka.Ch24V19.rule_mutual_cycle' depends on axioms: [propext]
'Madhyamaka.Ch24V19.rule_supported_from_outside' depends on axioms: [propext]
'Madhyamaka.Ch24V19.peer_supported_from_rule' depends on axioms: [propext]
'Madhyamaka.Ch24V19.all_items_derived_with_seed' depends on axioms: [propext]
'Madhyamaka.Ch24V19.all_items_unsupported_without_seed' depends on axioms: [propext]
'Madhyamaka.Ch24V19.self_loop_not_enough' depends on axioms: [propext]
'Madhyamaka.Ch24V19.mutual_cycle_not_enough' depends on axioms: [propext]
'Madhyamaka.Ch24V19.supporting_rule_needs_outside_root' depends on axioms: [propext]
'Madhyamaka.Ch24V19.validity_not_automatic' depends on axioms: [propext]
'Madhyamaka.Ch24V19.derivation_fixed' does not depend on any axioms
'Madhyamaka.Ch24V19.fixed_set_contains_least' does not depend on any axioms
'Madhyamaka.Ch24V19.circular_set_fixed' depends on axioms: [propext]
'Madhyamaka.Ch24V19.circular_fixed_not_supported' depends on axioms: [propext]
'Madhyamaka.Ch24V19.fixed_points_need_not_be_least' depends on axioms: [propext]
'Madhyamaka.Ch24V19.unknown_domain_extension_can_fail' depends on axioms: [propext]
'Madhyamaka.Ch24V19.soundness_missing_edge_preservation' depends on axioms: [propext]
'Madhyamaka.Ch24V19.rule_not_automatic_truth_when_supported' depends on axioms: [propext]
'Madhyamaka.Ch24V19.late_agrees_on_prefix' depends on axioms: [propext]
'Madhyamaka.Ch24V19.late_differs_after_prefix' depends on axioms: [propext]
'Madhyamaka.Ch24V19.late_has_dependency' depends on axioms: [propext]
'Madhyamaka.Ch24V19.prefix_same_but_dependency_differs' depends on axioms: [propext]
'Madhyamaka.Ch24V19.no_prefix_decider_for_dependency' depends on axioms: [propext]
EXIT=0
ca9d9d5a3226bac28d188242432f279ab702156b
72a05c61df519446f2a9296139eaae922fe25d10e94774db3bf27e42772ea83d  Ch24V19.lean
```

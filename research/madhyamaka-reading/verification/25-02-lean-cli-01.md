# MMK 25.2 Lean CLI verification
- Scheduled reading #382, 2026-12-31 05:00 JST. Actual Lean v4.30.0-rc2, official archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 checked before extraction; driver commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc.
- Source commit 0624a687fa73b68efe7619ec428eee411cc2ee94; blob bf493044e18e7be3bd8922dcd89c4c55b030596f; SHA256 269d2b3c1c9160f11c5564f5ff6b3b6395387d929abeb95236383df8bdbe085b. Exact source fetched and matched.
- First run exit1: two implicit relation arguments required explicit function types (generated error recovery sorryAx reports); unused label binder warning. Corrected and reran, final exit0, 54 theorem reports, 51 no axioms, 3 standard three. No sorryAx, new axioms, sorry, admit, native_decide in verified source. No claim of full project build, independent runner, Governance or integration.
```
"4.30.0-rc2"
'Madhyamaka.Ch25V02.constant_invariant' does not depend on any axioms
'Madhyamaka.Ch25V02.factors_separate' does not depend on any axioms
'Madhyamaka.Ch25V02.separates_bool_factors' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V02.factor_iff' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V02.label_fixes_property' does not depend on any axioms
'Madhyamaka.Ch25V02.factor_invariant' does not depend on any axioms
'Madhyamaka.Ch25V02.invariant_restrict' does not depend on any axioms
'Madhyamaka.Ch25V02.invariant_union' does not depend on any axioms
'Madhyamaka.Ch25V02.invariant_union_left' does not depend on any axioms
'Madhyamaka.Ch25V02.invariant_union_right' does not depend on any axioms
'Madhyamaka.Ch25V02.reach_edge' does not depend on any axioms
'Madhyamaka.Ch25V02.reach_trans' does not depend on any axioms
'Madhyamaka.Ch25V02.invariant_reach' does not depend on any axioms
'Madhyamaka.Ch25V02.invariant_iff_reach' does not depend on any axioms
'Madhyamaka.Ch25V02.invariant_sym' does not depend on any axioms
'Madhyamaka.Ch25V02.invariant_component' does not depend on any axioms
'Madhyamaka.Ch25V02.component_invariance_iff' does not depend on any axioms
'Madhyamaka.Ch25V02.invariant_connected_constant' does not depend on any axioms
'Madhyamaka.Ch25V02.edge_difference_not_invariant' does not depend on any axioms
'Madhyamaka.Ch25V02.reachable_difference_not_invariant' does not depend on any axioms
'Madhyamaka.Ch25V02.difference_blocks_component' does not depend on any axioms
'Madhyamaka.Ch25V02.difference_blocks_both_directions' does not depend on any axioms
'Madhyamaka.Ch25V02.sound_difference' does not depend on any axioms
'Madhyamaka.Ch25V02.observed_change_refutes_invariance' does not depend on any axioms
'Madhyamaka.Ch25V02.observed_change_refutes_factor' does not depend on any axioms
'Madhyamaka.Ch25V02.observed_change_refutes_three' does not depend on any axioms
'Madhyamaka.Ch25V02.observed_change_alternatives' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V02.old_invariant' does not depend on any axioms
'Madhyamaka.Ch25V02.label_invariant' does not depend on any axioms
'Madhyamaka.Ch25V02.signal_not_constant' does not depend on any axioms
'Madhyamaka.Ch25V02.label_not_separating' does not depend on any axioms
'Madhyamaka.Ch25V02.label_no_factor' does not depend on any axioms
'Madhyamaka.Ch25V02.signal_not_new_invariant' does not depend on any axioms
'Madhyamaka.Ch25V02.old_included' does not depend on any axioms
'Madhyamaka.Ch25V02.expansion_refutes_old_invariance' does not depend on any axioms
'Madhyamaka.Ch25V02.constant_label_not_enough' does not depend on any axioms
'Madhyamaka.Ch25V02.drop_no_reverse' does not depend on any axioms
'Madhyamaka.Ch25V02.drop_connected' does not depend on any axioms
'Madhyamaka.Ch25V02.component_not_operational_reverse' does not depend on any axioms
'Madhyamaka.Ch25V02.blind_sound_signal' does not depend on any axioms
'Madhyamaka.Ch25V02.blind_sound_zero' does not depend on any axioms
'Madhyamaka.Ch25V02.zero_invariant' does not depend on any axioms
'Madhyamaka.Ch25V02.same_observation_different_invariance' does not depend on any axioms
'Madhyamaka.Ch25V02.blind_no_decider' does not depend on any axioms
'Madhyamaka.Ch25V02.readout_sound' does not depend on any axioms
'Madhyamaka.Ch25V02.precise_observation_refutes' does not depend on any axioms
'Madhyamaka.Ch25V02.local_no_global_constant' does not depend on any axioms
'Madhyamaka.Ch25V02.identity_factors' does not depend on any axioms
'Madhyamaka.Ch25V02.constant_factors' does not depend on any axioms
'Madhyamaka.Ch25V02.readout_unsound_zero' does not depend on any axioms
'Madhyamaka.Ch25V02.first_alternative_only' does not depend on any axioms
'Madhyamaka.Ch25V02.second_alternative_only' does not depend on any axioms
'Madhyamaka.Ch25V02.third_alternative_only' does not depend on any axioms
'Madhyamaka.Ch25V02.comparison_required' does not depend on any axioms
EXIT=0
bf493044e18e7be3bd8922dcd89c4c55b030596f
269d2b3c1c9160f11c5564f5ff6b3b6395387d929abeb95236383df8bdbe085b  Ch25V02.lean
```

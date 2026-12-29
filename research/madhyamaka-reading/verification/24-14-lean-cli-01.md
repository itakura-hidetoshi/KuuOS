# 24.14 実Lean CLI証拠（2026-12-30 JST）
- Source commit b3e678f5e8b71e9f21f5ee1ce2d8b01e236ca8d6
- Blob b512eb076878f946b2bbac0471d2761d2a3edadd
- SHA-256 a0a24826e1310577a38a3b221ab6591524a90dc9a5746ac329ff5efc389b380b
- Lean 4.30.0-rc2 official release archive SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 verified; Lean commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc.
- Invocation `lean Ch24V14.lean` official binary. Initial37 exit1 (unknown Bool.and_eq_true.mp; compiler recovery sorryAx rejected), repaired by simp 37 exit0. Extension48 exit1 (simp_all did not progress on token projection), corrected with omega and added six directional/abstract results; final54 exit0. No sorry/admit/native_decide in final. 33 no axioms, 19 propext only, 1 propext/Quot.sound, 1 standard three. CI not run.
```text
"4.30.0-rc2"
'Madhyamaka.Ch24V14.invariant_reach' does not depend on any axioms
'Madhyamaka.Ch24V14.reach_change_refutes_invariant' does not depend on any axioms
'Madhyamaka.Ch24V14.invariant_iff_reach_invariant' does not depend on any axioms
'Madhyamaka.Ch24V14.no_reach_different' does not depend on any axioms
'Madhyamaka.Ch24V14.reach_mono' does not depend on any axioms
'Madhyamaka.Ch24V14.eligible_grow_iff' depends on axioms: [propext]
'Madhyamaka.Ch24V14.idle_possible' does not depend on any axioms
'Madhyamaka.Ch24V14.denied_unchanged' depends on axioms: [propext]
'Madhyamaka.Ch24V14.unexecuted_unchanged' depends on axioms: [propext]
'Madhyamaka.Ch24V14.ineligible_unchanged' depends on axioms: [propext]
'Madhyamaka.Ch24V14.executed_eligible' depends on axioms: [propext]
'Madhyamaka.Ch24V14.actual_is_possible' depends on axioms: [propext]
'Madhyamaka.Ch24V14.every_possible_has_execution' depends on axioms: [propext]
'Madhyamaka.Ch24V14.change_requires_authorization' depends on axioms: [propext]
'Madhyamaka.Ch24V14.change_requires_execution' depends on axioms: [propext]
'Madhyamaka.Ch24V14.change_requires_eligibility' depends on axioms: [propext]
'Madhyamaka.Ch24V14.rise_possible' does not depend on any axioms
'Madhyamaka.Ch24V14.fall_possible' does not depend on any axioms
'Madhyamaka.Ch24V14.retag_possible' does not depend on any axioms
'Madhyamaka.Ch24V14.no_support_no_rise' depends on axioms: [propext]
'Madhyamaka.Ch24V14.resource_without_request_not_growth' does not depend on any axioms
'Madhyamaka.Ch24V14.request_without_resource_not_growth' does not depend on any axioms
'Madhyamaka.Ch24V14.eligible_not_actual' does not depend on any axioms
'Madhyamaka.Ch24V14.same_conditions_two_actuals' does not depend on any axioms
'Madhyamaka.Ch24V14.no_authority_despite_conditions' does not depend on any axioms
'Madhyamaka.Ch24V14.actual_rise' does not depend on any axioms
'Madhyamaka.Ch24V14.actual_fall' does not depend on any axioms
'Madhyamaka.Ch24V14.stable_despite_eligibility' does not depend on any axioms
'Madhyamaka.Ch24V14.tag_change_not_observable_presence' does not depend on any axioms
'Madhyamaka.Ch24V14.tag_context_invariant' depends on axioms: [propext]
'Madhyamaka.Ch24V14.tag_reach_not_state_fixed' does not depend on any axioms
'Madhyamaka.Ch24V14.tag_invariant_prevents_rise' depends on axioms: [propext]
'Madhyamaka.Ch24V14.rise_refutes_presence_invariance' does not depend on any axioms
'Madhyamaka.Ch24V14.observed_invariant_not_global_fixed' depends on axioms: [propext]
'Madhyamaka.Ch24V14.any_context_rise' does not depend on any axioms
'Madhyamaka.Ch24V14.any_context_fall' does not depend on any axioms
'Madhyamaka.Ch24V14.possible_cycle_without_actual_schedule' does not depend on any axioms
'Madhyamaka.Ch24V14.mass_step' does not depend on any axioms
'Madhyamaka.Ch24V14.left_attainable' does not depend on any axioms
'Madhyamaka.Ch24V14.right_attainable' does not depend on any axioms
'Madhyamaka.Ch24V14.both_unattainable' does not depend on any axioms
'Madhyamaka.Ch24V14.local_possibility_not_joint' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V14.reachable_adverse_change' does not depend on any axioms
'Madhyamaka.Ch24V14.stable_observable_not_fixed_world' does not depend on any axioms
'Madhyamaka.Ch24V14.run_append' depends on axioms: [propext]
'Madhyamaka.Ch24V14.schedule_differs_same_start' does not depend on any axioms
'Madhyamaka.Ch24V14.cycle_endpoint_does_not_recover_history' does not depend on any axioms
'Madhyamaka.Ch24V14.cycling_not_fixed_along_path' does not depend on any axioms
'Madhyamaka.Ch24V14.rise_preserves_present' depends on axioms: [propext]
'Madhyamaka.Ch24V14.rise_reach_preserves_present' depends on axioms: [propext]
'Madhyamaka.Ch24V14.rise_context_no_reverse' depends on axioms: [propext]
'Madhyamaka.Ch24V14.noninvariance_not_all_reachable' depends on axioms: [propext]
'Madhyamaka.Ch24V14.no_changing_step_from_invariant' does not depend on any axioms
'Madhyamaka.Ch24V14.changing_step_classical' depends on axioms: [propext, Classical.choice, Quot.sound]
EXIT=0
b512eb076878f946b2bbac0471d2761d2a3edadd
a0a24826e1310577a38a3b221ab6591524a90dc9a5746ac329ff5efc389b380b  Ch24V14.lean
```

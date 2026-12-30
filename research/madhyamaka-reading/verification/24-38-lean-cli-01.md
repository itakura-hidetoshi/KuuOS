# 24.38 Lean CLI 01

2026-12-31 01:00 JST run. Actual Lean 4.30.0-rc2 commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc, verified official release archive SHA256. Initial CLI exit 1 (unfold Birth/Death for decidability; case split the unused input of flip); second exit 0 with unused simp warnings; final simp_all replacement, exit 0, no warnings. 40 theorem reports: 36 axiom-free, 1 propext, 3 standard axioms. No sorry, admit, native_decide or added axioms in final source. No separate runner claimed.
Source commit 631fc3a998233cd2370305499f2db76e984b6fc9; blob 47d0c0efbf436dd231a580d72c8fd5f70e529d2d; SHA256 b7f42d6a546b8215a815e7f0bb958a1d615b9540a3d877a542c5b66930c848d8.

```text
"4.30.0-rc2"
'Madhyamaka.Ch24V38.changed_not_fixed' does not depend on any axioms
'Madhyamaka.Ch24V38.fixed_not_changed' does not depend on any axioms
'Madhyamaka.Ch24V38.no_change_fixed' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V38.not_fixed_changed' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V38.fixed_of_no_actual' does not depend on any axioms
'Madhyamaka.Ch24V38.change_refutes_hypothesis' does not depend on any axioms
'Madhyamaka.Ch24V38.fixed_restrict' does not depend on any axioms
'Madhyamaka.Ch24V38.changed_expand' does not depend on any axioms
'Madhyamaka.Ch24V38.fixed_observation' does not depend on any axioms
'Madhyamaka.Ch24V38.observed_change' does not depend on any axioms
'Madhyamaka.Ch24V38.observed_witness' does not depend on any axioms
'Madhyamaka.Ch24V38.separation_fixed' does not depend on any axioms
'Madhyamaka.Ch24V38.injective_separates' does not depend on any axioms
'Madhyamaka.Ch24V38.observed_fixed_iff' does not depend on any axioms
'Madhyamaka.Ch24V38.joint_separation' does not depend on any axioms
'Madhyamaka.Ch24V38.partial_fixed' does not depend on any axioms
'Madhyamaka.Ch24V38.partial_changed' does not depend on any axioms
'Madhyamaka.Ch24V38.coarse_not_separating' does not depend on any axioms
'Madhyamaka.Ch24V38.local_not_global_fixed' does not depend on any axioms
'Madhyamaka.Ch24V38.local_separation_not_global_injective' does not depend on any axioms
'Madhyamaka.Ch24V38.birth_change' does not depend on any axioms
'Madhyamaka.Ch24V38.death_change' does not depend on any axioms
'Madhyamaka.Ch24V38.birth_not_death' does not depend on any axioms
'Madhyamaka.Ch24V38.flag_change_iff' depends on axioms: [propext]
'Madhyamaka.Ch24V38.birth_witness' does not depend on any axioms
'Madhyamaka.Ch24V38.death_witness' does not depend on any axioms
'Madhyamaka.Ch24V38.changing_but_no_birth_death' does not depend on any axioms
'Madhyamaka.Ch24V38.fixed_blocks_birth' does not depend on any axioms
'Madhyamaka.Ch24V38.fixed_blocks_death' does not depend on any axioms
'Madhyamaka.Ch24V38.flip_input_independent' does not depend on any axioms
'Madhyamaka.Ch24V38.flip_changes' does not depend on any axioms
'Madhyamaka.Ch24V38.independence_not_fixed' does not depend on any axioms
'Madhyamaka.Ch24V38.possible_not_actual' does not depend on any axioms
'Madhyamaka.Ch24V38.changing_observer_same_state' does not depend on any axioms
'Madhyamaka.Ch24V38.variable_observer_change_or_state_change' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V38.coarse_same_trace' does not depend on any axioms
'Madhyamaka.Ch24V38.stagnant_fixed' does not depend on any axioms
'Madhyamaka.Ch24V38.coarse_no_complete_classifier' does not depend on any axioms
'Madhyamaka.Ch24V38.separated_joint_components' does not depend on any axioms
'Madhyamaka.Ch24V38.birth_target_differs' does not depend on any axioms
EXIT=0
47d0c0efbf436dd231a580d72c8fd5f70e529d2d
b7f42d6a546b8215a815e7f0bb958a1d615b9540a3d877a542c5b66930c848d8  Ch24V38.lean
```

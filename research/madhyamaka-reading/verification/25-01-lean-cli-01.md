# MMK 25.1 Lean CLI verification
- 2026-12-31 04:00 JST scheduled reading #381. Lean v4.30.0-rc2 official archive SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 (checked before extraction), actual Lean.versionString shown below.
- Source commit 122bb9e10b7effaf12c2aad0563d3a29e1fcc72f; blob 945d314eb0b84fd64df36b977f1c3b10bd3839d2; SHA256 4b41fa43ceee98b2a57e3722d536db49c21002618f98d69b80f236026d3ed27c. Source fetched and matched at this commit.
- First run exit 1: two refl branch binders were excessive, corrected without altering propositions. Final run exit 0, 53/53 theorem reports; 49 no axioms, 2 propext only, 2 standard three. No new axioms, sorry, admit, native_decide. Standalone Lean CLI (import Lean); no claim of full KuuOS build, independent runner, Governance or integration.
- Actual output:
```
"4.30.0-rc2"
'Madhyamaka.Ch25V01.constant_fixed' does not depend on any axioms
'Madhyamaka.Ch25V01.cease_not_constant' does not depend on any axioms
'Madhyamaka.Ch25V01.rise_not_constant' does not depend on any axioms
'Madhyamaka.Ch25V01.cease_reverse_rise' does not depend on any axioms
'Madhyamaka.Ch25V01.rise_reverse_cease' does not depend on any axioms
'Madhyamaka.Ch25V01.unequal_cases' does not depend on any axioms
'Madhyamaka.Ch25V01.nonconstant_witness' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V01.nonconstant_rise' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V01.live_nonconstant' does not depend on any axioms
'Madhyamaka.Ch25V01.fixed_blocks_cease' does not depend on any axioms
'Madhyamaka.Ch25V01.no_live_if_constant' does not depend on any axioms
'Madhyamaka.Ch25V01.live_monotone' does not depend on any axioms
'Madhyamaka.Ch25V01.fixed_restrict' does not depend on any axioms
'Madhyamaka.Ch25V01.actual_possible' does not depend on any axioms
'Madhyamaka.Ch25V01.actual_nonconstant' does not depend on any axioms
'Madhyamaka.Ch25V01.actual_observed_edge' does not depend on any axioms
'Madhyamaka.Ch25V01.reach_one' does not depend on any axioms
'Madhyamaka.Ch25V01.reach_trans' does not depend on any axioms
'Madhyamaka.Ch25V01.stable_current' does not depend on any axioms
'Madhyamaka.Ch25V01.stable_step' does not depend on any axioms
'Madhyamaka.Ch25V01.stable_reach' does not depend on any axioms
'Madhyamaka.Ch25V01.relapse_refutes_stable' does not depend on any axioms
'Madhyamaka.Ch25V01.stable_of_closed' does not depend on any axioms
'Madhyamaka.Ch25V01.observed_clear' does not depend on any axioms
'Madhyamaka.Ch25V01.observed_positive' does not depend on any axioms
'Madhyamaka.Ch25V01.observed_cease' does not depend on any axioms
'Madhyamaka.Ch25V01.observed_actual_cease' does not depend on any axioms
'Madhyamaka.Ch25V01.missing_not_complete' does not depend on any axioms
'Madhyamaka.Ch25V01.signal_cease' does not depend on any axioms
'Madhyamaka.Ch25V01.signal_nonconstant' does not depend on any axioms
'Madhyamaka.Ch25V01.signal_idle_fixed' does not depend on any axioms
'Madhyamaka.Ch25V01.signal_idle_no_live' does not depend on any axioms
'Madhyamaka.Ch25V01.signal_drop_live' does not depend on any axioms
'Madhyamaka.Ch25V01.no_actual_live_counterexample' does not depend on any axioms
'Madhyamaka.Ch25V01.drop_stable' does not depend on any axioms
'Madhyamaka.Ch25V01.restore_reaches' does not depend on any axioms
'Madhyamaka.Ch25V01.both_not_stable' does not depend on any axioms
'Madhyamaka.Ch25V01.both_ceases' does not depend on any axioms
'Madhyamaka.Ch25V01.drop_and_both_same_cease' does not depend on any axioms
'Madhyamaka.Ch25V01.blank_sound' does not depend on any axioms
'Madhyamaka.Ch25V01.blank_positive' does not depend on any axioms
'Madhyamaka.Ch25V01.blank_negative' does not depend on any axioms
'Madhyamaka.Ch25V01.blank_no_classifier' does not depend on any axioms
'Madhyamaka.Ch25V01.drop_reverse_not_permitted' does not depend on any axioms
'Madhyamaka.Ch25V01.context_reverse_not_actual' does not depend on any axioms
'Madhyamaka.Ch25V01.lineage_cease' does not depend on any axioms
'Madhyamaka.Ch25V01.lineage_required' does not depend on any axioms
'Madhyamaka.Ch25V01.comparison_not_lineage' does not depend on any axioms
'Madhyamaka.Ch25V01.first_removed' does not depend on any axioms
'Madhyamaka.Ch25V01.first_removal_retains_second' does not depend on any axioms
'Madhyamaka.Ch25V01.first_removed_not_clear' does not depend on any axioms
'Madhyamaka.Ch25V01.first_removed_clear_if_second_absent' depends on axioms: [propext]
'Madhyamaka.Ch25V01.first_removal_cease' depends on axioms: [propext]
EXIT=0
945d314eb0b84fd64df36b977f1c3b10bd3839d2
4b41fa43ceee98b2a57e3722d536db49c21002618f98d69b80f236026d3ed27c  Ch25V01.lean
```

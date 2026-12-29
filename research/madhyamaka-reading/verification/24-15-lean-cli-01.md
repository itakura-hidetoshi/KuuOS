# 24.15 実Lean CLI証拠（2026-12-30 JST）
- Source commit 22db1b8bd76ccea391a2d9ca6449f4bbc63f20ae
- Blob 8bb5806d6cd4dc104c7a6faf211829117f30bf3d
- SHA-256 ad4e923999a1d3e50e7efa9ff9f523b8b88d786ce06af804fec24dfab503014d
- Lean 4.30.0-rc2 official archive SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 verified; Lean commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc.
- Invocation `lean Ch24V15.lean` official binary. Initial31 exit0 (constructor name shadowing warnings fixed in next version); added 40 candidate exit1 (Bool negation precedence in temporal contradiction; compiler recovery sorryAx rejected). Parentheses corrected and six more added, final46 exit0. No sorry/admit/native_decide, 21 no axioms, 8 propext only, 17 propext/Quot.sound. No CI started.
```text
"4.30.0-rc2"
'Madhyamaka.Ch24V15.sat_restrict' does not depend on any axioms
'Madhyamaka.Ch24V15.unsat_extend' does not depend on any axioms
'Madhyamaka.Ch24V15.minimal_member_critical' does not depend on any axioms
'Madhyamaka.Ch24V15.independent_core_blocks_removal' does not depend on any axioms
'Madhyamaka.Ch24V15.worlds_complete' depends on axioms: [propext]
'Madhyamaka.Ch24V15.fits_iff' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V15.checkedSat_iff' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V15.checkedUnsat_iff' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V15.remove_membership' depends on axioms: [propext]
'Madhyamaka.Ch24V15.checkedCore_iff' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V15.p_core_verified' does not depend on any axioms
'Madhyamaka.Ch24V15.q_core_verified' does not depend on any axioms
'Madhyamaka.Ch24V15.p_core_minimal' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V15.q_core_minimal' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V15.distinct_cores' does not depend on any axioms
'Madhyamaka.Ch24V15.full_unsat' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V15.full_not_minimal' does not depend on any axioms
'Madhyamaka.Ch24V15.remove_any_from_full' does not depend on any axioms
'Madhyamaka.Ch24V15.no_single_removal_repairs' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V15.remove_one_from_each_repairs' does not depend on any axioms
'Madhyamaka.Ch24V15.p_and_q_consistent' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V15.p_core_remove_p' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V15.p_core_remove_notP' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V15.no_full_individual_critical' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V15.reporter_change_keeps_validity' does not depend on any axioms
'Madhyamaka.Ch24V15.attribution_change_keeps_validity' does not depend on any axioms
'Madhyamaka.Ch24V15.reporter_change_keeps_minimality' does not depend on any axioms
'Madhyamaka.Ch24V15.false_report_possible' does not depend on any axioms
'Madhyamaka.Ch24V15.same_reporter_different_validity' does not depend on any axioms
'Madhyamaka.Ch24V15.valid_report_different_attribution' does not depend on any axioms
'Madhyamaka.Ch24V15.no_reporter_decoder' does not depend on any axioms
'Madhyamaka.Ch24V15.core_transfers_if_in_scope' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V15.true_report_other_scope_not_unsat' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V15.individual_owners_consistent_joint_conflict' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V15.change_attribution_not_change_actual_owner' depends on axioms: [propext]
'Madhyamaka.Ch24V15.across_time_consistent' depends on axioms: [propext]
'Madhyamaka.Ch24V15.same_time_conflicts' depends on axioms: [propext]
'Madhyamaka.Ch24V15.forgetting_time_same_premises' does not depend on any axioms
'Madhyamaka.Ch24V15.forgetting_time_can_create_conflict' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V15.local_critical_not_global_repair' does not depend on any axioms
'Madhyamaka.Ch24V15.minimal_strict_subset_sat' does not depend on any axioms
'Madhyamaka.Ch24V15.reverse_unsat_monotonicity_fails' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V15.removal_not_negation' does not depend on any axioms
'Madhyamaka.Ch24V15.provenance_gate_can_change_scope' depends on axioms: [propext]
'Madhyamaka.Ch24V15.provenance_gate_can_change_consistency' depends on axioms: [propext]
'Madhyamaka.Ch24V15.actual_owner_not_reported_source' depends on axioms: [propext]
EXIT=0
8bb5806d6cd4dc104c7a6faf211829117f30bf3d
ad4e923999a1d3e50e7efa9ff9f523b8b88d786ce06af804fec24dfab503014d  Ch24V15.lean
```

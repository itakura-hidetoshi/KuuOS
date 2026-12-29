# MMK 24.17 actual Lean CLI receipt

2026-12-30 JST. Source commit de2d1287e0dc60f8aefe96ce19f966627213bbee; blob ea8a0da2c7c0c570953354a80a476e77db3b4f68; SHA256 272d159b42846495fafb26e4b56da92cebaff1755a85d2a33aac2747dc4a191c.
Official Lean v4.30.0-rc2 commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc; release archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 verified. Invocation: lean Ch24V17.lean.
Rejected candidate 1 (45 theorems, exit1, blob 675d89af56e0ef705f61fc78f27a4a75a66b3c44): lines90/102 equality evidence after case analysis expected true=true. Candidate 2 (54, exit1, blob bc0de5356e43e88bcfc8c75f00f968183bbbc797): line251 open variable in decide; both failed candidates had transient sorryAx, not accepted. Fixed by rfl then simp. Final 54 declarations, axioms 31 none, 22 propext, 1 propext/Quot.sound; no sorryAx, no sorry/admit/native_decide in source. Local CLI only; CI and production integration not performed. Finite enumeration separate: {"runs":192,"enabled":12,"executed":6,"birth":1,"death":2,"executedNoChange":3,"eligibleNotExecuted":6,"materialMissingPersistent":47,"denied":48}.

```text
"4.30.0-rc2"
'Madhyamaka.Ch24V17.performed_requires_eligible' depends on axioms: [propext]
'Madhyamaka.Ch24V17.performed_requires_attempt' depends on axioms: [propext]
'Madhyamaka.Ch24V17.eligible_requires_authority' depends on axioms: [propext]
'Madhyamaka.Ch24V17.eligible_requires_ready' depends on axioms: [propext]
'Madhyamaka.Ch24V17.make_needs_material' depends on axioms: [propext]
'Madhyamaka.Ch24V17.make_needs_agent' depends on axioms: [propext]
'Madhyamaka.Ch24V17.make_needs_tool' depends on axioms: [propext]
'Madhyamaka.Ch24V17.not_performed_keeps' depends on axioms: [propext]
'Madhyamaka.Ch24V17.make_performed' depends on axioms: [propext]
'Madhyamaka.Ch24V17.remove_performed' depends on axioms: [propext]
'Madhyamaka.Ch24V17.birth_iff' depends on axioms: [propext]
'Madhyamaka.Ch24V17.death_iff' depends on axioms: [propext]
'Madhyamaka.Ch24V17.birth_needs_material' depends on axioms: [propext]
'Madhyamaka.Ch24V17.birth_needs_agent' depends on axioms: [propext]
'Madhyamaka.Ch24V17.birth_needs_tool' depends on axioms: [propext]
'Madhyamaka.Ch24V17.birth_needs_authority' depends on axioms: [propext]
'Madhyamaka.Ch24V17.birth_needs_attempt' depends on axioms: [propext]
'Madhyamaka.Ch24V17.birth_death_exclusive' does not depend on any axioms
'Madhyamaka.Ch24V17.changed_iff_birth_or_death' depends on axioms: [propext]
'Madhyamaka.Ch24V17.fixed_edge_excludes_birth' does not depend on any axioms
'Madhyamaka.Ch24V17.fixed_edge_excludes_death' does not depend on any axioms
'Madhyamaka.Ch24V17.build_birth' does not depend on any axioms
'Madhyamaka.Ch24V17.erase_death' does not depend on any axioms
'Madhyamaka.Ch24V17.no_material_changes_birth' does not depend on any axioms
'Madhyamaka.Ch24V17.no_agent_changes_birth' does not depend on any axioms
'Madhyamaka.Ch24V17.no_tool_changes_birth' does not depend on any axioms
'Madhyamaka.Ch24V17.denied_though_physically_ready' does not depend on any axioms
'Madhyamaka.Ch24V17.ready_not_actual' does not depend on any axioms
'Madhyamaka.Ch24V17.performed_not_birth' does not depend on any axioms
'Madhyamaka.Ch24V17.performed_not_death' does not depend on any axioms
'Madhyamaka.Ch24V17.absent_material_not_destruction' does not depend on any axioms
'Madhyamaka.Ch24V17.remove_without_material' does not depend on any axioms
'Madhyamaka.Ch24V17.make_noninjective' does not depend on any axioms
'Madhyamaka.Ch24V17.same_result_different_agent' does not depend on any axioms
'Madhyamaka.Ch24V17.same_result_different_instrument' does not depend on any axioms
'Madhyamaka.Ch24V17.no_agent_decoder' does not depend on any axioms
'Madhyamaka.Ch24V17.no_instrument_decoder' does not depend on any axioms
'Madhyamaka.Ch24V17.run_append' does not depend on any axioms
'Madhyamaka.Ch24V17.no_change_run' depends on axioms: [propext]
'Madhyamaka.Ch24V17.round_trip_same_state' does not depend on any axioms
'Madhyamaka.Ch24V17.round_trip_not_empty_history' does not depend on any axioms
'Madhyamaka.Ch24V17.order_matters' does not depend on any axioms
'Madhyamaka.Ch24V17.no_history_decoder' does not depend on any axioms
'Madhyamaka.Ch24V17.no_nonempty_script_inverse' depends on axioms: [propext]
'Madhyamaka.Ch24V17.witness_excludes_invariant' does not depend on any axioms
'Madhyamaka.Ch24V17.invariant_coordinate' does not depend on any axioms
'Madhyamaka.Ch24V17.other_coordinate_changes' depends on axioms: [propext]
'Madhyamaka.Ch24V17.invariant_not_whole_state' depends on axioms: [propext]
'Madhyamaka.Ch24V17.receipt_exists_iff_performed' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V17.unchanged_state_not_same_receipt' does not depend on any axioms
'Madhyamaka.Ch24V17.receipt_absent_not_absent_object' does not depend on any axioms
'Madhyamaka.Ch24V17.receipt_false_not_missing' does not depend on any axioms
'Madhyamaka.Ch24V17.authority_not_readiness' does not depend on any axioms
'Madhyamaka.Ch24V17.full_comparison_not_singleton' does not depend on any axioms
EXIT=0
ea8a0da2c7c0c570953354a80a476e77db3b4f68
272d159b42846495fafb26e4b56da92cebaff1755a85d2a33aac2747dc4a191c  Ch24V17.lean
```

# 26.3 Lean CLI 01

2027-01-01 06 JST. Lean 4.30.0-rc2, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc; release archive SHA256 verified. Source commit f29b6b5768c29710b514515884d348976d3c7a11, blob 8ef8bd6e1407ea1b8d665aef6b5ecb6709ffc770, exact content readback matched. SHA256 c6ada5b115b82c8eced3fb9486ee01155ba3effd41ab81fc33d6bc5a3d0f6b61. Invocation `lean -DwarningAsError=true Ch26V03.lean`, actual final exit 0. 38 theorems (33 no axioms, 4 propext, 1 propext + Quot.sound). No prohibited axioms.

```
"4.30.0-rc2"
'Madhyamaka.Ch26V03.contact_window' does not depend on any axioms
'Madhyamaka.Ch26V03.contact_object' does not depend on any axioms
'Madhyamaka.Ch26V03.contact_recognition' does not depend on any axioms
'Madhyamaka.Ch26V03.contact_pairs' does not depend on any axioms
'Madhyamaka.Ch26V03.contact_transport' does not depend on any axioms
'Madhyamaka.Ch26V03.contact_requires_live' does not depend on any axioms
'Madhyamaka.Ch26V03.window_not_sufficient' does not depend on any axioms
'Madhyamaka.Ch26V03.pairwise_without_common' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch26V03.aligned_contact' does not depend on any axioms
'Madhyamaka.Ch26V03.coexistence_not_alignment' does not depend on any axioms
'Madhyamaka.Ch26V03.recognition_equal_inputs' does not depend on any axioms
'Madhyamaka.Ch26V03.representation_changes_window' does not depend on any axioms
'Madhyamaka.Ch26V03.same_object_different_attention' does not depend on any axioms
'Madhyamaka.Ch26V03.different_object_same_recognition' does not depend on any axioms
'Madhyamaka.Ch26V03.missing_not_negative' does not depend on any axioms
'Madhyamaka.Ch26V03.missing_world_collision' does not depend on any axioms
'Madhyamaka.Ch26V03.enabled_separates' does not depend on any axioms
'Madhyamaka.Ch26V03.report_none_iff' does not depend on any axioms
'Madhyamaka.Ch26V03.false_report_requires_enabled' does not depend on any axioms
'Madhyamaka.Ch26V03.refinement_preserves' does not depend on any axioms
'Madhyamaka.Ch26V03.active_window_splits' does not depend on any axioms
'Madhyamaka.Ch26V03.actual_requires_window' depends on axioms: [propext]
'Madhyamaka.Ch26V03.actual_requires_present' depends on axioms: [propext]
'Madhyamaka.Ch26V03.actual_requires_attention' depends on axioms: [propext]
'Madhyamaka.Ch26V03.actual_requires_compat' depends on axioms: [propext]
'Madhyamaka.Ch26V03.actual_sufficient' does not depend on any axioms
'Madhyamaka.Ch26V03.active_open_not_contact' does not depend on any axioms
'Madhyamaka.Ch26V03.open_not_compatible' does not depend on any axioms
'Madhyamaka.Ch26V03.no_attention_no_contact' does not depend on any axioms
'Madhyamaka.Ch26V03.prior_recognition_changes_next' does not depend on any axioms
'Madhyamaka.Ch26V03.time_indexed_feedback' does not depend on any axioms
'Madhyamaka.Ch26V03.same_observed' does not depend on any axioms
'Madhyamaka.Ch26V03.intervention_separates' does not depend on any axioms
'Madhyamaka.Ch26V03.realized_aligned' does not depend on any axioms
'Madhyamaka.Ch26V03.aligned_not_realized' does not depend on any axioms
'Madhyamaka.Ch26V03.actual_unobserved' does not depend on any axioms
'Madhyamaka.Ch26V03.actual_and_replay_same_value' does not depend on any axioms
'Madhyamaka.Ch26V03.mutual_two_fixed_points' does not depend on any axioms
EXIT=0
8ef8bd6e1407ea1b8d665aef6b5ecb6709ffc770
c6ada5b115b82c8eced3fb9486ee01155ba3effd41ab81fc33d6bc5a3d0f6b61  Ch26V03.lean
```

Early runs had unused binder/Decidable synthesis and reserved identifier errors; repaired before the final check. No proof weakening. Scope: stipulated operational and finite examples, not doctrine or C60/runtime integration.

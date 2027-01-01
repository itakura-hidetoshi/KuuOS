# 26.9 Lean CLI verification 01

- 2027-01-01 12:00 JST scheduled reading #413.
- Source: [Ch26V09.lean](https://github.com/itakura-hidetoshi/KuuOS/blob/c94986c676cdfff0271c4d21381b66449a905434/research/madhyamaka-reading/lean/Ch26V09.lean)
- Source commit: `c94986c676cdfff0271c4d21381b66449a905434`; Git blob: `19903e09fa5a6293f17f91f6d5fbc7ea9a66fb55`; SHA-256: `479488d812e5f5c1626e37ea7f234af094a8483b45c8e14a4b29a21f265b991f`.
- Lean 4.30.0-rc2 (3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc); official archive SHA-256 verified.
- Actual `lean -DwarningAsError=true Ch26V09.lean`, exit 0, 44 theorems. Axioms {"propext+Quot.sound":7,"none":32,"propext+Classical.choice+Quot.sound":5}. No sorry/admit/native_decide/new axioms. Exact committed source readback matches checked text.
- Initial check had implicit equality transport mismatch in lag lemma; explicitly rewrote index equality, added input-invariance and independent preserved judgments. Final rerun below. No CI or runtime changes.

```text
"4.30.0-rc2"
'Madhyamaka.Ch26V09.absent_if_necessary_lag' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch26V09.necessary_lag_comp' does not depend on any axioms
'Madhyamaka.Ch26V09.absent_after_two_lags' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch26V09.absent_conj_left' does not depend on any axioms
'Madhyamaka.Ch26V09.absent_disj_both' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch26V09.absent_disj_implies_each' does not depend on any axioms
'Madhyamaka.Ch26V09.alternative_root_survives' does not depend on any axioms
'Madhyamaka.Ch26V09.sufficient_not_necessary' does not depend on any axioms
'Madhyamaka.Ch26V09.cut_blocks' does not depend on any axioms
'Madhyamaka.Ch26V09.cut_nonproduction' does not depend on any axioms
'Madhyamaka.Ch26V09.complete_cut_for_nonderived' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch26V09.cut_iff_nonderived' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch26V09.retain_independent_root' does not depend on any axioms
'Madhyamaka.Ch26V09.rootless_derivation_impossible' does not depend on any axioms
'Madhyamaka.Ch26V09.local_cut_closed' does not depend on any axioms
'Madhyamaka.Ch26V09.bad_cut' does not depend on any axioms
'Madhyamaka.Ch26V09.kept_retained' does not depend on any axioms
'Madhyamaka.Ch26V09.shared_retained' does not depend on any axioms
'Madhyamaka.Ch26V09.no_input_existing_true' does not depend on any axioms
'Madhyamaka.Ch26V09.no_input_no_new_true' does not depend on any axioms
'Madhyamaka.Ch26V09.run_add' does not depend on any axioms
'Madhyamaka.Ch26V09.run_fixed' does not depend on any axioms
'Madhyamaka.Ch26V09.latch_survives_no_input' does not depend on any axioms
'Madhyamaka.Ch26V09.clean_stably' does not depend on any axioms
'Madhyamaka.Ch26V09.clean_persists_after' does not depend on any axioms
'Madhyamaka.Ch26V09.rank_bound_while_unclean' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch26V09.ranked_eventually_clean' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch26V09.ranked_permanently_clean' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch26V09.down_stable' does not depend on any axioms
'Madhyamaka.Ch26V09.down_decreases' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch26V09.down_clean' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch26V09.transient_clean' does not depend on any axioms
'Madhyamaka.Ch26V09.no_stability_of_toggle' does not depend on any axioms
'Madhyamaka.Ch26V09.gate_masks' does not depend on any axioms
'Madhyamaka.Ch26V09.gate_reopening_distinguishes' does not depend on any axioms
'Madhyamaka.Ch26V09.sufficiently_long_silence' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch26V09.arbitrary_prefix_not_eventual_absence' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch26V09.report_withheld_no_revision' does not depend on any axioms
'Madhyamaka.Ch26V09.independent_correction_can_change' does not depend on any axioms
'Madhyamaka.Ch26V09.correct_label_no_rule_change' does not depend on any axioms
'Madhyamaka.Ch26V09.input_invariant' does not depend on any axioms
'Madhyamaka.Ch26V09.clean_and_protected' does not depend on any axioms
'Madhyamaka.Ch26V09.invariant_region_not_reached' does not depend on any axioms
'Madhyamaka.Ch26V09.training_update_can_fail_with_wrong_data' does not depend on any axioms
EXIT=0
19903e09fa5a6293f17f91f6d5fbc7ea9a66fb55
479488d812e5f5c1626e37ea7f234af094a8483b45c8e14a4b29a21f265b991f  Ch26V09.lean
```

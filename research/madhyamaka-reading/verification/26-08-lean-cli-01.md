# 26.8 Lean CLI verification 01

- 2027-01-01 11:00 JST scheduled reading #412.
- Source: [Ch26V08.lean](https://github.com/itakura-hidetoshi/KuuOS/blob/499e70793b2a5919b26e9a511aa325e0c1d0a917/research/madhyamaka-reading/lean/Ch26V08.lean)
- Source commit: `499e70793b2a5919b26e9a511aa325e0c1d0a917`; Git blob: `8d6a91efca1a2ff8f38e9c1e9c82c5d81e6ad0c2`; SHA-256: `b637dfc17060116f01077cdd0319f8500eb68f002cfb5ba81bf42293544d4a7f`.
- Lean 4.30.0-rc2 (3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc); official archive SHA-256 verified.
- Actual `lean -DwarningAsError=true Ch26V08.lean`, exit 0, 51 theorems. Axioms {"none":49,"propext+Quot.sound":1,"propext":1}. No sorry/admit/native_decide/new axioms. Exact committed source readback matches checked text.
- Initial check failed on folded Grounded in contradiction and implicit function inference in iterate_fixed; exposed equality and specified the function. Final rerun below. No CI, production changes or main write.

```text
"4.30.0-rc2"
'Madhyamaka.Ch26V08.missing_not_grounded' does not depend on any axioms
'Madhyamaka.Ch26V08.correct_guess_without_evidence' does not depend on any axioms
'Madhyamaka.Ch26V08.evidence_without_correct_belief' does not depend on any axioms
'Madhyamaka.Ch26V08.false_report_not_grounded' does not depend on any axioms
'Madhyamaka.Ch26V08.revise_on_grounded' does not depend on any axioms
'Madhyamaka.Ch26V08.missing_retains' does not depend on any axioms
'Madhyamaka.Ch26V08.fixed_ignores_evidence' does not depend on any axioms
'Madhyamaka.Ch26V08.fixed_wrong_with_evidence' does not depend on any axioms
'Madhyamaka.Ch26V08.updating_false_report_can_fail' does not depend on any axioms
'Madhyamaka.Ch26V08.correct_fixed_and_revisable_same_outcome' does not depend on any axioms
'Madhyamaka.Ch26V08.fixed_and_revisable_disagree_on_counterevidence' does not depend on any axioms
'Madhyamaka.Ch26V08.factor_fiber' does not depend on any axioms
'Madhyamaka.Ch26V08.collision_blocks' does not depend on any axioms
'Madhyamaka.Ch26V08.current_same_rule_not_identified' does not depend on any axioms
'Madhyamaka.Ch26V08.response_no_decoder' does not depend on any axioms
'Madhyamaka.Ch26V08.excluded_window' does not depend on any axioms
'Madhyamaka.Ch26V08.wrong_belief_has_negative_report' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch26V08.confirm_when_right' does not depend on any axioms
'Madhyamaka.Ch26V08.confirm_when_wrong' depends on axioms: [propext]
'Madhyamaka.Ch26V08.confirmation_step_stagnates' does not depend on any axioms
'Madhyamaka.Ch26V08.iterate_fixed' does not depend on any axioms
'Madhyamaka.Ch26V08.confirmation_stagnates_forever' does not depend on any axioms
'Madhyamaka.Ch26V08.wrong_forever_in_model' does not depend on any axioms
'Madhyamaka.Ch26V08.independent_observation_escapes' does not depend on any axioms
'Madhyamaka.Ch26V08.no_data_not_counterevidence' does not depend on any axioms
'Madhyamaka.Ch26V08.correct_model_not_enough_to_change_rule' does not depend on any axioms
'Madhyamaka.Ch26V08.release_lock_not_enough_if_model_wrong' does not depend on any axioms
'Madhyamaka.Ch26V08.joint_change_stops_bad_formation' does not depend on any axioms
'Madhyamaka.Ch26V08.formation_false_iff' does not depend on any axioms
'Madhyamaka.Ch26V08.no_bad_formation_still_action' does not depend on any axioms
'Madhyamaka.Ch26V08.no_action_not_no_bad_formation' does not depend on any axioms
'Madhyamaka.Ch26V08.no_authority_no_ordinary_execution' does not depend on any axioms
'Madhyamaka.Ch26V08.authorized_not_necessarily_executed' does not depend on any axioms
'Madhyamaka.Ch26V08.no_uniform_policy_in_collision' does not depend on any axioms
'Madhyamaka.Ch26V08.uniform_policy_from_common_fiber' does not depend on any axioms
'Madhyamaka.Ch26V08.refinement_preserves_old_judgments' does not depend on any axioms
'Madhyamaka.Ch26V08.local_repair_preserves_other' does not depend on any axioms
'Madhyamaka.Ch26V08.local_repair_corrects_counterexample' does not depend on any axioms
'Madhyamaka.Ch26V08.local_repair_does_not_guarantee_global' does not depend on any axioms
'Madhyamaka.Ch26V08.repair_archive' does not depend on any axioms
'Madhyamaka.Ch26V08.repair_grounded' does not depend on any axioms
'Madhyamaka.Ch26V08.repair_can_change_not_erase' does not depend on any axioms
'Madhyamaka.Ch26V08.complete_knowledge' does not depend on any axioms
'Madhyamaka.Ch26V08.defective_policy_despite_knowledge' does not depend on any axioms
'Madhyamaka.Ch26V08.adaptive_policy_correct' does not depend on any axioms
'Madhyamaka.Ch26V08.fixed_policy_correct_only_false' does not depend on any axioms
'Madhyamaka.Ch26V08.separation_retained' does not depend on any axioms
'Madhyamaka.Ch26V08.no_separation_on_retained_window' does not depend on any axioms
'Madhyamaka.Ch26V08.only_safe_query_not_separating' does not depend on any axioms
'Madhyamaka.Ch26V08.extra_query_separates' does not depend on any axioms
'Madhyamaka.Ch26V08.truthful_output_without_retained_witness' does not depend on any axioms
EXIT=0
8d6a91efca1a2ff8f38e9c1e9c82c5d81e6ad0c2
b637dfc17060116f01077cdd0319f8500eb68f002cfb5ba81bf42293544d4a7f  Ch26V08.lean
```

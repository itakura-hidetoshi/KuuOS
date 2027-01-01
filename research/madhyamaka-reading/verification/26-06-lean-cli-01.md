# 26.6 Lean CLI verification 01

- 2027-01-01 09:00 JST scheduled reading #410.
- Source: [Ch26V06.lean](https://github.com/itakura-hidetoshi/KuuOS/blob/51eb0f8064909f6915ce18816b9b9961840e2a4d/research/madhyamaka-reading/lean/Ch26V06.lean)
- Source commit: `51eb0f8064909f6915ce18816b9b9961840e2a4d`; Git blob: `2c4d84a6bebc5dc546aa10b60c45ab175304e994`; SHA-256: `ec715ed11d4343b9e98e42aed44ae6a9f3cf1b33cf5b1128e1b477c26b12d881`.
- Lean 4.30.0-rc2 (3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc); official archive SHA-256 verified.
- Actual `lean -DwarningAsError=true Ch26V06.lean`, exit 0, 42 theorems. Axiom counts: {"none":34,"propext":6,"propext+Quot.sound":2}. No sorry/admit/native_decide/new axioms. Source retrieved at exact commit, byte-equivalent to checked text.
- Initial factor composition rewrite failed on an unreduced lambda; explicitly changed the goal and reran; final output below. Added protected agreement and rule revision then reran all. No CI or production integration.

```text
"4.30.0-rc2"
'Madhyamaka.Ch26V06.same_mediator_same_result' does not depend on any axioms
'Madhyamaka.Ch26V06.result_diff_mediator_diff' does not depend on any axioms
'Madhyamaka.Ch26V06.mediator_recovery_if_injective' does not depend on any axioms
'Madhyamaka.Ch26V06.mediator_recovery_fails' does not depend on any axioms
'Madhyamaka.Ch26V06.factor_fiber' does not depend on any axioms
'Madhyamaka.Ch26V06.collision_blocks' does not depend on any axioms
'Madhyamaka.Ch26V06.factor_on_section' does not depend on any axioms
'Madhyamaka.Ch26V06.factor_comp' does not depend on any axioms
'Madhyamaka.Ch26V06.natural_equivalent' does not depend on any axioms
'Madhyamaka.Ch26V06.all_natural_equivalent' does not depend on any axioms
'Madhyamaka.Ch26V06.intervention_diff' does not depend on any axioms
'Madhyamaka.Ch26V06.intervene_other_diff' does not depend on any axioms
'Madhyamaka.Ch26V06.no_model_from_natural' does not depend on any axioms
'Madhyamaka.Ch26V06.joint_needs_left' does not depend on any axioms
'Madhyamaka.Ch26V06.joint_needs_right' does not depend on any axioms
'Madhyamaka.Ch26V06.alternate_survives_left' does not depend on any axioms
'Madhyamaka.Ch26V06.alternate_survives_right' does not depend on any axioms
'Madhyamaka.Ch26V06.joint_same_natural' does not depend on any axioms
'Madhyamaka.Ch26V06.joint_different_intervention' does not depend on any axioms
'Madhyamaka.Ch26V06.new_present' depends on axioms: [propext]
'Madhyamaka.Ch26V06.presence_without_birth' does not depend on any axioms
'Madhyamaka.Ch26V06.two_routes_same_presence' does not depend on any axioms
'Madhyamaka.Ch26V06.two_routes_different_birth' does not depend on any axioms
'Madhyamaka.Ch26V06.no_birth_from_presence' does not depend on any axioms
'Madhyamaka.Ch26V06.run_append' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch26V06.run_same_state' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch26V06.run_stationary' depends on axioms: [propext]
'Madhyamaka.Ch26V06.no_new_input_retains' depends on axioms: [propext]
'Madhyamaka.Ch26V06.retained_true' depends on axioms: [propext]
'Madhyamaka.Ch26V06.reset_after_step' depends on axioms: [propext]
'Madhyamaka.Ch26V06.retention_vs_reset' does not depend on any axioms
'Madhyamaka.Ch26V06.early_late_same_endpoint' does not depend on any axioms
'Madhyamaka.Ch26V06.early_late_different_intermediate' does not depend on any axioms
'Madhyamaka.Ch26V06.no_intermediate_from_endpoint' does not depend on any axioms
'Madhyamaka.Ch26V06.withdrawing_prior_not_enough' does not depend on any axioms
'Madhyamaka.Ch26V06.withdrawing_all_sufficient' does not depend on any axioms
'Madhyamaka.Ch26V06.revision_changes_later_response' does not depend on any axioms
'Madhyamaka.Ch26V06.current_agreement_not_future_rule' does not depend on any axioms
'Madhyamaka.Ch26V06.protected_refl' does not depend on any axioms
'Madhyamaka.Ch26V06.protected_chain' does not depend on any axioms
'Madhyamaka.Ch26V06.protected_local_not_global' depends on axioms: [propext]
'Madhyamaka.Ch26V06.protected_composition' does not depend on any axioms
EXIT=0
2c4d84a6bebc5dc546aa10b60c45ab175304e994
ec715ed11d4343b9e98e42aed44ae6a9f3cf1b33cf5b1128e1b477c26b12d881  Ch26V06.lean
```

# 24.7 Lean CLI verification 01
- 2026-12-29 JST. Lean v4.30.0-rc2, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc, release archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 verified by sha256sum.
- Source commit cbbfe46720e6cbbf270de9fcf143edeeb4c64142, blob 28c6a16329f4a98126c929cc9a32c6edde8d6f21, SHA256 dc17e70a113fb9ef02b0c6b81a1e21f7e958687c7b76cd7e01aa6ae2aaaede8c.
- Invocation: lean Ch24V07.lean; exit 0. 50 #print axioms results, no warnings, no sorry/admit/native_decide/new axiom in adopted source. First 44 checked successfully, expanded draft failed because Hidden binder type unspecified (exit 1, rejected draft sorryAx); corrected typed binder; rerun exit 0, no sorryAx. Not CI or independent runner; critique reviewed draft only.
- 40 no axioms, 8 propext, 2 propext and Quot.sound. Standalone finite model, no strict空 dependency or main integration.

```text
"4.30.0-rc2"
'Madhyamaka.Ch24V07.absent_no_variation' depends on axioms: [propext]
'Madhyamaka.Ch24V07.varies_not_absent' depends on axioms: [propext]
'Madhyamaka.Ch24V07.varies_present' depends on axioms: [propext]
'Madhyamaka.Ch24V07.absence_present_complement' does not depend on any axioms
'Madhyamaka.Ch24V07.absent_all_obs' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V07.variation_two_obs' depends on axioms: [propext]
'Madhyamaka.Ch24V07.variation_has_witness' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V07.counter_converse' does not depend on any axioms
'Madhyamaka.Ch24V07.counter_absence' does not depend on any axioms
'Madhyamaka.Ch24V07.opposite_direction' does not depend on any axioms
'Madhyamaka.Ch24V07.equal_variation_not_equal_observation' does not depend on any axioms
'Madhyamaka.Ch24V07.meaning_absent_rule' depends on axioms: [propext]
'Madhyamaka.Ch24V07.meaning_variation_rule' depends on axioms: [propext]
'Madhyamaka.Ch24V07.meaning_update_world' does not depend on any axioms
'Madhyamaka.Ch24V07.meaning_update_context' does not depend on any axioms
'Madhyamaka.Ch24V07.meaning_update_aim' does not depend on any axioms
'Madhyamaka.Ch24V07.meaning_update_obs' does not depend on any axioms
'Madhyamaka.Ch24V07.aim_update_meaning' does not depend on any axioms
'Madhyamaka.Ch24V07.aim_update_obs' does not depend on any axioms
'Madhyamaka.Ch24V07.aim_update_claim' does not depend on any axioms
'Madhyamaka.Ch24V07.meaning_correction_changes_claim' does not depend on any axioms
'Madhyamaka.Ch24V07.meaning_correction_preserves_obs' does not depend on any axioms
'Madhyamaka.Ch24V07.aim_distinct_same_claim' does not depend on any axioms
'Madhyamaka.Ch24V07.same_token_different_meaning' does not depend on any axioms
'Madhyamaka.Ch24V07.same_obs_different_meaning' does not depend on any axioms
'Madhyamaka.Ch24V07.same_obs_different_aim' does not depend on any axioms
'Madhyamaka.Ch24V07.no_meaning_decoder_token' does not depend on any axioms
'Madhyamaka.Ch24V07.no_meaning_decoder_obs' does not depend on any axioms
'Madhyamaka.Ch24V07.no_aim_decoder_obs' does not depend on any axioms
'Madhyamaka.Ch24V07.no_claim_decoder_obs' does not depend on any axioms
'Madhyamaka.Ch24V07.same_aim_not_truth' does not depend on any axioms
'Madhyamaka.Ch24V07.no_claim_decoder_aim' does not depend on any axioms
'Madhyamaka.Ch24V07.same_meaning_not_same_aim' does not depend on any axioms
'Madhyamaka.Ch24V07.same_aim_not_same_meaning' does not depend on any axioms
'Madhyamaka.Ch24V07.absence_objection_scoped' depends on axioms: [propext]
'Madhyamaka.Ch24V07.variation_reading_not_absence' depends on axioms: [propext]
'Madhyamaka.Ch24V07.no_universal_objection' does not depend on any axioms
'Madhyamaka.Ch24V07.one_obs_same_diff_variation' does not depend on any axioms
'Madhyamaka.Ch24V07.no_variation_decoder_single_obs' does not depend on any axioms
'Madhyamaka.Ch24V07.two_obs_reconstruct' does not depend on any axioms
'Madhyamaka.Ch24V07.full_obs_not_decode_meaning' does not depend on any axioms
'Madhyamaka.Ch24V07.full_obs_not_decode_aim' does not depend on any axioms
'Madhyamaka.Ch24V07.missing_obs_ambiguous' does not depend on any axioms
'Madhyamaka.Ch24V07.correction_not_permission' does not depend on any axioms
'Madhyamaka.Ch24V07.latent_marker_ambiguity' does not depend on any axioms
'Madhyamaka.Ch24V07.varying_with_constant_marker' does not depend on any axioms
'Madhyamaka.Ch24V07.no_hidden_decoder_response' does not depend on any axioms
'Madhyamaka.Ch24V07.order_changes_rise' does not depend on any axioms
'Madhyamaka.Ch24V07.variation_not_rise' does not depend on any axioms
'Madhyamaka.Ch24V07.no_rise_decoder_without_order' does not depend on any axioms
EXIT=0
28c6a16329f4a98126c929cc9a32c6edde8d6f21
dc17e70a113fb9ef02b0c6b81a1e21f7e958687c7b76cd7e01aa6ae2aaaede8c  Ch24V07.lean

```

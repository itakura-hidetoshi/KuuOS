# 24.9 Lean CLI verification 01
- 2026-12-29 JST. Lean v4.30.0-rc2, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc; verified release archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86.
- Source commit 9ce65dcbc825a8811a7b747984ad3a796ba4e282, blob 20e475b206699e91c317a2216fc094cc03210efe, SHA256 86b2d2e942d670c41af75766b44bf60d55bffc94d43e87c2a2316d16b9473edd.
- Invocation: lean Ch24V09.lean; exit 0. Initial 38 and final 41 successful, no warnings, no sorry/admit/native_decide/new axiom. 28 no axioms, 13 propext. Actual local CLI, not independent runner/CI. Standalone finite model, not main integration.
```text
"4.30.0-rc2"
'Madhyamaka.Ch24V09.contra_forward' does not depend on any axioms
'Madhyamaka.Ch24V09.negative_to_double' does not depend on any axioms
'Madhyamaka.Ch24V09.negative_to_decidable' does not depend on any axioms
'Madhyamaka.Ch24V09.double_to_negative' does not depend on any axioms
'Madhyamaka.Ch24V09.sufficient_not_implied' does not depend on any axioms
'Madhyamaka.Ch24V09.full_implies_distinguish' does not depend on any axioms
'Madhyamaka.Ch24V09.no_distinguish_no_full' does not depend on any axioms
'Madhyamaka.Ch24V09.distinguish_rows' does not depend on any axioms
'Madhyamaka.Ch24V09.full_rows' does not depend on any axioms
'Madhyamaka.Ch24V09.training_iff' depends on axioms: [propext]
'Madhyamaka.Ch24V09.whole_iff' depends on axioms: [propext]
'Madhyamaka.Ch24V09.correct_full' does not depend on any axioms
'Madhyamaka.Ch24V09.full_unique' depends on axioms: [propext]
'Madhyamaka.Ch24V09.target_only_distinguishes' depends on axioms: [propext]
'Madhyamaka.Ch24V09.other_failure_distinguishes' depends on axioms: [propext]
'Madhyamaka.Ch24V09.both_failure_distinguishes' depends on axioms: [propext]
'Madhyamaka.Ch24V09.target_only_not_full' does not depend on any axioms
'Madhyamaka.Ch24V09.other_failure_not_full' does not depend on any axioms
'Madhyamaka.Ch24V09.both_failure_not_full' does not depend on any axioms
'Madhyamaka.Ch24V09.discriminate_not_sufficient' depends on axioms: [propext]
'Madhyamaka.Ch24V09.always_no_fails_distinction' does not depend on any axioms
'Madhyamaka.Ch24V09.equal_training_unequal_whole' does not depend on any axioms
'Madhyamaka.Ch24V09.no_whole_decoder_training' does not depend on any axioms
'Madhyamaka.Ch24V09.training_identical_heldout_difference' does not depend on any axioms
'Madhyamaka.Ch24V09.extensions_same_known' depends on axioms: [propext]
'Madhyamaka.Ch24V09.full_known_correct' does not depend on any axioms
'Madhyamaka.Ch24V09.extension_unknown_difference' does not depend on any axioms
'Madhyamaka.Ch24V09.full_not_generalization' does not depend on any axioms
'Madhyamaka.Ch24V09.gate_generalizes_on_model' does not depend on any axioms
'Madhyamaka.Ch24V09.report_full_when_seen' depends on axioms: [propext]
'Madhyamaka.Ch24V09.no_report_when_missing' depends on axioms: [propext]
'Madhyamaka.Ch24V09.certification_sound_in_model' depends on axioms: [propext]
'Madhyamaka.Ch24V09.permission_requires_authority' depends on axioms: [propext]
'Madhyamaka.Ch24V09.missing_not_failure' does not depend on any axioms
'Madhyamaka.Ch24V09.missing_does_not_decode_full' does not depend on any axioms
'Madhyamaka.Ch24V09.no_whole_decoder_missing' does not depend on any axioms
'Madhyamaka.Ch24V09.report_not_permission' does not depend on any axioms
'Madhyamaka.Ch24V09.withdrawal_preserves_policy' does not depend on any axioms
'Madhyamaka.Ch24V09.distinguish_classification' depends on axioms: [propext]
'Madhyamaka.Ch24V09.known_table_independent' does not depend on any axioms
'Madhyamaka.Ch24V09.no_extension_decoder' does not depend on any axioms
EXIT=0
20e475b206699e91c317a2216fc094cc03210efe
86b2d2e942d670c41af75766b44bf60d55bffc94d43e87c2a2316d16b9473edd  Ch24V09.lean

```

# 24.8 Lean CLI verification 01
- 2026-12-29 JST. Lean v4.30.0-rc2, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc; verified release archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86.
- Source commit e09c7a4d5afbe2288298fbdab79946781e357bdb, blob 2dacc70fcae9a03b340986563d59ea584d067e27, SHA256 7367055fd2052c81033109c3ae8600c64097461c8bca9e9431b52dbf4d390659.
- Invocation: lean Ch24V08.lean; exit 0; initial 40 theorems and final 48 after alternate critique both successful. No warnings, no sorry/admit/native_decide/new axiom. 39 no axioms, 9 propext; actual local CLI, not independent runner or CI. Standalone finite model, not main integration.
```text
"4.30.0-rc2"
'Madhyamaka.Ch24V08.decode_code' does not depend on any axioms
'Madhyamaka.Ch24V08.code_decode' does not depend on any axioms
'Madhyamaka.Ch24V08.raw_decode' does not depend on any axioms
'Madhyamaka.Ch24V08.recode_id' does not depend on any axioms
'Madhyamaka.Ch24V08.recode_comp' does not depend on any axioms
'Madhyamaka.Ch24V08.recode_inverse' does not depend on any axioms
'Madhyamaka.Ch24V08.recode_raw' does not depend on any axioms
'Madhyamaka.Ch24V08.compatible_transport' does not depend on any axioms
'Madhyamaka.Ch24V08.transport_iff_values' does not depend on any axioms
'Madhyamaka.Ch24V08.same_target_transport_iff' depends on axioms: [propext]
'Madhyamaka.Ch24V08.stable_world_same_target' does not depend on any axioms
'Madhyamaka.Ch24V08.raw_change_same_scope' does not depend on any axioms
'Madhyamaka.Ch24V08.same_raw_different_value' does not depend on any axioms
'Madhyamaka.Ch24V08.same_raw_not_same_target' does not depend on any axioms
'Madhyamaka.Ch24V08.cross_target_accidental_transport' does not depend on any axioms
'Madhyamaka.Ch24V08.cross_target_failed_transport' does not depend on any axioms
'Madhyamaka.Ch24V08.same_target_changed_world' does not depend on any axioms
'Madhyamaka.Ch24V08.same_target_same_value_not_same_world' does not depend on any axioms
'Madhyamaka.Ch24V08.accidental_not_compatible' does not depend on any axioms
'Madhyamaka.Ch24V08.no_value_decoder_without_frame' does not depend on any axioms
'Madhyamaka.Ch24V08.no_target_decoder_raw' does not depend on any axioms
'Madhyamaka.Ch24V08.delta_recode_invariant' depends on axioms: [propext]
'Madhyamaka.Ch24V08.delta_from_two_decoded' does not depend on any axioms
'Madhyamaka.Ch24V08.same_now_diff_relation' does not depend on any axioms
'Madhyamaka.Ch24V08.no_delta_decoder_now' does not depend on any axioms
'Madhyamaka.Ch24V08.same_delta_diff_current' does not depend on any axioms
'Madhyamaka.Ch24V08.support_requires_both' depends on axioms: [propext]
'Madhyamaka.Ch24V08.delivery_requires_support' depends on axioms: [propext]
'Madhyamaka.Ch24V08.confirmation_requires_delivery' depends on axioms: [propext]
'Madhyamaka.Ch24V08.permission_requires_confirmation' depends on axioms: [propext]
'Madhyamaka.Ch24V08.code_not_sufficient' does not depend on any axioms
'Madhyamaka.Ch24V08.relation_not_sufficient' does not depend on any axioms
'Madhyamaka.Ch24V08.support_not_delivery' does not depend on any axioms
'Madhyamaka.Ch24V08.delivery_not_understanding' does not depend on any axioms
'Madhyamaka.Ch24V08.understanding_not_authority' does not depend on any axioms
'Madhyamaka.Ch24V08.all_checks_permitted' does not depend on any axioms
'Madhyamaka.Ch24V08.same_delivery_diff_understanding' does not depend on any axioms
'Madhyamaka.Ch24V08.same_confirmation_diff_authority' does not depend on any axioms
'Madhyamaka.Ch24V08.no_confirmation_decoder_delivered' does not depend on any axioms
'Madhyamaka.Ch24V08.no_permission_decoder_confirmed' does not depend on any axioms
'Madhyamaka.Ch24V08.compatible_comp' does not depend on any axioms
'Madhyamaka.Ch24V08.compatible_recode_path' does not depend on any axioms
'Madhyamaka.Ch24V08.report_requires_receipts' depends on axioms: [propext]
'Madhyamaka.Ch24V08.report_complete' depends on axioms: [propext]
'Madhyamaka.Ch24V08.report_missing_alt' depends on axioms: [propext]
'Madhyamaka.Ch24V08.withdrawal_changes_report_not_history' does not depend on any axioms
'Madhyamaka.Ch24V08.missing_relation_ambiguity' does not depend on any axioms
'Madhyamaka.Ch24V08.no_relation_decoder_from_report' does not depend on any axioms
EXIT=0
2dacc70fcae9a03b340986563d59ea584d067e27
7367055fd2052c81033109c3ae8600c64097461c8bca9e9431b52dbf4d390659  Ch24V08.lean

```

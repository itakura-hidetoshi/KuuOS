# 27.24 Lean CLI evidence (01)

- Session #437 / 2027-01-02 12:00 JST
- Toolchain: official Lean 4.30.0-rc2 (release archive SHA-256 checked: 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86).
- Invocation: `lean -DwarningAsError=true Ch27V24.lean` after independent critique changes; initial 48-theorem candidate also passed, final source includes eight further lemmas.
- Source: [Ch27V24.lean](https://github.com/itakura-hidetoshi/KuuOS/blob/9412616a7b6278525f5888e3c3365a33f2c0e554/research/madhyamaka-reading/lean/Ch27V24.lean), commit `9412616a7b6278525f5888e3c3365a33f2c0e554`.
- Git blob: `ba5360ca58e3dfab9a41144fd13c530693e1937b`; SHA-256 `41a03547789d757ce5ecde71173424a6ebaa635c51b829846b91d485dda64d2f`.
- Final exit status 0; 56/56 printed axiom records matched theorem names; no sorry, admit, native_decide or new axioms. Counts {"none":42,"propext":11,"Quot.sound":2,"propext+Quot.sound":1}. No mathlib or runtime deployment tested. Readback at source commit matched exact UTF-8 source.
- Separate JavaScript finite test: {"checks":58066,"fail":0,"trajectories":18432,"collisionGroups":268,"historyKeys":286,"stableHidden":64,"ruleEqualExtDiff":8,"retainedSilent":10912}. Five-step dispatch sequences, eight tagged Boolean functions plus absent storage, both initial values; 268 output-signature groups with varying pulse histories (groups partitioned by fixed rule and initial value). This is model testing, not Lean verification of real world traces.

## Final CLI output

```text
"4.30.0-rc2"
'Madhyamaka.Ch27V24.persistent_stay' does not depend on any axioms
'Madhyamaka.Ch27V24.cutoff_prefix' depends on axioms: [propext]
'Madhyamaka.Ch27V24.cutoff_after' depends on axioms: [propext]
'Madhyamaka.Ch27V24.cutoff_not_persistent' depends on axioms: [propext]
'Madhyamaka.Ch27V24.finite_prefix_not_persistence' depends on axioms: [propext]
'Madhyamaka.Ch27V24.all_prefix_eq' depends on axioms: [Quot.sound]
'Madhyamaka.Ch27V24.persistence_iff_steps' does not depend on any axioms
'Madhyamaka.Ch27V24.ext_refl' does not depend on any axioms
'Madhyamaka.Ch27V24.ext_symm' does not depend on any axioms
'Madhyamaka.Ch27V24.ext_trans' does not depend on any axioms
'Madhyamaka.Ch27V24.same_rule_same_environment' does not depend on any axioms
'Madhyamaka.Ch27V24.persistence_of_rule_allows_change' does not depend on any axioms
'Madhyamaka.Ch27V24.changed_rules_same_reading' does not depend on any axioms
'Madhyamaka.Ch27V24.changed_rules_separated_at_other_reading' does not depend on any axioms
'Madhyamaka.Ch27V24.ext_eq_not_identity' does not depend on any axioms
'Madhyamaka.Ch27V24.equality_implies_ext_eq' does not depend on any axioms
'Madhyamaka.Ch27V24.complete_behavior_observation' does not depend on any axioms
'Madhyamaka.Ch27V24.key_and_ext_eq_imply_identity' depends on axioms: [Quot.sound]
'Madhyamaka.Ch27V24.distinct_time_distinct_event' does not depend on any axioms
'Madhyamaka.Ch27V24.constant_output_distinct_events' does not depend on any axioms
'Madhyamaka.Ch27V24.finite_values_infinite_events' does not depend on any axioms
'Madhyamaka.Ch27V24.output_no_event_decoder' does not depend on any axioms
'Madhyamaka.Ch27V24.storage_does_not_force_pulse' depends on axioms: [propext]
'Madhyamaka.Ch27V24.same_storage_same_value_different_execution' depends on axioms: [propext]
'Madhyamaka.Ch27V24.value_change_not_pulse' depends on axioms: [propext]
'Madhyamaka.Ch27V24.no_pulse_decoder' does not depend on any axioms
'Madhyamaka.Ch27V24.suppressed_not_generated' does not depend on any axioms
'Madhyamaka.Ch27V24.retained_capability_can_run' does not depend on any axioms
'Madhyamaka.Ch27V24.retained_capability_can_be_silent' does not depend on any axioms
'Madhyamaka.Ch27V24.erased_capability_cannot_run' does not depend on any axioms
'Madhyamaka.Ch27V24.silence_cannot_distinguish_retention' depends on axioms: [propext]
'Madhyamaka.Ch27V24.external_independent' does not depend on any axioms
'Madhyamaka.Ch27V24.silent_independent' does not depend on any axioms
'Madhyamaka.Ch27V24.independent_but_generated' does not depend on any axioms
'Madhyamaka.Ch27V24.independent_and_no_generation' does not depend on any axioms
'Madhyamaka.Ch27V24.disabled_independent' does not depend on any axioms
'Madhyamaka.Ch27V24.enabled_not_independent' does not depend on any axioms
'Madhyamaka.Ch27V24.observed_silence_does_not_identify_independence' does not depend on any axioms
'Madhyamaka.Ch27V24.presence_not_dependency' depends on axioms: [propext]
'Madhyamaka.Ch27V24.absence_not_nonproduction' does not depend on any axioms
'Madhyamaka.Ch27V24.missing_ne_observed_silence' does not depend on any axioms
'Madhyamaka.Ch27V24.observed_silence_ne_false_output' does not depend on any axioms
'Madhyamaka.Ch27V24.fixed_output_does_not_fix_frame' does not depend on any axioms
'Madhyamaka.Ch27V24.one_silent_sample_not_independence' does not depend on any axioms
'Madhyamaka.Ch27V24.dispatch_preserves_storage' does not depend on any axioms
'Madhyamaka.Ch27V24.same_output_distinct_dispatch' depends on axioms: [propext]
'Madhyamaka.Ch27V24.refresh_without_generation' depends on axioms: [propext]
'Madhyamaka.Ch27V24.after_cutoff_retention_not_eternal' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V24.output_change_implies_context_change' does not depend on any axioms
'Madhyamaka.Ch27V24.injective_output_change_iff' does not depend on any axioms
'Madhyamaka.Ch27V24.context_change_hidden_by_constant' does not depend on any axioms
'Madhyamaka.Ch27V24.deterministic_fixed_point' does not depend on any axioms
'Madhyamaka.Ch27V24.histories_equal_readings' does not depend on any axioms
'Madhyamaka.Ch27V24.histories_different_pulses' does not depend on any axioms
'Madhyamaka.Ch27V24.no_trace_decoder' does not depend on any axioms
'Madhyamaka.Ch27V24.no_hash_trace_decoder' does not depend on any axioms
EXIT=0
ba5360ca58e3dfab9a41144fd13c530693e1937b
41a03547789d757ce5ecde71173424a6ebaa635c51b829846b91d485dda64d2f  Ch27V24.lean
```

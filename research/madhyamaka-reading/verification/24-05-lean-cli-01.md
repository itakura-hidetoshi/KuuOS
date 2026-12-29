# MMK 24.5 Lean CLI evidence
2026-12-29 16:00 JST. Lean v4.30.0-rc2 commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc. Official archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 verified OK.
Source commit 53ca13ab5c41f554fcd4046dc679579cb91db11f, blob 7c7b635f6b429c91c538dfbf51fdeb5d3c673f47, SHA256 58263318c1a958fdc4b387bfad68f4efe3fa5e3f75ea640f30cf5ab4e0762d06.
Initial 42 theorems exit0 warnings0. After critique, 7 further theorems (negation scope, double negation/classical inverse, exact seed criterion, acceptance). Final 49 theorems exit0 warnings0, 36 no axioms, 11 propext, 1 propext and Quot.sound, 1 propext/Classical.choice/Quot.sound. No sorry/admit/native_decide/new axioms. No GitHub CI or independent runner certification; research branch only.
Invocation: `lean Ch24V05.lean`.

```text
"4.30.0-rc2"
'Madhyamaka.Ch24V05.both_absent_no_b' does not depend on any axioms
'Madhyamaka.Ch24V05.stronger_implies_joint' does not depend on any axioms
'Madhyamaka.Ch24V05.stronger_no_d' does not depend on any axioms
'Madhyamaka.Ch24V05.stronger_no_s' does not depend on any axioms
'Madhyamaka.Ch24V05.joint_not_stronger' does not depend on any axioms
'Madhyamaka.Ch24V05.joint_not_single_d' does not depend on any axioms
'Madhyamaka.Ch24V05.bridge_needed' does not depend on any axioms
'Madhyamaka.Ch24V05.both_not_sufficient' does not depend on any axioms
'Madhyamaka.Ch24V05.no_b_not_no_d_s' does not depend on any axioms
'Madhyamaka.Ch24V05.bit_refl' does not depend on any axioms
'Madhyamaka.Ch24V05.bit_trans' does not depend on any axioms
'Madhyamaka.Ch24V05.bit_or' depends on axioms: [propext]
'Madhyamaka.Ch24V05.bit_and' depends on axioms: [propext]
'Madhyamaka.Ch24V05.bit_left' depends on axioms: [propext]
'Madhyamaka.Ch24V05.le_refl' does not depend on any axioms
'Madhyamaka.Ch24V05.le_trans' does not depend on any axioms
'Madhyamaka.Ch24V05.empty_le' does not depend on any axioms
'Madhyamaka.Ch24V05.step_extensive' depends on axioms: [propext]
'Madhyamaka.Ch24V05.step_mono' depends on axioms: [propext]
'Madhyamaka.Ch24V05.seed_mono' depends on axioms: [propext]
'Madhyamaka.Ch24V05.run_empty_no_seed' does not depend on any axioms
'Madhyamaka.Ch24V05.run_full_no_seed' does not depend on any axioms
'Madhyamaka.Ch24V05.fixed_not_derivable' does not depend on any axioms
'Madhyamaka.Ch24V05.step_ascending' depends on axioms: [propext]
'Madhyamaka.Ch24V05.reaches_fixed_bound' does not depend on any axioms
'Madhyamaka.Ch24V05.run_after_two' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V05.run_below_fixed' depends on axioms: [propext]
'Madhyamaka.Ch24V05.least_fixed' depends on axioms: [propext]
'Madhyamaka.Ch24V05.d_only' does not depend on any axioms
'Madhyamaka.Ch24V05.s_only' does not depend on any axioms
'Madhyamaka.Ch24V05.two_seeds_full' does not depend on any axioms
'Madhyamaka.Ch24V05.b_seed_full' does not depend on any axioms
'Madhyamaka.Ch24V05.different_sources_same_outcome' does not depend on any axioms
'Madhyamaka.Ch24V05.no_seed_decoder' does not depend on any axioms
'Madhyamaka.Ch24V05.different_source_histories' does not depend on any axioms
'Madhyamaka.Ch24V05.no_history_decoder' does not depend on any axioms
'Madhyamaka.Ch24V05.withdrawn_seed_no_current' does not depend on any axioms
'Madhyamaka.Ch24V05.old_record_not_current' does not depend on any axioms
'Madhyamaka.Ch24V05.merely_continuing_not_revalidation' does not depend on any axioms
'Madhyamaka.Ch24V05.missing_not_empty' depends on axioms: [propext]
'Madhyamaka.Ch24V05.missing_ambiguity' does not depend on any axioms
'Madhyamaka.Ch24V05.no_missing_decoder' does not depend on any axioms
'Madhyamaka.Ch24V05.no_both_not_both_absent' does not depend on any axioms
'Madhyamaka.Ch24V05.absence_bridge_double_neg' does not depend on any axioms
'Madhyamaka.Ch24V05.absence_bridge_classical' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V05.full_iff_seed' depends on axioms: [propext]
'Madhyamaka.Ch24V05.reject_all_seed' does not depend on any axioms
'Madhyamaka.Ch24V05.unaccepted_candidate_not_derived' does not depend on any axioms
'Madhyamaka.Ch24V05.accepted_context_changes' does not depend on any axioms
EXIT=0
7c7b635f6b429c91c538dfbf51fdeb5d3c673f47
58263318c1a958fdc4b387bfad68f4efe3fa5e3f75ea640f30cf5ab4e0762d06  Ch24V05.lean
```

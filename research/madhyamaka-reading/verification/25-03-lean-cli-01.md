# MMK 25.3 Lean CLI verification
- Scheduled reading #383, 2026-12-31 06:00 JST. Actual Lean v4.30.0-rc2 official archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 checked before extraction; Lean commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc.
- Source commit af53e511340b1f9a3fa3beb9cc637e4e57af969b; blob 5dc37e01611b9f1034b24d17e997c03657098d29; SHA256 eabf5fcbc903f211f48386a16fbf4a9115370c49b4adb2daf9f96cd3701b355a. Exact source readback matched.
- CLI exit0 on 53, 61, then final 62 theorem reports: 42 none, 14 propext, 4 propext and Quot.sound, 2 standard three. No sorryAx/new axioms/sorry/admit/native_decide. Standalone Lean CLI, no full-project build or independent runner/Governance/integration claim.
```
"4.30.0-rc2"
'Madhyamaka.Ch25V03.negative_sound' does not depend on any axioms
'Madhyamaka.Ch25V03.negative_complete' does not depend on any axioms
'Madhyamaka.Ch25V03.complete_negative' does not depend on any axioms
'Madhyamaka.Ch25V03.negative_iff' does not depend on any axioms
'Madhyamaka.Ch25V03.support_truth' does not depend on any axioms
'Madhyamaka.Ch25V03.negative_support' does not depend on any axioms
'Madhyamaka.Ch25V03.support_restrict' does not depend on any axioms
'Madhyamaka.Ch25V03.empty_support' does not depend on any axioms
'Madhyamaka.Ch25V03.zero_negative' does not depend on any axioms
'Madhyamaka.Ch25V03.spike_pos' depends on axioms: [propext]
'Madhyamaka.Ch25V03.spike_not_negative' depends on axioms: [propext]
'Madhyamaka.Ch25V03.blank_sound' does not depend on any axioms
'Madhyamaka.Ch25V03.blank_not_complete' depends on axioms: [propext]
'Madhyamaka.Ch25V03.blank_not_negative' depends on axioms: [propext]
'Madhyamaka.Ch25V03.blank_possible_and_not' depends on axioms: [propext]
'Madhyamaka.Ch25V03.blank_not_supported' depends on axioms: [propext]
'Madhyamaka.Ch25V03.mask_sound' depends on axioms: [propext]
'Madhyamaka.Ch25V03.mask_full_complete' depends on axioms: [propext]
'Madhyamaka.Ch25V03.mask_missing_not_complete' depends on axioms: [propext]
'Madhyamaka.Ch25V03.mask_missing_same' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V03.mask_missing_not_supported' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V03.mask_full_support' depends on axioms: [propext]
'Madhyamaka.Ch25V03.mask_missing_no_classifier' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V03.mask_full_classifier' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V03.mask_support_iff_full' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V03.mask_classifier_iff_full' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V03.rectify_actual' does not depend on any axioms
'Madhyamaka.Ch25V03.rectify_belief' does not depend on any axioms
'Madhyamaka.Ch25V03.rectify_fear' does not depend on any axioms
'Madhyamaka.Ch25V03.rectify_correction' does not depend on any axioms
'Madhyamaka.Ch25V03.correction_no_loss' does not depend on any axioms
'Madhyamaka.Ch25V03.loss_no_correction' does not depend on any axioms
'Madhyamaka.Ch25V03.rectify_no_loss' does not depend on any axioms
'Madhyamaka.Ch25V03.rectify_no_fear_gone' does not depend on any axioms
'Madhyamaka.Ch25V03.actual_reading' depends on axioms: [propext]
'Madhyamaka.Ch25V03.belief_reading' depends on axioms: [propext]
'Madhyamaka.Ch25V03.faithful_drop_loss' does not depend on any axioms
'Madhyamaka.Ch25V03.faithful_drop_refutes_correction' does not depend on any axioms
'Madhyamaka.Ch25V03.mistaken_correction' does not depend on any axioms
'Madhyamaka.Ch25V03.corrected_afraid' does not depend on any axioms
'Madhyamaka.Ch25V03.initial_fear_cleared' does not depend on any axioms
'Madhyamaka.Ch25V03.remaining_fear' does not depend on any axioms
'Madhyamaka.Ch25V03.real_loss' does not depend on any axioms
'Madhyamaka.Ch25V03.corrected_drop' does not depend on any axioms
'Madhyamaka.Ch25V03.loss_drop' does not depend on any axioms
'Madhyamaka.Ch25V03.switched_drop' does not depend on any axioms
'Madhyamaka.Ch25V03.switch_no_correction' does not depend on any axioms
'Madhyamaka.Ch25V03.switch_no_loss' does not depend on any axioms
'Madhyamaka.Ch25V03.same_trace_three' does not depend on any axioms
'Madhyamaka.Ch25V03.trace_no_loss_classifier' does not depend on any axioms
'Madhyamaka.Ch25V03.trace_no_correction_classifier' does not depend on any axioms
'Madhyamaka.Ch25V03.trace_no_fear_classifier' does not depend on any axioms
'Madhyamaka.Ch25V03.lost_but_report_persists' does not depend on any axioms
'Madhyamaka.Ch25V03.revise_same_actual' does not depend on any axioms
'Madhyamaka.Ch25V03.revise_correction_iff' does not depend on any axioms
'Madhyamaka.Ch25V03.wrong_revision_not_correction' does not depend on any axioms
'Madhyamaka.Ch25V03.reified_revision_counterexample' does not depend on any axioms
'Madhyamaka.Ch25V03.correction_not_irreversible' does not depend on any axioms
'Madhyamaka.Ch25V03.certified_truth' does not depend on any axioms
'Madhyamaka.Ch25V03.certified_not_empty' does not depend on any axioms
'Madhyamaka.Ch25V03.nonempty_wrong_candidate' depends on axioms: [propext]
'Madhyamaka.Ch25V03.drop_correction_three_bits' depends on axioms: [propext]
EXIT=0
5dc37e01611b9f1034b24d17e997c03657098d29
eabf5fcbc903f211f48386a16fbf4a9115370c49b4adb2daf9f96cd3701b355a  Ch25V03.lean
```

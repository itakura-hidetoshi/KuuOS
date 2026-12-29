# 24.10 Lean CLI verification 01
- 2026-12-29 JST. Lean v4.30.0-rc2, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc; verified release archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86.
- Source commit 7a0272ae0713547dcf7b740c0c96f4713d6bb157, blob f9d72b6f4f0305133c35400694c996cbb2e7868d, SHA256 d776f4b96ac2c046790c2bd46253ca4e1686bbb7cdb24b07bcbfffe5132a646a.
- Invocation: lean Ch24V10.lean; exit 0; initial 43 and final 48 after adding explicit prior route support successful. No warnings, no sorry/admit/native_decide/new axiom. 23 no axioms, 25 propext. Actual local CLI, not independent runner/CI. Standalone finite model, not main integration.
```text
"4.30.0-rc2"
'Madhyamaka.Ch24V10.negative_chain' does not depend on any axioms
'Madhyamaka.Ch24V10.chain_without_middle_not_enough' does not depend on any axioms
'Madhyamaka.Ch24V10.necessary_not_sufficient' does not depend on any axioms
'Madhyamaka.Ch24V10.negative_chain_two' does not depend on any axioms
'Madhyamaka.Ch24V10.success_requires_available' depends on axioms: [propext]
'Madhyamaka.Ch24V10.success_requires_use' depends on axioms: [propext]
'Madhyamaka.Ch24V10.success_requires_fit' depends on axioms: [propext]
'Madhyamaka.Ch24V10.success_iff' depends on axioms: [propext]
'Madhyamaka.Ch24V10.taught_iff_routes' depends on axioms: [propext]
'Madhyamaka.Ch24V10.taught_requires_medium' depends on axioms: [propext]
'Madhyamaka.Ch24V10.no_medium_no_teaching' depends on axioms: [propext]
'Madhyamaka.Ch24V10.received_requires_teaching' depends on axioms: [propext]
'Madhyamaka.Ch24V10.received_requires_receipt' depends on axioms: [propext]
'Madhyamaka.Ch24V10.attained_via_branch' depends on axioms: [propext]
'Madhyamaka.Ch24V10.attained_requires_receipt_without_other' depends on axioms: [propext]
'Madhyamaka.Ch24V10.attained_requires_study_without_other' depends on axioms: [propext]
'Madhyamaka.Ch24V10.goal_requires_attainment' depends on axioms: [propext]
'Madhyamaka.Ch24V10.goal_requires_practice' depends on axioms: [propext]
'Madhyamaka.Ch24V10.goal_chain_without_other' depends on axioms: [propext]
'Madhyamaka.Ch24V10.no_attainment_no_goal' depends on axioms: [propext]
'Madhyamaka.Ch24V10.no_teach_no_attain_without_other' depends on axioms: [propext]
'Madhyamaka.Ch24V10.no_medium_no_goal_without_other' depends on axioms: [propext]
'Madhyamaka.Ch24V10.available_not_enough' does not depend on any axioms
'Madhyamaka.Ch24V10.taught_not_receipt' does not depend on any axioms
'Madhyamaka.Ch24V10.received_not_attainment' does not depend on any axioms
'Madhyamaka.Ch24V10.attained_not_goal' does not depend on any axioms
'Madhyamaka.Ch24V10.all_steps_goal' does not depend on any axioms
'Madhyamaka.Ch24V10.no_specific_medium_other_works' does not depend on any axioms
'Madhyamaka.Ch24V10.prior_route_counterexample' does not depend on any axioms
'Madhyamaka.Ch24V10.no_current_medium_same_diff_attainment' does not depend on any axioms
'Madhyamaka.Ch24V10.no_attainment_decoder_medium' does not depend on any axioms
'Madhyamaka.Ch24V10.same_taught_diff_attain' does not depend on any axioms
'Madhyamaka.Ch24V10.no_attained_decoder_taught' does not depend on any axioms
'Madhyamaka.Ch24V10.same_attainment_diff_goal' does not depend on any axioms
'Madhyamaka.Ch24V10.no_goal_decoder_attained' does not depend on any axioms
'Madhyamaka.Ch24V10.report_when_seen' depends on axioms: [propext]
'Madhyamaka.Ch24V10.no_report_missing' depends on axioms: [propext]
'Madhyamaka.Ch24V10.positive_report_sound' depends on axioms: [propext]
'Madhyamaka.Ch24V10.missing_not_failure' does not depend on any axioms
'Madhyamaka.Ch24V10.missing_ambiguity' does not depend on any axioms
'Madhyamaka.Ch24V10.no_goal_decoder_report' does not depend on any axioms
'Madhyamaka.Ch24V10.same_report_not_authority' does not depend on any axioms
'Madhyamaka.Ch24V10.withdrawal_keeps_process' does not depend on any axioms
'Madhyamaka.Ch24V10.prior_route_support' depends on axioms: [propext]
'Madhyamaka.Ch24V10.prior_goal_support' depends on axioms: [propext]
'Madhyamaka.Ch24V10.prior_goal_medium' depends on axioms: [propext]
'Madhyamaka.Ch24V10.prior_closed_witness' does not depend on any axioms
'Madhyamaka.Ch24V10.no_either_teaching_no_goal' depends on axioms: [propext]
EXIT=0
f9d72b6f4f0305133c35400694c996cbb2e7868d
d776f4b96ac2c046790c2bd46253ca4e1686bbb7cdb24b07bcbfffe5132a646a  Ch24V10.lean

```

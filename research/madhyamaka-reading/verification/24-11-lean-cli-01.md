# 24.11 実Lean CLI証拠（2026-12-29 JST）
- source commit ee76d8249b0776d87e258e0a67c46d27f7c9bc52
- source blob ef8bf20235066d17d94edd21584078f6bbf091ad
- source SHA-256 0fe22b5423244cfa4f0d7c773b6988e167e2bf16a6308990d288f6a68b4082bb
- Lean 4.30.0-rc2 official release archive SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 verified; Lean commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc.
- Actual invocation: `lean Ch24V11.lean` (official binary, no mathlib); exit 0. Initial 40 theorems exit 0; after critique 51 exit 0 (50 without axioms, 1 propext). No sorry/admit/native_decide; CI not run.
- Output:
```text
"4.30.0-rc2"
'Madhyamaka.Ch24V11.observed_true' does not depend on any axioms
'Madhyamaka.Ch24V11.observed_false' does not depend on any axioms
'Madhyamaka.Ch24V11.missing' does not depend on any axioms
'Madhyamaka.Ch24V11.missing_same_two_worlds' does not depend on any axioms
'Madhyamaka.Ch24V11.missing_not_negative' does not depend on any axioms
'Madhyamaka.Ch24V11.observed_decode' does not depend on any axioms
'Madhyamaka.Ch24V11.conditional_exact' does not depend on any axioms
'Madhyamaka.Ch24V11.conditional_hold_missing' does not depend on any axioms
'Madhyamaka.Ch24V11.nihilist_constant' does not depend on any axioms
'Madhyamaka.Ch24V11.reify_constant' does not depend on any axioms
'Madhyamaka.Ch24V11.unknown_constant' does not depend on any axioms
'Madhyamaka.Ch24V11.conditional_no_mismatch' does not depend on any axioms
'Madhyamaka.Ch24V11.nihilist_error' does not depend on any axioms
'Madhyamaka.Ch24V11.reify_error' does not depend on any axioms
'Madhyamaka.Ch24V11.unknown_no_mismatch' does not depend on any axioms
'Madhyamaka.Ch24V11.unknown_not_complete' does not depend on any axioms
'Madhyamaka.Ch24V11.nihilist_accidental' does not depend on any axioms
'Madhyamaka.Ch24V11.reify_accidental' does not depend on any axioms
'Madhyamaka.Ch24V11.nihilist_fails_other' does not depend on any axioms
'Madhyamaka.Ch24V11.reify_fails_other' does not depend on any axioms
'Madhyamaka.Ch24V11.no_grasp_decoder' does not depend on any axioms
'Madhyamaka.Ch24V11.local_loss_factor' does not depend on any axioms
'Madhyamaka.Ch24V11.no_execution_no_local_loss' does not depend on any axioms
'Madhyamaka.Ch24V11.no_exposure_no_local_loss' does not depend on any axioms
'Madhyamaka.Ch24V11.hold_no_local_loss' does not depend on any axioms
'Madhyamaka.Ch24V11.fully_exposed_loss_matches' does not depend on any axioms
'Madhyamaka.Ch24V11.conditional_local_safe' does not depend on any axioms
'Madhyamaka.Ch24V11.nihilist_local_loss' does not depend on any axioms
'Madhyamaka.Ch24V11.reify_local_loss' does not depend on any axioms
'Madhyamaka.Ch24V11.bad_grasp_without_loss' does not depend on any axioms
'Madhyamaka.Ch24V11.correct_grasp_other_loss' does not depend on any axioms
'Madhyamaka.Ch24V11.loss_without_local_error' does not depend on any axioms
'Madhyamaka.Ch24V11.no_cause_decoder' does not depend on any axioms
'Madhyamaka.Ch24V11.revise_support' does not depend on any axioms
'Madhyamaka.Ch24V11.revise_observation' does not depend on any axioms
'Madhyamaka.Ch24V11.revise_mismatch' does not depend on any axioms
'Madhyamaka.Ch24V11.revise_idempotent' does not depend on any axioms
'Madhyamaka.Ch24V11.correction_can_change_command' does not depend on any axioms
'Madhyamaka.Ch24V11.correction_can_keep_command' does not depend on any axioms
'Madhyamaka.Ch24V11.correction_not_authority' depends on axioms: [propext]
'Madhyamaka.Ch24V11.false_positive_mismatch' does not depend on any axioms
'Madhyamaka.Ch24V11.false_negative_mismatch' does not depend on any axioms
'Madhyamaka.Ch24V11.accurate_sample_safe' does not depend on any axioms
'Madhyamaka.Ch24V11.urgent_hold_loss' does not depend on any axioms
'Madhyamaka.Ch24V11.nonurgent_hold_no_loss' does not depend on any axioms
'Madhyamaka.Ch24V11.correction_not_enough_missing' does not depend on any axioms
'Madhyamaka.Ch24V11.correction_can_avoid_loss' does not depend on any axioms
'Madhyamaka.Ch24V11.erroneous_sample_can_expose' does not depend on any axioms
'Madhyamaka.Ch24V11.same_outcome_different_process' does not depend on any axioms
'Madhyamaka.Ch24V11.revise_keeps_authority' does not depend on any axioms
'Madhyamaka.Ch24V11.correct_without_authority' does not depend on any axioms
EXIT=0
ef8bf20235066d17d94edd21584078f6bbf091ad
0fe22b5423244cfa4f0d7c773b6988e167e2bf16a6308990d288f6a68b4082bb  Ch24V11.lean
```

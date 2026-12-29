# MMK 24.2 Lean CLI evidence
2026-12-29 13:00 JST. Lean v4.30.0-rc2, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc; official archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 verified OK.
Source commit 9ea6bddddc0d812441f5b78a267345bb604fe1db, blob c6a4980d176afebcd6523b9a73090d9e4812d546, SHA256 7c7241a1b54d9ed319a638f0694fbe28bfedd1f601dfc4167d209528a21b5c14.
Initial run exit 1: decide with free variable and reducibility/Decidable inference on attempted/performed, four failed theorems; error recovery displayed sorryAx in rejected candidate. Replaced tactics with explicit simp/unfolding; final run exit 0, warning 0, 44 proofs, 33 no axioms and 11 propext, no sorryAx/admit/native_decide/new axiom. No GitHub CI or independent runner certification; research-only.
Invocation: `lean Ch24V02.lean`.

```text
"4.30.0-rc2"
'Madhyamaka.Ch24V02.no_condition_no_done' does not depend on any axioms
'Madhyamaka.Ch24V02.done_implies_condition' does not depend on any axioms
'Madhyamaka.Ch24V02.no_done_not_no_condition' does not depend on any axioms
'Madhyamaka.Ch24V02.bridge_needed' does not depend on any axioms
'Madhyamaka.Ch24V02.support_not_sufficient' does not depend on any axioms
'Madhyamaka.Ch24V02.know_not_abandon' does not depend on any axioms
'Madhyamaka.Ch24V02.know_not_realize' does not depend on any axioms
'Madhyamaka.Ch24V02.know_not_cultivate' does not depend on any axioms
'Madhyamaka.Ch24V02.cut_primary' does not depend on any axioms
'Madhyamaka.Ch24V02.cut_preserves_other' does not depend on any axioms
'Madhyamaka.Ch24V02.cut_preserves_mask' does not depend on any axioms
'Madhyamaka.Ch24V02.cut_burden' does not depend on any axioms
'Madhyamaka.Ch24V02.cut_sufficient_if_no_other' depends on axioms: [propext]
'Madhyamaka.Ch24V02.cut_not_sufficient' does not depend on any axioms
'Madhyamaka.Ch24V02.cover_burden' depends on axioms: [propext]
'Madhyamaka.Ch24V02.cover_preserves_primary' does not depend on any axioms
'Madhyamaka.Ch24V02.clear_not_cut' does not depend on any axioms
'Madhyamaka.Ch24V02.recurrence_after_uncover' does not depend on any axioms
'Madhyamaka.Ch24V02.recurrence_after_restore' does not depend on any axioms
'Madhyamaka.Ch24V02.same_burden_diff_cause' does not depend on any axioms
'Madhyamaka.Ch24V02.no_cause_decoder' does not depend on any axioms
'Madhyamaka.Ch24V02.same_burden_diff_response' does not depend on any axioms
'Madhyamaka.Ch24V02.no_response_decoder' does not depend on any axioms
'Madhyamaka.Ch24V02.missing_not_clear' depends on axioms: [propext]
'Madhyamaka.Ch24V02.seen_clear' depends on axioms: [propext]
'Madhyamaka.Ch24V02.missing_ambiguous' does not depend on any axioms
'Madhyamaka.Ch24V02.blocked' does not depend on any axioms
'Madhyamaka.Ch24V02.unrequested' depends on axioms: [propext]
'Madhyamaka.Ch24V02.not_performed' depends on axioms: [propext]
'Madhyamaka.Ch24V02.executed' does not depend on any axioms
'Madhyamaka.Ch24V02.verified_requires_before' depends on axioms: [propext]
'Madhyamaka.Ch24V02.verified_requires_after' depends on axioms: [propext]
'Madhyamaka.Ch24V02.verified_not_causal' does not depend on any axioms
'Madhyamaka.Ch24V02.executed_not_clear' does not depend on any axioms
'Madhyamaka.Ch24V02.same_post_different_execution' does not depend on any axioms
'Madhyamaka.Ch24V02.practice_disabled' does not depend on any axioms
'Madhyamaka.Ch24V02.practice_enabled' does not depend on any axioms
'Madhyamaka.Ch24V02.practice_count_not_effect' does not depend on any axioms
'Madhyamaka.Ch24V02.contextual_no_condition' does not depend on any axioms
'Madhyamaka.Ch24V02.contextual_necessary' does not depend on any axioms
'Madhyamaka.Ch24V02.local_absence_not_global' does not depend on any axioms
'Madhyamaka.Ch24V02.performed_implies_attempt' depends on axioms: [propext]
'Madhyamaka.Ch24V02.attempt_not_performed' depends on axioms: [propext]
'Madhyamaka.Ch24V02.permission_not_attempt' depends on axioms: [propext]
EXIT=0
c6a4980d176afebcd6523b9a73090d9e4812d546
7c7241a1b54d9ed319a638f0694fbe28bfedd1f601dfc4167d209528a21b5c14  Ch24V02.lean
```

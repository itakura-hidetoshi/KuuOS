# MMK 24.6 Lean CLI evidence
2026-12-29 17:00 JST. Lean v4.30.0-rc2 commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc. Official archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 verified OK.
Source commit 207e8b3a8034c0e2e8255c6d3befa66e5b6c2588, blob fb8e6205ec56a571fdc05a852f0481fb70f7d678, SHA256 608cb2d6b508e3b51071c456ebfc1a508d67c5fce31aa0cc1f8bf965393fccff.
First candidate exit1, simplification order, insufficient cases, redundant tactic, compiler recovery sorryAx; repaired exit0 (40 theorems). Added permission-preserving contrast; candidate exit1 precedence of &&/equality, fixed explicit parentheses. Added separate physical effect and overdetermination after critique. Final 49 theorems exit0 warnings0, 33 no axioms, 16 propext. No sorryAx/admit/native_decide/new axioms in accepted source. No GitHub CI or independent runner certification, research branch only.
Invocation: `lean Ch24V06.lean`.

```text
"4.30.0-rc2"
'Madhyamaka.Ch24V06.no_request_no_exec' depends on axioms: [propext]
'Madhyamaka.Ch24V06.no_authority_no_exec' depends on axioms: [propext]
'Madhyamaka.Ch24V06.no_performance_no_exec' depends on axioms: [propext]
'Madhyamaka.Ch24V06.execution_requires_all' depends on axioms: [propext]
'Madhyamaka.Ch24V06.all_exec' depends on axioms: [propext]
'Madhyamaka.Ch24V06.without_act_no_exec' depends on axioms: [propext]
'Madhyamaka.Ch24V06.without_act_outcome' depends on axioms: [propext]
'Madhyamaka.Ch24V06.with_act_exec' does not depend on any axioms
'Madhyamaka.Ch24V06.with_act_outcome' does not depend on any axioms
'Madhyamaka.Ch24V06.no_enabling_no_other' depends on axioms: [propext]
'Madhyamaka.Ch24V06.independent_cause' depends on axioms: [propext]
'Madhyamaka.Ch24V06.permission_not_exec' does not depend on any axioms
'Madhyamaka.Ch24V06.executed_not_outcome' does not depend on any axioms
'Madhyamaka.Ch24V06.outcome_without_execution' does not depend on any axioms
'Madhyamaka.Ch24V06.same_outcome_diff_exec' does not depend on any axioms
'Madhyamaka.Ch24V06.no_exec_decoder' does not depend on any axioms
'Madhyamaka.Ch24V06.same_exec_diff_outcome' does not depend on any axioms
'Madhyamaka.Ch24V06.no_outcome_decoder' does not depend on any axioms
'Madhyamaka.Ch24V06.contrast_rule' does not depend on any axioms
'Madhyamaka.Ch24V06.credit_rule' does not depend on any axioms
'Madhyamaka.Ch24V06.credit_implies_exec' depends on axioms: [propext]
'Madhyamaka.Ch24V06.credit_implies_contrast' depends on axioms: [propext]
'Madhyamaka.Ch24V06.contrast_not_actual_credit' does not depend on any axioms
'Madhyamaka.Ch24V06.actual_but_other_not_credit' does not depend on any axioms
'Madhyamaka.Ch24V06.same_pair_diff_credit' does not depend on any axioms
'Madhyamaka.Ch24V06.no_credit_decoder' does not depend on any axioms
'Madhyamaka.Ch24V06.absent_criterion' does not depend on any axioms
'Madhyamaka.Ch24V06.criterion_difference' does not depend on any axioms
'Madhyamaka.Ch24V06.same_effect_different_assessment' does not depend on any axioms
'Madhyamaka.Ch24V06.same_assessment_different_effect' does not depend on any axioms
'Madhyamaka.Ch24V06.no_effect_norm_decoder' does not depend on any axioms
'Madhyamaka.Ch24V06.no_criterion_not_negative' depends on axioms: [propext]
'Madhyamaka.Ch24V06.missing_not_false' depends on axioms: [propext]
'Madhyamaka.Ch24V06.missing_ambiguity' does not depend on any axioms
'Madhyamaka.Ch24V06.no_missing_decoder' does not depend on any axioms
'Madhyamaka.Ch24V06.no_context_no_effect' does not depend on any axioms
'Madhyamaka.Ch24V06.context_rule_active' does not depend on any axioms
'Madhyamaka.Ch24V06.not_intrinsic_constant' does not depend on any axioms
'Madhyamaka.Ch24V06.conditional_law' depends on axioms: [propext]
'Madhyamaka.Ch24V06.context_nonconstant_not_all_absent' does not depend on any axioms
'Madhyamaka.Ch24V06.perform_only_preserves_authority' does not depend on any axioms
'Madhyamaka.Ch24V06.perform_only_preserves_request' does not depend on any axioms
'Madhyamaka.Ch24V06.performed_only_no_authority' depends on axioms: [propext]
'Madhyamaka.Ch24V06.actual_policy_contrast' does not depend on any axioms
'Madhyamaka.Ch24V06.ideal_contrast_not_policy_permission' does not depend on any axioms
'Madhyamaka.Ch24V06.unauthorized_physical_effect' does not depend on any axioms
'Madhyamaka.Ch24V06.overdetermined_route_without_butfor' does not depend on any axioms
'Madhyamaka.Ch24V06.physical_law_not_authority' depends on axioms: [propext]
'Madhyamaka.Ch24V06.same_context_not_all_criteria_valid' does not depend on any axioms
EXIT=0
fb8e6205ec56a571fdc05a852f0481fb70f7d678
608cb2d6b508e3b51071c456ebfc1a508d67c5fce31aa0cc1f8bf965393fccff  Ch24V06.lean
```

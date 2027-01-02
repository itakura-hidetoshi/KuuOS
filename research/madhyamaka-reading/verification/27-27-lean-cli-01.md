# 27.27 Lean CLI evidence (01)

- Session #440 / 2027-01-02 15:00 JST. Official Lean 4.30.0-rc2, release archive SHA-256 checked (5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86).
- Invocation: `lean -DwarningAsError=true Ch27V27.lean`.
- Source: [Ch27V27.lean](https://github.com/itakura-hidetoshi/KuuOS/blob/ec1609639366bbdefb46735bfe16d810820d9895/research/madhyamaka-reading/lean/Ch27V27.lean), commit `ec1609639366bbdefb46735bfe16d810820d9895`, blob `cdf4a9a89be63fe5060d7a90d72b272593f64050`, SHA-256 `775d766ae8951d11072b90b858e4aad2e3d67c34453ef0552629b3f1744f6c8e`.
- Initial check after critique additions failed with opaque anti predicate Decidable synthesis for four Boolean witness terms (dependent print output contained sorryAx). Replaced those proof terms with direct constructor distinction Bool.noConfusion. Final exit 0, 67 declaration names matched 67 axiom records; no sorry/admit/native_decide/new axioms or sorryAx in final output. {"none":61,"propext+Quot.sound":4,"propext":2}. No mathlib or runtime proof/deployment.
- Separate finite JS test: {"checks":10112,"fail":0,"relationPairs":256,"alias":42,"cuts":64,"changedSameProj":8,"comp":4096,"noncommute":1536,"invariantCases":1664,"outputsLost":1664,"records":16}; 16 binary relations on Bool×Bool, all 256 ordered pairs, 42 distinct pairs share marginals; 64 single-edge cut choices, 8 actually change relation without changing either projection. 4,096 relation/mask/map combinations for pull/push; direct-image cut differs in 1,536, 1,664 fiber-invariant cases all agree. 16 Boolean judgment records checked. 10,112 assertions, zero failures. Synthetic finite test only.

## Final CLI output

```text
"4.30.0-rc2"
'Madhyamaka.Ch27V27.effective_requires_relation' does not depend on any axioms
'Madhyamaka.Ch27V27.effective_requires_subject' does not depend on any axioms
'Madhyamaka.Ch27V27.effective_requires_object' does not depend on any axioms
'Madhyamaka.Ch27V27.unavailable_object_masks_relation' does not depend on any axioms
'Madhyamaka.Ch27V27.endpoints_not_relation' does not depend on any axioms
'Madhyamaka.Ch27V27.stored_relation_not_effective' does not depend on any axioms
'Madhyamaka.Ch27V27.cut_subset' does not depend on any axioms
'Madhyamaka.Ch27V27.cut_removed' does not depend on any axioms
'Madhyamaka.Ch27V27.cut_other' does not depend on any axioms
'Madhyamaka.Ch27V27.cut_other_subject' does not depend on any axioms
'Madhyamaka.Ch27V27.cut_other_object' does not depend on any axioms
'Madhyamaka.Ch27V27.cut_idempotent' does not depend on any axioms
'Madhyamaka.Ch27V27.cuts_commute' does not depend on any axioms
'Madhyamaka.Ch27V27.cut_row_removed' does not depend on any axioms
'Madhyamaka.Ch27V27.cut_column_removed' does not depend on any axioms
'Madhyamaka.Ch27V27.cut_row_other' does not depend on any axioms
'Madhyamaka.Ch27V27.cut_column_other' does not depend on any axioms
'Madhyamaka.Ch27V27.cut_row_implies_cut_edge' does not depend on any axioms
'Madhyamaka.Ch27V27.cut_col_implies_cut_edge' does not depend on any axioms
'Madhyamaka.Ch27V27.cut_relation_not_delete_endpoints' does not depend on any axioms
'Madhyamaka.Ch27V27.dom_monotone' does not depend on any axioms
'Madhyamaka.Ch27V27.ran_monotone' does not depend on any axioms
'Madhyamaka.Ch27V27.cut_dom_can_survive' does not depend on any axioms
'Madhyamaka.Ch27V27.cut_ran_can_survive' does not depend on any axioms
'Madhyamaka.Ch27V27.diag_full_dom' does not depend on any axioms
'Madhyamaka.Ch27V27.diag_full_ran' does not depend on any axioms
'Madhyamaka.Ch27V27.anti_full_dom' does not depend on any axioms
'Madhyamaka.Ch27V27.anti_full_ran' does not depend on any axioms
'Madhyamaka.Ch27V27.diag_anti_disjoint' does not depend on any axioms
'Madhyamaka.Ch27V27.diag_anti_distinct' does not depend on any axioms
'Madhyamaka.Ch27V27.same_dom_ran_distinct_relations' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V27.no_projection_decoder' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V27.full_cut_dom' does not depend on any axioms
'Madhyamaka.Ch27V27.full_cut_ran' does not depend on any axioms
'Madhyamaka.Ch27V27.edge_lost_both_projections_same' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V27.cut_row_not_same_as_cut_edge' does not depend on any axioms
'Madhyamaka.Ch27V27.cut_column_not_same_as_cut_edge' does not depend on any axioms
'Madhyamaka.Ch27V27.cut_edge_not_symmetric_operation' does not depend on any axioms
'Madhyamaka.Ch27V27.release_keeps_record' does not depend on any axioms
'Madhyamaka.Ch27V27.release_keeps_acceptance' does not depend on any axioms
'Madhyamaka.Ch27V27.release_removes_flag' does not depend on any axioms
'Madhyamaka.Ch27V27.release_keeps_permission' does not depend on any axioms
'Madhyamaka.Ch27V27.release_keeps_justification' does not depend on any axioms
'Madhyamaka.Ch27V27.release_keeps_execution' does not depend on any axioms
'Madhyamaka.Ch27V27.release_is_idempotent' does not depend on any axioms
'Madhyamaka.Ch27V27.retract_keeps_evidence' does not depend on any axioms
'Madhyamaka.Ch27V27.retract_removes_acceptance' does not depend on any axioms
'Madhyamaka.Ch27V27.retract_disables_execution' depends on axioms: [propext]
'Madhyamaka.Ch27V27.release_not_retraction' does not depend on any axioms
'Madhyamaka.Ch27V27.release_without_justification' does not depend on any axioms
'Madhyamaka.Ch27V27.justified_without_permission' does not depend on any axioms
'Madhyamaka.Ch27V27.may_act_requires_permission' depends on axioms: [propext]
'Madhyamaka.Ch27V27.acceptance_not_justification' does not depend on any axioms
'Madhyamaka.Ch27V27.permission_not_justification' does not depend on any axioms
'Madhyamaka.Ch27V27.remaining_independent_support' does not depend on any axioms
'Madhyamaka.Ch27V27.only_support_removed' does not depend on any axioms
'Madhyamaka.Ch27V27.same_adopted_result_different_supports' does not depend on any axioms
'Madhyamaka.Ch27V27.no_support_decoder' does not depend on any axioms
'Madhyamaka.Ch27V27.missing_not_observed_nonrelation' does not depend on any axioms
'Madhyamaka.Ch27V27.pull_cut_commutes' does not depend on any axioms
'Madhyamaka.Ch27V27.cut_after_push_implies_push_cut' does not depend on any axioms
'Madhyamaka.Ch27V27.push_cut_commutes_if_fiber_invariant' does not depend on any axioms
'Madhyamaka.Ch27V27.push_cut_counterexample' does not depend on any axioms
'Madhyamaka.Ch27V27.cut_not_injective' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V27.judgment_withdrawal_not_relation_loss' does not depend on any axioms
'Madhyamaka.Ch27V27.conjunctive_support_loss' does not depend on any axioms
'Madhyamaka.Ch27V27.common_source_loss' does not depend on any axioms
EXIT=0
cdf4a9a89be63fe5060d7a90d72b272593f64050
775d766ae8951d11072b90b858e4aad2e3d67c34453ef0552629b3f1744f6c8e  Ch27V27.lean
```

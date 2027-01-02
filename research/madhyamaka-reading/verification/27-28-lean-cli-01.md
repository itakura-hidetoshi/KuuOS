# 27.28 Lean CLI evidence (01)

- Session #441 / 2027-01-02 16:00 JST; official Lean 4.30.0-rc2 release archive SHA-256 checked (5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86).
- Invocation: `lean -DwarningAsError=true Ch27V28.lean`.
- Source: [Ch27V28.lean](https://github.com/itakura-hidetoshi/KuuOS/blob/2d195b1947d1fcb6b53a5ae2bc8db0c1b7182190/research/madhyamaka-reading/lean/Ch27V28.lean), commit `2d195b1947d1fcb6b53a5ae2bc8db0c1b7182190`, blob `eae634668f21b08e45f86a32733ac6ca979cde13`, SHA-256 `9a413fffff1e83906b564c5a3361c00be11bc6e5a579ce86efbd2c3922016282`.
- Initial check exit 1: missing Decidable for opaque onlyTrue predicate in three witnesses; replaced by explicit Bool constructor contradictions. Independent critique motivated relative-domain restriction, long/short comparison, neither-certain classification and finite classifier soundness. Second check failed at Decidable for opaque longer/shorter; unfolded definitions and verified. Failed-candidate diagnostic prints included sorryAx but final source contains none. Final exit 0; 73 theorem names match 73 axiom records: {"none":53,"propext+Classical.choice+Quot.sound":13,"propext+Quot.sound":7}. No sorry/admit/native_decide/new axioms; no sorryAx. No production or mathlib proof.
- Separate JS enumeration of 4 worlds, 16 candidate subsets ×16 predicates and submodels/second predicates: {"checks":4709,"fail":0,"pairs":256,"yes":65,"no":65,"und":110,"none":16,"bothUncertain":126,"allOrGap":110,"refine":1296,"agreementPreserved":350,"validTruth":1000,"wrongCertain":488,"complement":1040,"bothFalseNonComplement":369,"lists":511}. 511 Boolean lists length ≤8 tested classification. 4,709 checks zero failures. Synthetic finite results, not empirical truth.

## Final CLI output

```text
"4.30.0-rc2"
'Madhyamaka.Ch27V28.scoped_disjoint' does not depend on any axioms
'Madhyamaka.Ch27V28.scoped_cover' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V28.outside_no_scoped_decision' does not depend on any axioms
'Madhyamaka.Ch27V28.both_scoped_absent_iff_outside' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V28.scoped_negative_ne_unrestricted_negative' does not depend on any axioms
'Madhyamaka.Ch27V28.reject_scoped_pos_not_neg' does not depend on any axioms
'Madhyamaka.Ch27V28.scoped_neg_downward' does not depend on any axioms
'Madhyamaka.Ch27V28.scoped_pos_downward' does not depend on any axioms
'Madhyamaka.Ch27V28.changing_domain_changes_relative_negation' does not depend on any axioms
'Madhyamaka.Ch27V28.all_empty_vacuous' does not depend on any axioms
'Madhyamaka.Ch27V28.no_model_no_certain' does not depend on any axioms
'Madhyamaka.Ch27V28.no_model_no_refuted' does not depend on any axioms
'Madhyamaka.Ch27V28.no_model_no_undecided' does not depend on any axioms
'Madhyamaka.Ch27V28.certain_implies_possible' does not depend on any axioms
'Madhyamaka.Ch27V28.certain_refuted_disjoint' does not depend on any axioms
'Madhyamaka.Ch27V28.undecided_nonempty' does not depend on any axioms
'Madhyamaka.Ch27V28.undecided_not_certain' does not depend on any axioms
'Madhyamaka.Ch27V28.undecided_not_refuted' does not depend on any axioms
'Madhyamaka.Ch27V28.lack_all_gives_countermodel' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V28.lack_all_neg_gives_witness' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V28.neither_certain_on_nonempty' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V28.three_way_on_nonempty' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V28.four_outcomes' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V28.certain_restrict' does not depend on any axioms
'Madhyamaka.Ch27V28.refuted_restrict' does not depend on any axioms
'Madhyamaka.Ch27V28.possible_expand' does not depend on any axioms
'Madhyamaka.Ch27V28.undecided_expand' does not depend on any axioms
'Madhyamaka.Ch27V28.certain_sound_if_retained' does not depend on any axioms
'Madhyamaka.Ch27V28.refuted_sound_if_retained' does not depend on any axioms
'Madhyamaka.Ch27V28.mixed_candidates' does not depend on any axioms
'Madhyamaka.Ch27V28.singleton_true_certain' does not depend on any axioms
'Madhyamaka.Ch27V28.singleton_false_refuted' does not depend on any axioms
'Madhyamaka.Ch27V28.certain_expand_can_lose_certainty' does not depend on any axioms
'Madhyamaka.Ch27V28.restriction_can_delete_true_model' does not depend on any axioms
'Madhyamaka.Ch27V28.excluded_middle_certain' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V28.certain_disjunction_not_individual' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V28.certain_conjunction_iff' does not depend on any axioms
'Madhyamaka.Ch27V28.disjunction_certain_from_either' does not depend on any axioms
'Madhyamaka.Ch27V28.opposed_certain_iff_refuted' does not depend on any axioms
'Madhyamaka.Ch27V28.opposed_no_both_certain' does not depend on any axioms
'Madhyamaka.Ch27V28.opposed_no_both_refuted' does not depend on any axioms
'Madhyamaka.Ch27V28.nonopposed_both_refuted' does not depend on any axioms
'Madhyamaka.Ch27V28.opponent_requires_domain_check' does not depend on any axioms
'Madhyamaka.Ch27V28.opposed_on_empty_vacuous' does not depend on any axioms
'Madhyamaka.Ch27V28.empty_classifies_noModel' does not depend on any axioms
'Madhyamaka.Ch27V28.one_true_classifies_yes' does not depend on any axioms
'Madhyamaka.Ch27V28.one_false_classifies_no' does not depend on any axioms
'Madhyamaka.Ch27V28.both_classifies_undecided' does not depend on any axioms
'Madhyamaka.Ch27V28.flip_bits_yes_no' does not depend on any axioms
'Madhyamaka.Ch27V28.position_not_candidate_count' does not depend on any axioms
'Madhyamaka.Ch27V28.missing_not_no_model' does not depend on any axioms
'Madhyamaka.Ch27V28.undecided_not_no_model' does not depend on any axioms
'Madhyamaka.Ch27V28.scoped_neg_restriction' does not depend on any axioms
'Madhyamaka.Ch27V28.outside_expands' does not depend on any axioms
'Madhyamaka.Ch27V28.neither_certain_iff' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V28.quantifier_disjunction_gap' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V28.false_consensus_when_true_model_excluded' does not depend on any axioms
'Madhyamaka.Ch27V28.comparison_opposed_but_not_complement' does not depend on any axioms
'Madhyamaka.Ch27V28.long_short_exclusion' does not depend on any axioms
'Madhyamaka.Ch27V28.fixed_object_different_reference' does not depend on any axioms
'Madhyamaka.Ch27V28.not_long_iff_le' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V28.seen_true_iff' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V28.seen_false_iff' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V28.seen_true_false_iff' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V28.seen_false_false_iff' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V28.bits_yes_iff' does not depend on any axioms
'Madhyamaka.Ch27V28.bits_no_iff' does not depend on any axioms
'Madhyamaka.Ch27V28.bits_undecided_iff' does not depend on any axioms
'Madhyamaka.Ch27V28.bits_no_model_iff' does not depend on any axioms
'Madhyamaka.Ch27V28.classifier_yes_sound' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V28.classifier_no_sound' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V28.classifier_undecided_sound' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V28.classifier_empty_iff' depends on axioms: [propext, Classical.choice, Quot.sound]
EXIT=0
eae634668f21b08e45f86a32733ac6ca979cde13
9a413fffff1e83906b564c5a3361c00be11bc6e5a579ce86efbd2c3922016282  Ch27V28.lean
```

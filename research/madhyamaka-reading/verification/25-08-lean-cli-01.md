# 25.8 Lean CLI 実検査

2026-12-31 JST、Lean 4.30.0-rc2 (commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc)。固定リリース archive SHA-256 照合成功。
対象 commit 87347eeba7441cc4fcce8c74e53e32d219ee0a42、blob ae18db7c8ed7313321f189f9b3e499a05b5af31c、SHA-256 ffa8a87343a17812e76366d64bef1777efc0d2ac2c50e898aee1ca4cffdf3314。GitHub readback と検査入力の完全一致。直接 Lean、exit 0、69定理（67公理なし、2標準3公理）。sorry/admit/native_decide、新規公理なし。独立CI・mathlib・本番実装の認証ではない。

```text
"4.30.0-rc2"
'Madhyamaka.Ch25V08.has_ref' does not depend on any axioms
'Madhyamaka.Ch25V08.no_has_iff' does not depend on any axioms
'Madhyamaka.Ch25V08.negative_iff' does not depend on any axioms
'Madhyamaka.Ch25V08.negative_no_has' does not depend on any axioms
'Madhyamaka.Ch25V08.no_ref_no_has' does not depend on any axioms
'Madhyamaka.Ch25V08.no_ref_allneg' does not depend on any axioms
'Madhyamaka.Ch25V08.no_ref_allpos' does not depend on any axioms
'Madhyamaka.Ch25V08.no_ref_not_negative' does not depend on any axioms
'Madhyamaka.Ch25V08.no_ref_not_positive' does not depend on any axioms
'Madhyamaka.Ch25V08.positive_has' does not depend on any axioms
'Madhyamaka.Ch25V08.negative_has_counterexample' does not depend on any axioms
'Madhyamaka.Ch25V08.positive_negative_exclusive' does not depend on any axioms
'Madhyamaka.Ch25V08.mixed_ref' does not depend on any axioms
'Madhyamaka.Ch25V08.mixed_not_negative' does not depend on any axioms
'Madhyamaka.Ch25V08.mixed_not_positive' does not depend on any axioms
'Madhyamaka.Ch25V08.negative_sound' does not depend on any axioms
'Madhyamaka.Ch25V08.positive_sound' does not depend on any axioms
'Madhyamaka.Ch25V08.nonempty_neg_from_not_has' does not depend on any axioms
'Madhyamaka.Ch25V08.no_has_cases' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V08.cases_no_has' does not depend on any axioms
'Madhyamaka.Ch25V08.no_has_disjunction' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V08.has_mono' does not depend on any axioms
'Madhyamaka.Ch25V08.ref_mono' does not depend on any axioms
'Madhyamaka.Ch25V08.allneg_anti' does not depend on any axioms
'Madhyamaka.Ch25V08.noref_anti' does not depend on any axioms
'Madhyamaka.Ch25V08.refine_negative' does not depend on any axioms
'Madhyamaka.Ch25V08.bounded_negative' does not depend on any axioms
'Madhyamaka.Ch25V08.bounded_noref' does not depend on any axioms
'Madhyamaka.Ch25V08.bounded_not_noref' does not depend on any axioms
'Madhyamaka.Ch25V08.bounded_has' does not depend on any axioms
'Madhyamaka.Ch25V08.blue_ref' does not depend on any axioms
'Madhyamaka.Ch25V08.blue_neg_red' does not depend on any axioms
'Madhyamaka.Ch25V08.empty_noref' does not depend on any axioms
'Madhyamaka.Ch25V08.empty_no_red' does not depend on any axioms
'Madhyamaka.Ch25V08.blue_no_red' does not depend on any axioms
'Madhyamaka.Ch25V08.empty_not_neg_red' does not depend on any axioms
'Madhyamaka.Ch25V08.both_mixed' does not depend on any axioms
'Madhyamaka.Ch25V08.blue_in_all' does not depend on any axioms
'Madhyamaka.Ch25V08.empty_in_blue' does not depend on any axioms
'Madhyamaka.Ch25V08.all_not_negative' does not depend on any axioms
'Madhyamaka.Ch25V08.negative_subset_not_enough' does not depend on any axioms
'Madhyamaka.Ch25V08.no_ref_lower_not_enough' does not depend on any axioms
'Madhyamaka.Ch25V08.same_negative_sentence_distinct_reference' does not depend on any axioms
'Madhyamaka.Ch25V08.name_false_noref' does not depend on any axioms
'Madhyamaka.Ch25V08.name_true_negative' does not depend on any axioms
'Madhyamaka.Ch25V08.name_only_no_classifier' does not depend on any axioms
'Madhyamaka.Ch25V08.ground_root_exists' does not depend on any axioms
'Madhyamaka.Ch25V08.no_roots_no_ground' does not depend on any axioms
'Madhyamaka.Ch25V08.mutual_no_roots' does not depend on any axioms
'Madhyamaka.Ch25V08.root_a_both' does not depend on any axioms
'Madhyamaka.Ch25V08.root_b_both' does not depend on any axioms
'Madhyamaka.Ch25V08.mutual_ground_iff_root' does not depend on any axioms
'Madhyamaka.Ch25V08.mutual_equivalence' does not depend on any axioms
'Madhyamaka.Ch25V08.ground_sound' does not depend on any axioms
'Madhyamaka.Ch25V08.ground_closed' does not depend on any axioms
'Madhyamaka.Ch25V08.all_closed_iff_ground' does not depend on any axioms
'Madhyamaka.Ch25V08.all_true_closed' does not depend on any axioms
'Madhyamaka.Ch25V08.all_false_closed' does not depend on any axioms
'Madhyamaka.Ch25V08.closed_not_ground' does not depend on any axioms
'Madhyamaka.Ch25V08.world_neg_ref' does not depend on any axioms
'Madhyamaka.Ch25V08.no_world_neg_none' does not depend on any axioms
'Madhyamaka.Ch25V08.world_blue_neg' does not depend on any axioms
'Madhyamaka.Ch25V08.world_red_not_neg' does not depend on any axioms
'Madhyamaka.Ch25V08.uniform_neg_sound' does not depend on any axioms
'Madhyamaka.Ch25V08.uniform_noref_sound' does not depend on any axioms
'Madhyamaka.Ch25V08.uniform_exclusive' does not depend on any axioms
'Madhyamaka.Ch25V08.actual_neg_not_uniform' does not depend on any axioms
'Madhyamaka.Ch25V08.possible_nonreference_blocks_uniform' does not depend on any axioms
'Madhyamaka.Ch25V08.empty_not_uniform' does not depend on any axioms
EXIT=0
ae18db7c8ed7313321f189f9b3e499a05b5af31c
ffa8a87343a17812e76366d64bef1777efc0d2ac2c50e898aee1ca4cffdf3314  Ch25V08.lean
```

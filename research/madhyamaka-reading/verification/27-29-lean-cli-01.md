# 27.29 — 実Lean検査 01

- 2027-01-02 17:00 JST 第442回
- Lean v4.30.0-rc2 (commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc), 公式アーカイブ SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功。
- ソースコミット f691c38ce78670e697c92b8f76f13d3f8e5dc3a8、blob f0701ce08147df817543e040a136ef9255f14d2b、SHA256 89de24cacf7e1464a80413aa2b74d262cd11d8f646c339e6f688d317b6f3eec4。GitHub再取得一致。
- 初回は unused variable a 一件で exit 1。束縛変数を _a とし、定理名 no_image_implies_local_not を明確化して再検査。最終 `lean -DwarningAsError=true Ch27V29.lean` exit 0。43定理、公理なし35、propextのみ8、sorryAx・新規公理なし。哲学・空OS実装・CI認証ではない。

```text
"4.30.0-rc2"
'Madhyamaka.Ch27V29.factor_implies_fiber' depends on axioms: [propext]
'Madhyamaka.Ch27V29.fiber_image_exact' does not depend on any axioms
'Madhyamaka.Ch27V29.fiber_implies_factor' does not depend on any axioms
'Madhyamaka.Ch27V29.factor_iff_fiber' depends on axioms: [propext]
'Madhyamaka.Ch27V29.image_joint_forward' does not depend on any axioms
'Madhyamaka.Ch27V29.image_joint_back_of_left_fiber' does not depend on any axioms
'Madhyamaka.Ch27V29.image_joint_back_of_right_fiber' does not depend on any axioms
'Madhyamaka.Ch27V29.joint_fiber' depends on axioms: [propext]
'Madhyamaka.Ch27V29.image_comp' does not depend on any axioms
'Madhyamaka.Ch27V29.factor_refinement' does not depend on any axioms
'Madhyamaka.Ch27V29.no_factor_of_collision' depends on axioms: [propext]
'Madhyamaka.Ch27V29.no_image_implies_local_not' does not depend on any axioms
'Madhyamaka.Ch27V29.trueEvidencedOccurrence_occ' does not depend on any axioms
'Madhyamaka.Ch27V29.trueEvidencedOccurrence_val' does not depend on any axioms
'Madhyamaka.Ch27V29.trueEvidencedOccurrence_ev' does not depend on any axioms
'Madhyamaka.Ch27V29.occurrence_without_validity' does not depend on any axioms
'Madhyamaka.Ch27V29.validity_without_occurrence' does not depend on any axioms
'Madhyamaka.Ch27V29.occurrence_with_validity_without_evidence' does not depend on any axioms
'Madhyamaka.Ch27V29.evidence_without_validity' does not depend on any axioms
'Madhyamaka.Ch27V29.occurrence_factor_by_uttered' does not depend on any axioms
'Madhyamaka.Ch27V29.validity_factor_by_valid' does not depend on any axioms
'Madhyamaka.Ch27V29.uttered_no_validity_decoder' depends on axioms: [propext]
'Madhyamaka.Ch27V29.valid_no_occurrence_decoder' depends on axioms: [propext]
'Madhyamaka.Ch27V29.occval_no_trueEvidencedOccurrence_decoder' depends on axioms: [propext]
'Madhyamaka.Ch27V29.separated_witnesses_not_joint' does not depend on any axioms
'Madhyamaka.Ch27V29.enabled_subject' does not depend on any axioms
'Madhyamaka.Ch27V29.enabled_object' does not depend on any axioms
'Madhyamaka.Ch27V29.enabled_time' does not depend on any axioms
'Madhyamaka.Ch27V29.enabled_support' does not depend on any axioms
'Madhyamaka.Ch27V29.subject_can_be_missing' does not depend on any axioms
'Madhyamaka.Ch27V29.object_can_be_missing' does not depend on any axioms
'Madhyamaka.Ch27V29.time_can_be_missing' does not depend on any axioms
'Madhyamaka.Ch27V29.support_can_be_missing' does not depend on any axioms
'Madhyamaka.Ch27V29.forgotten_support_collision' depends on axioms: [propext]
'Madhyamaka.Ch27V29.closed_model_no_external_cause' does not depend on any axioms
'Madhyamaka.Ch27V29.closed_model_no_external_effect' does not depend on any axioms
'Madhyamaka.Ch27V29.closed_model_allows_internal_edge' does not depend on any axioms
'Madhyamaka.Ch27V29.domain_closure_requires_condition' does not depend on any axioms
'Madhyamaka.Ch27V29.nonempty_fiber_constant_not_empty' does not depend on any axioms
'Madhyamaka.Ch27V29.same_scope_does_not_force_same_validity' does not depend on any axioms
'Madhyamaka.Ch27V29.factor_unique_on_image' does not depend on any axioms
'Madhyamaka.Ch27V29.factor_unique_if_surjective' does not depend on any axioms
'Madhyamaka.Ch27V29.off_image_unconstrained' does not depend on any axioms
EXIT=0
f0701ce08147df817543e040a136ef9255f14d2b
89de24cacf7e1464a80413aa2b74d262cd11d8f646c339e6f688d317b6f3eec4  Ch27V29.lean
```

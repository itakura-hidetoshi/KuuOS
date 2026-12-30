# 24.22 / 第362回 Lean CLI 実検査
 
- 検査対象コミット d04965155fe358d782faca877800dafce419544d
- blob 2b07be1e8c280d54a2a87a793f9d33b665215ef1
- SHA-256 034116f8c9cdb92d8b696a4383c83c22879e0aaf4f59108d62050712fbf46f9a
- Lean 4.30.0-rc2 x86_64 Linux release commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。公式archive SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合OK。
- 初回47定理 exit1：先行して未定義の OrCause/AndCause を simp リストに含め2エラー、未使用simp警告。blob 8ea2b5cffbd5bf2abe01794ce3ccd4656c14881e。必要な定義のみ展開して47定理 exit0、blob 52875165d8e817d600c47400bbcec956739419b1。追加58定理 exit0、blob 1755df37da779c0b2faaedba8f0cda67ac042eb8。講評反映後69定理 exit0。
- invocation: lean Ch24V22.lean。公理なし32、propextのみ37、sorry/admit/native_decide/新公理なし。最終エラー警告なし。CI・独立runner未実行。
```
"4.30.0-rc2"
'Madhyamaka.Ch24V22.prior_excludes_birth' does not depend on any axioms
'Madhyamaka.Ch24V22.birth_not_persist' does not depend on any axioms
'Madhyamaka.Ch24V22.four_cases' depends on axioms: [propext]
'Madhyamaka.Ch24V22.birth_death_exclusive' does not depend on any axioms
'Madhyamaka.Ch24V22.no_birth_not_absence' depends on axioms: [propext]
'Madhyamaka.Ch24V22.activated_iff' depends on axioms: [propext]
'Madhyamaka.Ch24V22.activated_candidate' depends on axioms: [propext]
'Madhyamaka.Ch24V22.candidate_not_activation' depends on axioms: [propext]
'Madhyamaka.Ch24V22.no_birth_already_present' does not depend on any axioms
'Madhyamaka.Ch24V22.absent_next_iff' depends on axioms: [propext]
'Madhyamaka.Ch24V22.birth_iff' depends on axioms: [propext]
'Madhyamaka.Ch24V22.birth_needs_exec' depends on axioms: [propext]
'Madhyamaka.Ch24V22.birth_needs_input' depends on axioms: [propext]
'Madhyamaka.Ch24V22.birth_needs_eligible' depends on axioms: [propext]
'Madhyamaka.Ch24V22.birth_needs_no_erase' depends on axioms: [propext]
'Madhyamaka.Ch24V22.erase_prevents_presence' depends on axioms: [propext]
'Madhyamaka.Ch24V22.active_can_be_masked_by_erase' does not depend on any axioms
'Madhyamaka.Ch24V22.persist_with_no_generation' depends on axioms: [propext]
'Madhyamaka.Ch24V22.no_maintain_no_generation' does not depend on any axioms
'Madhyamaka.Ch24V22.prior_true_can_need_generation' does not depend on any axioms
'Madhyamaka.Ch24V22.generation_without_birth' does not depend on any axioms
'Madhyamaka.Ch24V22.erase_after_prior_is_death' depends on axioms: [propext]
'Madhyamaka.Ch24V22.erase_allows_later_birth' does not depend on any axioms
'Madhyamaka.Ch24V22.persistent_not_birth' does not depend on any axioms
'Madhyamaka.Ch24V22.absent_input_effect_iff' depends on axioms: [propext]
'Madhyamaka.Ch24V22.held_prior_masks_input' depends on axioms: [propext]
'Madhyamaka.Ch24V22.unheld_prior_input_effect' depends on axioms: [propext]
'Madhyamaka.Ch24V22.contrast_is_not_birth' depends on axioms: [propext]
'Madhyamaka.Ch24V22.masked_effect_not_absent_activation' depends on axioms: [propext]
'Madhyamaka.Ch24V22.or_first_alone' does not depend on any axioms
'Madhyamaka.Ch24V22.or_second_alone' does not depend on any axioms
'Madhyamaka.Ch24V22.or_first_masked' depends on axioms: [propext]
'Madhyamaka.Ch24V22.or_second_masked' depends on axioms: [propext]
'Madhyamaka.Ch24V22.or_joint_withdrawal' does not depend on any axioms
'Madhyamaka.Ch24V22.or_first_effect_when_other_absent' depends on axioms: [propext]
'Madhyamaka.Ch24V22.and_both_needed' does not depend on any axioms
'Madhyamaka.Ch24V22.and_effect_if_other_true' depends on axioms: [propext]
'Madhyamaka.Ch24V22.and_no_effect_if_other_false' depends on axioms: [propext]
'Madhyamaka.Ch24V22.both_adequate_outputs_same' does not depend on any axioms
'Madhyamaka.Ch24V22.removal_distinguishes_candidate_models' depends on axioms: [propext]
'Madhyamaka.Ch24V22.no_decoder_of_cause' does not depend on any axioms
'Madhyamaka.Ch24V22.no_decoder_prior' does not depend on any axioms
'Madhyamaka.Ch24V22.read_birth_reflects' depends on axioms: [propext]
'Madhyamaka.Ch24V22.read_birth_complete' does not depend on any axioms
'Madhyamaka.Ch24V22.missing_birth_not_negative' does not depend on any axioms
'Madhyamaka.Ch24V22.same_missing_birth' does not depend on any axioms
'Madhyamaka.Ch24V22.bridge_excludes_birth' does not depend on any axioms
'Madhyamaka.Ch24V22.feasible_implies_algebraic' does not depend on any axioms
'Madhyamaka.Ch24V22.algebraic_not_feasible' depends on axioms: [propext]
'Madhyamaka.Ch24V22.confounded_agreement' does not depend on any axioms
'Madhyamaka.Ch24V22.confounded_first_effect' depends on axioms: [propext]
'Madhyamaka.Ch24V22.confounded_first_no_effect' depends on axioms: [propext]
'Madhyamaka.Ch24V22.confounded_observation_not_cause' depends on axioms: [propext]
'Madhyamaka.Ch24V22.stable_total_new_component' does not depend on any axioms
'Madhyamaka.Ch24V22.replacement_same_total' does not depend on any axioms
'Madhyamaka.Ch24V22.endpoint_persistence_hides_rebirth' does not depend on any axioms
'Madhyamaka.Ch24V22.no_birth_not_no_inner_birth' does not depend on any axioms
'Madhyamaka.Ch24V22.equal_totals_no_decoder_identity' does not depend on any axioms
'Madhyamaka.Ch24V22.authorized_implies_actual' does not depend on any axioms
'Madhyamaka.Ch24V22.actual_without_authority' depends on axioms: [propext]
'Madhyamaka.Ch24V22.authority_without_execution' depends on axioms: [propext]
'Madhyamaka.Ch24V22.both_fixed' does not depend on any axioms
'Madhyamaka.Ch24V22.hold_only_no_birth' depends on axioms: [propext]
'Madhyamaka.Ch24V22.or_minimal_first' depends on axioms: [propext]
'Madhyamaka.Ch24V22.or_minimal_second' depends on axioms: [propext]
'Madhyamaka.Ch24V22.or_both_not_minimal' does not depend on any axioms
'Madhyamaka.Ch24V22.and_both_minimal' depends on axioms: [propext]
'Madhyamaka.Ch24V22.transport_contrast' does not depend on any axioms
'Madhyamaka.Ch24V22.collapse_output_loses_contrast' depends on axioms: [propext]
2b07be1e8c280d54a2a87a793f9d33b665215ef1
034116f8c9cdb92d8b696a4383c83c22879e0aaf4f59108d62050712fbf46f9a  Ch24V22.lean

```

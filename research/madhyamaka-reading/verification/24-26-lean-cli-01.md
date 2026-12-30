# 24.26 — Lean CLI 実検査
2026-12-30 JST。source commit a818476b9e5fcb748b05b0edd217ffd830b12485, Git blob f3cd1b5c7a759ab3d76efeb561d679052fb2314f, SHA-256 395916c9235fcfe511ac07c3d7dcd42148a7dd3e521cc019bd777854528a8f79.
公式 Lean v4.30.0-rc2 Linux archive SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功。Lean commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。
初回37定理 exit1（利用不可のpush_neg、未使用変数）、古典的反証とBool場合分けに修正。査読反映49定理 exit1（Bool否定の構文、未使用変数）、修正と追加6定理 exit0（出力は49の公理のみ）。ペア分離例明確化、未使用警告修正と全55の公理出力を追加した最終実行exit0。52無公理、1 propext、2標準3公理。新規axiom/sorry/admit/native_decideなし。GitHub CI未実行、独立runner認証ではない。

```text
lean Ch24V26.lean
"4.30.0-rc2"
'Madhyamaka.Ch24V26.known_factive' does not depend on any axioms
'Madhyamaka.Ch24V26.known_unique' does not depend on any axioms
'Madhyamaka.Ch24V26.empty_not_known' does not depend on any axioms
'Madhyamaka.Ch24V26.empty_vacuous_agreement' does not depend on any axioms
'Madhyamaka.Ch24V26.refinement_retains' does not depend on any axioms
'Madhyamaka.Ch24V26.actual_refinement' does not depend on any axioms
'Madhyamaka.Ch24V26.correct_observation_preserves' does not depend on any axioms
'Madhyamaka.Ch24V26.refinement_order' does not depend on any axioms
'Madhyamaka.Ch24V26.ambiguity_excludes_known' does not depend on any axioms
'Madhyamaka.Ch24V26.nonempty_cases' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V26.unknown_not_false' does not depend on any axioms
'Madhyamaka.Ch24V26.constant_observation_no_gain' does not depend on any axioms
'Madhyamaka.Ch24V26.observation_separation_gives_knowledge' does not depend on any axioms
'Madhyamaka.Ch24V26.indistinguishable_no_decoder' does not depend on any axioms
'Madhyamaka.Ch24V26.same_obs_refinement' does not depend on any axioms
'Madhyamaka.Ch24V26.indistinguishable_blocks_known' does not depend on any axioms
'Madhyamaka.Ch24V26.blind_ambiguous' does not depend on any axioms
'Madhyamaka.Ch24V26.blind_reobserve_no_gain' does not depend on any axioms
'Madhyamaka.Ch24V26.read_true_learns' does not depend on any axioms
'Madhyamaka.Ch24V26.read_false_learns' does not depend on any axioms
'Madhyamaka.Ch24V26.contradictory_observations_empty' does not depend on any axioms
'Madhyamaka.Ch24V26.contradictory_observations_not_known' does not depend on any axioms
'Madhyamaka.Ch24V26.actual_world_stays_same_new_knowledge' does not depend on any axioms
'Madhyamaka.Ch24V26.missing_not_false' does not depend on any axioms
'Madhyamaka.Ch24V26.missing_truths_equal' does not depend on any axioms
'Madhyamaka.Ch24V26.visible_reflects' depends on axioms: [propext]
'Madhyamaka.Ch24V26.update_none' does not depend on any axioms
'Madhyamaka.Ch24V26.update_some' does not depend on any axioms
'Madhyamaka.Ch24V26.missing_no_new_fact' does not depend on any axioms
'Madhyamaka.Ch24V26.wrong_report_not_truth' does not depend on any axioms
'Madhyamaka.Ch24V26.observers_differ_same_world' does not depend on any axioms
'Madhyamaka.Ch24V26.path_invariant' does not depend on any axioms
'Madhyamaka.Ch24V26.invariant_no_new' does not depend on any axioms
'Madhyamaka.Ch24V26.bridge_no_new' does not depend on any axioms
'Madhyamaka.Ch24V26.world_constant_not_knowledge_invariant' does not depend on any axioms
'Madhyamaka.Ch24V26.new_label_not_new_knowledge' does not depend on any axioms
'Madhyamaka.Ch24V26.invariant_not_required_for_single_failure' does not depend on any axioms
'Madhyamaka.Ch24V26.no_gain_paths' does not depend on any axioms
'Madhyamaka.Ch24V26.no_gain_iff_paths' does not depend on any axioms
'Madhyamaka.Ch24V26.invariant_implies_no_gain' does not depend on any axioms
'Madhyamaka.Ch24V26.loss_without_gain_not_invariant' does not depend on any axioms
'Madhyamaka.Ch24V26.expansion_can_lose_knowledge' does not depend on any axioms
'Madhyamaka.Ch24V26.changing_question_loses_old_answer' does not depend on any axioms
'Madhyamaka.Ch24V26.adaptive_history_equal' does not depend on any axioms
'Madhyamaka.Ch24V26.adaptive_no_decoder' does not depend on any axioms
'Madhyamaka.Ch24V26.pair_separation_not_complete' does not depend on any axioms
'Madhyamaka.Ch24V26.a_second_sensor_resolves' does not depend on any axioms
'Madhyamaka.Ch24V26.query_diff_means_not_same_observation_and_answer' does not depend on any axioms
'Madhyamaka.Ch24V26.unknown_actual_positive_and_negative_possible' does not depend on any axioms
'Madhyamaka.Ch24V26.known_exists_iff_not_ambiguous' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V26.empty_conflict_not_world_absence' does not depend on any axioms
'Madhyamaka.Ch24V26.separating_sensor_removes_rival' does not depend on any axioms
'Madhyamaka.Ch24V26.query_agreement_under_same_semantics' does not depend on any axioms
'Madhyamaka.Ch24V26.knowledge_from_complete_history' does not depend on any axioms
'Madhyamaka.Ch24V26.no_new_knowledge_for_all_schedules' does not depend on any axioms
EXIT=0
f3cd1b5c7a759ab3d76efeb561d679052fb2314f
395916c9235fcfe511ac07c3d7dcd42148a7dd3e521cc019bd777854528a8f79  Ch24V26.lean

```

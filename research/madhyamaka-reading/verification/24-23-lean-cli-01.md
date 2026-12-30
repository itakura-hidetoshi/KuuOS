# 24.23 — Lean CLI 実検査

2026-12-30 JST。source commit c3108979cb8932066a3471d69046390b2214e02a, Git blob 82f59ef448a866c801bc5d66556b23948a42f648, SHA-256 19c786e9e9907e112454a89d5d696df335cd7df569e9f9574bcafa3fbbff84b3.
公式 Lean 4.30.0-rc2 Linux archive SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86照合成功。Lean commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。
初回45定理はDeath/BirthのDecidable未合成でexit非0（暫定出力にsorryAx）。定義の論理同値を保ちDecidableインスタンスを明示し、追加52定理exit0。査読反映後55定理の最終実行exit0。46無公理、7 propext、1 Quot.sound、1標準3公理。新規axiom/sorry/admit/native_decideなし。GitHub CIは未実行、独立runner認証ではない。

```text
lean Ch24V23.lean
"4.30.0-rc2"
'Madhyamaka.Ch24V23.death_iff' does not depend on any axioms
'Madhyamaka.Ch24V23.birth_iff' does not depend on any axioms
'Madhyamaka.Ch24V23.erase_clears' does not depend on any axioms
'Madhyamaka.Ch24V23.withdraw_hold_and_generation' does not depend on any axioms
'Madhyamaka.Ch24V23.withdraw_generation_held' does not depend on any axioms
'Madhyamaka.Ch24V23.withdraw_hold_generated' does not depend on any axioms
'Madhyamaka.Ch24V23.absence_no_generation' does not depend on any axioms
'Madhyamaka.Ch24V23.erase_not_permanent' does not depend on any axioms
'Madhyamaka.Ch24V23.no_generation_does_not_erase' does not depend on any axioms
'Madhyamaka.Ch24V23.absence_not_death' does not depend on any axioms
'Madhyamaka.Ch24V23.death_not_birth' does not depend on any axioms
'Madhyamaka.Ch24V23.no_birth_from_false' does not depend on any axioms
'Madhyamaka.Ch24V23.no_death_from_true' does not depend on any axioms
'Madhyamaka.Ch24V23.invariant_no_death' does not depend on any axioms
'Madhyamaka.Ch24V23.invariant_no_birth' does not depend on any axioms
'Madhyamaka.Ch24V23.invariant_iff_no_events' does not depend on any axioms
'Madhyamaka.Ch24V23.no_death_not_invariant' depends on axioms: [propext]
'Madhyamaka.Ch24V23.invariant_const' does not depend on any axioms
'Madhyamaka.Ch24V23.stable_absent_iff' does not depend on any axioms
'Madhyamaka.Ch24V23.absent_iff' depends on axioms: [Quot.sound]
'Madhyamaka.Ch24V23.delayed_prefix' depends on axioms: [propext]
'Madhyamaka.Ch24V23.delayed_reappears' depends on axioms: [propext]
'Madhyamaka.Ch24V23.delayed_not_absent' depends on axioms: [propext]
'Madhyamaka.Ch24V23.finite_prefix_counterexample' depends on axioms: [propext]
'Madhyamaka.Ch24V23.no_prefix_only_decider' depends on axioms: [propext]
'Madhyamaka.Ch24V23.cycle_death' does not depend on any axioms
'Madhyamaka.Ch24V23.cycle_rebirth' does not depend on any axioms
'Madhyamaka.Ch24V23.death_not_stable' does not depend on any axioms
'Madhyamaka.Ch24V23.missing_not_negative' does not depend on any axioms
'Madhyamaka.Ch24V23.missing_not_positive' does not depend on any axioms
'Madhyamaka.Ch24V23.missing_same' does not depend on any axioms
'Madhyamaka.Ch24V23.report_death_reflects' depends on axioms: [propext]
'Madhyamaka.Ch24V23.report_death_visible' does not depend on any axioms
'Madhyamaka.Ch24V23.stopped_report_not_death' does not depend on any axioms
'Madhyamaka.Ch24V23.concern_cessation_not_object_death' does not depend on any axioms
'Madhyamaka.Ch24V23.object_death_not_load_death' does not depend on any axioms
'Madhyamaka.Ch24V23.available_not_executed' does not depend on any axioms
'Madhyamaka.Ch24V23.selected_not_available' does not depend on any axioms
'Madhyamaka.Ch24V23.actual_erase_death' does not depend on any axioms
'Madhyamaka.Ch24V23.redundant_withdraw_not_loss' does not depend on any axioms
'Madhyamaka.Ch24V23.joint_withdraw_loss' does not depend on any axioms
'Madhyamaka.Ch24V23.unsupported_not_observed_false' does not depend on any axioms
'Madhyamaka.Ch24V23.same_total_hides_death' does not depend on any axioms
'Madhyamaka.Ch24V23.bridge_excludes_death' does not depend on any axioms
'Madhyamaka.Ch24V23.suffix_no_generation' does not depend on any axioms
'Madhyamaka.Ch24V23.permanent_death_iff' does not depend on any axioms
'Madhyamaka.Ch24V23.erase_masks_generation' does not depend on any axioms
'Madhyamaka.Ch24V23.no_generation_not_necessary_for_absent' does not depend on any axioms
'Madhyamaka.Ch24V23.property_constant_not_persistence' does not depend on any axioms
'Madhyamaka.Ch24V23.rejecting_essential_not_guaranteeing_death' does not depend on any axioms
'Madhyamaka.Ch24V23.absent_suffix_under_absorption' does not depend on any axioms
'Madhyamaka.Ch24V23.no_death_from_present' does not depend on any axioms
'Madhyamaka.Ch24V23.bridge_converse_countermodel' does not depend on any axioms
'Madhyamaka.Ch24V23.no_report_decoder' does not depend on any axioms
'Madhyamaka.Ch24V23.erasing_once_does_not_imply_no_birth' depends on axioms: [propext, Classical.choice, Quot.sound]
EXIT=0
82f59ef448a866c801bc5d66556b23948a42f648
19c786e9e9907e112454a89d5d696df335cd7df569e9f9574bcafa3fbbff84b3  Ch24V23.lean

```

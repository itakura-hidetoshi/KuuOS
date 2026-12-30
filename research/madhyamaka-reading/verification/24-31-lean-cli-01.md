# 24.31 実Lean CLI検査（2026-12-30 JST）
- 原本 commit `966393e6366bdf4f33b4a553a49b2c1d9334d82c`、blob `9d98dcb80e6bd2781f7fd9e4732219be4a388d96`、SHA-256 `caeda06fd12368304d8faf0c8573f239ca03d2142d2e59d7193162ae0cc00864`
- Lean v4.30.0-rc2 (3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc)、公式 Linux archive SHA-256 `5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86` 確認。
- 実行 `lean Ch24V31.lean`、71定理版 exit 0、最終75定理版 exit 0。64公理なし、8 propext、2 propext/Quot.sound、1標準3公理。新規公理・sorry・admit・native_decideなし。Lean MCP/独立CIは今回未実行。
- 研究ブランチ限定、正本main/本番変更なし。別経路批評は実Lean実行ではない。

```text
"4.30.0-rc2"
'Madhyamaka.Ch24V31.mutual_iff' does not depend on any axioms
'Madhyamaka.Ch24V31.absent_A_absent_B' does not depend on any axioms
'Madhyamaka.Ch24V31.absent_B_absent_A' does not depend on any axioms
'Madhyamaka.Ch24V31.both_from_A' does not depend on any axioms
'Madhyamaka.Ch24V31.both_from_B' does not depend on any axioms
'Madhyamaka.Ch24V31.mutual_false' does not depend on any axioms
'Madhyamaka.Ch24V31.mutual_true' does not depend on any axioms
'Madhyamaka.Ch24V31.forward_only' does not depend on any axioms
'Madhyamaka.Ch24V31.reverse_only' does not depend on any axioms
'Madhyamaka.Ch24V31.absent_both_not_contradiction' does not depend on any axioms
'Madhyamaka.Ch24V31.negative_A' does not depend on any axioms
'Madhyamaka.Ch24V31.positive_A_classical' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch24V31.qualification_realized' does not depend on any axioms
'Madhyamaka.Ch24V31.qualification_valid_target' does not depend on any axioms
'Madhyamaka.Ch24V31.goal_and_person_not_realization' does not depend on any axioms
'Madhyamaka.Ch24V31.realized_not_valid' does not depend on any axioms
'Madhyamaka.Ch24V31.same_target_not_same_actor' does not depend on any axioms
'Madhyamaka.Ch24V31.label_sound_not_complete' does not depend on any axioms
'Madhyamaka.Ch24V31.label_complete_not_sound' does not depend on any axioms
'Madhyamaka.Ch24V31.labels_equivalent' does not depend on any axioms
'Madhyamaka.Ch24V31.qualification_not_authority' does not depend on any axioms
'Madhyamaka.Ch24V31.invariant_no_variation' does not depend on any axioms
'Madhyamaka.Ch24V31.no_variation_invariant' does not depend on any axioms
'Madhyamaka.Ch24V31.variation_restricted' does not depend on any axioms
'Madhyamaka.Ch24V31.invariant_restricted' does not depend on any axioms
'Madhyamaka.Ch24V31.variation_not_same_background' does not depend on any axioms
'Madhyamaka.Ch24V31.fixed_observed_not_global' does not depend on any axioms
'Madhyamaka.Ch24V31.same_values_variation' does not depend on any axioms
'Madhyamaka.Ch24V31.same_values_invariant' does not depend on any axioms
'Madhyamaka.Ch24V31.local_evidence_not_all_contexts' does not depend on any axioms
'Madhyamaka.Ch24V31.obs_agree' does not depend on any axioms
'Madhyamaka.Ch24V31.obs_diagonal' does not depend on any axioms
'Madhyamaka.Ch24V31.doA_disagrees' does not depend on any axioms
'Madhyamaka.Ch24V31.doB_disagrees' does not depend on any axioms
'Madhyamaka.Ch24V31.doA_same_value' does not depend on any axioms
'Madhyamaka.Ch24V31.doB_same_value' does not depend on any axioms
'Madhyamaka.Ch24V31.interventionA_target' does not depend on any axioms
'Madhyamaka.Ch24V31.interventionB_target' does not depend on any axioms
'Madhyamaka.Ch24V31.passive_no_decoder' does not depend on any axioms
'Madhyamaka.Ch24V31.readA_intervention' does not depend on any axioms
'Madhyamaka.Ch24V31.readB_intervention' does not depend on any axioms
'Madhyamaka.Ch24V31.missing_not_negative' does not depend on any axioms
'Madhyamaka.Ch24V31.grounded_root' does not depend on any axioms
'Madhyamaka.Ch24V31.root_both' does not depend on any axioms
'Madhyamaka.Ch24V31.grounded_a_iff' does not depend on any axioms
'Madhyamaka.Ch24V31.grounded_b_iff' does not depend on any axioms
'Madhyamaka.Ch24V31.grounded_mutual' does not depend on any axioms
'Madhyamaka.Ch24V31.no_roots_no_derivation' does not depend on any axioms
'Madhyamaka.Ch24V31.root_removal_alternative' does not depend on any axioms
'Madhyamaka.Ch24V31.root_removal_all' does not depend on any axioms
'Madhyamaka.Ch24V31.same_fixed_valuation_no_ground' does not depend on any axioms
'Madhyamaka.Ch24V31.root_transport' does not depend on any axioms
'Madhyamaka.Ch24V31.joint_fixed_reductio' does not depend on any axioms
'Madhyamaka.Ch24V31.individual_fixed_reductio' does not depend on any axioms
'Madhyamaka.Ch24V31.joint_not_individual' does not depend on any axioms
'Madhyamaka.Ch24V31.fixed_with_no_dep_consistent' does not depend on any axioms
'Madhyamaka.Ch24V31.witness_rejects_fixed' does not depend on any axioms
'Madhyamaka.Ch24V31.obs3_agree' does not depend on any axioms
'Madhyamaka.Ch24V31.common_no_cross_A' depends on axioms: [propext]
'Madhyamaka.Ch24V31.common_no_cross_B' depends on axioms: [propext]
'Madhyamaka.Ch24V31.common_covariation' does not depend on any axioms
'Madhyamaka.Ch24V31.one_probe_A_not_enough' depends on axioms: [propext]
'Madhyamaka.Ch24V31.one_probe_B_not_enough' depends on axioms: [propext]
'Madhyamaka.Ch24V31.two_probes_decode' depends on axioms: [propext]
'Madhyamaka.Ch24V31.fingerprint_injective' depends on axioms: [propext]
'Madhyamaka.Ch24V31.no_factor' does not depend on any axioms
'Madhyamaka.Ch24V31.obs3_no_decoder' does not depend on any axioms
'Madhyamaka.Ch24V31.swap_fixed_iff' does not depend on any axioms
'Madhyamaka.Ch24V31.swap_twice' does not depend on any axioms
'Madhyamaka.Ch24V31.swap_not_converged' does not depend on any axioms
'Madhyamaka.Ch24V31.temporal_not_from_same_time' does not depend on any axioms
'Madhyamaka.Ch24V31.all_A_probes_reverse_common' depends on axioms: [propext]
'Madhyamaka.Ch24V31.all_B_probes_forward_common' depends on axioms: [propext]
'Madhyamaka.Ch24V31.no_A_only_decoder' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch24V31.no_B_only_decoder' depends on axioms: [propext, Quot.sound]
EXIT=0
9d98dcb80e6bd2781f7fd9e4732219be4a388d96
caeda06fd12368304d8faf0c8573f239ca03d2142d2e59d7193162ae0cc00864  Ch24V31.lean
```

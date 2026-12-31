# 第397回 中論25.17 Lean CLI実検査

- Lean v4.30.0-rc2 x86_64 Linux、公式archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 一致、Lean commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。
- 2026-12-31 20:00 JST回。最初の環境準備中に実行パス未生成、準備完了後実行。初版で依存等式の置換を修正、feasibility/検出完全性を追加。最終 `lean -DwarningAsError=true Ch25V17.lean` exit0、警告なし、62定理。
- source commit: a8493fd231a010cd00c268cd74cc5d9b02a4cebf
- source blob: 5b6a4fbf8a44f82eac86900cf84a52d27b7449f3
- source SHA256: 8324f6c0883e75f2e8b2a2b1c62b16f3365a922c74b35be6424e06e22072dad4
- 実行ファイルとソースcommit読戻し一致。公理37なし、24 propext、1 propext+Quot.sound。新規公理・sorryAx・native_decideなし。
- 別経路論理批評済み。原典校合とLean直接実行は別。

```text
"4.30.0-rc2"
'Madhyamaka.Ch25V17.classify_first' does not depend on any axioms
'Madhyamaka.Ch25V17.classify_second' does not depend on any axioms
'Madhyamaka.Ch25V17.classify_both' does not depend on any axioms
'Madhyamaka.Ch25V17.classify_neither' does not depend on any axioms
'Madhyamaka.Ch25V17.classify_surj' does not depend on any axioms
'Madhyamaka.Ch25V17.classify_injective' depends on axioms: [propext]
'Madhyamaka.Ch25V17.abstains_iff_none' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V17.none_claims_no_corner' depends on axioms: [propext]
'Madhyamaka.Ch25V17.none_not_neither' depends on axioms: [propext]
'Madhyamaka.Ch25V17.some_not_abstain' depends on axioms: [propext]
'Madhyamaka.Ch25V17.claim_unique' does not depend on any axioms
'Madhyamaka.Ch25V17.abstention_not_all_false' does not depend on any axioms
'Madhyamaka.Ch25V17.observation_closed' does not depend on any axioms
'Madhyamaka.Ch25V17.observation_open' does not depend on any axioms
'Madhyamaka.Ch25V17.identity_closed' does not depend on any axioms
'Madhyamaka.Ch25V17.identity_open' does not depend on any axioms
'Madhyamaka.Ch25V17.appearance_absent_iff' depends on axioms: [propext]
'Madhyamaka.Ch25V17.appearance_positive_iff' depends on axioms: [propext]
'Madhyamaka.Ch25V17.original_implies_visible' depends on axioms: [propext]
'Madhyamaka.Ch25V17.sound_negative_excludes_original' depends on axioms: [propext]
'Madhyamaka.Ch25V17.sound_negative_excludes_other' depends on axioms: [propext]
'Madhyamaka.Ch25V17.closed_survival_alias' does not depend on any axioms
'Madhyamaka.Ch25V17.closed_survival_diff' does not depend on any axioms
'Madhyamaka.Ch25V17.open_replacement_alias' does not depend on any axioms
'Madhyamaka.Ch25V17.open_replacement_diff' does not depend on any axioms
'Madhyamaka.Ch25V17.closed_no_survival_classifier' does not depend on any axioms
'Madhyamaka.Ch25V17.open_no_survival_classifier' does not depend on any axioms
'Madhyamaka.Ch25V17.same_positive_different_identity' does not depend on any axioms
'Madhyamaka.Ch25V17.identity_separates' does not depend on any axioms
'Madhyamaka.Ch25V17.identity_not_complete_world' does not depend on any axioms
'Madhyamaka.Ch25V17.appearance_identity_not_complete_world' does not depend on any axioms
'Madhyamaka.Ch25V17.open_no_corner_classifier' does not depend on any axioms
'Madhyamaka.Ch25V17.fits_none' does not depend on any axioms
'Madhyamaka.Ch25V17.fits_some' does not depend on any axioms
'Madhyamaka.Ch25V17.compatible_no_data' does not depend on any axioms
'Madhyamaka.Ch25V17.decision_sound' depends on axioms: [propext]
'Madhyamaka.Ch25V17.both_missing_ambiguous' does not depend on any axioms
'Madhyamaka.Ch25V17.appearance_only_ambiguous' does not depend on any axioms
'Madhyamaka.Ch25V17.decision_incomplete_iff' depends on axioms: [propext]
'Madhyamaka.Ch25V17.unknown_ambiguous' depends on axioms: [propext]
'Madhyamaka.Ch25V17.unknown_no_uniform' depends on axioms: [propext]
'Madhyamaka.Ch25V17.uniform_iff_decision' depends on axioms: [propext]
'Madhyamaka.Ch25V17.conflicting_signals_no_world' depends on axioms: [propext]
'Madhyamaka.Ch25V17.contradiction_not_uniform' depends on axioms: [propext]
'Madhyamaka.Ch25V17.contradiction_may_emit_value' does not depend on any axioms
'Madhyamaka.Ch25V17.contradiction_requires_separate_check' depends on axioms: [propext]
'Madhyamaka.Ch25V17.aligned_sample' does not depend on any axioms
'Madhyamaka.Ch25V17.transfer_iff_same_tags' does not depend on any axioms
'Madhyamaka.Ch25V17.time_erasure_counterexample' does not depend on any axioms
'Madhyamaka.Ch25V17.reference_erasure_counterexample' does not depend on any axioms
'Madhyamaka.Ch25V17.missing_sample_sound' does not depend on any axioms
'Madhyamaka.Ch25V17.same_missing_different_world' does not depend on any axioms
'Madhyamaka.Ch25V17.same_prior_different_later' does not depend on any axioms
'Madhyamaka.Ch25V17.prior_only_no_future_classifier' does not depend on any axioms
'Madhyamaka.Ch25V17.conflict_iff' depends on axioms: [propext]
'Madhyamaka.Ch25V17.feasible_iff' depends on axioms: [propext]
'Madhyamaka.Ch25V17.certified_known_iff' depends on axioms: [propext]
'Madhyamaka.Ch25V17.certified_conflict_iff' depends on axioms: [propext]
'Madhyamaka.Ch25V17.certified_hold_two_witnesses' depends on axioms: [propext]
'Madhyamaka.Ch25V17.incomplete_detector_false_negative' does not depend on any axioms
'Madhyamaka.Ch25V17.detector_positive_sound' depends on axioms: [propext]
'Madhyamaka.Ch25V17.complete_detector_negative' depends on axioms: [propext]
EXIT=0
5b6a4fbf8a44f82eac86900cf84a52d27b7449f3
8324f6c0883e75f2e8b2a2b1c62b16f3365a922c74b35be6424e06e22072dad4  Ch25V17.lean
```

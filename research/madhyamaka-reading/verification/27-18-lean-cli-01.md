# 27.18 — Lean CLI 実検査（#431、2027-01-02 06:00 JST）
- 公式配布アーカイブ SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功、Lean v4.30.0-rc2 commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。
- [入力](../lean/Ch27V18.lean)（[固定ソース](https://github.com/itakura-hidetoshi/KuuOS/blob/18fec77cf84d71a682b992152ea499c5d5368ecf/research/madhyamaka-reading/lean/Ch27V18.lean)）Git blob 965630dfb9ed71660955c83a05a1f818f9b3e53a、SHA-256 e05ee01b9aa6b53316a60bd3dfa9b386a38b038fd4bae40cbdba491ba26a0e2b、再取得一致。
- `lean -DwarningAsError=true Ch27V18.lean` 初回終了0。50定理（無公理依存46、propext 4）。新規公理・sorry/admit/native_decide なし。実Lean CLI、独立runnerや本体CIではない。

```text
"4.30.0-rc2"
'Madhyamaka.Ch27V18.neither_complements_impossible' does not depend on any axioms
'Madhyamaka.Ch27V18.both_complements_impossible' does not depend on any axioms
'Madhyamaka.Ch27V18.independent_neither' does not depend on any axioms
'Madhyamaka.Ch27V18.independent_both' does not depend on any axioms
'Madhyamaka.Ch27V18.neither_not_either' does not depend on any axioms
'Madhyamaka.Ch27V18.not_either_neither' does not depend on any axioms
'Madhyamaka.Ch27V18.judged_requires_frame' does not depend on any axioms
'Madhyamaka.Ch27V18.denied_requires_frame' does not depend on any axioms
'Madhyamaka.Ch27V18.judged_denied_conflict' does not depend on any axioms
'Madhyamaka.Ch27V18.denied_rejects' does not depend on any axioms
'Madhyamaka.Ch27V18.reject_denied_if_frame' does not depend on any axioms
'Madhyamaka.Ch27V18.reject_not_denied' does not depend on any axioms
'Madhyamaka.Ch27V18.frame_absence_rejects' does not depend on any axioms
'Madhyamaka.Ch27V18.frame_absence_no_denial' does not depend on any axioms
'Madhyamaka.Ch27V18.frame_absence_not_truth_value' does not depend on any axioms
'Madhyamaka.Ch27V18.neither_requires_each_frame' does not depend on any axioms
'Madhyamaka.Ch27V18.neither_failure_left' does not depend on any axioms
'Madhyamaka.Ch27V18.neither_failure_right' does not depend on any axioms
'Madhyamaka.Ch27V18.neither_ordinary_not_guarded' does not depend on any axioms
'Madhyamaka.Ch27V18.frame_pair_not_enough' does not depend on any axioms
'Madhyamaka.Ch27V18.guard_not_both_truth' does not depend on any axioms
'Madhyamaka.Ch27V18.independent_negation_exists_absent' does not depend on any axioms
'Madhyamaka.Ch27V18.partial_neg_none' does not depend on any axioms
'Madhyamaka.Ch27V18.partial_neg_true' does not depend on any axioms
'Madhyamaka.Ch27V18.partial_neg_false' does not depend on any axioms
'Madhyamaka.Ch27V18.partial_neg_involution' does not depend on any axioms
'Madhyamaka.Ch27V18.neg_none_iff' depends on axioms: [propext]
'Madhyamaka.Ch27V18.missing_not_false' does not depend on any axioms
'Madhyamaka.Ch27V18.partial_neg_not_default' does not depend on any axioms
'Madhyamaka.Ch27V18.assessment_neg_swap' does not depend on any axioms
'Madhyamaka.Ch27V18.assessment_involution' does not depend on any axioms
'Madhyamaka.Ch27V18.absent_scope_not_missing' does not depend on any axioms
'Madhyamaka.Ch27V18.missing_not_refuted' does not depend on any axioms
'Madhyamaka.Ch27V18.no_pos_not_refute' does not depend on any axioms
'Madhyamaka.Ch27V18.valid_missing' does not depend on any axioms
'Madhyamaka.Ch27V18.no_scope_overrides_flags' does not depend on any axioms
'Madhyamaka.Ch27V18.supported_requires_scope' depends on axioms: [propext]
'Madhyamaka.Ch27V18.refuted_requires_negative' depends on axioms: [propext]
'Madhyamaka.Ch27V18.no_data_consistent_true' does not depend on any axioms
'Madhyamaka.Ch27V18.no_data_consistent_false' does not depend on any axioms
'Madhyamaka.Ch27V18.sound_no_conflict' does not depend on any axioms
'Madhyamaka.Ch27V18.empty_evidence_sound' does not depend on any axioms
'Madhyamaka.Ch27V18.missing_truth_underdetermined' does not depend on any axioms
'Madhyamaka.Ch27V18.evidence_not_scope_proof' does not depend on any axioms
'Madhyamaka.Ch27V18.scope_unknown_not_outside' does not depend on any axioms
'Madhyamaka.Ch27V18.scope_unknown_not_missing' does not depend on any axioms
'Madhyamaka.Ch27V18.unknown_scope_holds_flags' does not depend on any axioms
'Madhyamaka.Ch27V18.scoped_neg_swap' does not depend on any axioms
'Madhyamaka.Ch27V18.scope_known_supported' depends on axioms: [propext]
'Madhyamaka.Ch27V18.scope_unknown_not_negative' does not depend on any axioms
EXIT=0
965630dfb9ed71660955c83a05a1f818f9b3e53a
e05ee01b9aa6b53316a60bd3dfa9b386a38b038fd4bae40cbdba491ba26a0e2b  Ch27V18.lean
```

独立の有限検査（JavaScript）：枠と命題4組、二枠・二独立述語16組、適用状態3種×正負証拠4種12組、真偽との健全性比較、部分否定3値を全数検査。106検査失敗0。見解拒否が成立した否定を意味しない2例、通常の両否定が成立しても枠の不成立により型付き両否定不成立3例、両枠あり両否定成立1例。適用未確認4と適用外4を区別、適用内で欠測1・証拠衝突1、欠測は真偽両方と健全に両立。実データ・本番システム・哲学全体の検証ではない。

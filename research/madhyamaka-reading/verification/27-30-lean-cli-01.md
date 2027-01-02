# 27.30 — 実Lean検査 01

- 2027-01-02 18:00 JST 第443回
- Lean v4.30.0-rc2 (commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc), 公式アーカイブ SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功。
- ソースコミット d897d8142d5873cee3dd0ad5f1015c179346104b、blob d66072e71cf5c414cffbe996a2534d36e493f817、SHA256 34215bcde2c3eb4bbf58853dedcccd070d6123b97f390e637f74e84698b64b88。GitHub再取得一致。
- 初回は List.noConfusion の型不整合2件、simp 未使用引数2件、candidate_iff の match/if の分岐失敗（exit 1、派生 sorryAx）。リスト構成子の明示、simp 引数の整理、match 明示後の if 条件での分割に修正し、Correct による真偽と候補の反例を追加。最終 `lean -DwarningAsError=true Ch27V30.lean` exit 0。51定理、公理なし29、propextのみ19、propext+Quot.sound 3、sorryAx・新規公理なし。判定模型の結果であり、無執着・慈悲・実装・CI認証ではない。

```text
"4.30.0-rc2"
'Madhyamaka.Ch27V30.release_unlocked' does not depend on any axioms
'Madhyamaka.Ch27V30.release_claim' does not depend on any axioms
'Madhyamaka.Ch27V30.release_archive' does not depend on any axioms
'Madhyamaka.Ch27V30.release_permission' does not depend on any axioms
'Madhyamaka.Ch27V30.release_idem' does not depend on any axioms
'Madhyamaka.Ch27V30.freeze_release' does not depend on any axioms
'Madhyamaka.Ch27V30.release_freeze' does not depend on any axioms
'Madhyamaka.Ch27V30.release_not_injective' does not depend on any axioms
'Madhyamaka.Ch27V30.no_release_left_inverse' does not depend on any axioms
'Madhyamaka.Ch27V30.provenance_left_inverse' does not depend on any axioms
'Madhyamaka.Ch27V30.provenance_injective' does not depend on any axioms
'Madhyamaka.Ch27V30.release_not_erase' does not depend on any axioms
'Madhyamaka.Ch27V30.qualified_none' depends on axioms: [propext]
'Madhyamaka.Ch27V30.qualified_no_separate' depends on axioms: [propext]
'Madhyamaka.Ch27V30.qualified_outside_scope' depends on axioms: [propext]
'Madhyamaka.Ch27V30.qualified_some' depends on axioms: [propext]
'Madhyamaka.Ch27V30.locked_no_revision' depends on axioms: [propext]
'Madhyamaka.Ch27V30.unqualified_no_revision' depends on axioms: [propext]
'Madhyamaka.Ch27V30.revision_lock' does not depend on any axioms
'Madhyamaka.Ch27V30.revision_archive' does not depend on any axioms
'Madhyamaka.Ch27V30.revision_permission' does not depend on any axioms
'Madhyamaka.Ch27V30.unlocked_qualified_claim' depends on axioms: [propext]
'Madhyamaka.Ch27V30.release_then_qualified' depends on axioms: [propext]
'Madhyamaka.Ch27V30.release_no_information' depends on axioms: [propext]
'Madhyamaka.Ch27V30.release_then_revision_correct_given_exact' depends on axioms: [propext]
'Madhyamaka.Ch27V30.release_alone_not_truth' does not depend on any axioms
'Madhyamaka.Ch27V30.qualify_not_truth' does not depend on any axioms
'Madhyamaka.Ch27V30.release_then_bad_report_can_err' does not depend on any axioms
'Madhyamaka.Ch27V30.revise_release_order_matters' does not depend on any axioms
'Madhyamaka.Ch27V30.relock_blocks_repair' depends on axioms: [propext]
'Madhyamaka.Ch27V30.revision_idem' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V30.candidate_iff' depends on axioms: [propext]
'Madhyamaka.Ch27V30.candidate_requires_current' depends on axioms: [propext]
'Madhyamaka.Ch27V30.candidate_requires_permission' depends on axioms: [propext]
'Madhyamaka.Ch27V30.candidate_hold_unqualified' depends on axioms: [propext]
'Madhyamaka.Ch27V30.candidate_hold_denied' depends on axioms: [propext]
'Madhyamaka.Ch27V30.candidate_after_release_revision' depends on axioms: [propext]
'Madhyamaka.Ch27V30.release_no_new_permission' depends on axioms: [propext]
'Madhyamaka.Ch27V30.locked_but_agreeing_candidate' does not depend on any axioms
'Madhyamaka.Ch27V30.unlocked_but_missing_hold' does not depend on any axioms
'Madhyamaka.Ch27V30.unlocked_but_denied_hold' does not depend on any axioms
'Madhyamaka.Ch27V30.follow_lock' does not depend on any axioms
'Madhyamaka.Ch27V30.follow_archive' does not depend on any axioms
'Madhyamaka.Ch27V30.follow_permission' does not depend on any axioms
'Madhyamaka.Ch27V30.follow_append_one' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V30.latest_qualified_wins_unlocked' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V30.declared_purpose_not_effect' does not depend on any axioms
'Madhyamaka.Ch27V30.release_correctness_unchanged' does not depend on any axioms
'Madhyamaka.Ch27V30.released_wrong_can_remain_wrong' does not depend on any axioms
'Madhyamaka.Ch27V30.candidate_true_if_exact' depends on axioms: [propext]
'Madhyamaka.Ch27V30.qualified_and_permitted_can_still_be_wrong' does not depend on any axioms
EXIT=0
d66072e71cf5c414cffbe996a2534d36e493f817
34215bcde2c3eb4bbf58853dedcccd070d6123b97f390e637f74e84698b64b88  Ch27V30.lean
```

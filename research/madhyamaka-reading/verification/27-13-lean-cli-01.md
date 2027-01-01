# 27.13 — Lean CLI 実検査（#426、2027-01-02 01:00 JST）

- 公式配布アーカイブ SHA-256 を固定値 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 と照合成功。Lean v4.30.0-rc2 commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。
- [入力](../lean/Ch27V13.lean)（[固定ソース](https://github.com/itakura-hidetoshi/KuuOS/blob/f98e8b0d587f8a1bb0ce3ed325e4ba6db5d445eb/research/madhyamaka-reading/lean/Ch27V13.lean)）Git blob `65bf22a0a7db1f8ce8831facb0fa0367f2529f16`、SHA-256 `b895ec9e3366e18a46b070f7b90f08929dcd216f38a446fedd278492423a939b`。コミット後再取得内容一致。
- 初版46定理候補は文脈別の健全性例でタクティク構文エラー。講評の依存条件と成立障害の分離を8定理追加、健全性例を cases/simp に修正。最終 `lean -DwarningAsError=true Ch27V13.lean` 終了0。
- 54定理、無公理依存47、propext 5、標準3公理2。新規公理、sorry/admit、native_decide なし。実Lean CLI、独立runnerや本体CIではない。

```text
"4.30.0-rc2"
'Madhyamaka.Ch27V13.positive_iff' does not depend on any axioms
'Madhyamaka.Ch27V13.negative_iff' does not depend on any axioms
'Madhyamaka.Ch27V13.conflict_iff' does not depend on any axioms
'Madhyamaka.Ch27V13.missing_iff' does not depend on any axioms
'Madhyamaka.Ch27V13.status_exhaustive' depends on axioms: [propext]
'Madhyamaka.Ch27V13.positive_sound' does not depend on any axioms
'Madhyamaka.Ch27V13.negative_sound' does not depend on any axioms
'Madhyamaka.Ch27V13.sound_no_conflict' does not depend on any axioms
'Madhyamaka.Ch27V13.complete_no_missing' does not depend on any axioms
'Madhyamaka.Ch27V13.sound_complete_classical' does not depend on any axioms
'Madhyamaka.Ch27V13.no_pos_under_complete' does not depend on any axioms
'Madhyamaka.Ch27V13.missing_sound_true' does not depend on any axioms
'Madhyamaka.Ch27V13.missing_sound_false' does not depend on any axioms
'Madhyamaka.Ch27V13.missing_does_not_fix_truth' does not depend on any axioms
'Madhyamaka.Ch27V13.merge_comm' does not depend on any axioms
'Madhyamaka.Ch27V13.merge_assoc' does not depend on any axioms
'Madhyamaka.Ch27V13.merge_idem' does not depend on any axioms
'Madhyamaka.Ch27V13.merge_left_info' depends on axioms: [propext]
'Madhyamaka.Ch27V13.merge_right_info' depends on axioms: [propext]
'Madhyamaka.Ch27V13.info_trans' does not depend on any axioms
'Madhyamaka.Ch27V13.merge_sound' depends on axioms: [propext]
'Madhyamaka.Ch27V13.complete_higher_info' does not depend on any axioms
'Madhyamaka.Ch27V13.conflict_persists' does not depend on any axioms
'Madhyamaka.Ch27V13.merge_missing_left' does not depend on any axioms
'Madhyamaka.Ch27V13.merge_positive_negative' does not depend on any axioms
'Madhyamaka.Ch27V13.empty_to_positive' does not depend on any axioms
'Madhyamaka.Ch27V13.empty_to_conflict' does not depend on any axioms
'Madhyamaka.Ch27V13.flip_involution' does not depend on any axioms
'Madhyamaka.Ch27V13.flip_positive_negative' does not depend on any axioms
'Madhyamaka.Ch27V13.flip_conflict' does not depend on any axioms
'Madhyamaka.Ch27V13.flip_missing' does not depend on any axioms
'Madhyamaka.Ch27V13.invalid_frame_no_view' does not depend on any axioms
'Madhyamaka.Ch27V13.no_positive_negative_support_not_both' does not depend on any axioms
'Madhyamaka.Ch27V13.both_warrant_requires_components' does not depend on any axioms
'Madhyamaka.Ch27V13.neither_warrant_requires_frame' does not depend on any axioms
'Madhyamaka.Ch27V13.no_warrants_even_with_frame' does not depend on any axioms
'Madhyamaka.Ch27V13.rejected_all_with_excluded_middle' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V13.rejected_first_not_negative_truth' does not depend on any axioms
'Madhyamaka.Ch27V13.lack_components_neither_independent' does not depend on any axioms
'Madhyamaka.Ch27V13.joint_separate' does not depend on any axioms
'Madhyamaka.Ch27V13.separate_joint_of_common' does not depend on any axioms
'Madhyamaka.Ch27V13.separate_not_joint' does not depend on any axioms
'Madhyamaka.Ch27V13.scoped_conflict_impossible' does not depend on any axioms
'Madhyamaka.Ch27V13.different_scopes_sound' depends on axioms: [propext]
'Madhyamaka.Ch27V13.logical_noncontradiction' does not depend on any axioms
'Madhyamaka.Ch27V13.logical_excluded_middle' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V13.both_and_neither_not_equiv' does not depend on any axioms
'Madhyamaka.Ch27V13.neither_dependency_requires_proof' does not depend on any axioms
'Madhyamaka.Ch27V13.all_views_blocked_under_dependencies' does not depend on any axioms
'Madhyamaka.Ch27V13.obstacle_refutes' does not depend on any axioms
'Madhyamaka.Ch27V13.no_support_not_obstacle' does not depend on any axioms
'Madhyamaka.Ch27V13.both_unsupported_and_blocked' does not depend on any axioms
'Madhyamaka.Ch27V13.proved_obstacle_precludes_sound_support' does not depend on any axioms
'Madhyamaka.Ch27V13.no_obstacle_not_support' does not depend on any axioms
EXIT=0
65bf22a0a7db1f8ce8831facb0fa0367f2529f16
b895ec9e3366e18a46b070f7b90f08929dcd216f38a446fedd278492423a939b  Ch27V13.lean

```

別途JS全列挙：2真理値×4証拠状態＝8組（健全かつ完全2）、16結合対（相異なる単方向証拠から衝突2）、64三重組、共通枠組み真偽×全16見解支持表＝32組（枠組み不成立16、肯定否定とも支持なしでも非共が支持される2）。三文脈の支持集合対64、両側非空だが共通文脈なし12。361判定、不一致0。有限証拠モデルの範囲。

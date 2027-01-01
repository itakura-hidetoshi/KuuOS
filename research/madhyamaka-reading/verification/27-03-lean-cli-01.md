# 27.3 Lean CLI 実行証拠（第416回）

- Lean 4.30.0-rc2 release、commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。公式配布アーカイブ SHA-256 照合 OK。
- コマンド: `lean -DwarningAsError=true Ch27V03.lean`
- source commit: `1f616c833426e90e6cba0dc4f3ef88c10ea996fa`
- Git blob: `b8825139ea4b4bacc180962adda09bb1fe460ea4`、SHA-256: `cfd6b6928629a9ae959fea621a69706c1eba68708e982132169fe4aa9f5c6615`、固定 commit 読み戻しと同一内容。
- 初回 rewrite の β 簡約不足、追加反例の Decidable 展開不足を修正し、最終ファイルで再実行。終了コード0。
- 公理集計: {"none":34,"Classical.choice":2,"Quot.sound":1,"propext+Quot.sound":5,"propext+Classical.choice+Quot.sound":1,"propext+Classical.choice":1}。最終44件。禁止公理・sorry等なし。
- 次は27.4。

```text
"4.30.0-rc2"
'Madhyamaka.Ch27V03.observation_difference' does not depend on any axioms
'Madhyamaka.Ch27V03.time_difference' does not depend on any axioms
'Madhyamaka.Ch27V03.same_state_same_key' does not depend on any axioms
'Madhyamaka.Ch27V03.same_state_same_observation' does not depend on any axioms
'Madhyamaka.Ch27V03.factors_constant' does not depend on any axioms
'Madhyamaka.Ch27V03.realized_surjective' does not depend on any axioms
'Madhyamaka.Ch27V03.descent_constant' does not depend on any axioms
'Madhyamaka.Ch27V03.constant_descent' depends on axioms: [Classical.choice]
'Madhyamaka.Ch27V03.descent_iff_constant' depends on axioms: [Classical.choice]
'Madhyamaka.Ch27V03.descent_unique' depends on axioms: [Quot.sound]
'Madhyamaka.Ch27V03.collision_no_descent' does not depend on any axioms
'Madhyamaka.Ch27V03.refine_constant' does not depend on any axioms
'Madhyamaka.Ch27V03.timed_factors' does not depend on any axioms
'Madhyamaka.Ch27V03.same_key_and_time' does not depend on any axioms
'Madhyamaka.Ch27V03.advance_not_self' does not depend on any axioms
'Madhyamaka.Ch27V03.advance_not_equal' does not depend on any axioms
'Madhyamaka.Ch27V03.advance_not_reverse' does not depend on any axioms
'Madhyamaka.Ch27V03.advance_comp' does not depend on any axioms
'Madhyamaka.Ch27V03.path_time' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V03.positive_path_not_equal' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V03.key_persists_on_path' does not depend on any axioms
'Madhyamaka.Ch27V03.continuity_with_change' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V03.missing_witness_not_equality' does not depend on any axioms
'Madhyamaka.Ch27V03.complete_witness_implies_equal' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V03.example_same_key' does not depend on any axioms
'Madhyamaka.Ch27V03.example_different_role' does not depend on any axioms
'Madhyamaka.Ch27V03.example_distinct_states' does not depend on any axioms
'Madhyamaka.Ch27V03.example_continuity' does not depend on any axioms
'Madhyamaka.Ch27V03.example_no_continuity' does not depend on any axioms
'Madhyamaka.Ch27V03.example_no_reverse' does not depend on any axioms
'Madhyamaka.Ch27V03.example_advancing' does not depend on any axioms
'Madhyamaka.Ch27V03.example_severed_advancing' does not depend on any axioms
'Madhyamaka.Ch27V03.example_key_persistent' does not depend on any axioms
'Madhyamaka.Ch27V03.example_untimed_no_descent' does not depend on any axioms
'Madhyamaka.Ch27V03.example_timed_descent' depends on axioms: [propext, Classical.choice]
'Madhyamaka.Ch27V03.example_missing_witness' does not depend on any axioms
'Madhyamaka.Ch27V03.missing_witness_counterexample' does not depend on any axioms
'Madhyamaka.Ch27V03.observation_same_history_varies' does not depend on any axioms
'Madhyamaka.Ch27V03.identity_does_not_require_history' does not depend on any axioms
'Madhyamaka.Ch27V03.joint_injective_recovers_state' does not depend on any axioms
'Madhyamaka.Ch27V03.timed_collision_counterexample' does not depend on any axioms
'Madhyamaka.Ch27V03.adjacent_advancing' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V03.advancing_not_transitive' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V03.no_uniform_history_reconstruction' does not depend on any axioms
EXIT=0
b8825139ea4b4bacc180962adda09bb1fe460ea4
cfd6b6928629a9ae959fea621a69706c1eba68708e982132169fe4aa9f5c6615  Ch27V03.lean

```

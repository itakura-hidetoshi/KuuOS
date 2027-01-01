# 27.15 — Lean CLI 実検査（#428、2027-01-02 03:00 JST）
- 公式配布アーカイブ SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功、Lean v4.30.0-rc2 commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。
- [入力](../lean/Ch27V15.lean)（[固定ソース](https://github.com/itakura-hidetoshi/KuuOS/blob/fc4908eb8e0a611e5a153d11ad96ba27e306079d/research/madhyamaka-reading/lean/Ch27V15.lean)）Git blob 16bb90b9d2049df828e48fe97345a99f34576787、SHA-256 c1965385c969995d70eba07d8f5190e1780b0ca87ffcdbfb6f0835b0e8f96013、再取得一致。
- 初版は BornAt の Decidable 解決3件失敗（終了1）、定義展開後に再実行。最終 `lean -DwarningAsError=true Ch27V15.lean` 終了0。35定理：公理なし29、propext 1、propext+Quot.sound 5。最終版に新規公理・sorry/admit/native_decide なし。独立runner・本体CIではない。

```text
"4.30.0-rc2"
'Madhyamaka.Ch27V15.always_no_birth' does not depend on any axioms
'Madhyamaka.Ch27V15.birth_not_always' does not depend on any axioms
'Madhyamaka.Ch27V15.born_present' does not depend on any axioms
'Madhyamaka.Ch27V15.born_not_never' does not depend on any axioms
'Madhyamaka.Ch27V15.never_no_birth' does not depend on any axioms
'Madhyamaka.Ch27V15.no_birth_not_always' does not depend on any axioms
'Madhyamaka.Ch27V15.no_birth_present_not_always' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V15.fixed_no_change' does not depend on any axioms
'Madhyamaka.Ch27V15.adjacent_fixed' does not depend on any axioms
'Madhyamaka.Ch27V15.fixed_iff_adjacent' does not depend on any axioms
'Madhyamaka.Ch27V15.fixed_observation' does not depend on any axioms
'Madhyamaka.Ch27V15.observed_fixed_of_injective' does not depend on any axioms
'Madhyamaka.Ch27V15.observed_fixed_on_image' does not depend on any axioms
'Madhyamaka.Ch27V15.fixed_key_change' does not depend on any axioms
'Madhyamaka.Ch27V15.persistent_presence_change' does not depend on any axioms
'Madhyamaka.Ch27V15.window_fixed_of_global' does not depend on any axioms
'Madhyamaka.Ch27V15.global_of_covered_window' does not depend on any axioms
'Madhyamaka.Ch27V15.window_not_global' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V15.seen_always_not_always' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V15.invariant_trace' does not depend on any axioms
'Madhyamaka.Ch27V15.stable_alone_not_present' does not depend on any axioms
'Madhyamaka.Ch27V15.invariant_not_fixed' does not depend on any axioms
'Madhyamaka.Ch27V15.trace_not_identity' does not depend on any axioms
'Madhyamaka.Ch27V15.always_in_context_not_independent' does not depend on any axioms
'Madhyamaka.Ch27V15.equal_context_output_not_same_conditions' does not depend on any axioms
'Madhyamaka.Ch27V15.constant_key_not_birth_invariant' does not depend on any axioms
'Madhyamaka.Ch27V15.same_entity_label_different_role' does not depend on any axioms
'Madhyamaka.Ch27V15.role_birth_not_entity_birth' does not depend on any axioms
'Madhyamaka.Ch27V15.same_endpoints_not_fixed' does not depend on any axioms
'Madhyamaka.Ch27V15.all_births_excluded_not_fixed' does not depend on any axioms
'Madhyamaka.Ch27V15.overlap_bridge' does not depend on any axioms
'Madhyamaka.Ch27V15.two_cover_global' does not depend on any axioms
'Madhyamaka.Ch27V15.disjoint_cover_not_global' depends on axioms: [propext]
'Madhyamaka.Ch27V15.generated_then_persistent' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V15.freeze_since_not_unborn' depends on axioms: [propext, Quot.sound]
EXIT=0
16bb90b9d2049df828e48fe97345a99f34576787
c1965385c969995d70eba07d8f5190e1780b0ca87ffcdbfb6f0835b0e8f96013  Ch27V15.lean
```

有限検査（JavaScript）：4時点の16二値履歴、各履歴の全16×16観測窓対、窓の全被覆・局所定数・交差からの全体定数を確認。4192検査失敗0。非生起だが全時点成立でない4履歴、両端一致でも変化6、定数鍵が変化を隠す14、分離された完全被覆で局所定数だが大域非定数28例、共通点のある完全被覆かつ局所定数130例は全て大域定数。出生後持続3履歴、同一期間で常に真の文脈と常に偽の文脈の対1組。有限合成例であり無限全体の経験的証明ではない。

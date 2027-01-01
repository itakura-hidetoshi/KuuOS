# 27.14 — Lean CLI 実検査（#427、2027-01-02 02:00 JST）

- 公式配布アーカイブ SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功。Lean v4.30.0-rc2 commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。
- [入力](../lean/Ch27V14.lean)（[固定ソース](https://github.com/itakura-hidetoshi/KuuOS/blob/f896a2854f30e4ea9f524fe2c0ecc19638e9a1f9/research/madhyamaka-reading/lean/Ch27V14.lean)）Git blob a9199082c5de35b4334fd5b6cadc3383cc136606、SHA-256 f8ff133d02693b9598a252338d2dddbedd6b83c108212b1d94ba3acbc35566a8。再取得一致。
- 初回は未使用束縛変数2件の警告エラーで終了1、束縛名のみ修正。最終 `lean -DwarningAsError=true Ch27V14.lean` 終了0、31定理、すべて公理依存なし。新規公理・sorry/admit/native_decide なし。実Lean CLIであり独立runner、本体CIではない。

```text
"4.30.0-rc2"
'Madhyamaka.Ch27V14.refuted_pull' does not depend on any axioms
'Madhyamaka.Ch27V14.refuted_push' does not depend on any axioms
'Madhyamaka.Ch27V14.refuted_iff' does not depend on any axioms
'Madhyamaka.Ch27V14.refuted_image' does not depend on any axioms
'Madhyamaka.Ch27V14.missing_coverage' does not depend on any axioms
'Madhyamaka.Ch27V14.missing_reflection' does not depend on any axioms
'Madhyamaka.Ch27V14.all_live_possible' does not depend on any axioms
'Madhyamaka.Ch27V14.no_live_no_possible' does not depend on any axioms
'Madhyamaka.Ch27V14.no_live_all' does not depend on any axioms
'Madhyamaka.Ch27V14.possible_live' does not depend on any axioms
'Madhyamaka.Ch27V14.all_excludes_counterexample' does not depend on any axioms
'Madhyamaka.Ch27V14.same_next_possible' does not depend on any axioms
'Madhyamaka.Ch27V14.same_next_all' does not depend on any axioms
'Madhyamaka.Ch27V14.same_next_iff_tests' does not depend on any axioms
'Madhyamaka.Ch27V14.equal_key_not_same_next' does not depend on any axioms
'Madhyamaka.Ch27V14.possible_not_all' does not depend on any axioms
'Madhyamaka.Ch27V14.decoder_injective' does not depend on any axioms
'Madhyamaka.Ch27V14.merge_no_decoder' does not depend on any axioms
'Madhyamaka.Ch27V14.deterministic_unique' does not depend on any axioms
'Madhyamaka.Ch27V14.merge_deterministic' does not depend on any axioms
'Madhyamaka.Ch27V14.reverse_step' does not depend on any axioms
'Madhyamaka.Ch27V14.reverse_involutive' does not depend on any axioms
'Madhyamaka.Ch27V14.converse_exists' does not depend on any axioms
'Madhyamaka.Ch27V14.converse_not_single_valued' does not depend on any axioms
'Madhyamaka.Ch27V14.reverse_not_actual' does not depend on any axioms
'Madhyamaka.Ch27V14.actual_future_not_identified' does not depend on any axioms
'Madhyamaka.Ch27V14.observed_future_not_past' does not depend on any axioms
'Madhyamaka.Ch27V14.refuted_push_support' does not depend on any axioms
'Madhyamaka.Ch27V14.support_cover_of_full' does not depend on any axioms
'Madhyamaka.Ch27V14.support_cover_not_full' does not depend on any axioms
'Madhyamaka.Ch27V14.no_actual_reverse_from_converse_only' does not depend on any axioms
EXIT=0
a9199082c5de35b4334fd5b6cadc3383cc136606
f8ff133d02693b9598a252338d2dddbedd6b83c108212b1d94ba3acbc35566a8  Ch27V14.lean
```

別の有限検査（JavaScript）：2状態から2状態への全4写像と全16述語対64例、16遷移関係と4終点述語を総当たり。支持領域だけの被覆も独立に検査。592検査、失敗0。全域被覆なしで反駁移送失敗2例、反映なし6例、空後続に対する全称の空虚真32状態・述語対、可能だが保証なし16対、同じ定数観測鍵でも異なる後続集合12関係、反例支持領域のみ被覆の非全射・非空支持6例。合成模型であり将来の実状態やC60本体を実測していない。

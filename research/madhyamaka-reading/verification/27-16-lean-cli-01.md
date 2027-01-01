# 27.16 — Lean CLI 実検査（#429、2027-01-02 04:00 JST）
- 公式配布アーカイブ SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功、Lean v4.30.0-rc2 commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc。
- [入力](../lean/Ch27V16.lean)（[固定ソース](https://github.com/itakura-hidetoshi/KuuOS/blob/c59cde28f882ffa58cf7eb3fd77eba7f1001f239/research/madhyamaka-reading/lean/Ch27V16.lean)）Git blob 912784a7183e6d5c9948d9dd1992e404e8c27969、SHA-256 ff94647c3a2e1e530c93cc6c42e425a049a1a63c613a996cfe352ba54c8c0c21、再取得一致。
- 初回の帰納・場合分けで添字付きコンストラクタの束縛名が余分な7箇所を修正。最終 `lean -DwarningAsError=true Ch27V16.lean` 終了0。35定理+命題値写像 historyReach 1宣言の公理検査（無公理依存34、propext+Quot.sound 2）。新規公理・sorry/admit/native_decide なし。実Lean CLI、独立runnerや本体CIでない。

```text
"4.30.0-rc2"
'Madhyamaka.Ch27V16.compose_intro' does not depend on any axioms
'Madhyamaka.Ch27V16.compose_left_cut' does not depend on any axioms
'Madhyamaka.Ch27V16.compose_right_cut' does not depend on any axioms
'Madhyamaka.Ch27V16.compose_assoc' does not depend on any axioms
'Madhyamaka.Ch27V16.compose_mono' does not depend on any axioms
'Madhyamaka.Ch27V16.both_local_no_shared_middle' does not depend on any axioms
'Madhyamaka.Ch27V16.same_mid_key_not_join' does not depend on any axioms
'Madhyamaka.Ch27V16.reach_edge' does not depend on any axioms
'Madhyamaka.Ch27V16.reach_trans' does not depend on any axioms
'Madhyamaka.Ch27V16.reach_mono' does not depend on any axioms
'Madhyamaka.Ch27V16.reach_closed' does not depend on any axioms
'Madhyamaka.Ch27V16.closed_cut' does not depend on any axioms
'Madhyamaka.Ch27V16.cut_characterization' does not depend on any axioms
'Madhyamaka.Ch27V16.empty_reach_eq' does not depend on any axioms
'Madhyamaka.Ch27V16.distinct_linked' does not depend on any axioms
'Madhyamaka.Ch27V16.identical_label_disconnected' does not depend on any axioms
'Madhyamaka.Ch27V16.reach_zero_not_eventful' does not depend on any axioms
'Madhyamaka.Ch27V16.reach_not_symmetric' does not depend on any axioms
'Madhyamaka.Ch27V16.possibility_not_actual' does not depend on any axioms
'Madhyamaka.Ch27V16.exact_time_trace_change' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V16.trace_edge_reach' does not depend on any axioms
'Madhyamaka.Ch27V16.trace_not_fixed_label' does not depend on any axioms
'Madhyamaka.Ch27V16.actual_chain_gives_possible' does not depend on any axioms
'Madhyamaka.Ch27V16.possible_not_given_chain' does not depend on any axioms
'Madhyamaka.Ch27V16.parallel_chains_not_unique' does not depend on any axioms
'Madhyamaka.Ch27V16.endpoint_no_direct_link' does not depend on any axioms
'Madhyamaka.Ch27V16.unequal_type_composition' does not depend on any axioms
'Madhyamaka.Ch27V16.chain_preserves_condition' does not depend on any axioms
'Madhyamaka.Ch27V16.chain_not_preserve_arbitrary' does not depend on any axioms
'Madhyamaka.Ch27V16.historyReach' does not depend on any axioms
'Madhyamaka.Ch27V16.history_append_length' does not depend on any axioms
'Madhyamaka.Ch27V16.identical_endpoint_histories_distinct' does not depend on any axioms
'Madhyamaka.Ch27V16.time_order_not_cause' does not depend on any axioms
'Madhyamaka.Ch27V16.strict_time_no_nonempty_loop' does not depend on any axioms
'Madhyamaka.Ch27V16.reach_time_monotone' does not depend on any axioms
'Madhyamaka.Ch27V16.strict_time_return_impossible' depends on axioms: [propext, Quot.sound]
EXIT=0
912784a7183e6d5c9948d9dd1992e404e8c27969
ff94647c3a2e1e530c93cc6c42e425a049a1a63c613a996cfe352ba54c8c0c21  Ch27V16.lean
```

別経路の有限検査（JavaScript）：3点の全512有向関係、全8点集合、全始終点の閉包カット同値を総当たり。3点中継の二局所支持全64組、2点の可能／実関係の包含81組について到達の包含を検査。計4996検査、失敗0。異点到達1920対、非対称到達720対、閉集合分離1152対、直接辺なしの異点到達384対、両局所支持あるが共通中継なし12、複数中継10、可能到達だが実到達なし54対。合成関係模型であり実データの因果証明、高次経路の完全モデルではない。

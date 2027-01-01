# 27.9 実 Lean CLI 検査 01

- 2027-01-01 21時台 JST。Lean v4.30.0-rc2 (3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc)、公式アーカイブ SHA-256 照合成功。
- コマンド `lean -DwarningAsError=true Ch27V09.lean`。
- [対象ソース](https://github.com/itakura-hidetoshi/KuuOS/blob/b42216dc54b7f8bedd60f765991be4eb55c170cc/research/madhyamaka-reading/lean/Ch27V09.lean)、commit b42216dc54b7f8bedd60f765991be4eb55c170cc、blob 8227ee646a2ac551c7599d2eede3fe369fdda569、SHA-256 056d64fdfc94680ef80c925e2f18ef5aa293cd4429842523dd6cebfcf8e44a8b。読戻し完全一致。
- 初回の未使用変数警告を修復、関係による保存の6定理も追加して再検査。最終終了コード0、45定理、公理なし38、Classical.choice 4、標準3公理3。追加公理・sorry/admit/native_decide なし。
- 研究用単独ファイルであり、Mathlib 全体、独立CI、本番実装を認証したものではない。

```text
"4.30.0-rc2"
'Madhyamaka.Ch27V09.decoder_retains' does not depend on any axioms
'Madhyamaka.Ch27V09.image_decoder' depends on axioms: [Classical.choice]
'Madhyamaka.Ch27V09.image_retains' does not depend on any axioms
'Madhyamaka.Ch27V09.image_decoder_iff' depends on axioms: [Classical.choice]
'Madhyamaka.Ch27V09.decoder_unique_on_image' does not depend on any axioms
'Madhyamaka.Ch27V09.decoder_surjective' depends on axioms: [Classical.choice]
'Madhyamaka.Ch27V09.decoder_surjective_iff' depends on axioms: [Classical.choice]
'Madhyamaka.Ch27V09.decoder_with_default' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V09.retains_identity' does not depend on any axioms
'Madhyamaka.Ch27V09.retain_self_iff_injective' does not depend on any axioms
'Madhyamaka.Ch27V09.retains_of_injective' does not depend on any axioms
'Madhyamaka.Ch27V09.retains_postcompose_key' does not depend on any axioms
'Madhyamaka.Ch27V09.retains_pair' does not depend on any axioms
'Madhyamaka.Ch27V09.retains_composite_implies_first' does not depend on any axioms
'Madhyamaka.Ch27V09.retains_composite_if_second_injective' does not depend on any axioms
'Madhyamaka.Ch27V09.retains_composite_on_image' does not depend on any axioms
'Madhyamaka.Ch27V09.decoder_composite_split' does not depend on any axioms
'Madhyamaka.Ch27V09.decoder_chain' does not depend on any axioms
'Madhyamaka.Ch27V09.separation_persists' does not depend on any axioms
'Madhyamaka.Ch27V09.separation_blocks_decoder' does not depend on any axioms
'Madhyamaka.Ch27V09.separation_blocks_later' does not depend on any axioms
'Madhyamaka.Ch27V09.retain_with_side_information' does not depend on any axioms
'Madhyamaka.Ch27V09.retain_side_iff' does not depend on any axioms
'Madhyamaka.Ch27V09.retain_side_iff_resolves' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V09.no_new_information_from_endpoint' does not depend on any axioms
'Madhyamaka.Ch27V09.no_decoder_from_endpoint_relabel' does not depend on any axioms
'Madhyamaka.Ch27V09.protected_prestate' does not depend on any axioms
'Madhyamaka.Ch27V09.erase_retains_first' does not depend on any axioms
'Madhyamaka.Ch27V09.erase_loses_second' does not depend on any axioms
'Madhyamaka.Ch27V09.no_reconstruct_second' does not depend on any axioms
'Madhyamaka.Ch27V09.retained_side_restores_second' does not depend on any axioms
'Madhyamaka.Ch27V09.noninjective_retention' does not depend on any axioms
'Madhyamaka.Ch27V09.nonempty_equal_endpoint_no_history' does not depend on any axioms
'Madhyamaka.Ch27V09.no_left_inverse_erased' does not depend on any axioms
'Madhyamaka.Ch27V09.no_later_injective_recovery' does not depend on any axioms
'Madhyamaka.Ch27V09.image_not_full_decoder' does not depend on any axioms
'Madhyamaka.Ch27V09.changes_iff_nonconstant' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch27V09.nonidentity_continuation' does not depend on any axioms
'Madhyamaka.Ch27V09.loss_and_variation' does not depend on any axioms
'Madhyamaka.Ch27V09.carries_merger' does not depend on any axioms
'Madhyamaka.Ch27V09.carries_branch' does not depend on any axioms
'Madhyamaka.Ch27V09.carries_comp' does not depend on any axioms
'Madhyamaka.Ch27V09.carries_graph_iff' does not depend on any axioms
'Madhyamaka.Ch27V09.carries_empty_vacuous' does not depend on any axioms
'Madhyamaka.Ch27V09.preserves_nonidentity_relation' does not depend on any axioms
EXIT=0
8227ee646a2ac551c7599d2eede3fe369fdda569
056d64fdfc94680ef80c925e2f18ef5aa293cd4429842523dd6cebfcf8e44a8b  Ch27V09.lean
```

# 27.8 実 Lean CLI 検査 01

- 2027-01-01 20時台 JST。Lean v4.30.0-rc2 (3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc)、公式アーカイブ SHA-256 照合成功。
- コマンド `lean -DwarningAsError=true Ch27V08.lean`。
- [対象ソース](https://github.com/itakura-hidetoshi/KuuOS/blob/28b065e3e5d93f6fc3b9d31aa32d4c213d8b49ec/research/madhyamaka-reading/lean/Ch27V08.lean)、commit 28b065e3e5d93f6fc3b9d31aa32d4c213d8b49ec、blob 33cc1956ae031e7c5d3b40b29e62786ca4916ac9、SHA-256 1d8c8f3a313db7180ed04ea7e62331c8cd850bee5cbb1549bc6d90e16ccdeec8。読戻し完全一致。
- 初回の未使用変数・Decidable 合成失敗、次回の未閉鎖ゴールを修復。有限例の証人を明示して再検査、最終終了コード0。43定理、公理なし36、propext 6、Classical.choice 1。追加公理・sorry/admit/native_decide なし。
- 研究用単独ファイル。mathlib 全体、独立CI、本番実装の認証ではない。

```text
"4.30.0-rc2"
'Madhyamaka.Ch27V08.supported_intro' does not depend on any axioms
'Madhyamaka.Ch27V08.support_mono' does not depend on any axioms
'Madhyamaka.Ch27V08.total_mono' does not depend on any axioms
'Madhyamaka.Ch27V08.functional_restrict' does not depend on any axioms
'Madhyamaka.Ch27V08.section_total' does not depend on any axioms
'Madhyamaka.Ch27V08.section_support' does not depend on any axioms
'Madhyamaka.Ch27V08.total_has_section' depends on axioms: [Classical.choice]
'Madhyamaka.Ch27V08.unique_section_pointwise' does not depend on any axioms
'Madhyamaka.Ch27V08.compatible_section' does not depend on any axioms
'Madhyamaka.Ch27V08.compatible_relax' does not depend on any axioms
'Madhyamaka.Ch27V08.total_nonempty_role' does not depend on any axioms
'Madhyamaka.Ch27V08.no_condition_no_support' does not depend on any axioms
'Madhyamaka.Ch27V08.shared_individual' does not depend on any axioms
'Madhyamaka.Ch27V08.shared_symm' does not depend on any axioms
'Madhyamaka.Ch27V08.shared_self_iff' does not depend on any axioms
'Madhyamaka.Ch27V08.shared_trans_functional' does not depend on any axioms
'Madhyamaka.Ch27V08.graph_total' does not depend on any axioms
'Madhyamaka.Ch27V08.graph_functional' does not depend on any axioms
'Madhyamaka.Ch27V08.graph_supported_iff' does not depend on any axioms
'Madhyamaka.Ch27V08.graph_from_section' does not depend on any axioms
'Madhyamaka.Ch27V08.graph_not_all_roles' does not depend on any axioms
'Madhyamaka.Ch27V08.allBool_total' does not depend on any axioms
'Madhyamaka.Ch27V08.allBool_not_functional' does not depend on any axioms
'Madhyamaka.Ch27V08.two_sections' does not depend on any axioms
'Madhyamaka.Ch27V08.common_role_distinct_conditions' does not depend on any axioms
'Madhyamaka.Ch27V08.local_without_shared' does not depend on any axioms
'Madhyamaka.Ch27V08.shared_nontransitive' does not depend on any axioms
'Madhyamaka.Ch27V08.restriction_destroys_total' does not depend on any axioms
'Madhyamaka.Ch27V08.flip_edge_forward' depends on axioms: [propext]
'Madhyamaka.Ch27V08.flip_edge_backward' depends on axioms: [propext]
'Madhyamaka.Ch27V08.all_pairs_locally_compatible' depends on axioms: [propext]
'Madhyamaka.Ch27V08.local_backward_compatible' depends on axioms: [propext]
'Madhyamaka.Ch27V08.flip_no_fixed' does not depend on any axioms
'Madhyamaka.Ch27V08.flip_no_global' depends on axioms: [propext]
'Madhyamaka.Ch27V08.same_has_global' does not depend on any axioms
'Madhyamaka.Ch27V08.flipOption_involutive' does not depend on any axioms
'Madhyamaka.Ch27V08.flipOption_nonidentity' does not depend on any axioms
'Madhyamaka.Ch27V08.flipOption_fixed' does not depend on any axioms
'Madhyamaka.Ch27V08.nonidentity_has_global' depends on axioms: [propext]
'Madhyamaka.Ch27V08.support_not_identity' does not depend on any axioms
'Madhyamaka.Ch27V08.selection_not_exhaustive' does not depend on any axioms
'Madhyamaka.Ch27V08.two_way_selection_iff' does not depend on any axioms
'Madhyamaka.Ch27V08.two_way_unrestricted_iff' does not depend on any axioms
EXIT=0
33cc1956ae031e7c5d3b40b29e62786ca4916ac9
1d8c8f3a313db7180ed04ea7e62331c8cd850bee5cbb1549bc6d90e16ccdeec8  Ch27V08.lean
```

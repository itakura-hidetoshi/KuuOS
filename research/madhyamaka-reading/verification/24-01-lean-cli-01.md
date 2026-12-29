# MMK 24.1 Lean CLI 証拠

- 2026-12-29 12:00 JST再開。11:00 JSTの環境接続失敗時は未検査・未書込み。
- Lean v4.30.0-rc2, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc, Release x86_64.
- 公式 release archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 を sha256sum -c で検証：OK。
- Source commit 07f268842cf29a3d93c47e58167887440304f20e, blob 35999c4bb71ecc9e470359847abf7893376058f0, SHA256 e762bb0cb2f3f880b8a8bb10da15284f7a7237c6b348762d490181bca754e15b.
- 初回38定理 exit 0、未使用変数2警告。変数名を修正し再実行、最終 exit 0 警告0。sorry/admit/native_decide/新規公理なし。全38定理の公理依存なし。
- 実行: `lean Ch24V01.lean`。GitHub CI は今回実行していない。独立 runner 認証なし。古典読解用の研究ブランチのみ。
- 最終CLI出力:

```text
"4.30.0-rc2"
'Madhyamaka.Ch24V01.supported_absent_when_no_support' does not depend on any axioms
'Madhyamaka.Ch24V01.absent_supported' does not depend on any axioms
'Madhyamaka.Ch24V01.no_support_all_absent' does not depend on any axioms
'Madhyamaka.Ch24V01.exact_support_implies_supported' does not depend on any axioms
'Madhyamaka.Ch24V01.all_absent_stable' does not depend on any axioms
'Madhyamaka.Ch24V01.stable_no_rise' does not depend on any axioms
'Madhyamaka.Ch24V01.stable_no_fall' does not depend on any axioms
'Madhyamaka.Ch24V01.no_rise_fall_stable' does not depend on any axioms
'Madhyamaka.Ch24V01.stable_iff' does not depend on any axioms
'Madhyamaka.Ch24V01.absence_no_events' does not depend on any axioms
'Madhyamaka.Ch24V01.dependent_supported' does not depend on any axioms
'Madhyamaka.Ch24V01.dependent_rise' does not depend on any axioms
'Madhyamaka.Ch24V01.dependent_fall' does not depend on any axioms
'Madhyamaka.Ch24V01.dependent_not_absent' does not depend on any axioms
'Madhyamaka.Ch24V01.dependence_not_no_events' does not depend on any axioms
'Madhyamaka.Ch24V01.constant_present_stable' does not depend on any axioms
'Madhyamaka.Ch24V01.constant_present_not_absent' does not depend on any axioms
'Madhyamaka.Ch24V01.stable_not_absent' does not depend on any axioms
'Madhyamaka.Ch24V01.support_not_sufficient' does not depend on any axioms
'Madhyamaka.Ch24V01.support_not_realized' does not depend on any axioms
'Madhyamaka.Ch24V01.forward_rise' does not depend on any axioms
'Madhyamaka.Ch24V01.forward_no_fall' does not depend on any axioms
'Madhyamaka.Ch24V01.identity_stable' does not depend on any axioms
'Madhyamaka.Ch24V01.stable_restriction' does not depend on any axioms
'Madhyamaka.Ch24V01.rise_extension' does not depend on any axioms
'Madhyamaka.Ch24V01.chain_of_objection' does not depend on any axioms
'Madhyamaka.Ch24V01.no_truth_bridge_not_given' does not depend on any axioms
'Madhyamaka.Ch24V01.missing_not_absent' does not depend on any axioms
'Madhyamaka.Ch24V01.missing_ambiguity' does not depend on any axioms
'Madhyamaka.Ch24V01.no_missing_decoder' does not depend on any axioms
'Madhyamaka.Ch24V01.same_initial_different_law' does not depend on any axioms
'Madhyamaka.Ch24V01.no_law_decoder' does not depend on any axioms
'Madhyamaka.Ch24V01.meta_support_changes' does not depend on any axioms
'Madhyamaka.Ch24V01.meta_support_supported' does not depend on any axioms
'Madhyamaka.Ch24V01.meta_false_absent' does not depend on any axioms
'Madhyamaka.Ch24V01.meta_true_rise' does not depend on any axioms
'Madhyamaka.Ch24V01.meta_true_fall' does not depend on any axioms
'Madhyamaka.Ch24V01.meta_same_initial' does not depend on any axioms
EXIT=0
35999c4bb71ecc9e470359847abf7893376058f0
e762bb0cb2f3f880b8a8bb10da15284f7a7237c6b348762d490181bca754e15b  Ch24V01.lean
```

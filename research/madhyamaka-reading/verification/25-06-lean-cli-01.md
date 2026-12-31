# 25.6 Lean CLI verification 01

- 第386回、2026-12-31 09:00 JST 定時回。Lean 4.30.0-rc2 commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc.
- source commit: 3bf7a6f97da5291dff1b8de01d7ea60488bea575
- source blob: 52d3364d985b1814c6c0c356528825380e7f898b
- source SHA-256: 1f65edd2873fc02efb5aa16ca4f4df53fd0d588ddb2ef58a83a1cd610459820d
- Invocation: lean Ch25V06.lean; exit 0. 初回3種類のBool暗黙引数・decidability誤り、修復後に追加した冗長支持のcast型誤りを修正、最終ファイル再実行。
- 57 theorem 宣言、54 公理依存なし、3 標準3公理。sorry/admit/native_decide、新規公理なし。研究ブランチのみ。

```text
"4.30.0-rc2"
'Madhyamaka.Ch25V06.included_refl' does not depend on any axioms
'Madhyamaka.Ch25V06.included_trans' does not depend on any axioms
'Madhyamaka.Ch25V06.holds_mono' does not depend on any axioms
'Madhyamaka.Ch25V06.family_mono' does not depend on any axioms
'Madhyamaka.Ch25V06.member_holds' does not depend on any axioms
'Madhyamaka.Ch25V06.empty_implies_universal' does not depend on any axioms
'Madhyamaka.Ch25V06.universal_implies_empty' does not depend on any axioms
'Madhyamaka.Ch25V06.universal_iff_empty' does not depend on any axioms
'Madhyamaka.Ch25V06.common_necessary' does not depend on any axioms
'Madhyamaka.Ch25V06.necessary_common' does not depend on any axioms
'Madhyamaka.Ch25V06.necessary_iff_common' does not depend on any axioms
'Madhyamaka.Ch25V06.no_necessity_from_empty' does not depend on any axioms
'Madhyamaka.Ch25V06.hit_excludes_drop' does not depend on any axioms
'Madhyamaka.Ch25V06.survives_iff' does not depend on any axioms
'Madhyamaka.Ch25V06.holds_after_drop_iff' does not depend on any axioms
'Madhyamaka.Ch25V06.cuts_no_holds' does not depend on any axioms
'Madhyamaka.Ch25V06.no_holds_cuts' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V06.cuts_iff' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V06.cut_mono' does not depend on any axioms
'Madhyamaka.Ch25V06.drop_sequential' does not depend on any axioms
'Madhyamaka.Ch25V06.drop_no_creation' does not depend on any axioms
'Madhyamaka.Ch25V06.no_cut_of_empty' does not depend on any axioms
'Madhyamaka.Ch25V06.local_cut_iff' does not depend on any axioms
'Madhyamaka.Ch25V06.local_necessity_iff' depends on axioms: [propext, Classical.choice, Quot.sound]
'Madhyamaka.Ch25V06.global_implies_local' does not depend on any axioms
'Madhyamaka.Ch25V06.either_false' does not depend on any axioms
'Madhyamaka.Ch25V06.either_true' does not depend on any axioms
'Madhyamaka.Ch25V06.either_no_empty' does not depend on any axioms
'Madhyamaka.Ch25V06.either_not_universal' does not depend on any axioms
'Madhyamaka.Ch25V06.either_no_common' does not depend on any axioms
'Madhyamaka.Ch25V06.either_no_necessary' does not depend on any axioms
'Madhyamaka.Ch25V06.either_survives_remove_false' does not depend on any axioms
'Madhyamaka.Ch25V06.either_survives_remove_true' does not depend on any axioms
'Madhyamaka.Ch25V06.either_remove_all' does not depend on any axioms
'Madhyamaka.Ch25V06.false_locally_necessary' does not depend on any axioms
'Madhyamaka.Ch25V06.false_not_globally_necessary' does not depend on any axioms
'Madhyamaka.Ch25V06.both_necessary' does not depend on any axioms
'Madhyamaka.Ch25V06.both_holds_all' does not depend on any axioms
'Madhyamaka.Ch25V06.both_not_at_false' does not depend on any axioms
'Madhyamaka.Ch25V06.same_initial' does not depend on any axioms
'Madhyamaka.Ch25V06.both_dies_remove_false' does not depend on any axioms
'Madhyamaka.Ch25V06.either_both_different_response' does not depend on any axioms
'Madhyamaka.Ch25V06.only_subset_either' does not depend on any axioms
'Madhyamaka.Ch25V06.only_cut_false' does not depend on any axioms
'Madhyamaka.Ch25V06.only_report_misses_survivor' does not depend on any axioms
'Madhyamaka.Ch25V06.lower_certifies' does not depend on any axioms
'Madhyamaka.Ch25V06.upper_refutes' does not depend on any axioms
'Madhyamaka.Ch25V06.lower_upper_not_complete' does not depend on any axioms
'Madhyamaka.Ch25V06.auto_holds' does not depend on any axioms
'Madhyamaka.Ch25V06.changed_family_defeats_cut' does not depend on any axioms
'Madhyamaka.Ch25V06.cover_forward' does not depend on any axioms
'Madhyamaka.Ch25V06.cover_backward' does not depend on any axioms
'Madhyamaka.Ch25V06.cover_iff' does not depend on any axioms
'Madhyamaka.Ch25V06.two_way_coverage' does not depend on any axioms
'Madhyamaka.Ch25V06.redundancy_same' does not depend on any axioms
'Madhyamaka.Ch25V06.redundancy_distinct' does not depend on any axioms
'Madhyamaka.Ch25V06.only_not_cover' does not depend on any axioms
EXIT=0
52d3364d985b1814c6c0c356528825380e7f898b
1f65edd2873fc02efb5aa16ca4f4df53fd0d588ddb2ef58a83a1cd610459820d  Ch25V06.lean

```

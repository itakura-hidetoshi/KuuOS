# 03.04 Lean Web 検査記録

- 2026-12-09 JST。[Ch03V04Designation.lean](../lean/Ch03V04Designation.lean)、70行、2,437 UTF-8 bytes。
- SHA-256: `ba0bd7e113d1bfffc04e4e2183c599ef1ea5aa8d27adc86c870e5cc1c384286f`。Git blob: `6de9ab0e935b26e2c8d8503337092edf12decf7f`。
- [Lean Web](https://live.lean-lang.org/) の Latest Mathlib / Lean v4.37.0-rc2。エディタからコピーし直して入力と全文一致。別に SHA-256 と Git blob を算出。
- 修正後の Infoview ファイル末尾 71:0、All Messages は情報8件、警告・エラーなし。`EOF Ch03V04` を観測。CLI・独立CIは未実行、ブラウザ終了コードなし。
- 初稿は `simp` による `propext` 依存を出力した。最終版では直接証明に置き換え、先行証拠は実際に異なる二つの履歴を構成し再検査。
- `#print axioms` は最終版の次の7件すべてで公理依存なし。コードに `sorry`、`admit`、新規公理なし。

- `Madhyamaka.Ch03V04.same_capacity_two_outcomes`
- `Madhyamaka.Ch03V04.facing_not_sufficient`
- `Madhyamaka.Ch03V04.capacity_with_no_current_name`
- `Madhyamaka.Ch03V04.designation_tracks_occurrence`
- `Madhyamaka.Ch03V04.same_name_different_prior`
- `Madhyamaka.Ch03V04.post_event_report_not_prior`
- `Madhyamaka.Ch03V04.earlier_observation_not_excluded`

合成模型であり、古典の解釈、現実の視覚、先行原因の有無を証明したものではない。

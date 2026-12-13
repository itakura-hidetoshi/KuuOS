# 09.12-lean-web-01

- 対象: [Ch09V12ScopedTemporalRefutation.lean](../lean/Ch09V12ScopedTemporalRefutation.lean)
- Lean Web: v4.37.0-rc2、MathlibDemo 環境。2026-12-13 JST。
- Lean Web MathlibDemo.lean EOF 121:0; All Messages 10 info, 0 warning, 0 error
- エディタ内容全体をコピーし、検査入力と完全一致。UTF-8 4834 bytes、LF 120、末尾LFあり。
- Git blob: `181757caf8754eab6244a0dc36656da7a71bbb7a`
- SHA-256: `9f6e37d23cdb532012ded40869876febfba1e2a5d989d8696fbbafdaf30e2d34`
- `#print axioms` の出力（下記はいずれも依存公理なし）:

- L111: `Ch09V12.bounded_refutation`
- L112: `Ch09V12.refutation_needs_coverage`
- L113: `Ch09V12.listed_refutations_do_not_cover_unmapped_domain`
- L114: `Ch09V12.a_missing_report_is_not_a_refutation`
- L115: `Ch09V12.temporal_roles_can_coexist_with_no_fixed_hypothesis`
- L116: `Ch09V12.lineage_link_does_not_require_matching_labels`
- L117: `Ch09V12.matching_labels_do_not_supply_lineage_link`
- L118: `Ch09V12.exclude_under_scoped_cover`
- L119: `Ch09V12.identical_logs_do_not_determine_subject_hypothesis`
- L120: `Ch09V12.later_attribution_can_match_an_earlier_actor`

観測結果はブラウザでの単体検査に限定。CLI終了コード、独立CI、空OS統合検査なし。時系列の網羅性と個別の否定根拠は仮定として明示し、中論の文献的・哲学的主張の証明にはしない。

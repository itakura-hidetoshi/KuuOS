# 20.14 Lean Web 単体検査

- 2026-12-19 JST。Lean Web「Latest Mathlib with Lean v4.38.0-rc1」、MathlibDemo.lean / All Messages。
- 初回は展開順で CarryAt が残り Decidable 合成に失敗。ResultAt を先に展開して修正。最終版は情報10件、エラー・警告なし、全件公理依存なし。
- エディター全文を読み戻し、検査入力と一致。UTF-8 3758 bytes、SHA-256 `1985b387b98f5c4cbb296ebc38612a977e8394f9b9a096f384ff2113cb9e7978`、Git blob `d476e46911c315ce6c387f5e73b1eab2ed16faef`。
- ブラウザー単体検査のみ。CLI終了コード・独立CI・本番実行は未観測。本文や解釈の証明ではない。

- `Madhyamaka.Ch20V14.two_segments_need_a_shared_carrier`：公理依存なし。
- `Madhyamaka.Ch20V14.matrix_coverage_does_not_prove_absence`：公理依存なし。
- `Madhyamaka.Ch20V14.both_conditions_matter_in_chain`：公理依存なし。
- `Madhyamaka.Ch20V14.all_rows_iff_all_columns`：公理依存なし。
- `Madhyamaka.Ch20V14.one_row_not_same_column`：公理依存なし。
- `Madhyamaka.Ch20V14.one_column_not_same_row`：公理依存なし。
- `Madhyamaka.Ch20V14.earlier_birth_not_always_loss`：公理依存なし。
- `Madhyamaka.Ch20V14.neither_run_has_present_result`：公理依存なし。
- `Madhyamaka.Ch20V14.same_prefix_different_later_conditions`：公理依存なし。
- `Madhyamaka.Ch20V14.mediated_result_without_direct_overlap`：公理依存なし。

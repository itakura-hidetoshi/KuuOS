# 09.11 合成Lean単体検査

- 検査日：2026-12-13 JST。
- 対象：[Ch09V11ScopeAndAttribution.lean](../lean/Ch09V11ScopeAndAttribution.lean) の完全な本文。4,615 UTF-8 バイト、LF 119。
- SHA-256：`480c3e7a6a9e46531564823666f77ce8495bc3b61263a87bd8235f9a586ac29a`。Git blob：`a14d682b17d03f18bc2b7c667ebc0ffc41b2c24e`。
- 実行：Lean Web MathlibDemo.lean EOF 120:0; All Messages 11 info, 0 warning, 0 error。ブラウザ上の選択は Lean v4.37.0-rc2。最終エディタの完全コピーを検査入力と照合。
- `#print axioms`：次の11宣言はいずれも依存公理なし。

- `Ch09V11.step_of_local_conditions`
- `Ch09V11.no_intrinsic_no_taking_under_hypothesis`
- `Ch09V11.conventional_event_without_intrinsic`
- `Ch09V11.occurrence_without_conventional_attribution`
- `Ch09V11.attribution_indicator_without_occurrence`
- `Ch09V11.event_and_intrinsic_do_not_supply_link`
- `Ch09V11.same_report_different_occurrence`
- `Ch09V11.unreported_occurrence`
- `Ch09V11.biconditional_alone_leaves_both_cases`
- `Ch09V11.dependent_negation_from_separate_premise`
- `Ch09V11.same_report_and_attribution_different_hypothesis`

暫定版の `decide` は未展開の命題について決定可能性を解決できず失敗した。最終版では具体的なブールの異なる構成子の排反を直接用い、修正後の全文を再検査した。上記件数は最終出力のみ。

Webの単体検査であり、CLIの終了コード、独立CI、KuuOS固定Leanでのビルド、外部妥当性の検証はない。龍樹の主張、知覚の機序、我の存在・不存在そのものは検査対象外。

# 04.05 合成模型の検査記録

- 2026-12-10 01時台 JST。Lean Web / Latest Mathlib、v4.37.0-rc2。
- 貼り戻しで最終ソースの一致を確認。EOF `MathlibDemo.lean:159:0`、All Messages 情報13・警告0・エラー0。最終13宣言すべて公理依存なし。
- 158行、UTF-8 5944 bytes。SHA-256 `0871c6efeab15e3ffe1e82aa074cf89c07dbe3e12cb39283a3cb8ea96f6d63b5`、Git blob `f835fcb993564e498353f9b442943503fdb98681`。ブラウザ計算と別のハッシュ計算が一致。
- 初版6宣言と、「何況」・場合分けを加えた9宣言版の出力を確認。網羅性を加えた途中版にはエラーが出た。網羅性の選択肢の名前を改め、活性と寄与の対照を追加した最終版で再検査。
- CLI終了コード、KuuOS固定ツールチェーンでのLake検査、別runner CIは未取得・未実施。第五偈や現実の因果についての証明ではない。

- `ExclusionNotCauseless.two_exclusions_leave_relational_cause`：公理依存なし。
- `ExclusionNotCauseless.same_listing_opposite_finite_cause_judgment`：公理依存なし。
- `ExclusionNotCauseless.law_and_effect_exclude_finite_causelessness`：公理依存なし。
- `ExclusionNotCauseless.relational_example_satisfies_law`：公理依存なし。
- `ExclusionNotCauseless.unknown_not_finite_exclusion`：公理依存なし。
- `ExclusionNotCauseless.support_and_two_exclusions_coexist`：公理依存なし。
- `ExclusionNotCauseless.each_prior_case_can_leave_conditional_explanation`：公理依存なし。
- `ExclusionNotCauseless.a_fortiori_requires_implication`：公理依存なし。
- `ExclusionNotCauseless.failed_easier_without_bridge_allows_harder`：公理依存なし。
- `ExclusionNotCauseless.same_exclusions_different_coverage`：公理依存なし。
- `ExclusionNotCauseless.matching_observation_not_matching_law`：公理依存なし。
- `ExclusionNotCauseless.activation_and_effect_do_not_fix_contribution`：公理依存なし。
- `ExclusionNotCauseless.no_effect_under_contributor_coverage`：公理依存なし。

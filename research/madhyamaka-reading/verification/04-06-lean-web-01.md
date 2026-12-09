# 04.06 合成模型の検査記録

- 2026-12-10 02時台 JST。Lean Web / Latest Mathlib、v4.37.0-rc2。
- エディタとの貼り戻し一致を観測。EOF `MathlibDemo.lean:152:0`。All Messages 情報14、警告0、エラー0。最終14宣言すべて公理依存なし。
- 151行、UTF-8 6280 bytes。SHA-256 `01172548aaf352383b8f98a0a88a3f88246a1c6e00ee1e229d1c15cac8c9066f`、Git blob `aee77955f502dadf38f8ee9e4191ad90bf36053d`。ブラウザのハッシュと別の計算結果が一致。
- 初版の7件から比較軸の束縛、別経路と部分／全体の計数、可能性・起動・成功・結果への結合を追加し、最終版を再検査した。
- CLI終了コード、固定KuuOS環境でのLake検査、別runner CI は未取得・未実施。合成模型だけを対象とする。

- `SimilarityCriteria.one_pair_different_similarity_verdicts`：公理依存なし。
- `SimilarityCriteria.similar_in_two_axes_does_not_imply_feasible`：公理依存なし。
- `SimilarityCriteria.formal_difference_does_not_preclude_generation`：公理依存なし。
- `SimilarityCriteria.matching_output_form_and_strength_do_not_transfer_generation`：公理依存なし。
- `SimilarityCriteria.compatibility_not_symmetric`：公理依存なし。
- `SimilarityCriteria.feasibility_and_execution_are_separate`：公理依存なし。
- `SimilarityCriteria.one_unit_and_batch_not_substitutable`：公理依存なし。
- `SimilarityCriteria.fixed_axis_cannot_both_agree_and_disagree`：公理依存なし。
- `SimilarityCriteria.changing_axes_does_not_create_contradiction`：公理依存なし。
- `SimilarityCriteria.matched_inputs_need_process_condition`：公理依存なし。
- `SimilarityCriteria.matching_output_does_not_identify_route`：公理依存なし。
- `SimilarityCriteria.same_agreement_profile_different_feasibility`：公理依存なし。
- `SimilarityCriteria.matching_constituents_not_matching_object_count`：公理依存なし。
- `SimilarityCriteria.feasible_and_invoked_need_success_and_binding`：公理依存なし。

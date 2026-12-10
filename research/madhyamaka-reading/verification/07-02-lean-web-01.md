# 07.02 Lean Web 検査記録

2026-12-11 JST。[最終ソース](../lean/Ch07V02LinkedMarks.lean)：UTF-8 6036 bytes、LF 178。
- Lean Web Latest Mathlib（Lean v4.37.0-rc2）。エディターからのコピーで最終ソース一致、EOF 179:0、All Messages 12 info / 0 warning / 0 error。
- SHA-256：`20e0f43ea77cc8234cf7f7b2649243fb2ae03acaa10d7794794534cd38eecd87`。Git blob：`ecbfb97489c80d5504f19e2cc972b0471d34dc63`。
- 次の12件の `#print axioms` がいずれも依存公理なし。

- `pooling_alternative_branches_is_not_enough`
- `common_prefix_does_not_identify_completion`
- `allowed_ending_does_not_imply_necessary_ending`
- `incomplete_row_can_still_be_marked`
- `missing_does_not_become_obstruction`
- `link_admission_requires_both_certificates`
- `one_row_cannot_have_all_marks`
- `ordered_covers`
- `joined_history_without_a_joint_row`
- `pooling_subjects_is_not_enough`
- `same_subject_and_coverage_are_not_enough`
- `records_agree_but_certification_differs`

初回は6件を確認。量化・接続状態、進行中の履歴、経路混在を追加した。途中で予約語をフィールド名に使ったために構造体の構文エラーと後続エラーが発生し、名称を修正して全件を再検査した。CLI終了コード・固定ツールチェーン・独立CIは取得していない。合成例の検査であり、偈や現実の生成を立証するものではない。

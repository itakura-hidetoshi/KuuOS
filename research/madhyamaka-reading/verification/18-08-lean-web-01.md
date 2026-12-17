# MMK 18.8 Lean Web 単体検査

- 実行日：2026-12-18 JST。
- Lean Web、Latest Mathlib with Lean v4.37.0、エディタ MathlibDemo.lean、All Messages。ブラウザにCLI終了コードなし。独立CIは未実施。
- 最終表示：エラー・警告なし、14件の公理診断。初版の if_pos / if_neg 廃止予定警告は ite_eq_left / ite_eq_right へ変更して再検査。
- コピーで実行対象とソース全文を照合。UTF-8 4140バイト、SHA-256 `9830562a9156eba3424f935054649ef4cf270f0de62138280cc94f9936fc251f`、Git blob `d230b69207dfa4545651e6a2a4b5fd6a1375f28e`。

| 宣言 | 公理 |
| --- | --- |
| `missing_left` | `propext`, `Classical.choice` |
| `missing_right` | `propext`, `Classical.choice` |
| `different_criteria` | `propext`, `Classical.choice` |
| `different_targets` | `propext`, `Classical.choice` |
| `same_scope_opposite` | `propext`, `Classical.choice` |
| `same_scope_same` | `propext`, `Classical.choice` |
| `fit_without_observed_effect` | なし |
| `fit_with_observed_failure` | なし |
| `distinct_labels_same_test` | なし |
| `matched_tests_opposite_conflict` | `propext`, `Classical.choice` |
| `missing_alignment_stays_separate` | `propext`, `Classical.choice` |
| `false_alignment_rejected_by_test` | `propext`, `Classical.choice` |
| `same_test_wrong_revision` | `propext`, `Classical.choice` |
| `agreement_not_truth` | `propext`, `Classical.choice` |

根本偈・注釈の証明、実環境での同値性や来歴の認証ではない。

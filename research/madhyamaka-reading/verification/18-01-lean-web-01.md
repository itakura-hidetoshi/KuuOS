# MMK 18.1 — Lean Web 単体検査 01

2026-12-18 JST。講評反映後、Lean Web Latest Mathlib with Lean v4.37.0 の MathlibDemo.lean の All Messages に情報19件、エラー・警告表示なし。エディタ全体のコピーを入力と照合。CLI終了コード・独立CIは取得していない。

- 対象：[Ch18V01.lean](../lean/Ch18V01.lean)
- UTF-8: 6344 bytes
- Git blob: `4f72eab7caf8d3eed054b62e36614f3da6a1be36`
- SHA-256: `dadbdc5dccbab1bb6de9949698d278f41034bb138f2613aa1e1934fceb348b24`

| 宣言（MMK181） | #print axioms |
|---|---|
| `same_trace_transfers_change` | なし |
| `stable_label_does_not_freeze_basis` | propext |
| `missing_does_not_record_either_side` | なし |
| `same_profile_not_same_link_evidence` | なし |
| `designation_has_no_output_without_support` | なし |
| `designation_with_support` | なし |
| `unchanged_candidate_excludes_same_changing_basis` | propext |
| `different_values_can_share_stability` | propext |
| `calibration_in_other_scope_is_not_transfer` | なし |
| `no_calibration_is_not_authorization` | なし |
| `maintained_designation_with_changing_profile` | propext |
| `named_mark_without_link_is_insufficient` | なし |
| `linked_mark_is_admissible` | なし |
| `baseline_fits_both` | なし |
| `test_distinguishes_only_the_specified_predictions` | なし |
| `changing_property_does_not_require_cessation` | propext |
| `same_values_do_not_identify_records` | なし |
| `matched_presence_transfers_cessation` | なし |
| `constant_stored_property_can_coexist_with_cessation` | なし |

検査対象は二時点の合成模型と限定的な証拠条件のみ。

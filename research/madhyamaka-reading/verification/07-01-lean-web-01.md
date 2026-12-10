# 07.01 Lean Web 検査記録

- 日付：2026-12-11 JST。対象：[Ch07V01MarksAndTrace.lean](../lean/Ch07V01MarksAndTrace.lean)、UTF-8 5188 bytes、LF 153。
- 検査：Lean Web（Latest Mathlib、Lean v4.37.0-rc2）。最終ソースを入力し、コピーで全ソース一致を照合。EOF 154:0、All Messages は info 14、warning 0、error 0。
- SHA-256: `9b73f5f49922097b4635b103494b72ea70cdbfec92370b54d7435b4aa86b1392`
- Git blob: `f2d0614f332b607b95696f69ee02259ac4f0ea47`
- 結果：全14件の `#print axioms` が依存公理なし。

- `agree_when_extra_present`
- `disagree_when_extra_removed`
- `observed_agreement_under_different_updates`
- `event_can_have_its_own_trace`
- `arrival_matches_arising`
- `coverage_not_transferred_to_transition`
- `marks_exclude_at_same_time`
- `each_mark_occurs`
- `no_time_has_all_marks`
- `exclusion_does_not_prevent_trace_coverage`
- `same_rule_classifies_trace`
- `worlds_share_trace`
- `worlds_disagree_on_hypothesis`
- `no_trace_only_decision`

初回は時点・観測射影の8件を検査。講評に沿って対象と生起の階層、生成規則の差を追加し、上記が最終ソースの再検査結果。CLIの終了コード、正本の固定ツールチェーンでのコンパイル、独立CIは取得していない。根本偈や因果一般の証明ではない。

# 04.04 合成模型の検査記録

- 2026-12-10 00時台 JST。Lean Web / Latest Mathlib、v4.37.0-rc2。
- ファイルを貼り戻しで完全一致確認。EOF `MathlibDemo.lean:138:0`、All Messages は情報11、警告0、エラー0。最終版の11宣言すべてに公理依存なしの表示。
- 137行、UTF-8 5819 bytes。SHA-256 `7c83fe11494ae7400165e05d47731d102ed51e62aa5fd670dd067527d737068a`、Git blob `9cd152380602cf02ce0ab16f6fff16181f620161`。ブラウザのハッシュと別の環境でのハッシュが一致。
- 初版は検査情報6件（うち1件で `propext`）。修正途中で真偽値の場合分けが不足し未解決目標が出た。書換後にその値を場合分けし、最終版は `sorryAx` を含まない。困難を哲学的命題の証明済みに置き換えていない。
- CLI終了コード、固定KuuOSツールチェーンでのLake検査、別runner CI は未取得・未実施。対象は[合成模型](../lean/Ch04V04PriorColorScope.lean)のみ。

- `PriorColorScope.already_excludes_same_interval_onset`：公理依存なし。
- `PriorColorScope.not_in_candidate_can_be_new`：公理依存なし。
- `PriorColorScope.same_prior_different_enabling`：公理依存なし。
- `PriorColorScope.same_onset_different_difference`：公理依存なし。
- `PriorColorScope.holding_context_fixed_embedding_not_outcome`：公理依存なし。
- `PriorColorScope.holding_embedding_fixed_presence_can_vary`：公理依存なし。
- `PriorColorScope.no_onset_does_not_exclude_maintenance_dependency`：公理依存なし。
- `PriorColorScope.same_unembedded_candidates_distinct_selected_outcome`：公理依存なし。
- `PriorColorScope.selective_without_unique_outcome`：公理依存なし。
- `PriorColorScope.equal_non_inherence_different_eligible_sets`：公理依存なし。
- `PriorColorScope.equal_display_does_not_identify_retained_token`：公理依存なし。

# 第45回 合成模型の検査

- 対象：[Ch03V06MutualSupport.lean](../lean/Ch03V06MutualSupport.lean)、UTF-8 2,207 bytes（末尾 LF を含む）。
- Git blob: `42ba3d7ddb4b56e28f803cf092bfcd92e3c85502`
- SHA-256: `9f58bf469708bf3b77b408db65233c7673707a966452e74a5a58f9db070f925e`
- 実行：Lean Web; Latest Mathlib; EOF 59:0; All Messages 6 info, 0 warning, 0 error。入力後にエディタからコピーした内容と照合し、末尾と全メッセージを観測。ブラウザ検査にプロセス終了コードはない。初回のページ表示は遅延したが、同じページが利用可能になった後にモデルを検査した。

全6定理について `#print axioms` は公理への依存なしを報告。

- `Madhyamaka.Ch03V06.mutual_support_transfers_negation`
- `Madhyamaka.Ch03V06.same_scope_exhaustion`
- `Madhyamaka.Ch03V06.shared_relation_support`
- `Madhyamaka.Ch03V06.full_model_all_roles`
- `Madhyamaka.Ch03V06.empty_model_body_without_roles`
- `Madhyamaka.Ch03V06.one_direction_not_enough`

空OSの固定 Lean、外部CI、本番動作は検査していない。対象は合成模型であり、『中論』全体やその解釈、現実の認識過程は証明していない。

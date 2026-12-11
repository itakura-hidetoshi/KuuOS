# 07-11 合成模型の検査記録

- 対象: [Ch07V11ScopedContact.lean](../lean/Ch07V11ScopedContact.lean)、LF 115行、3,971 bytes。
- [Lean Web](https://live.lean-lang.org/) Latest Mathlib、Lean v4.37.0-rc2。最終入力をエディタから再コピーして完全一致を確認。末尾116:0、All Messages は情報11・警告0・エラー0。
- 先行7件の模型に、講評を受け、許容文脈内の到達可能性と、時間差のある対象・来歴・順序照合を各2件追加。最終版を再検査した。
- SHA-256: `3fd42fb9f88b6eee94ebd28e8bc3ddd0f89e70467822190c65bf37b3dc3091e8`
- Git blob: `1b56a2474d66b0b3c20e21042787c2928cf2668d`
- シェルの終了コード、独立CI、KuuOS全体ビルドは未取得・未実行。

全11定理で `#print axioms` の観測は依存公理なし。
- `Madhyamaka.Ch07V11.no_contact_candidate_without_arrival`
- `Madhyamaka.Ch07V11.emission_before_arrival`
- `Madhyamaka.Ch07V11.common_forming_label_different_eligibility`
- `Madhyamaka.Ch07V11.contact_not_sufficient_for_change`
- `Madhyamaka.Ch07V11.no_arrival_not_no_change`
- `Madhyamaka.Ch07V11.different_instants_cannot_join`
- `Madhyamaka.Ch07V11.different_targets_cannot_join`
- `Madhyamaka.Ch07V11.not_arrived_now_but_may_arrive`
- `Madhyamaka.Ch07V11.blocked_in_all_allowed_frames`
- `Madhyamaka.Ch07V11.delay_with_matching_lineage`
- `Madhyamaka.Ch07V11.same_target_and_order_wrong_lineage`

検査は合成モデルのみ。本文、物理的な作用、実環境での操作の成功を認証しない。

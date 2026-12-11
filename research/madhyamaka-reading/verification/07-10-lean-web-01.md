# 07-10 合成模型の検査記録

- 対象: [Ch07V10LampTransition.lean](../lean/Ch07V10LampTransition.lean)、LF 107行、3,741 bytes。
- 実行: [Lean Web](https://live.lean-lang.org/)、Latest Mathlib、Lean v4.37.0-rc2。最終ソースを貼り付け、エディタから再コピーして入力テキストの完全一致を確認。末尾 108:0、All Messages で情報9・警告0・エラー0。シェル終了コード、個別CI、KuuOS全体のビルドは未取得・未実行。
- 途中の4件の Decidable 合成エラーは対象の述語を明示展開して解消。その後、暗から非暗への変化の命名を訂正し、二光源の反例を追加して最終版を再検査した。
- SHA-256: `3460bff92e585e60197e17777721ff1e8e59aa4b23507317f111e4302aa111f6`
- Git blob: `63ebf0956271361476621297c12eec09e85dceb0`

## 最終版の公理確認
全9件について `#print axioms` の実出力はいずれも依存公理なし。
- `Madhyamaka.Ch07V10.clearing_requires_prior_dark`
- `Madhyamaka.Ch07V10.clearing_requires_present_no_dark`
- `Madhyamaka.Ch07V10.same_now_distinct_transition`
- `Madhyamaka.Ch07V10.no_now_only_detector`
- `Madhyamaka.Ch07V10.cross_place_not_clearing`
- `Madhyamaka.Ch07V10.same_transition_different_dependence`
- `Madhyamaka.Ch07V10.no_trace_only_attribution`
- `Madhyamaka.Ch07V10.non_dark_maintenance_not_clearing`
- `Madhyamaka.Ch07V10.redundant_lamp_supplies_and_suffices_but_not_necessary`

上記は合成模型だけの検査であり、『中論』本文・光の物理的作用・因果関係を証明しない。

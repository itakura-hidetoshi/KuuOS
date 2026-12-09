# 第46回 合成模型の検査

- 対象：[Ch03V07RouteDependence.lean](../lean/Ch03V07RouteDependence.lean)、UTF-8 1,828 bytes（末尾 LF を含む）。
- Git blob: `953a6a55b01b26ba1383592c25fbdc590f11b5a1`
- SHA-256: `10f77156bf3269a40cbde79f2cc6eb3942cb3f72306e1e5a45c8fb328fe1b866`
- 実行：Lean Web; Latest Mathlib; EOF 61:0; All Messages 6 info, 0 warning, 0 error。エディタへの入力とコピーで一致を確認し、末尾・全メッセージを観測。プロセス終了コードは得ていない。最初の5定理を検査後、査読を受け時間の反例を加え、最終版6定理を再検査。

`#print axioms` は全6定理について公理への依存なしを報告。

- `Madhyamaka.Ch03V07.no_output_of_no_required_support`
- `Madhyamaka.Ch03V07.no_output_of_aligned_chain`
- `Madhyamaka.Ch03V07.visual_route_loss_not_global_loss`
- `Madhyamaka.Ch03V07.no_record_does_not_refute_actual`
- `Madhyamaka.Ch03V07.fixed_route_exclusion`
- `Madhyamaka.Ch03V07.no_current_support_does_not_refute_past_supported_output`

原典の解釈、現実の因果・認識機構、空OSの固定 Lean・CI・実行状態の検査ではない。

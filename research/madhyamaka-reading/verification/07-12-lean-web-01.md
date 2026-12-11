# 07-12 合成模型の検査記録

- 対象: [Ch07V12ScopedNonarrival.lean](../lean/Ch07V12ScopedNonarrival.lean)、LF 93行、3,528 bytes。
- [Lean Web](https://live.lean-lang.org/) Latest Mathlib、Lean v4.37.0-rc2。エディタから再取得した文字列が入力と完全一致。末尾94:0。All Messages は情報10・警告0・エラー0。
- 初回のパーサ診断は予約語 `partial` を識別子に使ったことに起因し、`partialReach` に改名して解消。媒介で範囲を限定する対照定理を追加し、講評に沿って個別可能性と共同実現の反例も加え、最終ソースを再検査した。
- SHA-256: `1bbbf81a4481e305bc98c73c0c867530547efc30fcfc63768e1d04b42f70f574`
- Git blob: `59cc14d86e942851432e5fab434e91145f1fad14`
- シェル終了コード、独立CI、リポジトリ全体のビルドは未取得・未実行。

全10件の `#print axioms` は依存公理なし。
- `Madhyamaka.Ch07V12.transfer_within_outside`
- `Madhyamaka.Ch07V12.global_needs_coverage`
- `Madhyamaka.Ch07V12.contrary_effect_refutes_uniformity`
- `Madhyamaka.Ch07V12.same_nonarrival_different_effect`
- `Madhyamaka.Ch07V12.mediated_fixture_blocks_transfer`
- `Madhyamaka.Ch07V12.partial_is_uniform`
- `Madhyamaka.Ch07V12.coverage_is_not_automatic`
- `Madhyamaka.Ch07V12.unknown_not_unreached`
- `Madhyamaka.Ch07V12.scoped_law_can_hold_while_uniformity_fails`

- `Madhyamaka.Ch07V12.individually_possible_not_jointly`

検査対象は合成モデルのみ。『中論』本文・実際の光学・因果を証明しない。

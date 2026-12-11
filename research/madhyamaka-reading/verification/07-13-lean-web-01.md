# 07-13 合成模型の検査記録

- 対象: [Ch07V13OppositionBridge.lean](../lean/Ch07V13OppositionBridge.lean)、LF 99行、3,631 bytes。
- [Lean Web](https://live.lean-lang.org/) Latest Mathlib、Lean v4.37.0-rc2。入力とコピーし直した文字列の完全一致。EOF 100:0、All Messages は情報10・警告0・エラー0。
- 初回の Decidable 合成エラーは `Opp` を明示展開して修復。講評を受けた理由の反転・状態の反例・結合だけを移す橋の反例を加えた最終版で再検査した。
- SHA-256 `ebed613cf300e929d7a30ae57a272777cdffcad4aaa160696f9d18ae630578d2`
- Git blob `12c5f7c0e38fa8a532764b7957baaeeb30ee4a0a`
- シェル終了コード、独立CI、KuuOS全体ビルドは未取得・未実行。

全10件の `#print axioms` が依存公理なし。
- `Madhyamaka.Ch07V13.transfer_both`
- `Madhyamaka.Ch07V13.missing_self_refutes_bundle`
- `Madhyamaka.Ch07V13.other_bridge_does_not_give_self`
- `Madhyamaka.Ch07V13.forward_bridge_not_reversible`
- `Madhyamaka.Ch07V13.symmetric_opposition_not_effect_bridge`
- `Madhyamaka.Ch07V13.blocked_self_keeps_other`
- `Madhyamaka.Ch07V13.same_reason_applies_to_the_reversed_pair`
- `Madhyamaka.Ch07V13.absent_reversed_self_refutes_the_reason`
- `Madhyamaka.Ch07V13.darkness_state_does_not_identify_cover`

- `Madhyamaka.Ch07V13.bundle_bridge_does_not_refute_self`

検査対象は合成模型だけ。原典全体や現実の照明・遮蔽・自己成立を証明しない。

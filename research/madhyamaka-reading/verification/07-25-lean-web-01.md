# 07.25 Lean Web 単体検査

- 検査日：2026-12-12 JST。
- 対象：[Ch07V25ScopedAging.lean](../lean/Ch07V25ScopedAging.lean)。UTF-8 2651 bytes、LF 81個、末尾改行あり。
- SHA-256：`6ed6b68d93bc3072f11a1af015cce38e91925076e52f84a342b0434589e4b7f3`。Git blob：`f7f3f793f21d8b062a0407240e727be80c2eaa06`。
- 実行面：[Lean Web](https://live.lean-lang.org/)、Latest Mathlib、Lean v4.37.0-rc2。エディターからコピーしたテキストと掲載入力の一致を確認。EOF 82:0、全診断で情報7、警告0、エラー0。CLIの終了コードは未取得。
- 7件すべての `#print axioms` は公理なし：`no_exempt_stay_in_scope`、`conditioned_persistence`、`output_stable_while_remaining_changes`、`liability_not_manifest_ending`、`later_end_and_no_unbounded_active`、`scoped_universal_does_not_cover_outside`、`same_current_window_different_later`。
- 講評中の別コードは検査対象外。掲載合成模型の検査であり、哲学的結論、CI、KuuOS固定ツールチェーンの検証ではない。

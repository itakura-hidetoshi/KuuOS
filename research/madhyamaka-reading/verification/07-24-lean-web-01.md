# 07.24 Lean Web 単体検査

- 検査日：2026-12-12 JST。
- 対象：[Ch07V24ScopedCessationPersistence.lean](../lean/Ch07V24ScopedCessationPersistence.lean)。UTF-8 2468 bytes、LF 80個、末尾改行あり。
- SHA-256：`6bdbb2e2a9fb160c3ab63c93867ce2204b8fe878588c238963e873e5e53d96c6`。Git blob：`bee445c8c47d49d18378bbac4cbcdcea122a0d0c`。
- 実行面：[Lean Web](https://live.lean-lang.org/)、Latest Mathlib、Lean v4.37.0-rc2。エディターからコピーしたテキストと掲載入力が一致。EOF 81:0、全診断で情報8、エラー0、警告0。CLIの終了コードは取得していない。
- 8件すべての `#print axioms` が公理なし：`same_scope_exclusion`、`concrete_exclusion`、`aspects_differ_same_object_time_place`、`not_ending_now_but_later`、`no_report_can_coexist_with_ending`、`not_ending_insufficient_for_stay`、`process_and_stay_overlap_same_scope`、`process_is_not_exclusive`。
- 講評に含まれる別コードを実行したのではなく、独立に作成し、同一索引での終了過程の反例を加えた掲載最終版を検査した。CI、KuuOS固定ツールチェーン、哲学の命題は対象外。

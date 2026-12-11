# 07.23 Lean Web 単体検査

- 検査日：2026-12-12 JST。
- 対象：[Ch07V23ScopedPersistence.lean](../lean/Ch07V23ScopedPersistence.lean)。UTF-8 3083 bytes、LF 94個、末尾改行あり。
- SHA-256：`299de45a19a24096d1c4ce36f1eb2b7dde5a0dcbc752a74c9951f5b7b3ea9b7e`。Git blob：`78509223be0f37cbe0d01d10eab186950da8636e`。
- 実行面：[Lean Web](https://live.lean-lang.org/)、Latest Mathlib、Lean v4.37.0-rc2。掲載入力はエディターからコピーしたテキストと同一。EOF 95:0から全診断を確認：情報10、警告0、エラー0。CLIの終了コードは取得していない。
- 10件すべての `#print axioms` が公理なし：`scoped_exclusion`、`exclusion_without_cover`、`no_birth_no_required_stay`、`born_not_enough`、`conditional_continuity`、`continuity_without_unconditional_stay`、`expiry_not_unbirth`、`no_stay_without_birth_by`、`no_new_birth_can_coexist_with_stay`、`mutual_bridges_do_not_force_absence`。
- 初回の文書コメントと、定義越しの `Decidable` の診断を修正し、時点を明示した追加版を再検査。ここで認証したのは掲載した合成Leanファイルのみ。講評に出た別コード、KuuOS固定ツールチェーン、CI、原典の哲学的結論はこの検証に含めない。

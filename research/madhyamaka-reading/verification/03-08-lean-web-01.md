# T1564-03-08 実行検査

- 日付：2026-12-09 JST。Lean Web（https://live.lean-lang.org/）、Latest Mathlib / Lean v4.37.0-rc2。
- 対象：[Ch03V08StructuralTransport.lean](../lean/Ch03V08StructuralTransport.lean)、UTF-8 1,848 bytes、Git blob 6e45ea6667339c79063c9e517efe5d6a4635ac2b、SHA-256 01f5a4fbadb37f3579d62ef91a4a05dc2ffe2bcb338051f1c26d19cdfe4959f9。エディタ全文をコピーして投入内容と一致確認。別途 Git blob と SHA-256 を照合。
- 終点 MathlibDemo.lean:52:0、All Messages は情報5・警告0・エラー0。CLI 終了コードは観測なし。
- `no_target_of_reflected_witness`：`#print axioms` は依存公理なし。
- `no_event_without_local_support`：`#print axioms` は依存公理なし。
- `local_support_can_differ`：`#print axioms` は依存公理なし。
- `forward_map_not_enough`：`#print axioms` は依存公理なし。
- `conditional_occurrence_without_autonomy`：`#print axioms` は依存公理なし。

## 修正履歴と境界

初回はエラー6件。依存型で数値の OfNat が解決しない点と、Prop を Prod に入れた点を、Nat 型注記と Nonempty を使う論理積に修正した。次は Nat.noConfusion の型不一致1件を明示の Nat.succ_ne_self に変更。初回と中間回は合格扱いにしない。

検査は上の合成ファイルのみ。KuuOS の固定本番 toolchain や CI の検査、根本偈・注釈の数学的認証ではない。

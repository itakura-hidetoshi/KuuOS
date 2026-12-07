# 01.02 Lean 単体検査（2026-12-07 JST）

- [対象ソース](../lean/Ch01V02RelativeOther.lean) の Git blob: `8f680ec611f8694ea1823197dd069756709e45b3`。UTF-8 SHA-256: `76c8f482685eab6d84db74f41d077530725f59af5404a5d27dd5fb50b699f480`。
- [Lean Web](https://live.lean-lang.org/) の Latest Mathlib with Lean v4.37.0-rc2 で検査。エディターから元の全文を取り出して照合した。
- 初回（SHA-256 `d77e8ffd49ddf15dbd607eb985c423725d1c94011b0375df489a8d46f1657906`）：41行の `decide` に対し `Decidable (¬ onlyTrueIntrinsic false)` が見つからずエラー1件。該当定理は一時的なエラー回復として `sorryAx` を報告。初回を合格にしない。
- 修正：型を変えず、該当する否定を `false = true` の矛盾から直接導いた。再実行は Info 4件、エラー・警告0件。以下4定理の `#print axioms` 出力はすべて「does not depend on any axioms」。`relative_other_not_object_only`、`no_intrinsic_other_iff`、`lack_at_target_not_enough`、`relation_outlives_intrinsic_witness`。
- プロセス終了コード・署名は表示されない。KuuOS固定版でのLakeビルド、独立CI、本番認証、文献解釈の証明ではない。

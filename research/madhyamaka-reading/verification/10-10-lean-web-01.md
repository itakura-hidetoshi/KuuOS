# 10.10 Lean Web 単体検査

- 実観測日時：2026-12-13 23:00 JST の講義回。2026-12-14 JST に講評受領・記録。
- 対象：[`lean/Ch10V10GroundingNotFit.lean`](../lean/Ch10V10GroundingNotFit.lean)、UTF-8 LF 1,660 B、Git blob `5da14ee18fe848350d11d1babe711c0ad09a8ae6`、SHA-256 `4b9cd7cc7f6dc06ca0d5257f77f4669a911abb71112dc05852af4187f0c6530c`。エディタからコピーした全文を投入ソースに照合。
- Lean Web v4.37.0-rc2、MathlibDemo.lean EOF 56:0、All Messages 5 info・警告0・エラー0。CLI終了コードは取得していない。各 `#print axioms` は次の5定理に依存公理なしと表示。

- `MMK.Ch10V10.no_role_from_unseeded_cycle`
- `MMK.Ch10V10.seed_breaks_derivational_deadlock`
- `MMK.Ch10V10.both_assignments_fit`
- `MMK.Ch10V10.selected_by_fire_value`
- `MMK.Ch10V10.a_unique_fit_is_not_a_seed`

検査は合成モデルの単体検査のみ。教師は報告を論評し独立実行はしていない。KuuOSの固定環境・CI・実際の燃焼・原典解釈の検証ではない。

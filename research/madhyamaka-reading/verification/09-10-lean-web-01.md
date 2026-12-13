# 09.10-lean-web-01 — Lean Web 単体検査

- 2026-12-13 JST。[合成Lean本文](../lean/Ch09V10ConditionAndTaking.lean)、講評反映後の版。
- [Lean Web](https://live.lean-lang.org/) の Latest Mathlib with Lean v4.37.0-rc2。単一エディタ `MathlibDemo.lean` 末尾 104:0、All Messages は 9 info、0 warning、0 error。
- 指定9宣言は `#print axioms` で全て依存公理なし。エディタからの完全再取得が投入本文と一致。UTF-8 4,709 B、LF 103、末尾改行あり。
- Git blob `7a671a96514efa027da33207d8a159a2c562b234`、SHA-256 `335375dcb1828cd513220d05b8f3c1e04888ec2cc69362f50a210d5bcd61bae8`。独立CI、CLI終了コード、プロジェクト全体の検査は未取得。原典の哲学的結論を認証しない。

## 公理診断した宣言（全て空集合）

- `Madhyamaka.Ch09V10.causal_path_is_not_a_direct_edge`
- `Madhyamaka.Ch09V10.early_conditions_do_not_settle_subject_hypotheses`
- `Madhyamaka.Ch09V10.same_basis_cannot_be_both_required_and_optional`
- `Madhyamaka.Ch09V10.contradiction_needs_a_dependence_bridge`
- `Madhyamaka.Ch09V10.removing_one_basis_does_not_remove_alternative_support`
- `Madhyamaka.Ch09V10.earlier_person_need_not_be_earlier_taker`
- `Madhyamaka.Ch09V10.ordinary_taking_does_not_imply_person_requires_that_basis`
- `Madhyamaka.Ch09V10.ancestor_in_a_path_can_coexist_with_an_alternative`
- `Madhyamaka.Ch09V10.unassigned_subject_report_is_neither_assertion_nor_denial`

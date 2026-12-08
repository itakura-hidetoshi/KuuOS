# 02.07 実Lean検査記録

- 実施日：2026-12-08 JST。[対象](../lean/Ch02V07ScopedMutualDependence.lean) 81 行、2614 バイト。
- [Lean Web](https://live.lean-lang.org/) で `Latest Mathlib with Lean v4.37.0-rc2` を選択。各回の入力全文は専用エディタから再コピーして一致を確認。
- R1：8件すべて公理依存なし、エラー0、警告0。SHA-256 `8aedd08881484b25aaab0ae6ef839ff78d9e5bc9608d97811cc486e7c4f681d1`。
- R2：固定点の同値と、観測条件つきの決定を追加。全メッセージ欄の出力は情報10件、エラー0、警告0。以下はすべて `does not depend on any axioms`。
- `Ch02V07.missing_going_blocks_role`
- `Ch02V07.converse_not_forced`
- `Ch02V07.mutual_rules`
- `Ch02V07.mutual_rules_allow_joint_truth`
- `Ch02V07.person_and_role_differ`
- `Ch02V07.unobserved_but_going`
- `Ch02V07.reciprocal_rules_do_not_fix_state`
- `Ch02V07.neither_truth_nor_falsity_from_reciprocal_rules`
- `Ch02V07.reciprocal_iff_fixed`
- `Ch02V07.anchor_determines_pair`
- R2 Git blob `41315ce7584a2047665fb7f66bfb8d9f6686c4c4`、SHA-256 `6a2383259267aa944b78202c52b8519ac5ebd3d271794d8effadfdd62c49c5f4`。
- CLI終了コード、独立CI、KuuOS固定ツールチェーン、哲学的解釈の真偽は対象外。

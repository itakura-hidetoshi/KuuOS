# 02.23 合成模型の実Lean検査

- 日時：2026-12-09 10時台 JST。
- [Ch02V23EventIndexedRole.lean](../lean/Ch02V23EventIndexedRole.lean) UTF-8、LF、84行 / 3018バイト。Git blob `c711e2b0ab62d609bd9a721c46e0132fde150904`、SHA-256 `83ac0b738456f08ac9a1266e01bcf260716e3d4a693a2eec09b8eecdaad857e0`。
- [Lean Web](https://live.lean-lang.org/) Latest Mathlib / Lean v4.37.0-rc2。エディタ全バッファをコピーし、掲載候補との実バイト一致を確認。Infoview末尾 MathlibDemo.lean:85:0、All Messagesは情報10、警告0、エラー0。
- 初稿（blob `2b05627b915e1c26086979fb2e4812c08948e0a2`）は識別子に使用した予約語による構文障害。修正後七定理、粒度の反例追加後九定理、全体に別の二役が存在しても局所の重複を排除しない反例を追加し、全十定理を再検査。
- `#print axioms` は全十定理で公理非依存（名前空間 Madhyamaka.Ch02V23）：
  - `globally_distinct_pair_does_not_prevent_local_collision`
  - `one_group_can_have_two_subevents`
  - `group_boundary_still_rejects_other_group`
  - `separate_of_at_most_one`
  - `at_most_one_of_separate`
  - `same_relation_iff`
  - `shared_person_two_events`
  - `coarse_not_at_most_one`
  - `scoped_at_most_one`
  - `distinct_scoped_roles_same_owner`
- 正本固定ツールチェーン、実行終了コード、別runner独立CIは未観測。古典の解釈や行為の権限を証明していない。

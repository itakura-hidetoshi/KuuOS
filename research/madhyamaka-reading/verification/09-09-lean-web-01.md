# 09.09-lean-web-01 — Lean Web 単体検査

- 2026-12-13 JST。[合成Lean本文](../lean/Ch09V09CoPresenceAndCoActivity.lean)、講評反映後の版。
- [Lean Web](https://live.lean-lang.org/) で Latest Mathlib with Lean v4.37.0-rc2 を使用。単一エディタ `MathlibDemo.lean` の末尾 128:0。All Messages は 9 info、0 warning、0 error。
- 最終版の指定9宣言は `#print axioms` で全て依存公理なし。エディタから完全に再取得して投入本文と一致。UTF-8 5,381 B、LF 127、末尾改行あり。
- Git blob `cbac43486c50ce967b9a7e2194a4c29188629f7b`、SHA-256 `cd66f4ffb4f675c32bb1b89a9db8736addcb2fcaf80a0571de33a6cbb6d7029f`。独立CI、CLI終了コード、プロジェクト全体の検査は未取得。原典の哲学的結論・生理学を認証したものではない。

## 公理診断した宣言（全て空集合）

- `Madhyamaka.Ch09V09.distinct_bearers_can_be_present_without_joint_activity`
- `Madhyamaka.Ch09V09.separate_possibilities_do_not_glue_under_one_slot`
- `Madhyamaka.Ch09V09.joint_option_is_not_current_occurrence`
- `Madhyamaka.Ch09V09.joint_activity_can_have_one_bearer_and_omit_third`
- `Madhyamaka.Ch09V09.joint_witness_from_explicit_combination`
- `Madhyamaka.Ch09V09.distinct_role_names_only_give_distinct_bearers_with_a_bridge`
- `Madhyamaka.Ch09V09.lack_of_observation_is_not_negative_evidence`
- `Madhyamaka.Ch09V09.separate_identifiers_do_not_ensure_co_presence`
- `Madhyamaka.Ch09V09.co_presence_and_joint_option_still_allow_idle_case`

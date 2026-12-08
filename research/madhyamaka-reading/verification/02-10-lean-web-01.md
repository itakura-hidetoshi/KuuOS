# 02.10 実Lean検査記録

- 2026-12-08 JST、[Lean Web](https://live.lean-lang.org/) の `Latest Mathlib with Lean v4.37.0-rc2`。両版とも投入全文を再コピーし一致確認。
- 初版：46行、1809バイト、SHA-256 `07c2ae777190b1d41fab90ac4b458522069426e1566da3a01f3cec725a51d15c`、情報5件（公理依存なし）、警告・エラー0。
- 添削後：[検査対象](../lean/Ch02V10TwoRoles.lean) 60行、2458バイト。SHA-256 `101f50a54dd8584531825c0da60976f225902a0dba970a0d8ba017eedb233068`、Git blob `8d70bf59835da21cfc45a1dfc74126b25605ac5d`。Infoview の All Messages は情報7件、警告・エラー0。`#print axioms` は次の7件すべて公理依存なし。

- `Ch02V10.distinct_role_slots_can_share_step`
- `Ch02V10.separation_from_incompatible_event_predicates`
- `Ch02V10.no_separation_from_two_predicates_alone`
- `Ch02V10.distinct_steps_do_not_force_distinct_sources`
- `Ch02V10.two_evidence_labels_need_not_be_independent`
- `Ch02V10.strict_precedence_separates_events`
- `Ch02V10.two_occurrences_with_one_actor_are_consistent`

ローカルLeanの終了コード、別runner CI、KuuOS固定ツールチェーンでの検査は未取得。合成モデルの検査であり、原典解釈や実環境の検証ではない。

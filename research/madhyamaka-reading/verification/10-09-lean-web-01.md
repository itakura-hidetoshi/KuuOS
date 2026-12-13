# 10.09 — Lean Web 単体検査 01

[最終ソース](../lean/Ch10V09FirstEstablishment.lean) のUTF-8 2,497 B、LF75をエディタから再コピーして照合。Git blob `204dcb8202d6d206b4211beccdfd74ff94e21f4d`、SHA-256 `b7f9c52f3afe0938db9c29af2e750f18c07784f6ce172828bff4a0e216848e30`。Latest Mathlib / Lean `v4.37.0-rc2`、`Lean Web MathlibDemo.lean EOF 76:0; All Messages 9 info, 0 warning, 0 error`。

次の9定理について個別に公理依存なしを観測。
- `Ch10V09FirstEstablishment.ready_object_can_coexist_with_subject`
- `Ch10V09FirstEstablishment.earlier_object_has_no_subject_yet`
- `Ch10V09FirstEstablishment.cannot_establish_from_active`
- `Ch10V09FirstEstablishment.can_recheck_active`
- `Ch10V09FirstEstablishment.recheck_does_not_change_state`
- `Ch10V09FirstEstablishment.another_epoch_allows_establishment`
- `Ch10V09FirstEstablishment.renewed_active_state_has_different_epoch`
- `Ch10V09FirstEstablishment.ready_subject_without_object_is_not_enough`
- `Ch10V09FirstEstablishment.ready_object_without_subject_is_not_enough`

初版の7定理版もEOF 62:0、情報7、警告・エラー0、公理依存なしを観測。入力SHA-256は `3933b15af46fbbc5ba89be79fa3b574748fe15c39247fc85669f3ed4748d6a16`。講評後に時刻模型の2定理を追加したときLeanサーバーが停止したため、一度再読み込みし、同じ最終入力と最終出力を再照合した。講評中の別サンプルコード、CLI終了コード、別runner、CI、正本toolchainはここでの検査対象外。

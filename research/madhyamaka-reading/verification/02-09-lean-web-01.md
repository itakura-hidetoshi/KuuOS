# 02.09 実Lean検査記録

- 2026-12-08 JST。[対象](../lean/Ch02V09RoleDependence.lean) 49 行、1818 バイト。SHA-256 `b8f3c4a60ac2a21c4f776d26df625a4eac5e037c2f6a0086ee6cba02859551d6`、Git blob `55daae47a657dc56d0dcb323de6fdae968ea3a4e`。
- [Lean Web](https://live.lean-lang.org/) の `Latest Mathlib with Lean v4.37.0-rc2`。投入全文を再コピーし、完全一致とSHA-256を確認。All Messages は情報7件、エラー0、警告0。
- `#print axioms` は次の全定理で公理依存なしと表示。

- `Ch02V09.no_act_no_role`
- `Ch02V09.person_can_remain`
- `Ch02V09.dependency_alone_prescribes_no_strict_order`
- `Ch02V09.role_and_use_need_not_have_distinct_events`
- `Ch02V09.named_role_cannot_supply_its_missing_ground`
- `Ch02V09.an_established_role_is_not_independent_permission`
- `Ch02V09.role_does_not_transport_without_new_ground`

ローカルLeanの終了コード、別runner CI、KuuOS固定ツールチェーンでの検査は取得していない。実行したのは合成モデルであり、偈の意味、日常の観察、実環境の権限を認証したわけではない。

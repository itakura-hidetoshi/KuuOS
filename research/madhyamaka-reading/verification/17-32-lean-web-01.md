# MMK 17.32 — Lean Web 単体検査 01

2026-12-17 JST。講評反映後、Lean Web の Latest Mathlib with Lean v4.37.0 のエディタで MathlibDemo.lean の All Messages を確認。情報10件、エラー・警告表示なし。エディタから全体をコピーし、投入した入力と一致。CLI終了コード・独立CIは取得していない。

- 対象：[Ch17V32.lean](../lean/Ch17V32.lean)
- UTF-8: 4469 bytes
- Git blob: `5eba7c3d0db8b0997a256bba421a5617a7f28f77`
- SHA-256: `51c61331cf79b7b7c4cec873cbca6643c5ecaa97c4fe643d391f231c43c0c029`

| 宣言（MMK1732） | #print axioms |
|---|---|
| `same_observation_different_roles` | なし |
| `wrong_target_refuses` | なし |
| `wrong_context_refuses` | なし |
| `wrong_kind_refuses` | なし |
| `performed_without_approval_record` | なし |
| `missing_observation_with_performer_record` | なし |
| `label_alone_has_no_realization_receipt` | なし |
| `same_kind_different_token` | propext |
| `actual_without_certificate_or_authorization` | なし |
| `authorization_without_performance` | なし |

検査範囲は合成模型のみ。中論の哲学的論証や実世界の証拠・権限の認証ではない。

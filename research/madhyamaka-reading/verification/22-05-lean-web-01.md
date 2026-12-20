# 22.5：Lean Web 実検査

2026-12-20 JST。Lean Web v4.38.0-rc2、MathlibDemo.lean のエディタと All Messages。差し替え後、エディタから取得した 3672 バイトが投入ソースと一致。初稿の Decidable 診断と修正途中のレコード記法エラーは合格に含めない。最終稿にエラーや sorryAx なし。CLI 終了コード・リポジトリCIは未観測。

- [検査ソース](../lean/Ch22V05.lean)
- Git blob: `323d7e8dc4e5603dfddba5a9075486b6520c1243`
- SHA-256: `28e4ead9d7026057cceb7c111be7332f45ca6dad5004862683ea2317bba21f9c`

| 宣言 | 公理 |
|---|---|
| `same_key_not_same_provenance` | なし |
| `prior_agent_with_new_role` | なし |
| `prior_agent_not_independent` | なし |
| `missing_registration_observation_with_eligibility` | なし |
| `same_display` | なし |
| `with_prior` | propext |
| `without_prior` | propext |
| `no_prior_test_from_display` | propext |
| `prior_not_sufficient` | propext |
| `wrong_key_not_prior` | propext |
| `scoped_taking_requires_prior` | なし |
| `observed_taking_has_no_such_bridge` | なし |
| `chronology_and_display_without_prior` | propext |

13宣言の有限合成検査。原典の哲学、実行主体の一般理論、実システムの権限は認証しない。

# 07.14 Lean Web 実行記録

- 実施日: 2026-12-11 JST
- 対象: [Ch07V14FirstAndPersistence.lean](../lean/Ch07V14FirstAndPersistence.lean)、LF 76 行、UTF-8 2,494 bytes
- SHA-256: `c51fe96c634f95d6dd31494ea539730cc1c4b55c38330cd8e54cf40bbe2e827a`
- Git blob SHA-1: `da67906831d80eeecd5df9ce66c37f79ad8c3a27`
- 実行: [Lean Web](https://live.lean-lang.org/) の Latest Mathlib with Lean v4.37.0-rc2。実エディタの全文を貼付し、コピーして投入ファイルと同一であることを確認。
- 診断: `MathlibDemo.lean:77:0`。All Messages は info 8 件、warning 0 件、error 0 件。
- 8 宣言それぞれの `#print axioms` が公理依存なしを表示。
  - `Ch07V14.first_lacks_prior_subject`
  - `Ch07V14.prior_subject_of_first_is_distinct`
  - `Ch07V14.persistence_is_not_first`
  - `Ch07V14.distinct_episode_same_label`
  - `Ch07V14.first_in_two_episodes`
  - `Ch07V14.same_label_distinct_subject_is_consistent`
  - `Ch07V14.maintenance_and_new_episode_coexist`
  - `Ch07V14.missing_reading_does_not_determine_prior`
- ブラウザ検査にシェル終了コードはなく、null。固定環境での独立 CI、哲学的命題の証明、実運用の認証ではない。

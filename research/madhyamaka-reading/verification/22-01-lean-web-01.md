# 22.1 Lean Web 単体検査

- 2026-12-20 JST。Lean Web v4.38.0-rc2、MathlibDemo.lean、All Messages。
- [検査ソース](../lean/Ch22V01.lean) 3039 bytes、Git blob `1b09d9ed2bb7255a697764cff281ce79cb0cf7b6`、SHA-256 `9a8313cd520c8670ecb0b47153378e669a379b7a6c57a86a4953d46984de6443`。エディタから読み戻して検査入力と一致。
- 初回は無条件の指定を用いた七宣言を検査。講評後、基礎を外すと指定が消える模型と、未観測でも候補枝が実際には成立し得る例を入れ、再検査した。
- 最終結果: 九宣言の `#print axioms` がすべて公理依存なし。エラー表示なし。ブラウザでの単体型検査であり、CLI終了コード・独立CI・哲学的主張の認証ではない。

- `covered_refuted`: []
- `scoped_claim_refuted`: []
- `designation_survives`: []
- `designation_fails_without_basis`: []
- `no_observed_mode_does_not_refute_candidate`: []
- `inclusion_directed`: []
- `possession_distinct`: []
- `nonidentical_yet_dependent`: []
- `two_branches_cover_only_with_bridges`: []

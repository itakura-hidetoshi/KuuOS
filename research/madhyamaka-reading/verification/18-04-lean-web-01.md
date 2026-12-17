# 18.4｜Lean Web単体検査

2026-12-18 JST。[Lean Web](https://live.lean-lang.org/) v4.37.0（Latest Mathlib / MathlibDemo.lean）。初稿は予約語 from が束縛子に使えず構文エラー、従属する出力も失敗。束縛子 t0 に修正し、講評に沿って持続と観測範囲の反例を加え再実行。最終版の全入力をコピーして照合、All Messages は情報8件のみ、エラー・警告なし。ブラウザ経路で終了コードは不明。CI・宗教的主張の認証ではない。

- [対象ソース](../lean/Ch18V04.lean)
- UTF-8 3008 bytes
- Git blob: `9ef066169c11976057c224674f0cfae1cc30603d`
- SHA-256: `c25c49a6ef9f82c855dad691a9b6da3ef13c2c6d3032d908c5518b7e13fd459b`

| Ch18V04の宣言 | #print axioms |
|---|---|
| `cut_all` | なし |
| `one_cut_can_leave_effect` | なし |
| `present_absence_is_not_future_absence` | なし |
| `missing_record_allows_two_statuses` | なし |
| `cut_does_not_erase_past` | なし |
| `persistent_cut_excludes_future` | なし |
| `cut_now_does_not_supply_persistence` | なし |
| `observed_cut_not_exhaustive` | なし |

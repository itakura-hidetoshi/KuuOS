# 03.02 Lean Web 検査記録

- 2026-12-09 JST。対象 [Ch03V02SelfScope.lean](../lean/Ch03V02SelfScope.lean)、73行、2,412 UTF-8 bytes。
- SHA-256: `7f4e465bf2a36440899b3a5ec3c34ee5f5809989c7e90a47d3f2f03b75d09266`。Git blob: `2ad338c7f75d0d6b94ef175e97983303e0dda35b`。
- [Lean Web](https://live.lean-lang.org/) の Latest Mathlib / Lean v4.37.0-rc2。入力をコピーし直して全文一致を確認。別に同一ソースから SHA-256 と Git blob を算出。
- 実行観測：Infoview ファイル末尾 74:0。All Messages は情報7件、警告・エラーなし。71:0 で `EOF Ch03V02`。CLI・独立CIは未実行。ブラウザは終了コードを返さない。
- 下記6件で `#print axioms` が公理依存なしを出力。コードに `sorry`、`admit`、新規公理なし。

- `Madhyamaka.Ch03V02.other_without_self`
- `Madhyamaka.Ch03V02.proxy_and_second_do_not_restore_self`
- `Madhyamaka.Ch03V02.conditional_reductio`
- `Madhyamaka.Ch03V02.uniform_on_color_without_self_eligibility`
- `Madhyamaka.Ch03V02.self_eligible_without_uniformity`
- `Madhyamaka.Ch03V02.distinct_domains_allow_outward`

検査対象は合成の関係模型であり、原典の解釈・現実の視覚・空OSランタイムを認証するものではない。

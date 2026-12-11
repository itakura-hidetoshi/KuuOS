# 07.08 Lean Web 検査 01

- 2026年12月11日（JST）。対象： [Ch07V08DirectionalEligibility.lean](../lean/Ch07V08DirectionalEligibility.lean)。
- [Lean Web](https://live.lean-lang.org/) の Latest Mathlib with Lean v4.37.0-rc2。エディタの全文をコピーし、投入したソースと完全一致を確認。UTF-8、LF 88個、3111バイト。
- Git blob SHA-1: `ee3aa5ebc9151a5c7bf4e67d3a259c2db59bd6ab`。ソース SHA-256: `43d4b6ef21c4914518eb35dbfc8677d73bec877d40f7e639839fe5027f698fed`。
- 仮読時の6定理に、講評を受けて初回と後の寄与に関する2定理を追加。最終EOF 89:0、All Messagesで8情報・警告0・エラー0。ブラウザ検査でCLIの終了コードは観測していない。
- 各 `#print axioms` が公理なしと表示：`later_without_initial`、`later_not_universal_initial`、`forward_only`、`forward_not_universal_reverse`、`separate_bridges_suffice`、`evidence_alone_not_enough`、`both_eligible_without_effect`、`exclusive_condition_without_collapse`。
- 検査対象は合成模型のみ。原典の意味、事実としての作用、二方向の実際の橋、物理的な発展模型、共同成果は認証していない。講評側の提示コードをそのまま実行したのではなく、読解者の別ファイルを検査した。

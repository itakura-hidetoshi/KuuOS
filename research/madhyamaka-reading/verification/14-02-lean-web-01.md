# 14.02 Lean 単体検査 01

2026-12-15 JST。Lean Web の Latest Mathlib / Lean v4.37.0-rc2。初回の未使用束縛名の警告1件は束縛名を _x に修正。再検査で入力全体をコピーし、候補文字列と一致。EOF 39:0、All Messages 情報3・警告0・エラー0。CLIの終了コードは取得していない。

- [検査ソース](../lean/Ch14V2Analogy.lean) 1242 bytes、Git blob `36aca4e3e76de6bcad330f645e4b792f288c0b49`、SHA-256 `0bfd030420aa70d38a754f634aa16c147f8388a82e1a1a04a2032954db00b1dd`。
- `#print axioms` 全3件：`absence_via_reflection`、`forward_only_counterexample`、`outside_image_uncontrolled` はすべて公理依存なし。
- 合成模型の単体検査。原典の無合や実運用を検証したものではない。

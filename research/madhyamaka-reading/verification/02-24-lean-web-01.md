# 02.24 合成模型の実Lean検査

- 2026-12-09 11時台 JST。[検査ソース](../lean/Ch02V24PriorRole.lean) は UTF-8/LF、78行、2905バイト。Git blob `82c9017e7e7c231b7b673a61137728633a2afcf2`、SHA-256 `910e3b05567827c5254d1a0bfe9fac1055fed1dc1e3e9d8d71cbf0a76036b094`。
- [Lean Web](https://live.lean-lang.org/) Latest Mathlib / Lean v4.37.0-rc2。エディタの全バッファを再取得して同一バイトを確認し、掲載候補の SHA-256 と Git blob を別計算で照合。
- 初稿 `3466b318d854bfb7d92a0baaa0f9639e8df3cd99` は五件の情報とエラー一件。反例定理で `intro` が期待したゴールを得られず、同定理の公理欄に `sorryAx` が現れた。ゴールを明示的に分けた版 `a6d59444c4f60024ec5b5e81fd7740fee2e6857c` は五件の情報のみ。住を別述語にした定理を追加し、全件再検査。
- 最終版は EOF `MathlibDemo.lean:79:0`、All Messages は情報6、エラー0、警告0。次の6件の `#print axioms` はいずれも公理に依存しない。
  - `no_stable_anchored_attribution`
  - `no_prior_required_use`
  - `ordinary_with_prior_person_without_prior_role`
  - `stable_label_not_enough_for_motion`
  - `anchored_not_a_ban_on_ordinary_use`
  - `no_stable_role_with_confirmed_rest`
- GitHub正本の固定ツールチェーン、CLIの終了コード、別runner独立CIは未観測。原典の哲学的主張を検証したわけではない。

# 16.07 Lean Web 単体検査 01

- 日付：2026-12-16 JST
- 対象：[Ch16V07.lean](../lean/Ch16V07.lean)、1716 bytes、Git blob `54be3eeb5af9802f78afb10c5769fe6bead3e302`、SHA-256 `7849edb0a72194e53d4f8d659a964dd76816e3a9aa0c989e0a2ddc77868c7eca`
- Lean v4.37.0（Latest Mathlib）、MathlibDemo.lean。エディタの全ソースを読み戻して一致を確認。
- 講評反映後の初回は、Option.noConfusion への等式の渡し方で2件失敗。型を明示した等式を cases で処理して再実行。
- 最終 All Messages：情報6、警告0、エラー0。六件の公理出力は全て依存無し：
  - `Ch16V07.missing_use_blocks_certification`
  - `Ch16V07.missing_is_not_refutation`
  - `Ch16V07.prior_not_sufficient`
  - `Ch16V07.no_prior_not_impossible`
  - `Ch16V07.certification_requires_support_and_match`
  - `Ch16V07.refuted_use_blocks_certification`
- ブラウザ実行のため CLI 終了コードはなし。リポジトリ全体のビルド、GitHub CI、原典の証明ではない。

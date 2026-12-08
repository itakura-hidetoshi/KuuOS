# 02.21 合成模型の実Lean検査

- 日時：2026-12-09 08時台 JST。
- [Ch02V21ExplanatoryCoverage.lean](../lean/Ch02V21ExplanatoryCoverage.lean)、UTF-8、LF、69行 / 2204バイト。Git blob `dbb694c73d4180f587fedc31304e0bcd4a1e30da`、SHA-256 `3edf634eca2c6446e67cc6e6ed5d130874f4e1bcdfde9f496ac7c60ea68b7954`。
- [Lean Web](https://live.lean-lang.org/) Latest Mathlib / Lean v4.37.0-rc2。全バッファをコピーして掲載候補と照合。Infoview末尾 MathlibDemo.lean:70:0、All Messagesは情報5、警告0、エラー0。
- `#print axioms` は全五定理で公理非依存（名前空間 Madhyamaka.Ch02V21）：
  - `no_success_under_cover`
  - `any_success_outside_failed_list`
  - `classification_by_equality`
  - `counterexample_even_with_decidable_identity`
  - `missing_link_blocks_this_model`
- これはブラウザ上の合成模型に対する型検査と公理表示。終了コード、正本固定ツールチェーン、独立CIは未観測。古典の解釈・出来事の存否・稼働時の権限検査ではない。

# 02.25 合成模型の実Lean検査

- 2026年12月9日 12時台 JST。[Leanソース](../lean/Ch02V25SupportedDesignation.lean) UTF-8/LF、70行 / 2789バイト。Git blob `6f1e9b719f9b7b4eb9bf17bda72750ebc787af0b`、SHA-256 `8ce5efcdd39041202b257e109e20e1227b017f47140df97076656a9898c321bb`。エディタの全バッファを再取得し一致を確認。掲載用ソースも別計算で照合した。
- [Lean Web](https://live.lean-lang.org/) Latest Mathlib / v4.37.0-rc2。先に相互支持の5定理、続いて到達可能性を実際の移動・到着と分ける2定理を追加し全件再検査。EOF `MathlibDemo.lean:71:0`、All Messages 情報7、警告0、エラー0。
- `#print axioms` は名前空間 `Madhyamaka.Ch02V25` の以下7定理ですべて公理非依存。
  - `destination_needs_roles`
  - `roles_with_destination`
  - `roles_without_destination`
  - `place_without_roles`
  - `contextual_evidence_yields_destination`
  - `reachable_before_moving`
  - `same_aim_different_reachability`
- プロセス終了コード、正本固定のツールチェーン、別runnerの独立CIは今回未観測。『中論』の存在論・読解の正しさを証明したものではない。

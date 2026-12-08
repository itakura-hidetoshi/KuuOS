# 02.19 Lean Web 検査記録 01

- 実行日：2026-12-09 JST。[Lean Web](https://live.lean-lang.org/)、Latest Mathlib、Lean v4.37.0-rc2。
- 対象：[Ch02V19RoleCollapse.lean](../lean/Ch02V19RoleCollapse.lean)、62行、2,013 UTF-8バイト、Git blob `12652696ccc71658f6cf5713398a375f343cd3d3`。
- エディター全量の読み戻しと掲載用ファイルの SHA-256 が一致：`971343a7d4e608453bb02835dcebbf58eabae7e2ef0a39b28ffdf1b9c9b35ed6`。
- 終端 `MathlibDemo.lean:63:0`。All Messages は情報7件のみ（54–60行の `#print axioms`）。七定理すべて公理依存なし、表示エラー・警告なし。終了コードは未観測。CI・別runner検査なし。
- 初回は役割射影の量化変数の型が未決定で、フィールド参照2箇所がエラーとなった。量化変数に `Entry` を明示して全件を再検査し、最終版ではエラーおよび `sorryAx` 依存が消えた。本文解釈の認証ではない。

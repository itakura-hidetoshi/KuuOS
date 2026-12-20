# 22.8 — Lean Web単体検査（2026-12-20 JST）

- [Ch22V08.lean](../lean/Ch22V08.lean)、2,191 UTF-8 bytes。エディターからのコピーで一致を確認。SHA-256 `985455fc87e6afb51f8bc830116d30b381c9fd7900ab085a474219ab09ba8136`、Git blob `b5ee73fc805d28ae9a71c2a11b0d97e725ed9b3a`。
- Lean v4.38.0-rc2（Latest Mathlib）、MathlibDemo.lean / All Messages。途中の試作の型エラーと未使用束縛の警告は最終版で解消。最終出力は以下6件のみ、sorryAxなし。CLI終了コードと独立CIは未取得。

- `MMK22_08.excludeWithCoverage`：公理依存なし。
- `MMK22_08.fiveFailuresWithoutCoverage`：公理依存なし。
- `MMK22_08.supportedWithoutIndependent`：公理依存なし。
- `MMK22_08.bareNamingNotSupport`：公理依存なし。
- `MMK22_08.missingNotNegative`：propext, Classical.choice。
- `MMK22_08.scopedSupportNoTransfer`：公理依存なし。

合成モデルの定理であり、五枝の哲学的網羅性、施設の現実での妥当性は証明していない。

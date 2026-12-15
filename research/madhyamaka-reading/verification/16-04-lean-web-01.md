# 16.04 — Lean Web 単体検査

2026-12-16 JST。Lean Web 選択環境 Latest Mathlib with Lean v4.37.0-rc2、MathlibDemo.lean。講評反映後、一度の Lean server 停止をページ再読込で解消し、同一エディタ内容の診断を再観測した。

- ソース 1785 bytes、SHA-256: `275142986bb0142880e457dfd049b180ebaef3702fae8673bf0a027ea369325a`、Git blob: `4abb040fd13bf698348dfcb65c8f206577d01593`。
- All Messages: info 5、警告 0、エラー 0。実コンパイラの終了コードはUIにない。GitHub CIではない。
- `#print axioms` で次の全宣言に公理依存なし：`signal_stops`、`stops_without_losses`、`no_losses_without_stop`、`excludes_stop_with_bridge`、`same_prefix_allows_rebound`。

合成モデル内の信号・役割・有限観測の検査。涅槃・輪廻・解脱に対する定理ではない。

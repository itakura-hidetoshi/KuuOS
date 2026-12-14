# 12.06 Lean Web 単体検査

- 2026-12-14 JST、Lean v4.37.0-rc2。KuuOS固定環境・CIとは別。
- [最終入力](../lean/Ch12V6SourceTrace.lean)：1170 UTF-8 bytes、35 LF。エディタの全選択再取得で投入原稿と一致。
- Git blob `2ea0964f0f7d3436b22cd2fdfc1810779c714719`、SHA-256 `50d5f4f2276913e46b60d67ffa65ee5e1a7dfc1b80be5fc393ef43d5467897da`。
- 初回の `Option.noConfusion` 直接適用には型不一致があり、2定理がエラー回復の `sorryAx` に依存した。矛盾の等式を引数に受け `nomatch` で消去する形に修正。
- 最終入力は EOF 36:0、情報4・警告0・エラー0。4つの `#print axioms` がすべて公理なし。CLI終了コードは未取得。
- 合成レコードだけの検査。項目の消去は五陰や取の消滅を表現せず、人物の不成立を証明しない。

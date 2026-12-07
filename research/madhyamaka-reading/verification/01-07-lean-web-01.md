# 01.07：単体Lean実行観測と改訂

2026-12-08 JST、[Lean Web](https://live.lean-lang.org/) の選択表示 Latest Mathlib with Lean v4.37.0-rc2。両版の全エディタ文字列をコピーし入力と一致を確認。Infoview の All Messages で観測した結果。CLI終了コード、KuuOS固定ツールチェーンと独立CIは未観測。

| 版 | 情報 | 警告 | エラー | SHA-256（UTF-8/LF） | Git blob |
| --- | ---: | ---: | ---: | --- | --- |
| R1 | 4 | 0 | 0 | `a9bca9dd52a213e24ea7f1998680a22eb90986820379a02cec2bb9b9eb78cc5e` | `b749a366452f6d282ba9bb0ffb61bca55c1ae814` |
| R2 | 6 | 0 | 0 | `006afb97222e3ba27b4964e6a3147d7de09ba38875d2c4b0ef397d1688622a2d` | `822dbdedc00b35e0b768a21074fc8d369a5bc4b9` |

`#print axioms` は全件公理依存なし。R2では同じ述語で添字同一を仮定すれば矛盾することと、異なる添字を区別すれば肯定・否定が共存する具体例を追加。R1はR2から `/- Opposing records` で始まる追加ブロックと追加の `#print axioms` 2行を除くことで復元できる。対象は合成模型だけで、本文解釈や因果の成立は認証していない。

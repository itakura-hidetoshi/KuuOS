# 01.06：単独Lean実行観測と改訂

2026-12-08 JST、[Lean Web](https://live.lean-lang.org/) の選択表示 Latest Mathlib with Lean v4.37.0-rc2。編集機に投入した全テキストはR1・R2とも全選択コピーで一致を確認。以下はエディタの Infoview における All Messages の観測で、CLI終了コード、KuuOS固定ツールチェーンや独立CIの観測ではない。

| 版 | 情報 | 警告 | エラー | SHA-256（UTF-8/LF） | Git blob ID |
| --- | ---: | ---: | ---: | --- | --- |
| R1 | 5 | 0 | 0 | `241cea390ec5e9523c85f86c8931c97aad76c17e81acd546c892fcbec167fc1c` | `d813c69a086922e77f8ff0679a2cfcde2435db2c` |
| R2 | 6 | 0 | 0 | `f51d2d8793131754c842b86689cabb6e1bb66d8c71290e50fe6cb4ec96633994` | `bcceaace3544b193a1d5cc81ad27779bb2cd4b3b` |

`#print axioms`：両版の `alreadyPresent_noLocalArising` は公理依存なし。その他（R1の残り4件、R2の追加1件）は `[propext]` のみ。R2はR1の既存定義・定理を維持し、両対象の見えている前状態・材料が一致しても、選択条件によって新たに成立する対象が入れ替わる例を追加した。R1を再現する差分は、R2の `/- Equal pre-state` から `#print axioms samePriorDifferentTarget` の行末まで（次の行の直前）を除くこと。原典の解釈、特定の縁への先在、現実の因果、適用権限はいずれもこの検査の対象外。

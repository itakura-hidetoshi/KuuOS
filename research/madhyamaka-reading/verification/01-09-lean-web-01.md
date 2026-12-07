# 01.09 Lean Web 検査記録

合成例のみ。Lean Web 表示は `Latest Mathlib with Lean v4.37.0-rc2`。初回はサーバー起動待ちが続き、一度再読込。起動後に診断欄で三版の公理表示を観測した。各版の入力はエディタから全量をコピーして投入文字列に一致。CLIの終了コード、GitHub CI、KuuOS固定版ビルド、独立認証、実MCPは観測していない。

| 版 | info / warning / error | ソース SHA-256 | Git blob |
| --- | --- | --- | --- |
| R1 | 4 / 0 / 0 | `807182b8efc35cbb74f2fcaecd80a47a1f66d8bd5ee89ea2f7635b7b66562c17` | `57a94c73563a73950b9fcc92f268896301188097` |
| R2 | 5 / 0 / 0 | `02d0c613c036934195113b5a2440dc36a09f54547fa468fffeb042f2ecf25a5c` | `ae4ee69dba6a25a6a2d6467fedfb181c08444f7e` |
| R3 | 6 / 0 / 0 | `f693fc5db76f69021488305bf47607d1a482eac88fd45c339c2840f547e45f30` | `1d11d8a0b0c43e3db17918ea2a39fd94f2c69024` |

- R1：4宣言に `propext` と `Classical.choice` が表示された。追加公理ではない。最終版には持ち越していない。
- R2：同じ照合表を Nat の数値パターンでなく、文脈の分岐と Bool 比較で記述。参照と現在の利用可能性を別にする定理を追加し、5宣言すべて公理依存なし。
- R3：参照・利用可能性だけでは推論で本文を使ったか決まらないという合成例を追加。6宣言すべて公理依存なし。[掲載コード](../lean/Ch01V09ObjectAndPresentation.lean) はこの版。
- R2 は R3 から `recordedSource`、`resolvedReferenceDoesNotDecideUse` とその公理表示を除いたもの。R1 の `resolve` は `(.left, 7)` と `(.left, 8)` を `some 10`、`(.right, 7)` を `some 20`、残りを `none` とする数値パターンの式で、R2 の利用可能性の定義・定理とその公理表示はない。R1/R2 の blob は計算値。

# 01.10 Lean Web 検査

環境は Lean Web 表示 `Latest Mathlib with Lean v4.37.0-rc2`。各版でエディタから全量をコピーして投入文字列と照合。下記は Infoview の表示で、CLI終了コード、独立CI、本番KuuOSの固定版ビルド、実MCP評価は観測していない。

| 版 | info / warning / error | SHA-256 | Git blob |
| --- | --- | --- | --- |
| R1 | 4 / 0 / 0 | `37d5e2af014dd78bef3ab48100267dd5ee32b006c2a6bb3dedf8d4a51002a9cb` | `7967c8a52a7b5581d07d46128e46e37e4c517c7b` |
| R2 | 5 / 0 / 0 | `e312a3008616de4322b27a38e84f1a87220aa440913efe9e2c18eabfdae81139` | `c31c0803e98ae2e20778a74846116330a7b4208a` |
| R3 | 6 / 0 / 0 | `1c540ef2451401f71ba536b818b37d5af4cce8c65ed30aba19f73f7e8f2ba917` | `79e04739a6f9e4187fecf158b72c3024919adf89` |

全版で掲載対象の定理に公理依存なし。R1 は作動条件の必要性、背景なしでの不十分性、背景を固定した規則、文脈なしの結果復元の不可能性。R2 は `alternative` と `agreeInSourceButNotTarget` 及び公理表示を追加。R3 は `backgroundOnly` と `positiveTriggerSliceDoesNotEstablishNecessity` 及び公理表示をさらに追加した。[掲載コード](../lean/Ch01V10ScopedCondition.lean) は R3。R1/R2 の blob は計算値。検査は合成機構の上での論理的対照に限定。

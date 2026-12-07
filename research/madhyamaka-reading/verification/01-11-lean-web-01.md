# 01.11 Lean Web 検査

Lean Web 選択表示は `Latest Mathlib with Lean v4.37.0-rc2`。各版でエディタから全量をコピーして、入力文字列と照合。以下は Infoview 表示。CLI終了コード・GitHub CI・固定版KuuOSビルド・実MCPは観測していない。

| 版 | info / warning / error | SHA-256 | Git blob |
| --- | --- | --- | --- |
| R1 | 3 / 0 / 0 | `963c072f705182758e767b24faf8a628b61f52ed0572fd9e8b5b22614b660844` | `e4bce654b47faa1319913d98c895bfee3f7adbce` |
| R2 | 4 / 0 / 0 | `7cd065d0696fd676633161170cf165ca9fde8d4663e3263e7963e1530922b536` | `534c49b85aa8e5403b53f6ca365427ac6c1c45ef` |
| R3 | 5 / 0 / 0 | `56e6c6527ab45da954886b10083d7347084a957d44985f1938d204c152c91ba6` | `7013cd5f7eb4050a0be0838806b60adfedd3587b` |

- R1：`notAnItemInStock` は `propext`、残る2定理は `propext`・`Classical.choice`。どちらも追加公理ではない。構成子パターンで組付けを定義し、在庫検査にはリスト所属の否定を使用した。
- R2：Bool 照合へ置き換え、同じ種類・個数でも配置で結果が変わることを追加。4定理すべて公理依存なし。
- R3：外側の利用条件 `withSupport` と `layoutAloneDoesNotSuffice` を追加。5定理すべて公理依存なし。[掲載コード](../lean/Ch01V11ContainmentAndAssembly.lean) はこの版。R2 はこの追加と対応する公理表示を除いた版。R1/R2 blobは計算値。

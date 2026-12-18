# DO η v8 R2　正本公開と継承

2026年12月18日 23時24分02秒 JST、[PR #3818](https://github.com/itakura-hidetoshi/KuuOS/pull/3818) を統合。[正本](https://github.com/itakura-hidetoshi/KuuOS/blob/951bd9511da1e6d9addbc62c5fad0f565877178e/formal/KUOS/Architecture/DependentOriginationEtaV8.lean) · [証明解説](https://github.com/itakura-hidetoshi/KuuOS/blob/4f83a2fe908a6b0d59753b445757ed115c049479/research/do-eta-v8-r2-20261218/proof-ja.md) · [独立認証](https://github.com/itakura-hidetoshi/KuuOS/blob/4f83a2fe908a6b0d59753b445757ed115c049479/research/do-eta-v8-r2-20261218/independent-receipt.json) · [修復記録](https://github.com/itakura-hidetoshi/KuuOS/blob/4f83a2fe908a6b0d59753b445757ed115c049479/research/do-eta-v8-r2-20261218/repairs-ja.md)

v5 の小さい宇宙で、重み付き延長 U から任意の Cat 値擬関手 V への強自然変換と修正の圏を、制限によって復元した。表現可能スタックへの制限には RepresentablesDescend を、元の圏の η には局所化の亜群性と非空のチャート族を使用した。C60 の physicalRestrictionEquivalence は W 上の随伴同値データと physicalCondition を維持する。

| 項目 | 確認結果 |
| --- | --- |
| 正本 | 951bd9511da1e6d9addbc62c5fad0f565877178e |
| 検証対象 | cee8ebac16efce35b24b7e8e0274886ba71a27d6 |
| 統合基点 | 6459c5842675bbc1d0b55af6288d7bb44545907c |
| 正式HEAD | 44c4d36ed093700bbfffc291c26d0aef65241661 |
| 統合予定版 | 7d4a653e5abc931875d2b581bb764a1a08752cfd |
| 共通ツリー | ea04d3a914a703bbca105271cedae3be880eed65 |
| 独立認証受領書digest | 02c60fc78bae2b1d0ab685474474607434f2b664e4a63b5063b2efa124ed0637 |
| 直接公理監査・実Lean MCP | 61/61、40/40 |
| 推移的依存・禁止名称・指定証拠一致 | 7,785件、0件、11/11 |
| Governance・統合後main | 5/5、5/5 |
| 公開カタログ | 61宣言とソースblob一致 |
| 公開キャッシュ | SHA-256、サイズ、CRC、内部アーカイブとビルドログ照合済み。v8の .olean は未収録 |

R1 の失敗、R2 の Sandbox 成功と個別 MCP の初回タイムアウト、再試行時の出力不足を保存した。最終の[独立認証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50308192288)で同一R2を再ビルドし、全文の診断、Lake生成物を読み込む個別の lean_verify と直接検証の公理一致を確認した。検証基点から統合基点への変更は独立の Qi v7.28 ファイル追加。統合予定版で改めて対象指定ビルドを実施した。

[次の課題](https://github.com/itakura-hidetoshi/KuuOS/blob/4f83a2fe908a6b0d59753b445757ed115c049479/research/do-eta-v8-r2-20261218/next-universality-ja.md) は点ごとの左擬 Kan 拡張と重み付き双余極限の保存。ここは紙上の案である。一般の自由余完備化と一般位相のスタック化は引き続き未証明。

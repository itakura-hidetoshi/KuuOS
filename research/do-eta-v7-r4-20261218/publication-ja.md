# DO η v7 R4　統合・正本公開と次の課題

2026年12月18日 21時21分52秒 JST に [PR #3816](https://github.com/itakura-hidetoshi/KuuOS/pull/3816) をマージコミットで統合した。

[Lean正本](https://github.com/itakura-hidetoshi/KuuOS/blob/3e82bd32fd1e9b01e0a752de40d0219a420e0a85/formal/KUOS/Architecture/DependentOriginationEtaV7.lean) · [証明解説](https://github.com/itakura-hidetoshi/KuuOS/blob/dc79db923301f8304134dcbae128cf7dfafa5098/research/do-eta-v7-r4-20261218/proof-ja.md) · [修復履歴](https://github.com/itakura-hidetoshi/KuuOS/blob/dc79db923301f8304134dcbae128cf7dfafa5098/research/do-eta-v7-r4-20261218/repairs-ja.md) · [独立認証受領書](https://github.com/itakura-hidetoshi/KuuOS/blob/dc79db923301f8304134dcbae128cf7dfafa5098/research/do-eta-v7-r4-20261218/independent-receipt.json) · [検証記録](https://github.com/itakura-hidetoshi/KuuOS/blob/dc79db923301f8304134dcbae128cf7dfafa5098/research/do-eta-v7-r4-20261218/evidence.json)

## 今回の結論

v5 の重み付き延長 U と任意の Cat 値擬関手 V に対し、二つの強自然変換 α, β からその制限を作る。制限後の間に任意の修正を一つ与えると、その制限を持つ元の修正がただ一つ存在する。可逆な修正だけに限らない。v6 の忠実性に v7 の充満性を合わせた。

- 表現可能対象が降下する場合は stackModificationUnique。
- 局所化が亜群で各対象のチャート族が非空の場合は etaModificationUnique。
- C60 の physicalExtension は W 上の随伴同値データと physicalCondition の下で physicalModificationUnique。

いずれも v5 の小さい宇宙の範囲にある。C60 のジグザグ比較と局所化の核の既証明を依存一覧で再確認した。一般の圏に対する v4 の二点鎖反例はそのまま残る。

## 認証と公開

| 確認項目 | 結果 |
| --- | --- |
| [Sandbox・別runner認証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50291150838) | SUCCESS / SUCCESS |
| 直接Lean公理監査 · 実Lean MCP | 24/24 · 21/21 |
| 公理集合 | Classical.choice, Quot.sound, propext |
| 型と値の推移的依存 · 禁止名称 | 7,433件 · 0件 |
| 指定証拠一致 | 11/11 |
| R1～R3失敗、R4両runnerのZIP | 計5件。SHA-256、サイズ、CRC、候補ソース、修復差分を照合 |
| [PR Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50293163494) | 5/5。統合予定版で V7 を個別ビルド |
| 統合後main | 観測した 5 件すべて成功。全件のIDは publication.json に記録 |
| [公開カタログ](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50294277534) | 2,947ソース、36,406宣言見出し、解析欠落0。V7の24宣言、公理照会名、blob一致 |
| [公開キャッシュの再読](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50295158474) | 941,255,843バイト、ZIPと内部アーカイブの照合成功。17,023項目 |

公開キャッシュに DependentOriginationEtaV7.olean は含まれない。V7 の検証根拠は上記の直接評価、実 Lean MCP、統合予定版への対象指定ビルドにある。main の107ルートと公開カタログの成功はそれぞれ別の確認である。追加の再現には、固定した正本で次を実行する。

```sh
lake -KleanArgs=-DwarningAsError=true -KleanArgs=-DsorryAsError=true build KUOS.Architecture.DependentOriginationEtaV7
```

## 固定版

| 対象 | SHA |
| --- | --- |
| 検証基点 | d4c41565471a09ea7bd8e590bca5cb7d911f0426 |
| 検証対象 | bc5e56da5e7f04f6ac2b21a5063b3c464b625879 |
| 正式PRのHEAD | b05cc6355b6ed2c2df4558eb401b45003c483522 |
| 統合予定コミット | 4289425f818facd86305ece21d57d4a276056e1e |
| 正本コミット | 3e82bd32fd1e9b01e0a752de40d0219a420e0a85 |
| 正式HEAD・統合予定版・統合正本の共通ツリー | becb063a93102a4e4e6a385dbe1d37277c1b4843 |
| Lean blob | 590cc23596240f982eaac1ec70a0f4462df41213 |
| Lean SHA-256 | 05cd1c95a155448ba446bdc763e264a6627479658fa71387e47d503752d59c68 |
| 独立認証受領書の再計算値 | f858b5f13fded6e6dd69c2ee935fe5bfe2fb43b15fdf7d8751980daa9c10cf76 |

## 次の開始点

[強自然変換の延長についての紙上導出](https://github.com/itakura-hidetoshi/KuuOS/blob/dc79db923301f8304134dcbae128cf7dfafa5098/research/do-eta-v7-r4-20261218/next-ess-surj-ja.md) は Lean 未検証。次は制限の本質的全射性である。入力 γ から神経を重みにする錐を構成し、強自然性の比較、恒等脚からの復元、元の圏への移送を検査する。これができると固定した U,V に対する制限関手の圏同値に進める。一般の自由余完備化と一般位相でのスタック化は引き続き未証明。

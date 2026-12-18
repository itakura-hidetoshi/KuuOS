# DO η v6 R5　継承記録

2026年12月18日 JST。リポジトリは itakura-hidetoshi/KuuOS。

## 正本

- v5 R4 は PR #3813 で 8bb20edda75eb605c8dc6a62eed4ece97b34a5a0 に統合した。重み付き双余極限、余米田、C60 を含む延長の存在判定を再利用した。
- v6 R5 は PR #3814 で ba460ab1a8f108ab074440897788e74c1d611eaa に統合した。研究対象は formal/KUOS/Architecture/DependentOriginationEtaV6.lean のみ。正本のルート設定と既証明は保持した。
- 検証対象は 6be12fd670c4cec7d330069085bd7038e47e97d9、Lean blob は adaf66eeaaf0e13295133da33c964ddbfd33c14e。PR HEAD は ed538b983566edaa2d8719da045c9b66c7633391、統合予定検査は 935819731ed78b097b92cdda54b647a168947484。統合後のソースと検証対象がバイト単位で一致した。
- [認証受領書・失敗履歴・解説](https://github.com/itakura-hidetoshi/KuuOS/tree/843e6d0a909136de8d497ebbd7ca110ca10f8a7f/research/do-eta-v6-r5-20261218) を保存した。独立認証の内部 digest は c293b55c7c674b75edc2f328142fe6ca9a2b6801d7c467298a84853b952a2a70。
- [検証CI](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50274337912) は別 runner 1000452020 と 1000452021。直接検査28宣言、Lean MCP 15定理、両者の推移的依存7361件、禁止名称0件、指定証拠11件一致。公理は Classical.choice、Quot.sound、propext の範囲内。Governance は全5件成功し、Strict Lean が当該モジュールを対象指定してビルドした。

## 形式的な到達範囲

表現可能対象が降下する場合、densityEquivalence がスタック間の Hom 圏と密度余錐の圏との同値を与える。densityEquivalence_functor で順方向は指定した余錐による制限と一致する。densityLiftUnique は余錐間の任意の修正に対する持ち上げの存在一意性である。

一方、延長間の制限では、テンソル延長 U の各対象が、表現可能対象からの射の像で同型を除いて覆われる。tensorPointLift は指定した密度余錐の余単位を直接使う。局所化が亜群かつ各チャート族が非空の場合、任意の同じ宇宙の Cat 値擬関手 V に対して、U から V への強自然変換の間の修正を η で制限すると、その一致と可逆性を検出できる。物理 C60 は physicalCondition の証拠を使う。physicalRestrictionFaithful と physicalModificationIsoIff が対応する。

## 次の研究

[次段階の紙上導出](https://github.com/itakura-hidetoshi/KuuOS/blob/843e6d0a909136de8d497ebbd7ca110ca10f8a7f/research/do-eta-v6-r5-20261218/next-fullness-ja.md) を参照。まず神経を重みにした制限を v5 の weightEquivalence と v4 の評価による前合成との合成に比較する。任意の修正の持ち上げの存在、強自然変換の本質的全射性、重み付き双余極限の保存、任意の位相でのスタック化が残る。v6 の密度余錐に関する充満性を、延長の制限の充満性に流用しない。

## 正本公開の確認

正本のカタログは対象 blob、署名プレビュー28件と公理照会28件が一致した。main の対象ツリーも PR と一致した。公開キャッシュの ZIP はハッシュ、サイズ、CRC、内部のアーカイブ、ビルドログ、マニフェストを照合した。V6 の .olean は公開キャッシュには含まれない。固定した正本で `lake build KUOS.Architecture.DependentOriginationEtaV6` を実行すると、対象と必要な親をビルドできる。

- [CodeAI repository-wide prior-proof library index v0.3](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50277102990) 成功
- [Sharded Full Governance Audit v0.2](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50277102914) 成功
- [KuuOS Lean Formal Validation](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50277103056) 成功
- [KuuOS Runtime Full Check](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50277102860) 成功
- [KuuOS canonical certified Lean project cache v1](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50277102908) 成功
- [KuuOS GitHub CI Completion Reentry v1.1](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50278048948) 成功

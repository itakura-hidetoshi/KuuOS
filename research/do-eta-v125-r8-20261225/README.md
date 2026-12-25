# DO η v125　任意の小サイト上の二段スタック化と有向6射

板倉英俊　2026年12月25日 JST

## 結論と適用範囲

小圏 C と Grothendieck 位相 J、Cat 値擬関手 F に対し、第一単位 $u_F:F\to P(F)$ と第二単位 $v_{P(F)}:P(F)\to K(P(F))$ を構成した。P(F) は前スタック、K(P(F)) はスタックである。任意のスタック Z に対し

$$
\operatorname{PsNat}(K(P(F)),Z)\simeq\operatorname{PsNat}(P(F),Z)\simeq\operatorname{PsNat}(F,Z).
$$

ここで各圏の射は修正である。前合成の充満忠実性は、延長された擬自然変換の間の修正を制限から一意に復元できることを意味する。対象の延長について得られるのは同型を伴う本質的全射性である。局所対象の実現の選択は許している。

## 第一段階

- allSections は v123.comparisonUnit の共役公式を任意の切断に拡張する。挿入射の像篩を使い、制限と合成の可換性を確認して層の分離性で結論する。idSections は恒等射の比較を扱う。
- globalSystem は単位・結合比較の自然性と整合性を満たす。pullEval で引戻しを比較し、homIso で各 Hom 前層を v119 の層化と同型にする。globalPrestack が前スタック性を与える。
- firstUnit は擬自然変換である。元の射が同じ像を持つ条件は v124.firstKernel の被覆条件に従う。
- firstFull は localLift を利用する。被覆脚で元の射に戻し、標的の Hom の分離性で修正の自然性を証明する。firstFaithful には標的の前スタック性も不要である。
- onHom、prolongAt、transportedSections、extension は v3 の pullHom の移送と v124 の延長を使う。extensionIso が制限後の復元を与え、firstUniversal が任意の前スタックを標的とする Hom 圏同値を与える。

## 第二段階

- secondUnit は v124.secondAt に、最大篩の降下データ上の比較を付けたもの。secondFixed はスタックに対して各成分が同値であることを示す。
- act は降下データの像を各チャートに取る。actIso により第二単位との比較を可逆修正にし、標的の第二単位の逆を使い secondEssential を得る。
- densityFull は一般の擬自然変換 v で、各成分が充満、各対象が被覆上で v の像に同型、標的が前スタックという条件から、制限の充満性を導く。sectionIndependent は表示の選択独立性、sectionPull は再制限との整合性、assembleValue は有効降下を与える。glueRestrict は復元した修正の制限を計算する。
- secondFull と secondFaithful は前スタックを標的として成り立つ。secondUniversal では標的にスタック性を要求する。空篩の被覆でも脚を一つ選ぶことは仮定しない。

## v118 への接続

units が v124.Units の全入力を構成し、finish が v123.complete によって assemble を供給する。constructed は fromStages の実データである。universalHom は合成前合成の圏同値。arbitrarySite は生成子への制限とその逆の局所同値・本質的全射性、arbitraryRaw は W による局所化から生の提示への合成判定を与える。v118.stackDUniversal に constructed を渡すと、その単位・余単位・両 swallowtail 条件も利用できる。

ここで除去した外部入力は普遍的スタック化の仮定である。サイトの亜群性は要求しない。v118 の小ささ、Cat の宇宙、NativeCocont、admissible と HasWeights、および rawDirected の条件は維持する。全対象双圏で任意の重み付き双余極限が存在するという主張を含まない。局所化や層化によって観測履歴が識別不能になる条件も残る。

## 有向6射

Six は v123.Five の二つの証拠の間の型である。交換の向きを context(chain, chain) から chain(context, context) へ取る。単位、順次合成、縦と文脈の合成で閉じる。v124.distinctPastes によって両端の5射は異なる。costSix は square 数の保存、balance は context 数の増分と交換回数の一致、fixedLength は同一境界での回数の一意性、mutualSix は双方に6射があることと端点の等しさの同値を与える。exchangeObstruction は生成交換の逆向きに6射がないことを証明する。

交換回数だけから任意の6射の存在や証拠の一意性は導いていない。C60 の真正 Five をこの型と同一視しない。高次交換の分類はこの生成規則の内部での定理である。


## 認証記録

[PR #4068](https://github.com/itakura-hidetoshi/KuuOS/pull/4068) ｜ [Lean](https://github.com/itakura-hidetoshi/KuuOS/blob/ef4c24fd9c1aeea7b83fedfc2e3f4a6d01be5a50/formal/KUOS/Architecture/DependentOriginationEtaV125.lean) ｜ [独立認証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51739583745) ｜ [Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51741186395) ｜ [受領書](publication.json)

111宣言、65定理。推移的依存の検査は11750件。失敗記録と修復内容は受領書に併記した。

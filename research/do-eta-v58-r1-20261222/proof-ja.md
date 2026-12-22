## DO η v58　局所化上の許容生成子と元のCat値文脈系

C は既定サイズの圏、W は射の性質、L = C[W⁻¹] は亜群、J は L 上の任意の Grothendieck 位相。標的は既存の RawHigherContextualSystem に合わせて Cat とする。局所化表示には v2.10 の higherPresentationUnitFunctor W を使い、二重反対圏を明示する。

### 元の文脈上の許容条件

* rawBoundary は空篩が Qx を覆うとき、任意の Y に対して Hom(Rx,Y) が Discrete Unit と圏同値になる条件。
* weightedLift は HigherLocalizationFactorization P のうち、P.lift に必要な全重み付き双余極限が存在するものが少なくとも一つあること。弱い W 許容性だけから因子分解を仮定しない。
* rawAdmissible は両者の連言。anyLiftIff は任意の持ち上げについて、その Hom 前層のスタック条件と rawBoundary の同値を与える。v30 の亜群判定、表示の対象全射性、比較の点ごとの同値を用いる。持ち上げ選択に依存しない判定は許容性部分についてのもの。

### 双圏同値

presentationLocal は v4.93、4.94、4.95 と v5.08 の忠実性・充満性・強自然変換の延長を組み合わせる。rawRestriction の局所同値を v22 の forgetHom で導き、rawEssential は比較を v11 で同値に昇格させる。rawUniversal は順逆の局所同値・本質的全射性、実際の合成に対する単位・余単位同値、両 swallowtail 条件を含む。

stackToRaw は v57 と rawRestriction の合成。stackToRawCriterion と stackRawCoherent でスタック上の余連続擬関手から許容文脈系まで接続する。L 上のサイトと、従来の DO₂ に使う反対圏上のサイトとの比較、および元の η による制限との同定は今後の課題。

### 障害とC60

rawFlat は点ごとの W 随伴同値データのもとで生成ホロノミーの自明性を導く。全持ち上げが必要な重みを持つ場合、rawFlatIff と physicalBoundaryIff はそれぞれ一般の平坦性と C60 の既存の経路比較条件を空被覆条件と組み合わせて必要十分条件を与える。既存の C60 と独立空の基盤は変更しない。

### 認証

[Sandbox と独立認証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51073730064) は R1 で成功。全30宣言で公理集合 Classical.choice、Quot.sound、propext が完全一致。Lean MCP 15定理。推移的依存8,815件、禁止名称0件。指定証拠11件一致。

基点 61cff1d764505646fe611398232f75bf5cf47175

検証対象 c4319fa3163cfc3d3d401b1038c959db2aa77798

Lean blob 9956783e6917897d35e02be5db412f0cf672f645

独立受領書 bedc738268eba4d254e269d0799267fbd31b06d05c116819beb8c72954aea452

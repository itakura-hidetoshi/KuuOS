# C60五行観測 v21 R1　入力依存の障害と二項演算の降下

[検証実行](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50784972406) ・ [候補Lean](https://github.com/itakura-hidetoshi/KuuOS/blob/31d368ac2b94ff55b5860b12fe80671a941336ae/formal/KUOS/Architecture/C60PhaseObservationV21.lean)

## 何を測るか

開集合 U 上の観測環の切断について P(a,b) = ab + ω(a,b) とする。ω に加法性や対称性を仮定しない。

- assocFormula と assocCriterion は結合律を次の等式で特徴づける。

  ω(a,b)c + ω(P(a,b),c) = aω(b,c) + ω(a,P(b,c))

- distFormula と distCriterion は P(a,b+c) = P(a,b)+P(a,c) が ω の第二引数の加法性と同値であることを示す。第一引数の加法性はこの定理の範囲外。
- constantCase と constantFix は v20 の定数障害の公式と補正判定を回収する。

## 復元に必要な情報

invisible では大域切断上の ω(a,b)=ab が非零であっても P(a,b)=2ab が上記の両法則を満たす。したがって両法則のずれだけから ω は一般には復元できない。基準積が与えられれば recoverInput により P(a,b)−ab が ω の値を返す。residualInput により δ を引くと残差は ω−δ となる。fixesIff と uniqueInput が保証する一意性は、全入力で元の積に戻す補正に限る。

## 局所性

descendIff は任意の小さい開被覆で、大域入力の各組を制限して得た局所出力が重なりで一致することと、指定された局所演算に制限される大域演算の一意存在との同値を示す。v20.glueCorrections を入力ごとに適用する。任意の大域演算が自動的に局所化するとは仮定しない。

assocLocal、distLocal、fixLocal は制限と可換な演算についての局所大域同値。大域から局所への向きでは、この観測環での零延長による resOnto を使う。inputCharts は任意のゲージで12五角形の読みを比較して補正を判定する。

## 証拠

基底 1b4a17488a60f9cd008976d59eefb70a2df62c1f、Lean blob e6d918de9b3283f2a731b9f9e5386084c25bf676。python3 check.py で二つの検証ZIP、受領書、公理、依存閉包を再照合できる。独立認証時点の記録であり、main の公開結果は別の実行で確認する。


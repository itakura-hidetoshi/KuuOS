# DO η v15 R2　各点での検出と表現可能重みの内部普遍錐

## 一般の重み

I を重みの添字、L を基礎とする。同じ宇宙の小さい通常圏を用いる。F は Iᵒᵖ から Ps(L,Cat) への擬関手。atPoint は各 l での評価擬関手で、任意の修正を成分に送る。testLegs は v8 の脚の作用と単位・合成の証明を使い、v14 の legs を任意の小圏値擬関手 V で検査する。

各 l で、v5 の tensor P (F.comp (atPoint l)) と universalCone を使える。fibreUniversal はこの普遍性を修正まで含む圏同値として与える。既に錐 a がある場合、pointComparison は像錐から実現した比較関手であり、pointComparison_iff はその同値性を全検査圏での普遍性に帰着する。任意の P に対する大域頂点の構成はまだ必要である。

## 表現可能な重み

v4 の rep の向きに合わせて I=(Mᵒᵖ)ᵒᵖ と書く。重み rep x の錐 c を恒等射で評価して得た脚 p を principal とする。内部比較に v4 の repEvaluation を後合成すると、p による前合成と定義上等しい。従って両端の対象への検査から v13 の detectAtEnds で随伴同値を得る。逆は v11 の promote と v6 の densityPre による。

v5 の repInclusion に像錐の実現関手を合成すると、weightCounitAt から V(p) への自然同型が得られる。repCoYoneda を消去し testPrincipal_iff が従う。評価擬関手を代入すると、全ての基礎対象での比較が圏同値であることと、全ての基礎擬関手を標的とした普遍性が同値になる。これが fibreDetection_iff である。absoluteTest はこの条件から任意の小圏値検査 V による保存を与える。

## 存在と保存

頂点を図式の x での値に取り、恒等射を repExtension で延長する。repCounit で主脚が恒等射と同型になるため、全標的で普遍性が成り立つ。Q ≃ rep x が与えられれば、reindexUniversal により Q に輸送できる。stackUniversal は v14 の InternalUniversal を満たすことを、stackPreserved は v14 の comparison_iff による実際の保存を証明する。全標的で普遍なので Hom 検査対象ごとのスタック条件は不要である。

physicalExistence は W 上の随伴同値データと physicalCondition を使い、physicalLift に対して存在と保存を同時に与える。任意重みの大域存在、一般位相のスタック化、任意の値域双圏、最終普遍性は未証明。

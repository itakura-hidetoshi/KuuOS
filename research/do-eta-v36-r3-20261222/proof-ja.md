# DO η v36　スタック反射における両単位律と結合律の可逆修正

K のすべての射が同型で、J は任意の Grothendieck 位相とする。空被覆を許す。L は v32 の反射、I は包含、T = IL、u は単位、ε は v33 の余単位、μ は v35 の multiply とする。以下で ≫ は左から右への合成を表す。

## 単位律

globalOuter は v35 の doubling の単位の逆で、u(T A) ≫ μ_A ≅ 𝟙 を大域的に与える。innerLeg は T(u_A) を成分とする強自然変換である。v33 の diagonalExchange の自然性を示して exchangeGlobal を構成し、μ で後合成して globalOuter と合成すると globalInner が得られる。innerComponent でその成分が v35 の innerUnit の射と一致する。

## 自然性の比較

v35 の multiplyApp は μ_A と I(ε_(L A)) の射の一致を与える。multiplySquare はさらに μ の自然性の射と ε の自然性を L(p) で評価して忘却した射が一致することを証明する。v22 の liftEquivalence における余単位の調整があるので、定義的な一致には頼らない。v31 の universal により対角射での前合成は忠実である。前合成後、結合子と可逆な単位を挿入して v35 の doubling と v33 の stackEquivalence の単位の自然性を比較する。firstSquare は T と LI の合成比較射を展開し、さらに T で写した正方形を同定する。

## 結合律

一般の自己擬関手 F と強自然変換 e : F ⇒ Id について、expandSquare は合成に対する自然性を展開する。selfSquare は e の自然性の射そのものに対する二次元の自然性を使い、合成比較同型と結合子を消去する。この等式をスタック上の F = LI、e = ε に適用する。firstLeg と secondLeg は三重合成の括弧を揃えた Tμ と μT である。globalAssociativity は次の各点の同型を大域的な可逆修正として与える。

T(μ_A) ≫ μ_A ≅ μ_(T A) ≫ μ_A

associativityComponent は構成した修正の成分が v35 の associativity の射と一致することを保証する。

## 範囲と次段階

今回の主張は三つの可逆修正の構成と成分の照合までである。擬モナドの五角形と単位整合性は別の等式である。次に四重合成の括弧と比較射を固定し、二つの貼合を同じ型に置いて検証する。スタック化自体の双同値、非亜群への拡張、一般の η の余連続普遍性は主張しない。

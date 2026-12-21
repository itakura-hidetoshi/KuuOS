# DO η v37　スタック反射の五角形と三つの単位整合性

K のすべての射が同型であると仮定し、J は空被覆を許す任意の Grothendieck 位相とする。L は v32 の reflector、I は包含、T = IL、u は単位、ε は v33 の余単位、μ は v35 の multiply とする。≫ は左から右への合成を表す。

## 四重合成

各 A で m = μ_A、n = μ_(TA)、k = μ_(T²A) と置く。v35 の a_A : Tm ≫ m ≅ n ≫ m は v36 の globalAssociativity の成分である。今回比較した二経路は、共通の始点 T²m ≫ (Tm ≫ m) から終点 (k ≫ n) ≫ m へ向かう。

- shortPath は内側の a_A、μ の m に対する自然性、左から k を合成した a_A を使う。
- longPath は T で写した a_A、左から Tn を合成した a_A、右から m を合成した a_(TA) を使う。mappedAssoc で T の合成比較同型を両側に入れる。

pentagonHom は v36 の selfSquare を F = LI、e = ε、p = ε_(LA) で適用し、包含で射を取り出して得る。multiplySquare と mappedAssocSquare で二経路の自然性の射を同定し、pentagon は同型の外延性で得る。括弧の変更を担う結合子は両経路の定義に明記した。

## 三つの単位挿入

| 宣言 | 証明の要点 |
|---|---|
| outerCoherence | v33 の stackEquivalence の単位の逆の自然性を ε_(LA) で評価する。outerComparison は逆射の一意性を使う。 |
| middleCoherence | v34 の reversePoint を LA で評価し、innerComparison を用いて T(u_(TA)) と結合修正の貼合を比較する。 |
| innerCoherence | 一般の F と e : F ⇒ Id に対する unitSquare を v33 の leftModification の成分に適用する。T²(u_A) を含む合成は T の合成比較で展開する。 |

v36 の innerComponent、associativityComponent と v35 の unitComponent により、採用した成分を大域的な修正と照合できる。ここでの結論は任意の A で成立する等式である。大域的な貼合全体を同一の修正型に格納した証明、非亜群への拡張、一般の η の余連続普遍性は今回の主張に含めない。

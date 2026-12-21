# DO η v38　スタック反射の五角形と単位整合性を大域的な可逆修正の等式として構成

基礎圏 K のすべての射が同型で、J は任意の Grothendieck 位相とする。空被覆を排除しない。T は v35 の endo、μ は multiply、u は v32 の unitInto。≫ は左から右への合成を表す。

## 四重合成

twice、thrice、four は Lean の comp の括弧を左から固定する。innermost、central、outermost は T⁴ ⇒ T³ の三つの強自然変換。最後の変換には TripleComparison を用い、恒等射と合成の比較を調整した。fourStart と fourEnd は T⁴ ⇒ T で、startApp と endApp が各成分を v37 の fourSource と fourTarget に照合する。

mappedGlobal は v5.71 の comparisonIso で後合成と縦合成を交換し、v36 の globalAssociativity を T で写して得る。shiftedGlobal の自然性は同じ結合修正を T で写した射に適用する。この二つと双圏の結合子を使い globalLong を合成した。longApp により v37 の longPath と成分が一致する。

globalShort は v37 の shortPath を成分とする。pentagonHom を使って globalLong の自然性をこの成分に移した。両経路の自然性を独立に仮定する必要はない。globalPentagon は同型と修正の外延性を順に使う。

## 三つの単位等式

- outerEquation は μ で globalOuter を左から合成した経路と、単位の自然性、結合修正、外側単位を使う経路を比較する。
- middleEquation は shiftedInner と恒等変換の後合成比較、globalOuter の逆を使う。v37 の middleCoherence は v34 の逆方向 swallowtail を用いた等式である。
- innerEquation は globalInner の T による像を、乗法の自然性と結合修正を経由する経路と比較する。

いずれも始点と終点を T² ⇒ T の強自然変換として固定し、Direct の自然性と v37 の成分等式から Pasted の自然性を導いた。coherence が四つの等式をまとめる。

## 適用範囲

ここで証明するのは上記の境界と比較射での四等式である。抽象的な擬モナド構造への格納、一般の非亜群、η の一般余連続普遍性までは主張しない。

# DO η v32　スタック化の擬関手と普遍射

K を圏、J をその上の Grothendieck 位相とし、P を K の反対圏から Cat への擬関手の双圏とする。1射には強自然変換、2射には可逆性を要求しない修正を取る。

## 亜群仮定を使わない構成

reflection は v31 の reflectSystem、onStrong、onHom を P の自己擬関手にする。恒等と合成の比較修正は各成分に恒等同型を置き、基礎圏の射に関する自然性を検査した。左右の whiskering、結合子、両単位子との整合性は族の成分で示した。globalUnit の擬自然性同型は diagonalSquare の逆である。

G がスタックならば、v31 の diagonalEquivalence を v11 の promote に渡した fixed により G から反射先への双圏内の同値を得る。

## K のすべての射が同型である場合

v31 の stackResult を使い、スタックの充満部分双圏に値を取る reflector と包含 inclusion を構成した。unitInto の終域は両者の合成である。合成された擬関手の単位・合成比較を含めて擬自然性を示した。

任意の F とスタック T に対し、homAdjunction は Stack(aF,T) ≌ P(F,iT) を与える。v22 の forgetHom と v31 の stackHomEquivalence の合成であり、universalArrow はその順関手が包含で射を戻した後に単位で前合成する関手であることを型に明示している。iterate は aF に fixed を適用して aF ≃ a(aF) を与える。

## 範囲

普遍射による左双随伴の判定条件までを扱う。余単位の大域化、両三角の可逆修正と swallowtail、冪等擬モナド、新しい η の余連続普遍性はここで主張しない。一般の非亜群で反射先のスタック性を結論しない。
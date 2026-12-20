# DO η v33　スタック化の余単位と左右の三角修正

K のすべての射が同型であり、J は K 上の任意の Grothendieck 位相とする。P は K の反対圏から Cat への擬関手の双圏、S はスタックの充満部分双圏とする。L は v32 の reflector、I は inclusion、u は unitInto を表す。

## 単位の制限と余単位

スタック T において、v32 の fixed は対角射を順射とする同値を与える。v22 の liftEquivalence でこれを S の内部へ移す。stackReturn はその順射を成分に持つ Id_S ⇒ LI で、非可逆修正に対する自然性も検査する。各成分の随伴から v27 の mateEquivalence により stackEquivalence を構成した。逆の強自然変換 stackCounit を ε とする。counitApp と returnApp は選んだ成分を同定する。

## 左右の三角

右三角は stackReturn と ε の合成を充満包含で P に戻す。rightApp は各成分が u_(IT) ≫ I(ε_T) であることを示す。rightModification は stackEquivalence の単位の逆を v22 の forgetHom で移したもの。

左三角の成分は L(u_A) ≫ ε_(LA) である。v5.61 と v5.62 の前合成・後合成の法則、v5.54 の三重合成比較を使い、擬関手の比較同型を残したまま両脚を作る。diagonalExchange は L(u_A) と stackReturn_(LA) を結ぶ。二重の添字における比較を計算し、exchangeModification によって A に関する自然性を示す。これを ε の脚で右から合成し、modelModification につなげて leftModification を得る。

## 証明範囲

両三角について可逆修正を構成した。二つの修正を同時に使う swallowtail 方程式は別の証明を要する。冪等擬モナドの全整合性、空被覆を許す新しい η の余連続普遍性、一般の非亜群への反射は主張しない。
# DO η v34　スタック化の両方向の swallowtail 方程式

K のすべての射が同型で、J は任意の Grothendieck 位相とする。P は K の反対圏を局所離散双圏とみたときの Cat 値擬関手の双圏、S はスタックの充満部分双圏とする。L は v32 の reflector、I は inclusion、u は unitInto、ε は v33 の stackCounit を表す。

## 証明した等式

v33 の leftModification と rightModification をそのまま triL と triR に収めた。v5.61 と v5.63 の三角修正の前合成・後合成を使い、IL 上と LI 上で恒等変換を介して二つの三角を比較し、さらに u と ε でそれぞれ合成したものが forwardPaste と reversePaste である。

一方、forwardCell は u の u 自身に対する自然性の逆、reverseCell は ε の ε 自身に対する自然性の逆から、結合子と擬関手の比較同型を含めて構成した。比較の成分は三角修正から独立に指定する。両者の成分の一致を証明した後、v26 と同じく、その一致から修正の自然性を移した。forwardSwallowtail と reverseSwallowtail は、それぞれの可逆修正と三角から作った可逆修正が等しいという主張である。

## 逆方向の検出

v31 の universal によって対角射での前合成が圏同値になる。忠実性を使って、スタックの任意の対象上の比較を対角射の像で検査した。diagonalLaw は収縮の逆の自然性から従う。v33 の stackEquivalence の単位の逆の自然性を余単位で評価し、同型を消去することで逆方向の比較を得た。空被覆をもつ点でも添字の元の存在を仮定しない。

## 適用範囲

v5.59 の IncoherentBiadjunctionDatum は Whitehead 型の証明書を要求する。ここではスタック化を双同値と仮定せず、同じ向きの二つの方程式を実際の擬関手と修正に対して直接証明した。旧 CoherentBiadjunctionDatum 型への格納、冪等擬モナドの全整合性、新しい η の余連続普遍性、一般の非亜群への拡張は主張しない。
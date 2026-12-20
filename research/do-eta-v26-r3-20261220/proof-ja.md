# DO η v26　実際の単位・余単位の二つのswallowtail条件

## 成立範囲

一般の双圏間で、v4.89の WhiteheadBiequivalenceData を与える。このデータから v24 で選んだ逆擬関手を R、順方向を F、v25 の単位を u、余単位を ε と書く。対象ごとの同値と局所圏同値から作った同じ R と、実合成上の強自然変換および三角の可逆修正を用いる。v5.59 の ofTriangleCertificate による移行で、元の修正を保つことを sameForward と sameReverse で確認する。

## 単位側

forwardCell の四つの因子は、R の合成比較、逆結合子、単位の自身の成分に対する自然同型の逆、結合子である。成分を定める際に三角修正の貼り合わせを使わない。

単位成分を F で写した像と選択済みの被覆同値の逆射との間には componentImage がある。これに沿って v24 の比較正方形を輸送し、adjustedComp・adjustedUnit・adjustedCounit を得る。forwardCellSquare により四つの因子の貼り合わせを共役擬関手の計算に移し、v5.92 の conjugationForwardFourCell_cancelled を適用する。局所忠実性による反映で forwardCore が従う。v5.91 の消去同値を使って逆向き三角修正を戻し、v5.89 の展開式と一致させる。ここで R の恒等射比較を残している。

## 余単位側

reverseCell の四つの因子は、結合子、ε 自身の成分に対する自然同型の逆、逆結合子、F の合成比較の逆である。reverseCellImage で比較同型を右から合成し、交換則と逆同型の消去により v5.98 の共役計算へ移す。v25 の contractionSquare を反転し、F の恒等射比較の逆を含む貼り合わせに v5.99 の reverseConjugationFourCell_cancelled を適用する。可逆な比較射を消去すると v5.94 の成分展開と一致する。

## 成分から大域へ

両成分の等式を先に証明し、既存の貼り合わせが満たす自然性をこの等式で輸送する。これで各族が可逆修正を定める。修正の外延性から v5.65 と v5.66 の二つの等式が得られ、v5.101 の CoherentBiadjunctionDatum に格納できる。被覆同値の二段階の選択、結合子、擬関手の比較を保持した。任意の2射の可逆性を仮定していない。

## η と C60

etaCoherent は v22 の etaRestriction と v24 の etaReverse に対する構造である。etaSwallowtails は二式の連言を返す。physicalCoherent と physicalSwallowtails が C60 への特殊化である。ηへの適用範囲は Cat 値、局所化亜群、各対象のチャート族非空、PreservesAllInternal と HasHigherLocalizationFactorization による誘導双圏に限る。一般サイトでのスタック化、任意の値域双圏への普遍性、別途定義される許容システム全体との同値はここでは示していない。

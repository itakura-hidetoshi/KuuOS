# C60 五行観測 v9　内部可換環の表示と降下同値

D を既存の物理 DO₂、PS を D の反対双圏から小圏への擬関手の双圏とする。V は Dart の開集合、Uᵢ ⊆ V は小さい型で添字付けた固定開被覆。G は切断スタックの双米田像、L は v6 の整合族の擬関手である。

## 構造

InternalRing V F はこの観測対象に特化した双圏的な内部可換環の表示である。選んだ終対象は Y(Unit)、二項積は B = Y(Fin 2 → R(V))。ここで Y は定数離散スタックの双米田像を表す。対象 F への射影 p₀, p₁ を指定し、任意の P に対して Hom(P,B) → Hom(P,F)² が圏同値であることを要求する。

加算と乗算を B → F、反数を F → F、零と一を Y(Unit) → F として格納する。binary、unary、nullary はこれらの射の作用を全ての一般化要素で従来の演算と比較する。laws は結合・交換・零・逆元・単位・分配の八法則を可逆な変更射の存在として与える。uniqueCell により同じ両端を持つ変更射は一致する。入力側の射や2射には新たな同一視を課さない。

## 証明

- observationObject では v8 powers を Fin 2 に特殊化する。v8 terminalSource と parallel が終対象の条件を与える。
- descentObject では同じ B からの射影に v6 の E.hom を後合成する。localSquare は DO η v6 densityPost による Hom 圏同値を使う。局所の変更射を結合子で移し、二つの充満関手の逆像を取って充満性を得る。本質的全射性は各成分を戻して大域の積で組み、余単位で局所に戻す。忠実性は v8 parallel による。
- 両対象の法則は v8 obsRing と descRing を再利用する。descentPreserves は E.hom と E.inv の五演算保存を v7 forward、backwardOp と v8 scalarReturn から得る。ringDescent はその証拠と既存の随伴同値を束ねる。internalSquares は順方向で射影・零・一の等式と加算・乗算・反数の可逆な比較を与える。

同値の意味は PS の随伴同値に両方向の演算保存を付したもの。mathlib の通常の圏の CommRingObj や内部環全体の双圏を定義したものではない。被覆細分に関する整合性は対象外。
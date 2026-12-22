## DO η v42 — スタック化で同値になる射の二対象判定

任意の双圏の射 f : X ⟶ Y について、X と Y への前合成が両方とも圏同値であることと、f を順方向とする随伴同値が存在することを twoTargets で同値とする。順方向の検査には v6 densityPre を使う。逆向きは v41 identityOfPrecomp で片側の逆を取り、liftEquiv と liftForward で f を保ったまま随伴同値にする。

K の全ての射が可逆で J は空被覆を許す任意の Grothendieck 位相とする。v31 diagonalSquare と v40 fixedPrecomp を用い、各スタック H に対して p と Tp の前合成の同値性を transferTest で移送する。invertedIffPair と invertedIffStacks により、Tp の同値性、TF と TG への二試験、全スタックへの試験が同値となる。pairObstruction は失敗の検出、unitInverted は T が各単位を同値に送ることを示す。

既存 C60 は不変。試験対象が二つであることは各 Hom 圏の同値判定が有限計算になることを意味しない。一般の DO η の余連続普遍性は未証明。

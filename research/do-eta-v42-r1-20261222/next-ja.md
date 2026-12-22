# DO η v42 R1 から v43 へ
2026-12-22 JST。PR #3914、main 04664900b01714e5c5a0d89331c0c220ccb3be4f。Lean は formal/KUOS/Architecture/DependentOriginationEtaV42.lean。検証対象 546f32bc0653a2b2a811d5da9e7dd83fa29a6ffa。独立認証 #50944335373。14宣言、10定理、推移的依存4364件。証拠は verification.json と publication.json を参照。大容量キャッシュは識別子と digest を記録し、読戻しで v42 の olean が独立ビルドと一致。

## DO η v42 — スタック化で同値になる射の二対象判定

任意の双圏の射 f : X ⟶ Y について、X と Y への前合成が両方とも圏同値であることと、f を順方向とする随伴同値が存在することを twoTargets で同値とする。順方向の検査には v6 densityPre を使う。逆向きは v41 identityOfPrecomp で片側の逆を取り、liftEquiv と liftForward で f を保ったまま随伴同値にする。

K の全ての射が可逆で J は空被覆を許す任意の Grothendieck 位相とする。v31 diagonalSquare と v40 fixedPrecomp を用い、各スタック H に対して p と Tp の前合成の同値性を transferTest で移送する。invertedIffPair と invertedIffStacks により、Tp の同値性、TF と TG への二試験、全スタックへの試験が同値となる。pairObstruction は失敗の検出、unitInverted は T が各単位を同値に送ることを示す。

既存 C60 は不変。試験対象が二つであることは各 Hom 圏の同値判定が有限計算になることを意味しない。一般の DO η の余連続普遍性は未証明。

## v43 の候補
任意の双圏 E への擬関手 P について、T が同値に送るすべての射を P が同値に送ることと、各単位 u_A を P が同値に送ることの同値を示す。前者から後者は v42 unitInverted。逆向きは v31 diagonalSquare に P を適用し、P の合成比較と P(Tp) の同値性を利用する。v42 transferTest と twoTargets で前合成を通じて同値を反映できるか確認する。次に P と P∘T の比較を擬自然同値へ昇格する。一般の DO η の余連続普遍性は引き続き別の証明を要する。strict空と C60 を維持する。
# DO η v43 R1 から v44 へ
2026-12-22 JST。PR #3915、main 41e923a719e3a799becfa9b0351fbe5b7573ce0c。Lean は formal/KUOS/Architecture/DependentOriginationEtaV43.lean。検証対象 937187f07e479e5e4b05eac72d91274610cd463e。独立認証 #50955529473。16宣言、9定理、推移的依存4387件。証拠は verification.json と publication.json を参照。大容量キャッシュは識別子と digest を記録し、読戻しで v43 の olean が独立ビルドと一致。

## DO η v43 — 単位族による反転判定と擬自然な因子分解

基礎圏 K のすべての射が可逆、J は空被覆を許す任意の Grothendieck 位相。T は v39 のスタック化による自己擬関手。任意の双圏 E への擬関手 P について次の四条件が同値になる。

1. T が同値に送るすべての射を P も同値に送る。
2. 各 P(u_A) が同値である。
3. P と P ∘ T は擬関手の双圏で同値である。
4. ある Q に対して P と Q ∘ T は擬関手の双圏で同値である。

1 から 2 には v42 unitInverted を使う。2 から 3 には各 P(u_A) を成分とする強自然変換を作り、v27 mateEquivalence により随伴同値へ昇格する。comparisonHom は順方向の保存を保証する。4 から 1 には擬自然性の正方形、v42 transferTest と twoTargets を使う。unitObstruction は反転失敗を単位の反例に帰着する。

既存 C60 は不変。因子分解の存在を示した。因子分解間の強自然変換・修正に関する局所同値と一般の DO η の余連続普遍性は別途証明を要する。

## v44 の候補
v43 の T = i ∘ a_J を分解し、P が単位族を反転することと、スタック双圏上の擬関手 R について P ≃ R ∘ a_J が存在することの同値を示す。順方向の候補は R = P ∘ i。実際の合成擬関手の括弧の移送を検証する。逆方向では v33 の counit と左三角、または v22 liftEquivalence と v42 unitInverted から a_J(u_A) の同値性を得る。次に a_J による前合成の Hom 圏上の同値を検査する。一般の DO η の余連続普遍性は未証明。strict空と C60 を維持する。
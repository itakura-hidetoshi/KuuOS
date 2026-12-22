# DO η v40 R3 から v41 へ
2026-12-22 JST。PR #3912、main 6e2fd9bb93d611f62a663524e957339ab1175670。Lean は formal/KUOS/Architecture/DependentOriginationEtaV40.lean。検証対象 51cf648f186303231cb514f06ed5905f12c9e45f。独立認証 #50928550233。12宣言、10定理、推移的依存4338件。R1 は型の略記、R2 は障害の存在命題の変形で失敗。R3 で型と証拠の構成を明示。証拠は verification.json と publication.json を参照。大容量キャッシュは識別子と digest を記録し、読戻しで v40 の olean が独立ビルドと一致。

## DO η v40 — スタック化の固定対象と空被覆の障害

基礎圏 K のすべての射が可逆で、J は任意の Grothendieck 位相。v39 の T と単位 u を使用する。UnitFixed は u_F を順方向に持つ随伴同値の存在を要求する。

* stackIffFixed の順方向には v32 fixed を用いる。逆方向では v11 componentEquivalence により各点同値を得て、v31 stackResult と v3 stackOfPointwise により降下を移送する。
* fixedIffEquivalent と fixedIffImage により、F と TF の任意の同値の存在、および T の本質像への所属が、それぞれ指定単位の同値性と同値になる。
* obstruction は v30 groupoidStackTest によって非固定性を空被覆上で終圏と同値でないファイバーの存在に帰着する。failedComponent は v31 liveEquivalence により単位の失敗点を空被覆上に限定する。
* fixedHom と fixedPrecomp は固定対象への単位による前合成に v31 の Hom 同値を適用する。

C60 既存構造は不変。一般の DO η の余連続普遍性は未証明。

## v41 の候補
固定対象を単位に沿う前合成の普遍性で特徴付ける。全 A に対し Hom(TA,G) → Hom(A,G) が同値なら、A=G で恒等射を持ち上げ、u_G ≫ r ≅ 𝟙 G を得る。逆側 r ≫ u_G ≅ 𝟙 (TG) は reflectedFixed と fixedPrecomp による TG への前合成の充満忠実性から、結合子・単位子を含めて復元する。v11 の同値構成を参照。さらに A=G における恒等射の持ち上げだけで十分かを検査する。これは一般の DO η の余連続普遍性とは別の段階。strict空と C60 を維持する。
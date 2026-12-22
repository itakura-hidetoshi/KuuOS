# DO η v44 R2 から v45 へ
2026-12-22 JST。PR #3916、main 12d002018262a9b767870713f04d679f5819d863。Lean は formal/KUOS/Architecture/DependentOriginationEtaV44.lean。検証対象 5f2a33607e9c6f511dddcae77408956a25c173db。独立認証 #50960475406。15宣言、6定理、推移的依存4406件。R1 は前合成の合成の型推論で失敗。R2 で結合子の型を明記。証拠は verification.json と publication.json を参照。大容量キャッシュは識別子と digest を記録し、読戻しで v44 の olean が独立ビルドと一致。

## DO η v44 — スタック双圏を経由する因子分解

K のすべての射が可逆、J は空被覆を許す任意の Grothendieck 位相。任意の双圏 E への擬関手 P に対して、各単位の像が同値であることと、スタック双圏上の擬関手 R と P ≃ R ∘ a_J が存在することの同値を示す。

標準因子は P ∘ i。v5.54 の TripleComparison を使い、三重合成の二つの括弧付けの単位・合成比較を照合する。v43 assemble により各 P(u_A) を成分とする比較を随伴同値へ昇格する。逆方向は v22 liftEquivalence、v42 の判定、v43 transportInverse を再利用する。

v33 stackEquivalence を用いた recovery により、任意の因子 R が P ∘ i と同値になることを示す。compareFactors は二つの因子を結ぶ同値を構成する。選んだ比較と整合する同値の一意性、強自然変換と修正に関する局所同値、一般の DO η の余連続普遍性は未証明。C60 は不変。

## v45 の候補
スタック双圏から任意の双圏 E への擬関手 R,S に対し、a_J による前合成 Hom(R,S) → Hom(R ∘ a_J,S ∘ a_J) を強自然変換と修正の両方で構成する。v5.61 の strongTrans・modification と v44 recovery を再利用する。逆方向の候補は i による制限を recovery R の順方向と recovery S の逆方向で挟む。まず修正の忠実性と充満性を検査し、本質的全射性・自然同型まで進める。compareFactors だけから局所同値を仮定しない。一般の DO η の余連続普遍性は未証明。strict空と C60 を維持する。
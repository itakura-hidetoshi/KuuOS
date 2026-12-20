# DO η v25 — 実際の合成擬関手の単位・余単位と両三角の可逆修正

## 対象と仮定

一般の双圏 L, M の WhiteheadBiequivalenceData E から始める。F は E.forward、R は v24 の reversePseudo E。局所圏同値と対象上の本質的全射性が入力である。単位・余単位の大域的自然性や三角の可逆修正を入力に追加していない。

η への適用は v23 の etaWhiteheadBiequivalence である。Cat 値、局所化で全ての射が可逆、各対象のチャート族が非空という条件を維持する。始域は PreservesAllInternal、標的は HasHigherLocalizationFactorization を満たす対象の誘導双圏である。C60 では physicalWhiteheadBiequivalence を使う。

## 余単位

各 X の被覆同値を e_X : F(RX) ≃ X と書く。T は e_X による共役擬関手。v24 の比較 α_p : F(Rp) ≅ T(p) の2射・単位・合成に対する整合式を edgeCell、edgeId、edgeComp に移す。合成の式には F と R の実際の合成比較が共に含まれる。

ε_X = e_X.hom とし、F(Rp) ≫ ε_Y から ε_X ≫ p への同型を、α_p の右 whiskering と modelCounit の自然性同型の合成で定める。counitComp は交換法則によって比較を隣の自然性正方形の反対側に移す。これで actualCounit : F ∘ R ⇒ Id_M を得る。途中の T と F ∘ R を同一視する等式は使わない。

## 単位

u_A は sourceCover E A の順射で、F(u_A) ≅ e_{FA}.inv は局所圏同値の余単位である。modelReturn を F で前合成した強自然変換を使い、p ≫ u_B ≅ u_A ≫ R(Fp) を局所充満忠実性で持ち上げる。unitSquare がその像を確定する。任意の2射に対する自然性、恒等射と合成の条件は、v24 の貼り合わせと忠実性による反映から従う。actualUnit : Id_L ⇒ R ∘ F を得る。

## 実際の二つの三角

forwardTriangle は F による単位の後合成と、F による余単位の前合成の vcomp である。forwardUnitImage と交換法則によって v5.52 の ForwardTriangle.naturality を移し、F(u_A) ≫ ε_{FA} ≅ 𝟙_{FA} が可逆修正となる。

reverseTriangle は R による単位の前合成と、R による余単位の後合成の vcomp である。v5.54 の TripleComparison で三重合成の括弧を調整する。middle は α_{F(Rp)} と T(α_p) を順に合成する。X, Y, F(RX), F(RY) の四つの被覆を区別したまま v5.56 の自然性を反映し、u_{RX} ≫ R(ε_X) ≅ 𝟙_{RX} を可逆修正として得る。

v5.29 と v5.31 の証明書にこの二つの vcomp と可逆修正を格納する。forwardRepresentative、reverseRepresentative が実際の合成との一致を明示する。η と物理例の前向き・逆向き擬関手が v22・v24 のものと一致することも確認する。

## 範囲

今回の三角は可逆修正の段階である。両修正をさらに結ぶ高次整合条件（swallowtail）、任意の値域双圏での普遍性、一般の位相でのスタック化、別定義の許容システムとの同値は別の課題である。空・縁起は数学的構成の解釈に属する。

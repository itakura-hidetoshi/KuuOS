# DO η v20 R3 — 随伴同値に沿う重み付き比較の輸送

固定した小さい Cat 値図式 G、スタック双圏上の Cat 値擬関手 V と随伴同値 E : U_G ≃ V をとる。I と重み P は同じ小宇宙で、J は Iᵒᵖ からスタック双圏への擬関手とする。

## 実際の比較

wrap は基礎の脚と修正をスタック射とその2射に載せる。actualLegs は V を適用し、v8 の legConeUnit と legConeComp で錐の整合性を与える。忘却擬関手の構造射の末尾の恒等射を R2 で明示した。assocUnit と assocPair は v5 の pseudoAssocEq の成分計算で括弧を合わせる。

任意の検査圏 Z に対して sourceChange は各 E_{J_i} による前合成を与える。v11 の成分同値判定と promote により随伴同値となる。mixed では v7 の extensionCompAt を使う。fibreSquare は脚の間の修正、legTransport は添字射、transportSquare は検査関手間の任意の自然変換に関して整合する。

v10 の realization_iff で全 Z の比較へ移り、正方形の両縦辺の圏同値を消去する。transport_iff は候補錐の内部普遍性を仮定しない。allTransport はこれを内部普遍錐全体に適用する。

## 適用範囲

表現可能対象が降下するなら v19 の allInternal_iff_density と合成できる。指定した生成元比較についての v11 の PreservesPresentation は随伴同値を供給し、v19 の AllDensity が保存を供給する。両条件の役割を分けた。

physicalTransport は任意の局所化後図式を扱う。physicalPresentation は元の物理系に対する W 上の随伴同値データと physicalCondition を保つ。自由余完備化の双圏同値、一般スタック化、任意の値域双圏への拡張は主張しない。
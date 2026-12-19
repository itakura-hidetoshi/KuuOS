# DO η v14 R2　小さい通常圏上の図式の保存

Lean の I は重み側の添字。図式は Iᵒᵖ 上の擬関手であり、添字圏と各値の宇宙は u に揃える。全てのスタック射と修正を基礎の強自然変換と修正で表す。

## 比較の構成

F はスタック図式を忘却したもの、X は頂点の基礎、P は任意の Cat 値重みとする。legs F X は対象 i で Hom(Fᵢ,X) を取る。probes では反対向きの結合子が必要になる。action は後合成と v6 の probeRestriction を合成する。

exchange は各 i の v5 の制限関手を束ねる。恒等と合成について、まず図式 F の制約 2 射を restrictWeight_cell で移し、restrictWeight_id と restrictWeight_comp を使う。v11 の promote により同じ順射が随伴同値を与える。

imageLegs は v8 の legAction と legSquare に恒等変換を渡して構成した。脚 p の像は tensorLeftMap G p である。内部錐 a に対する実際の比較関手は realize (a ≫ imageLegs F G X) であり、向きは P ⋆ (U_G F) → U_G X。

comparisonSquare は像錐上の coneComparison に exchange を後合成した関手と、restrictFunctor に内部比較を合成した関手の自然同型である。各脚の restrictWeightAt を使って legIsoStrong を構成し、修正との自然性も確認した。後合成側はこの自然同型で直接扱った。restrictWeight_post と v12・v13 の米田図式用判定は推移的依存に含めていない。

## 条件と限界

comparison_iff は、比較関手が圏同値であることと、全 Z に対して Hom(G−,Z) への内部比較が圏同値であることの同値。v10 の realization_iff と v6 の densityPost を用いる。この判定自体に降下仮定はない。

InternalUniversal は各スタック Y について基礎の Hom(X,Y) から重み付き錐圏への比較が同値という条件。preservesDiagram は各 Hom(G−,Z) がスタックならこの条件から保存を導く。これらが降下しない場合も保存不能とは結論しない。亜群かつ各チャート族非空なら v4 で降下が従う。physicalDiagram は v3 の physicalLift に必要な W 上の随伴同値データと physicalCondition のもとで C60 に適用する。

内部普遍錐の一般存在、任意の双圏添字、任意の値域双圏、一般スタック化、元の η に沿う最終普遍性は主張しない。哲学的対応は解釈の層に留まる。

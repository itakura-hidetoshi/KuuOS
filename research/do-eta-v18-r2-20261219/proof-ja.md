# DO η v18 — 任意重みの各点判定

板倉英俊 / Hidetoshi Itakura

I, L は同一宇宙の小圏。F は I の反対圏を添字とする Ps(L, Cat) の図式、P は I 上の任意の小さい Cat 値重み。標準頂点を X、標準錐を b、候補を Y, c とする。

1. v17 の reconstruct による r : X ⟶ Y の成分は定義上 v15 の pointComparison。表現可能性は使わない。
2. 標的 Z ごとに、米田擬関手の合成同型を probes F に制限する。任意の修正 m への自然性は各脚 p で associator_inv_naturality_right p r m に帰着する。可逆性を要求しない。
3. この同型に b による前合成を施し、結合子の逆で括弧を移す。v17 の recoverCone による同型 Φ_Y(r) ≅ c を前合成関手に移すと、r による前合成と Φ_Z の合成から候補比較への自然同型を得る。
4. v17 の assembledUniversal で Φ_Z を消去できる。標的 X と Y での検査から v13 の detectAtEnds、v11 の componentEquivalence で各点同値を得る。逆向きは v11 の promote と v6 の densityPre で全標的へ戻す。
5. 内部から各点へ進むには X の降下を明示する。Y は既にスタック。逆向きは全標的からの制限だけで成立する。亜群・チャート非空なら v16 の stackVertex が X の降下を与える。
6. C60 は physicalIso と physicalNonempty を使う。保存は v14 の physicalDiagram により、W 上の随伴同値データと physicalCondition の下で、検査した同じ候補錐に適用される。

一般位相での標準頂点の降下、スタック化、任意値域への自由余完備化の双圏同値、元の η への最終接続は未証明。「縁起」は解釈である。

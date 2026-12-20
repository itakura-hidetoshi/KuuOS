# DO η v21 R3　生成元への制限からの復元

表現可能対象が降下する場合に、スタック双圏上の小さい Cat 値擬関手 V を考える。restricted は v19 の generators と V の合成 G。反対圏の向きをそろえるため、restrictionBridge で indexedDiagram G と stackYoneda ⋙ V の間に恒等成分の強自然変換を明示した。構造射の比較は表現可能対象間の2射についての v4 の一意性に限定している。

## 標準錐から復元まで

nerveLegs はスタック射と修正を基礎の脚に移す。unwrapStackHom の各成分を v11 の promote で随伴同値に昇格し、v19 の denseAction と合成して nerveUniversal を得る。V がすべての既存の内部重み付き双余極限を保存するなら、この標準錐の像も普遍になる。

generatorComparison は v9 の lanUnit の逆と restrictionBridge の合成。triangle が指定比較を v8 の legCone に戻す。matchAt は各脚の修正への自然性、reverseBridge と matchCone は添字射との整合性を与える。realizeFunctor がこの同型を実際の比較関手の同型へ送り、v10 の realization_iff が検査圏全体の比較と結び付ける。

standard_iff が指定された比較に対する PreservesPresentation と標準錐の保存を結ぶ。recovery では v11 の densityPromotion_iff により、前向き射が指定された extendStrong と等しい随伴同値を得る。

## 全保存の判定

preservation_iff は、全内部保存が標準錐の保存と G の AllDensity の連言に同値であることを示す。逆向きには v20 の presentationTransport を使う。一般の場合、標準錐の保存だけから任意の内部表示の保存は主張しない。

局所化が亜群で各チャート族が非空なら groupoidRecovery により、V が全内部保存を満たすことと U_G ≃ V の存在が同値になる。physicalRecovery は C60 への特殊化。局所化以前の物理系からの持ち上げ条件は緩めていない。任意値域への一般化、一般位相のスタック化、擬関手双圏の同値そのものは対象外。
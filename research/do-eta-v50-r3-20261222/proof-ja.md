## DO η v50 スタック化による余連続性の移送と反映

局所サイズ u の双圏で、強自然変換 t : V ⇒ W の各成分に沿う前合成が対象 Z への Hom 圏の同値を与えるとき、V と W による重み付き像円錐の Z での比較関手が同値である条件は一致する。restrictLegs と moveSquare を構成し、v11 promote と v6 densityPost で証明する。

この判定を強自然同値に適用して NativeCocont の不変性を得る。さらに v32 unitInto に対し v31 の普遍性をスタック対象だけで適用し、v49 localTestIff と合成の対象別比較を経て reflectorCocont を導く。逆向きは v44 recovery と v49 recoveredCocont を再利用する。

基礎圏 K が亜群、J は空被覆を許す任意の Grothendieck 位相。v49 の内部余連続性、v48 の表示による余連続性と R ∘ a_J の前層上の余連続性は同値。対象は同じサイズ条件の Cat 値重みと局所離散な添字の図式。C60 の既存構造を維持。スタック化の単位と DO η は区別し、一般基礎圏への拡張、DO η の最終普遍性は未証明。

検証基点 0d1bf9804defc5e040352b075b3c296543e8edd1。正式基点 ebce2ad0b7206244021012ae747f1a057c14d987 では依存閉包外の TwoTruthsReobservationV2.lean が追加されている。R1 の射の型表示と R2 の自然性等式の適用を修復し、失敗ログと差分を保存。

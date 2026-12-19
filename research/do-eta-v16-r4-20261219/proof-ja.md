# DO η v16 R4　任意の小さい重みの各点テンソルと大域錐

## 構成

I と L は同じ宇宙 u の小さい通常圏。重み P は I から Cat への擬関手で、F は Iᵒᵖ から Ps(L, Cat) への擬関手とする。基礎の各対象 l で v15 の atPoint による評価を使い、F_l = F.comp (atPoint l) とする。vertex の値は v5 の tensor P F_l である。

基礎の射 f による Hom 図式の引き戻し pullTarget は F の射の強自然性を使う。baseMap は引き戻した普遍錐の実現である。baseCross は添字方向の交差を移すと F の自然性の 2 射が現れることを示す。これを落とすと一般の擬関手の合成は扱えない。v7 の tensorNatural を使い、右脚・左脚・交差での自然性から単位子と合成子を構成した。結合子と両単位子の整合性は F の各値の対応する公理に帰着する。

各脚 injection を強自然変換として組み、重み内の任意の射を修正 injectCell に送る。balance は基礎方向の修正の条件に baseCross を用いる。assembledCone の単位・合成には既存の tensor_unit と tensor_compositor を使う。新規の商や同一視は不要。

## 証明した範囲

evaluatedCone は各点で評価した像錐と v5 の普遍錐との可逆な修正を与える。pointUnit は v15 の実際の比較関手から恒等関手への自然同型。従って pointUniversal は全ての点で成立する。P の表現可能性は仮定しない。

局所化が亜群かつ各チャート族が非空なら stackVertex によって頂点はスタックになる。physicalAssembly は物理的 C60 上で任意の小さい重みとスタック図式に対し、頂点と各点普遍な錐の存在を証明する。physicalIso と physicalNonempty を再利用し、この構成には個別の物理的持ち上げは要らない。

各点の普遍性から v14 の InternalUniversal への昇格は未証明である。標的への強自然変換の復元と修正の完全な対応を要する。一般位相でのスタック化、任意の値域双圏、元の η に沿う最終普遍性も未証明。

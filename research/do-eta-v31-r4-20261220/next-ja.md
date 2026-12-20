# DO η v31 R4　公開結果と次の課題

亜群上の任意の Grothendieck 位相について、各 Cat 値擬関手 F に対するスタック化 aF と対角射、スタック G への前合成による Hom 圏同値を構成した。スタック性には亜群を仮定する。スタック G への前合成の同値そのものは一般の基礎圏で成立する。

認証記録 c3188719861b7f91ca1ac60c892624035364d204 に R1〜R3 の失敗証拠、修復差分、R4 両 ZIP と解説を保存した。局所記法 Sys を展開した 8 定理の文は全版で一致した。R4 は 22 宣言の公理集合と 8 定理の実 Lean MCP 検査を通過した。実際の推移的依存 3710 件に v30 の groupoidStackTest と forcedTerminal、v11 の promote、v3 の cancelDescentPostcomp を含む。

v32 の候補は onHom に恒等と合成の比較を与え、スタック化をスタックの誘導双圏への擬関手として構成すること。diagonalComparison と reflectedComparison を再利用して単位の整合性、再適用の同値、包含への左双随伴を順に検査する。一般位相における新しい η の余連続普遍性は引き続き未証明。

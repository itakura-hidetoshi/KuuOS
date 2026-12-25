# DO η v124　恒等脚と最大篩

板倉英俊　2026年12月25日 JST

## Lean が扱う範囲

任意の小サイト上の Cat 値擬関手 F に対し、X 上の圏は v120 の Label を恒等脚で評価したものとする。firstAt は対象を保つ。firstKernel は射 m,n の像が一致する必要十分条件を、恒等脚への引戻し後の等化篩が切片で被覆になることとして与える。F が前スタックのとき firstBijective が Hom 上の全単射を与える。空被覆を除外しない。

reindex は恒等脚に入る切片の射と v121 の baseFunctor の合成。reindexEval が各脚の Hom と層の切断の比較を与える。reindexUnit は元の射に対する第一単位と引戻しの可換性を与える。全切断上の合成比較の自然性は別途必要である。

prolong は標的 G が前スタックのとき、与えた Hom 前層射を層化経由で延長する。prolongSeq は入力が合成を保てば延長も合成を保つ。prolongSquare は両端の射が各脚の局所代表で可換図式を与えるとき、任意の切断でも同じ図式が可換になることを示す。入力の前層射を任意の擬自然変換から作る段階が残る。

前スタック F に対し、embedCover は任意の被覆篩 R の降下データ圏をチャート圏に充満忠実に送る。第二単位 secondAt は最大篩の比較との合成。最大篩の比較が同値であることだけに最小位相の既証明を使う。元のサイトの位相は変更しない。D の篩の脚 f に沿った引戻しは最大篩を持つため secondLocal が成り立つ。空篩ではこの全称命題から脚の存在を引き出せない。

Units は未構成の入力を明記する。finish は v123.complete で assemble を供給する。compositeHom と generators と toRaw は Units に依存する。v118 の無条件化、任意の擬関手への大域的な前スタック化、二段の擬自然単位、修正を含む両 Hom 圏同値の完成は主張しない。

## 交換の方向

v123 の Five の生成規則について directedSide は始端の印が非増加であると示す。両方の4射が正の長さなら順方向の初期値は 2、到着値は 1。逆向きの5射は存在しない。一方が長さ零なら v123.fourOrders により両端が一致するため単位で戻れる。順方向は v123.fifthExchange が常に与える。これは当該生成規則の範囲の分類である。

weightFive は square の個数を数える。chainCost と exchangeCost は個数の一致を示す。distinctPastes が示す通り合成順序の異なる構文証拠は残る。6射の存在、C60 の真正 Five との同一視、全高次圏の完成を主張しない。

## 認証記録

[PR #4066](https://github.com/itakura-hidetoshi/KuuOS/pull/4066) ｜ [Lean](https://github.com/itakura-hidetoshi/KuuOS/blob/e17bbf798dca229b022e102f52da1a21817604fc/formal/KUOS/Architecture/DependentOriginationEtaV124.lean) ｜ [独立認証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51730208862) ｜ [Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51731526866) ｜ [受領書](publication.json) ｜ [未認証の補論](extension.md)

40宣言、26定理。推移的依存の検査は11,544件。失敗記録と修復内容は受領書に併記した。

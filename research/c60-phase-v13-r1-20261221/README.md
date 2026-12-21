# C60 五行観測 v13 — 内部可換環表示の双圏と降下同値の持ち上げ

板倉英俊 / Hidetoshi Itakura. Apache-2.0.

## 対象と射

対象 Presentation は開集合 V、入力スタック上の Cat 値擬関手 F、v9 の InternalRing V F と Acts の証明を持つ。v9 は二項演算を指定した射影を通じて説明するが、一般化元の任意の変更射に対する演算の作用は独立のフィールドにしていない。Acts は加法・乗法・負号を通じた変更射の存在だけを求める。一意性は v9 uniqueCell から従う。大域切断と降下族の両方で v5 isoFromMap と v7 calcCongr からこの条件を証明した。すべての v9 表示で Acts が自動的に従うという主張は含めない。

1射は基礎の擬自然変換に v12 PreservesAcross の証明を添えた RingMap。inputIso は同型の両方向へ Acts を適用し、平行な変更射の一意性で逆元法則を得る。identityPreserves には右単位子、composePreserves には後合成による比較同型の輸送と結合子を使う。

2射 RingCell は基礎の変更射を保持する。演算比較と変更射からなる平行な合成は対象の uniqueCell で一致する。水平合成の両側の whiskering、垂直合成、結合子と単位子は基礎双圏から持ち上げた。presentationBicategory は mathlib の Bicategory の五角形、三角、交換則を含む。元の Kuu の任意の高次証拠への薄さや可逆性は仮定しない。

## v12 との照合

globalRingDiagram と localRingDiagram は被覆付き開集合の圏からこの双圏への擬関手。射は v12 basePreserves と locPreserves による。ringDescentMap と ringAssemblyMap は v12 varyingRingEquivalence の両方向の証明を使う。liftedDescent では各 fiberEq の単位と余単位を modification に持ち上げ、随伴同値を構成した。underlyingDescent は両図式の射、順逆の成分および順方向の自然性の比較射が v12 のデータに定義的に一致することを示す。開制限そのものの可逆性を主張しない。

## 再現

直接執筆。基底 eb8ac73b020dce58496ef83bbf5668d175b932ce。正本カタログ 17398712794 の 3,012 ファイル、37,624 宣言プレビューから内部環、演算保存、誘導双圏、持ち上げを名称検索。v7–v12 と DependentOriginationExactLiftableClassificationBicategoryV5_41 の実装を照合した。後者の分類対象と実際の持ち上げはこの環表示と型が異なるため、双圏インスタンスの構成方法を参照した。名称検索は新規性を保証しない。新しい原点、商、公理や充填可能性を追加していない。

python3 check.py で保存された検証 ZIP と独立認証受領書を再照合できる。

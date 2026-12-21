# C60 五行観測 v12 — 開集合の制限と被覆細分

板倉英俊 / Hidetoshi Itakura. Apache-2.0.

## 適用範囲と構成

i : W ⟶ V に対し pullAtlas は各 Uₖ を W ⊓ Uₖ に置き換える。元の添字を保ち、空の交わりも許す。被覆性には開集合束の分配律と W ≤ V を使う。pullCover は v11 の被覆圏の間の関手で、指定した細分選択をそのまま送る。

Covered は開集合とその小被覆の組。Change は逆向きの基底包含、細分選択と開集合の包含を保持する。varyingGlobal は v2 restrictStack の米田像、varyingLocal は v10 refinement を各射に割り当てる。changeSquare は二重制限を v4 sectionTest で比較した可逆な変更射。varyingDescent の擬自然性で恒等・合成の整合性を与える。varyingAssembly は changeSquare と各成分の単位・余単位を合成して構成した。varyingRingEquivalence は各成分の両方向の演算保存を v11 allRingCovers から得る。

v9 Preserves は両端に同じ開集合を要求するため、異なる開集合を許す PreservesAcross を導入した。sameRegion は同一基底での定義的一致。basePreserves は v7 calcRestrict を、locPreserves は v10 opIso を再利用し、零・単位の制限は各成分で直接検査。pullbackSquare は両方の制限の五演算保存と可逆比較を合わせる。mixedIso と mixedChoice は細分と引き戻しの順序および細分選択変更との整合性を表す。

同値は二つの図式の間であり、任意の開制限の可逆性は主張しない。平行変更射の一意性は成分の型と存在を確かめた上で離散切断とその降下族に限定する。絶対原点、新しい商、入射の可逆化や充填の仮定は追加しない。

## 来歴

直接執筆。基底 cd8219a9fbd909c3b62c3611c893486638bf4374。公開カタログ 17396806692 の 3,011 ファイル・37,594 宣言プレビューを対象に被覆の引き戻し、基底変更、制限、米田、環輸送の名称を検索。v2、v4–v11 の定義と型を照合。既存の局所制限、擬関手、随伴同値とその DO η 系列の依存を維持した。名称検索から新規性は結論しない。検証の再照合には python3 check.py を使う。

R1 は pullAtlas.covers の冗長な change に対する unusedTactic 警告をエラーとして検出した。R2 の Lean 差分は当該1行の削除のみ。定理文、証明条件、警告検査は維持した。

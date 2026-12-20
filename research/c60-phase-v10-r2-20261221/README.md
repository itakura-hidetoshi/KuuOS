# C60 五行観測 v10 — 開被覆の細分と環降下

板倉英俊 / Hidetoshi Itakura. Apache-2.0.

## 構成と適用範囲

基底は 4885593e0cfe9bc71568d902befa2ce1bbc0c617。直接執筆。小さい添字の開族 U, W に対して各 k の包含 dₖ : Wₖ ⟶ Uᵣ₍ₖ₎ を与える。入力スタック X における対象 a の k 成分を aᵣ₍ₖ₎ ≫ restrictStack dₖ とする。射は同じ制限による右 whiskering で送る。

1. overlap は任意の共通部分 T から Uᵢ ⊓ Uₗ への包含で既存の比較を制限し、v4 sectionTest で二重制限を照合する。refinedCompatible は T = Wₖ ⊓ Wₗ への特殊化。貼合解を選ぶ必要はない。
2. 入力の変更との比較は結合子。v6 componentIso と familyCellExt を使い、降下族の値域で必要な比較の存在と平行射の一意性を分ける。identityIso、compositeIso、choiceIso は被覆仮定なしで成り立つ。異なる添字写像の等号を要求しない。
3. U と W が同じ V を覆うとき、triangleIso は二重制限を直接制限と比較する。viaGlobal は余単位から ρ ≅ E_U.inv ≫ E_W.hom を与える。逆射 E_W.inv ≫ E_U.hom と順射 ρ に対する二つの同型を構成し、mkOfAdjointifyCounit で随伴同値にする。
4. v7 calcRestrict で一般化元の加法・乗法・負号を、比較三角で v8 scalarFamily の零・単位を輸送する。逆向きは backwardOp、forward、scalarReturn を合成する。ringRefinement は v9 Preserves の両方向を束ねる。choiceTriangle は細分選択の変更が三角と可換であることを表す。

## 再利用範囲

公開カタログ 17393900552（3,009ファイル、37,558宣言プレビュー）を名称で横断検索し、C60PhaseObservationV1–V9 と DependentOriginationEtaV11 の正本を参照。ContextualDescentV1_1 の RefinementCover は根からチャートへの射、RefinementTransitivityCalcRepairV1_2 の RefinementOfCover は従属添字を使う。ここでは独立した添字型と開集合の逆向き制限に対応する v5 compatibleFamily と v6 families を使用した。DO η v11 の promote は v6 represented を通じて使用。検索は新規性を保証しない。

細分比較の可逆性の対象は降下データ。元の入射やすべての高次証拠の可逆性は主張しない。トーサーの大域的原点、商、充填操作は追加しない。全被覆の圏上の環値擬関手を別構造として束ねる作業は範囲外。

## 検証履歴

R1 は宇宙引数を含む局所記法の quotPrecheck で失敗した。R2 では略記を展開し、表す型を維持した。各版の候補と診断は artifacts の検証 ZIP に保持。照合は python3 check.py で実行する。

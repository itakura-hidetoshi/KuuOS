# C60 五行観測 v11 — 固定した開集合の全小被覆にわたる降下

板倉英俊 / Hidetoshi Itakura. Apache-2.0.

## 構成

固定した V について OpenAtlas V は小さい添字型、開族、V への包含と被覆証明を持つ。Step A B は B の各開集合に対して A の包含先を指定する。細分選択は射の一部であり、異なる選択を同一視しない。恒等は恒等選択、合成は選択写像の逆順合成と包含射の合成である。

descentDiagram はこの圏の LocallyDiscrete から入力スタック上の Cat 値擬関手の双圏への擬関手。対象は v6 families、射は v10 refinement、恒等と合成の比較は identityIso と compositeIso.symm。擬関手の結合・単位の整合条件は比較の存在を確立した上で v7 localParallel により従う。globalDiagram は大域切断対象の米田擬関手を値に取る定値図式。

descend の自然性は v10 triangleIso の逆と左単位子の合成。assemble の自然性は viaGlobal と各被覆の随伴同値の単位から構成した。allCovers は v9 ringDescent の単位と余単位を modification に組み上げて随伴同値化する。allRingCovers は各成分の順逆で、allMaps は各細分の順逆で v9 Preserves を保証する。allRingTransport が図式の射と大域比較を結び付ける。

pickCocycle、pickHorizontal、pickDescent は、異なる選択の比較について縦合成、横合成、降下との可換性を表す。LocallyDiscrete の平行な異なる射に新しい 2 射を仮定しない。比較は値域で構成する。五行トーサーの原点、商、入射の可逆性、充填可能性を追加していない。

## 再利用と範囲

直接執筆。基底 91fb5c24bc06392d3e1674f594653e6d348bfece。カタログ 17395536354 の 3,010 ファイル・37,575 宣言プレビューを横断して被覆・細分・擬関手・比較の名称を検索。v1–v10 と DO η v11 の blob を照合し、DO η v4 の LocallyDiscrete の扱い、v6 の擬関手構成、v7 の平行変更射一意性、v9–v10 の内部環と比較を再利用した。一般の RefinementCover は根からチャート方向であり本構成は開集合の包含を使う。検索は新規性の証明ではない。

対象は同じ V の全小被覆。環対象と演算保存を伴う擬関手として提示した。任意の内部環からなる独立した標的双圏の一般論や、V 自体の変化への拡張は含めない。check.py と verification.json により artifacts の検証 ZIP を再照合できる。

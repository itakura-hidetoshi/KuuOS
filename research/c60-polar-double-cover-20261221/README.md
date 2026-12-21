# C60 極交換の非分裂中心二重被覆と四象

基準 8ca177d7ec13bf5b3135de9e8e5515499adcb9d8。正本カタログ3019ファイルの宣言を DoubleCover、Dicyclic、BinaryDihedral、movingSquare、C60FourImage、FourImageActual、PolarEquivariance 等で検索した。名称検索による新規性の主張はしない。旧 Gray v5.170、v5.172 は導入しない。現行 C60PoleExchange の D5、作用、忠実性、生成元、C60StrictPolarReal の極、共役、四象のフラグ、入射と単射、C60PolarEquivariance の State、movingSquare、moveMul、transportMul、componentTransport を利用する。imports.json はリポジトリ内の推移的依存56件の Git blob を記録する。

## 構成と限界

被覆元は (g,s)。g は D5、s は符号ビット。積の符号は s+t+b(g)b(h) mod 2。反転を二回重ねると符号が残る。down は全射で各ファイバーがちょうど二元。中心元 central は位数2で、全反転の持ち上げの平方に等しい。このため down の群準同型切断は存在しない。turn は位数4、step は五行の相生で、共役により逆転する。群の被覆であり曲面の被覆を主張しない。

複素輸送の符号補正は s+b(g)[p=南]。従来の固定基準の輸送に掛けると、turn の作用が移動元の局所共役に一致する。二回で複素振幅が −z になり極と五行は戻る。作用は状態全体で忠実。振幅ゼロでは符号を数値から検出できない。陰陽射影の同変性も保たれる。

## 四象との対応

北極を基準とし、端点ビットを s、隣接面ビットを s xor b(g) と選ぶ。この追加規約で turn は (a,b) ↦ (b,¬a)、central は (a,b) ↦ (¬a,¬b)。太陰 → 少陰 → 太陽 → 少陽 → 太陰。各辺で C60FourImageActualFlag に対応し、二回後のフラグは元と異なる。四象作用の核は五行回転の部分群。五行座標を別に保つと bridge が任意のチャート、複素振幅、五行、四象、被覆元について作用と読出しの可換性を与える。端点と面を選ぶ順序の一意性、全グラフの回転、伝統的命名の必然性は主張しない。

## 検証

- R1 15052db09f7ae3e2fa63285fad77e163b77b7a1c / 50753856525。transportSign の場合分けと bridge の定義的等式の証明が未完で失敗。エラー回復の出力は認証外。
- R2 b9cd8be4abc6afa90d351d605aee0d6dd8677b09 / 50754355599。g.b の場合分けと rfl を追加。定理文の差分なし。別 boot ID の両 runner で Lean 4.30.0-rc2 による検証に成功。30定理すべての公理集合は propext, Classical.choice, Quot.sound。両 .olean SHA-256 779fa8fa0277dbbdede855aa3720c6f5a6cb35c63fb5078916dbe9169e419c1b
- 正式候補 24054efa2b5824c910e58ba75e67fce83c6f019e、ソース blob 0b0ea0552966f6cd059e2d55ea33a0366baac1a9 は R2 と一致。
- 各 ZIP のバイト数、SHA-256、CRC と該当版のソースを確認。

- 17418420100.zip polar-double-cover-r1-sandbox sha256:a5bfb2d9f25052b65e6b72144444b1fd183d573029b4ebbe9b54f36f8d213736
- 17417138595.zip polar-double-cover-r1-independent sha256:87965a88a6d060629078bf20d49a45d65cf513f094b3166900a7f3b317b8bd04
- 17418062179.zip polar-double-cover-r2-independent sha256:8805da355199306f9f9a1e9e3bbc7de161b82f0219805694d416b5d5acff002d
- 17417504629.zip polar-double-cover-r2-sandbox sha256:69c1856de986f37f3865855ae0a5aed9329bad430aa4eabe55c34e0f74978add

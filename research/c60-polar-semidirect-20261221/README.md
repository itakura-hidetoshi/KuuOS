# 五行と四象の半直積

基準 3176d5670d895faab4a8089a930efc4368205546 の正本カタログ3020ファイルを Semidirect、Dicyclic、C60PolarDouble、FivePhase 等で宣言検索。Kuu.F112.PolygonNativeC60StrictIsotropySemidirectProduct の一般構成は分裂射から核と共役作用を作る。今回は具体的な ZMod 5 と ZMod 4 への座標、作用、四象の読出しを同時に指定するため、固定 mathlib 5450b53e5ddc75d46418fabb605edbf36bd0beb6 の SemidirectProduct に直接 MulEquiv を与えた。新規性は主張しない。

既証明の C60PoleExchange.signAct、C60PolarDoubleCover の Cover と積、normal、imageFibres、imageEquivariant、imageKernel、nonsplit、signAction を再利用。imports.json に推移的なリポジトリ内依存57件を記録。Gray 系列の再導入なし。

## 座標

g の五行を a、極交換ビットを b、残留符号ビットを s とすると coordinates(g) = (a, b + 2s)。逆は pack。極交換どうしの積で生じる符号が mod 4 加算の繰上がりに一致する。積は (a,j)(d,k) = (a + (−1)^j d, j+k)。五行と四象には乗法記法の Multiplicative (ZMod n) を用いた。全要素の標準形 step^i turn^j は一意。

四象の順序は前回と同じ太陰、少陰、太陽、少陽。positions と imageTranslation が四象の実際の作用を mod 4 の平行移動として同定する。作用 phi の核は 0 と 2。四象の2は五行を固定し複素振幅を反転する。四象への射影 fourProjection の核は五行回転で、fourSection が群準同型切断を与える。一方 down は四象座標の偶奇だけを取り出し五行座標を保つ。down の核は残留符号の二元で、既証明により切断はない。distinctExtensions はこの二つを同時に述べる。

## 検証

- R1 702f6498536dc594c69bd889e0c688c6281c5f82 / 50757087016。別 boot ID の両 runner で Lean 4.30.0-rc2 による検証に成功。18定理すべての公理集合は propext, Classical.choice, Quot.sound。両 .olean SHA-256 9fc7f5958a5fd4313df86cd668175dc426f1ab1b16a4e522cc27e3864eb59337
- 正式候補 230ca3538d2f5435b06bcdbef003cd343f05c17e、ソース blob d30c465690227774738d52fa7beeb57454aebe72 は R1 と一致。
- 各 ZIP のバイト数、SHA-256、CRC とソースを確認。

- 17418378758.zip polar-semidirect-r1-sandbox sha256:b4db056bdb5ae00d1f0c13192d81b2ee4ecc5055e46de1408256b41b0c943fbb
- 17418318330.zip polar-semidirect-r1-independent sha256:c22b3ef4807d4389554e177174afe7f1d970523de08a007ccf8f986a23c740dd

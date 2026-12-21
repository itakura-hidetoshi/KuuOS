# C60 極交換と複素共役の strict 空での再証明

旧 formal/KUOS/DependentOriginationGrayC60YinYangFourImagesV5_170.lean の11定理に対応する結果を、物理的な C60 と v2.4 LocalRealFrame を用いて再構成した。旧系列は参照対象のみ。型をまたぐ定義的等しさは主張しない。

固定チャートで κ は ±複素共役。極交換で κ は −κ になり、(z+κz)/2 と (z−κz)/2 は交換される。両射影は冪等で和は恒等。極とチャートを同時に反転すると κ は不変。符号の割当てはモデルの選択で、負の共役は体自己同型ではない。polarDart が既存 flipDart と両極五角形の入射をつなぐ。四象は各辺の二端点と二隣接面の選択。辺を保持した総数は360。

## 検証

- Base 99528c43f32dab3327a48c31c1b70ba6fd0aa9ff
- Formal 38e6961a92bdcae720b805a208120bbde9fbd986 / formal/KUOS/Architecture/C60StrictPolarReal.lean / blob b2341a13bce55edf0767f95ed936594d07c33cdb
- R1 5db9469ecfef78313919fa1ac0d9581c76862e30 run 50746830811 は Lean 成功後、複数行の公理出力の空白処理で失敗。
- R2 a938876919bb35b49aa8837a84772d84f8fe4f5e run 50747369109 は監査の空白処理を修正。同一 Lean ソース。別 boot ID の sandbox と independent が成功。
- Lean 4.30.0-rc2、21件の公理の和集合は propext, Classical.choice, Quot.sound。4 ZIP のサイズ、SHA-256、CRC、ソースを照合。全 .olean SHA-256 ecbe0306a8e4573ba340d43b60fd3ab7b451b8fd5a631277229137a00a946c91
- imports.json は基準コミットの推移的なリポジトリ内 import 54件と Git blob。旧 Gray 系列への依存なし。外部 mathlib は各 ZIP の manifest 参照。

- 17415105521.zip polar-real-r1-sandbox sha256:adaea988e022d456fcdb195631b027681bbf293353d1f9a2eeaa97f07add3938
- 17415076331.zip polar-real-r1-independent sha256:b931bf637d82a6465766a97a733f1713983d29c1567d41e58d08a4e4d546c87a
- 17415072617.zip polar-real-r2-sandbox sha256:6f5ae4fa766b8acfcf91231627921f92ed263c022a739a1d8dcf629d13271998
- 17414693481.zip polar-real-r2-independent sha256:205a22268423968dce844290b5ecd81250e38226ad07b7a8e35da126342a78f3

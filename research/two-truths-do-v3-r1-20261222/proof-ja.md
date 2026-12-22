# 二諦再観測 v3　左右のη表現からペアの代用可否を復元する

対象は [正本 v7.11 の _pair_records](https://github.com/itakura-hidetoshi/KuuOS/blob/fb965c4a0be92dfc369370b4b954e41746a46b5f/runtime/kuuos_runtime_two_truths_noncollapse_v7_11.py) が受け取る検査済みの二対象。Subject は対象ID、勝義側の状態とキャリアID、世俗側の世界ID、観測状態、運用署名の六項目を保持する。入力の適格性は上流で確認する。

## 許可の必要十分条件

左右の勝義側の状態がともに安定し、キャリアIDが等しく、両世界が観測済みで、運用署名が等しい場合に限りペアの代用を許す。世界IDの一致は要件に含めない。permitIff と forbidIff は同じ条件の肯定と否定を扱う。meaningIff、refutedIff、pendingReason により、保留・障害時には同値性は未確定で、相違確定には双方の安定と異なるIDが必要になる。混在時は障害を主分類とし、各端点を読み戻せる。worldVeto は勝義側の一致と代用禁止が両立することを示す。

## η評価と再観測

局所化圏が亜群で各チャート族が非空という v4 の前提下で、共通の文脈 c と検査済みの二対象をとる。定値の離散 Subject スタックを repCellExt、repCatIso、isStackOfGroupoid で構成する。η評価の逆関手により各対象を η(c) からの射で表示し、余単位から六項目の復元を得る。recoverCell と etaCompareCell はこの値域で2射に沿う読出しと比較結果の不変性を示す。任意の高次射の同一視は導入しない。

etaClassify と etaDecision はη表示上で元の比較結果と許可・禁止・相違判定を回復する。両側の再観測を必要とする場合は、pairReentryIff が v2 の packetEtaIff を左右別々に適用する。射影数も全射的な再索引も左右で異なってよい。両側の観測行の検査とη上の代用許可の連言が、元の両検査と Compatible の連言に同値となる。この依存経路には v1 の etaGateIff、v31 の familyMap と v4 の etaEvaluation が含まれる。

## 実行照合と境界

Python の実関数から、左右の勝義状態3種ずつ、世俗状態3種ずつ、ID・署名・世界ラベルの一致／不一致を掛け合わせて648例を作る。未観測の署名は正本と同様に空文字とする。Sandbox で6分類、三値の同値判定、代用フラグ、区別フラグを Lean で照合する。別ランナーは証拠ZIPとLeanの依存・公理を再検査する。

短縮IDの単射性や元の観測値の同一性は主張しない。キャリアIDと運用署名は入力であり、JSONの検証、署名の算出、対象と全行の来歴の照合、再試行対象の選択、外部行為の権限は今回の定理の範囲外。実行時の保留や障害を相違確定に変えない。

正本 fb965c4a0be92dfc369370b4b954e41746a46b5f のカタログ 17523805336 で reobserv、etaEvaluation、pairdecision、substitut、samvrti、paramartha、twotruth、packetGate、paircomparison、noncollapse を検索した。CoreGovernance の TwoTruthsGap は境界保存、GK5CA は多項式代入、F112 P81 は経路読出しの障害を扱う。二対象の比較判定には型と仮定が適合する DO η と二諦再観測の既証明を用いた。
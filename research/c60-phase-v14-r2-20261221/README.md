# C60 五行観測 v14 — 一般化元の変更射への作用の判定

板倉英俊 / Hidetoshi Itakura. Apache-2.0.

## 数学的な範囲

v9 の InternalRing V F を固定する。負号は unary と右 whiskering により無条件で作用する。二項演算については testSquare の本質的全射性から引数対 a,b の代表 q を選び、二つの射影と a,b の同型を得る。充満性で引数の変更射を q の間の射に持ち上げ、v8 parallel から関手法則が従う。これが pairFunctor。加法または乗法の構造射との後合成が binaryFunctor である。

actsIffMatches は、各引数対で q から計算した加法・乗法が指定された plusAt・timesAt とそれぞれ同型になることと Acts の同値を示す。actsIffStable により、任意の変更射への作用を調べるには同型な引数への置換に関する二項演算の安定性だけを調べればよい。順方向は v13 inputIso を利用する。逆方向では置換の安定性を一度だけ使い、任意の変更射を binaryFunctor で輸送する。

representedMatches は、引数対が実際に射影の対なら、選んだ代表と元の表示射を比較して Matches を導く。actsOfExactPairs は全引数対が等号で表示可能な場合の十分条件。obstructionIff は失敗の必要十分条件を非表示対での比較失敗に局在化する。等号で表示できないことだけから失敗は導かない。反例の存在や全 InternalRing での無条件の成立は未確定。coveredMatches は v13 globalActs と localActs により C60 の両対象で比較が常に成立することを示す。

## 来歴と検査

直接執筆。基底 a6e6fa333dec0f62bff8b0dda901a0652cd66b34。カタログ 17404025897 の 3,013 ファイル・37,648 宣言プレビューを名称検索し、v8 powers・parallel、v9 testSquare・InternalRing・localSquare、v13 Acts・inputIso・globalActs・localActs の型を照合した。検索は新規性を保証しない。代表選択は普遍性の証明内の選択であり、五行の原点も新しい商も加えない。

R1 は同型を構成する際の fin_cases で Prop からの除去制限に抵触した。R2 は添字の等式で場合分けし、定理文を保った。python3 check.py により検証 ZIP と独立認証受領書を再照合できる。

# DO η v130 — C60 の六角形に沿った五行系の整合条件と同期更新

板倉英俊（Hidetoshi Itakura）　2026年12月25日 JST

## 20面の検査と大域配置

既存の Physical の 12 個の五角形を頂点集合 Vertex として、六角形どうしが共有する 30 本の cross 辺に向き付き位相差 d(e) ∈ ZMod 5 を置く。twoHex と distinctHex が両側の実六角形への接続を確認する。faceEdges は各六角形の三つの cross 辺に対し既存の triangleEdges の順序で d₁ + d₂ = d₃ を要求する。六角形の残り三辺は同じ五角形内の接続であり、このモデルでは独立の辺変数を与えない。

descent は全20面の条件が、北の位相を任意に指定したとき全30辺を満たす配置が一意に存在することと同値だと示す。integrate が復元式、integrateExact が整合性の証明である。ambiguity は同じ辺データを持つ二配置を結ぶ一様な平行移動が一意であることを示す。配置を商にしない。各五角形の局所表示は P(v) + g(v) で実際の位相に移し、physicalFrame と updateFrame が基準変更の自由を保つ。

## 更新規則と障害

ここで選んだ伝播木は北から上環5点、対応する下環5点、下環の0番から南へ進む。南への辺は逆向きなので差を引く。北を変えず全点を同時更新する。threeRounds と twoNotEnough はこの方式の最悪時の復元回数が3であることを示す。任意の非同期方式の収束や自発的な起点選択は含まない。

- fixedTree と allEdges により、木での停止に全六角形の整合性を加えたとき、かつそのときに限り、全辺を満たす。falseStability では上環の1辺だけを +1 として、零配置のまま停止しても解が存在しない。defectTest で残差を辺ごとに測れる。
- compileShift は 0,1,2,3,4 を空語、相生、相剋、相侮、母へ写す。+1 の代表として相生を選んだ。子との同一視はない。updateLaw、updateThree、stableObservation で v129 の runBoard と DO の表示に接続する。recordedStep は記録付き更新を与える。
- orderWitness は北から上環、上環から下環への二つのコピー操作の順序で結果が変わることを示す。noncommutingWords は記録付き相生・相剋の非可換性を示す。一般の作用代数の分類は含まない。

## 陰陽反転と容量

既存の ProcessParity.convert を位相の符号反転で表現するモデルを採用した。signLaw、signedGradient、signedDescent、signRelax により配置と辺差を同時に反転すると整合性と更新が保たれる。一方 noLetterFlip は、5関係の各変位を反転する単射が存在しないことを示す。相生と子が両方とも母へ移るためである。幾何学的な南北交換そのものとは区別する。

自然数の入力 n、倍率 k、容量 c に対し既存の admittedQi と heldQi を使う。通過量 min(kn,c) が n を超える条件と下回る条件を amplify、suppress が与える。account は保留量を含めた収支。balance は反対向きの二入力の通過量差を五元位相で読む。cancellation は mod 5 での相殺、saturation は全辺で両方向が同じ容量に達した場合の整合性を示す。実測量や生理作用への対応は仮定していない。

直接 import は DependentOriginationEtaV129 のみ。strict空と C60 の既存ファイルは無変更。

## 認証記録

[PR #4080](https://github.com/itakura-hidetoshi/KuuOS/pull/4080) ｜ [Lean](https://github.com/itakura-hidetoshi/KuuOS/blob/89ae4c53dd397e059e0be094734da9db5fb8db4c/formal/KUOS/Architecture/DependentOriginationEtaV130.lean) ｜ [独立認証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51772325381) ｜ [Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51773323645) ｜ [受領書](publication.json)

51宣言、35定理。推移的依存の検査は9648件。失敗記録と修復内容は受領書に併記した。

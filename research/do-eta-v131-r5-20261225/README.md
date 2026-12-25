# DO η v131　五行の自律分散更新と六角形障害の修復

板倉英俊（Hidetoshi Itakura）　2026年12月25日 JST

## どの初期配置から整合状態に到達できるか

C60の五角形に対応する12頂点で、未観測を none、既知の位相を some で表す。pulse は選ばれた辺の一方向だけを読み、宛先が空なら、送信元に辺の変位を加えた結果を v130 の compileShift と v129 の advance で書く。逆方向は変位の負を用いる。既知値は保持する。辺差は固定し、最新値を読み、各有向辺は任意の時刻より後にも選ばれるとする。待ち時間に一様な上限は置かない。

- coverage は少なくとも一つの既知値から全頂点に値が届くことを示す。連結性は v130 の ambiguity を既知領域の指示関数に適用して導いた。
- convergence は辺差を実現する任意の配置 x に対し、有限時刻以後に全頂点が x に一致することと、初期既知値が全て x と一致することの同値である。矛盾した入力も上書きしない。
- anySeed と organization は任意の一頂点に一値を与えた場合の判定である。全20面の閉条件と、辺差を実現する一意な配置への収束が同値になる。位置は任意で、値は初期条件である。更新規則に特定の極は登場しない。局所基準の取り替えによる物理辺差の不変性を gaugeInvariant で使う。
- fairOscillation は別の規則に対する反例である。有向三角形で既知値の上書きを許し、A→B、C→A、B→C を毎巡実行すると (1,0,0) と (0,1,1) が交互に現れる。全C60有向辺に対する反例への拡張は主張しない。

## 隣接二面だけからの訂正

各面の残差は前二辺の和から第三辺を引く。閉じた辺差に一辺だけ非零の誤差を加えると、異常面はその辺の両隣に限られる。両面が異常な辺は一本に定まり、一方の残差に向きの係数を掛けると誤差を復元できる。correction は元入力を残して補正量を返す。repair は差し引いた結果が元の閉じた辺差と等しいことを示す。falseStopRepaired は v130 の停止反例にも適用する。複数故障への適用には別の条件が必要である。

## 陰陽と履歴

元の五関係に第六の標識を一つ加え、相生と母、子と追加標識、相剋と相侮を交換する。追加標識は Extended 型に属し、頂点の欠測とは別の用途である。符号反転と二重反転による語の復元が成立する。元の五文字だけで単射が作れないことは noLetterFlip を再利用した。位相が一巡しても非空の語を追記した状態は戻らない。recordFixed は記録まで固定する条件を与え、historyCycle と traceCriterion は非全射性、順序の識別、完全な履歴からの復元を保存する。

## 流入と保留の収支

各回に新規流入 i だけを g 倍し、前回の保留 B に加えて容量 c まで通す。固定係数では B(n) = max(0, B(0) + n(gi − c))。容量に余裕があれば遅くとも B(0) 回で保留が消え、等しければ保留は一定、超過時には毎回少なくとも一単位増える。これは自然数の収支であり、五元位相の相殺と区別する。

## 認証記録

[PR #4082](https://github.com/itakura-hidetoshi/KuuOS/pull/4082) ｜ [Lean](https://github.com/itakura-hidetoshi/KuuOS/blob/378b41a6dad7d48c9ebaf9a4caa85d53aa133736/formal/KUOS/Architecture/DependentOriginationEtaV131.lean) ｜ [Sandbox](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51777526959) ｜ [別runner独立認証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51778086825) ｜ [Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51778798217) ｜ [受領書](publication.json)

直接importは DependentOriginationEtaV130 のみ。51宣言、33定理。推移的依存 9666 件を検査。旧版の修復記録は受領書に収録。

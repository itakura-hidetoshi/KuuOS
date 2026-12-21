# C60 五行観測 v16 — 正規化の冪等性と乗法の保存条件

板倉英俊 / Hidetoshi Itakura. Apache-2.0.

## 一般の表示

基底 99528c43f32dab3327a48c31c1b70ba6fd0aa9ff。正本カタログ 17414178139 の 3016 ファイルを対象に名称検索し、v9 InternalRing、v14 liftPair、binaryFunctor、representedMatches、actsIffMatches、stableOfActs、v15 exampleRing の実装を照合した。名称検索は新規性の証明を与えない。

任意の入力 P と一般化射 a,b に対し、普遍性による liftPair のあとに元の加法射・乗法射を合成する。onPairs により、射影から厳密に得られる対では表示条件が維持される。負号、零、単位元、対象、射影、演算を表現する射は変更しない。

NormalLaws はこの評価での八つの環法則。これを満たせば normalizeRing が構成でき、normalActs が射への作用を与える。元の表示に Acts があれば normalOfActs が八法則を輸送する。twice は二回目の正規化と一回目の表示の等式。unchangedIff は正規化が可能な範囲で、全入力で元の二演算と同型になることと元の Acts の同値を示す。元の表示との比較は同型であり、表示そのものの等号は要求しない。

## v15 の反例

元の表示では failsActs が成立する。ここでは上の十分条件を使わず、liftLeft、liftRight、isoTest、auxCoord によって正規化の可視成分を計算する。入力を (x,u), (y,v) とすると和は x+y、積は xy。repairedLaws がこの計算から八法則を直接証明し、repairedActs が作用を与える。sumPreserved は加法を保存する。prodPreservedIff は元の積 xy+uv と同型になることの必要十分条件が全評価点で uv=0 であることを証明する。genuineLoss は全入力での乗法保存を否定する。元の補助成分や障害の記録を削除する操作はない。

任意の InternalRing から無条件に NormalLaws が従うかは未判定。正規化の普遍性や随伴も主張しない。

## 検証

R1 は v15 内の局所記法 SiteB、underlyingB がスコープ外のため失敗。R2 はこの二行の局所記法を同じ定義で追加した。定理文と証明本体は同一。check.py は各試行の候補、ZIPのサイズ、SHA-256、CRC、独立受領書、比較対象11件、宣言の公理、依存閉包の禁止パターンと再利用宣言を確認する。

独立認証後の main 724d5fdd6dfe77ed1ffbfea631c9cef524393671 との差分は #3893 の C60StrictPolarReal.lean 追加のみ。認証基底と統合先を区別し、統合版はPRとmainの検査対象とする。

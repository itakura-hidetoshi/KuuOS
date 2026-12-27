# 空OS 観照 K6　2026-12-27 JST

研究ブランチ research/minimal-core-v9-r17-native-cycle-20261208 への新規追記。観測時 main は dc6a471b8fe2ff750726d5b25b1d97143e5ed21a。検証は下記の各SHAに限定。Governance・正式統合・正本公開は行っていない。

## 観察と観照の成立条件

1. **真正Fiveと読取**　K5の五つの合成可能なF45木から同じ多角形 p 上の13セルを作る。K4.Paths env p に対し、K5.revise 後の信号と k5Occurrences を読む。k6Record は経路・証人も残す。k6Decode は局所タグと回数を回収する。正の回数を持つ証人とその echo は同じ経路上でも異なる。k6NoRead は経路単独で全証人の回数を復元することを排除する。
   
   さらに k6Window は回数 c を実際に読む辺タグ列の長さに使う。c>0 で元と echo の出力が異なる必要十分条件は経路長 > c。真正交換は c=1 なので長さ2以上で差が出る。短い経路では読取りが飽和するため、窓だけから回数を復元できない。回数を深さとする規則は今回の設計。根の一致を型で課すが、その根で特定の経路を証人だけから導出したわけではない。任意の境界での充填可能性も仮定しない。
2. **観察者の生成する読取型**　K4の局所読み（位相残差・出発タグ・帰着タグ）が同じで、辺タグ列が違う履歴を対にする。最初の食い違いに至る接頭辞を検査として追加できる。さらに Kind は実際に衝突のある局所読みと位置の対、Answer はその文脈で実現した値に限る依存型。列末を表す none と通信の欠測を区別する。bornNonconstant、recoverTrace、mandatory は非定数性、全生成位置での一致とタグ列一致の同値、一箇所だけ異なる対に必須の位置を与える。全経路の復元ではない。gap は R85CT.noGo を適用し、候補が全て盲目なら後処理でも差を回復できないと示す。検査文法とタグ取得は設計者が指定する。全履歴に関する存在定理と有限経験から発見された部分集合を区別する。
3. **相互変更**　K5.run と after を再利用。有限決定系の共同状態は固定点に達するか、最小周期が2以上の最終周期に入る。branching は同じ見え方から次が分かれることと、見え方だけの決定的更新が存在しないことの同値（K4.splitIff）。内部が決定的でも起きる。無限状態の分類や確率的分岐には拡張していない。
   
   試験6では同じ対を繰り返し読む。読取深度は1,3,9、初期値は深度1・保留。次の判定は現在の窓での差、次の深度は前の判定で決める。保留なら一段拡大、識別後に一段縮小する方式と保持する方式を比較した。最浅で同じ、最深で異なる二履歴なら、中間での判定によらず縮小方式は最小周期5、保持方式は3ステップ後から深度9・識別で固定。判定だけではどちらの次状態も決まらない。保持には深い読取りの費用がある。62,736対中、異なる51,291対すべてでこの挙動を確認した。深度3で分かれたのは26,848対。残りの同一タグ列11,445対は保留のまま。これは証人回数の数値モデルであり、Pythonで真正セルを構成した試験ではない。
4. **欠測の修復**　K5.region の観察者・面の局所領域二つを合わせて比較用領域を作る。到着済み領域と通信可能な組を走査する。scanIff と roster は完全な現時点の名簿を前提に有限走査を被覆条件に移す。restore は許可された候補全体で被覆できるときに限り費用最小の部分族が存在すると示す。surviveTwo は任意の二チャネル削除後も被覆できる条件を各対の三つの異なる証人で特徴付ける。チャネル番号の相違は物理障害の独立性を保証しない。asynchronous は版・時刻・競合条件と経路の存在を要求。disconnected は切断を越えられない対が残る場合の不可能性。
   
   試験2は32根×128時点。空支持113件は NO_DATA。3,983件で初回の点被覆3,363、対被覆2,483。欠落パケット再送・リンク再試行のモデルで障害1,500件中1,487件を修復し、13件は未解消。分断条件では点被覆3,978に対して対被覆931。再試行で到着する候補を乱数で模擬した。実回線上の無条件の到達保証はない。
5. **非亜群版 DO η**　実経路の部分集合の包含圏で、同一根の全対を要求する R85CFSite.topology を選んだ。generatedCover は K5.observerCover を二度使い、arrowAtlas と siteIff が Sieve.ofArrows の被覆所属と対被覆を同値にする。realCover は被覆の存在を導く。actual と repaired は K5Binding の非亜群版 V126 に上記の射族を渡し、修復前後の再検査を同値にする。A.IsPrestack と読みの射への単射符号化が前提。全対の選択は一つの要求仕様であり、唯一の自然な位相とは主張しない。支持が空のときの論理的な全称成立から観測成功を作らない。
6. **保持・忘却・再獲得**　reach は当期取得可能な検査と前期有効分の和。容量制約なしの実行可能性を possible で特徴付け、残存検査で分離できない対には新規取得が必要と forced で証明。optimalSchedule は R85CU.leastCost を再利用し、実行可能な履歴の総費用最小と Pareto 非支配を与える。demandLaw は同じ実行可能集合で取得単価を上げると最適取得数が増えないことを示す。bellman は加法費用の有限期間最適性を部分問題に分解する。個別の実装との全面的な精緻化証明は未実施。
   
   試験3は256例、12期、最大6検査、保持上限2。各期の識別と新鮮さ・取得制約を課し、保持延長、削除、使用を各1、取得を1/5/20として前向き探索と後向き再帰を照合。189例で実行可能、67例で不能、うち66例は上限を除いても不能。単価順に取得1,688/1,347/1,236、うち再取得928/624/522、有効保持741/1,477/2,018。未来の可用性を知るオフライン最適値。
7. **新しい区別と転用**　C60の32面・90辺から同じ根に戻る履歴を生成。各試験の評価は8シード×32根×4,096機会。16機会ごとに環境を更新し、類似・分布変化・新規長・復帰を各1,024機会とした。学習時は長さ3,6、新規長期に9を追加。評価してから8機会ごとの全列観測で更新する。等しい局所読みに絞るため端点方式の識別数は設計上0。識別なしは保留。延べ件数であり独立標本数ではない。

|試験|異なるタグ列の対|識別できた対|
|---|---:|---|
|1 接頭辞|783,866|凍結736,745、新規学習747,564、転用継続764,405、FIFO16で723,844、256機会ごと消去608,804|
|4 別シード・上限16|784,867|凍結702,468、新規717,651、転用726,848、任意深さ687,003、全語検査678,776、固定の長さと全位置784,867|
|5 別シード・位置生成|785,263|新規759,967、局所転用770,883、位置番号の共有785,072|

試験1で対なし35,808、新規長期の転用継続で2,755検査が新たに発生。試験4の転用と新規の差は全8シードで正だが、期間順に +9,229、−115、+103、−20。優位の大半は類似期。全位置を読む比較は文法も費用も異なる。試験5で共有したのは位置番号だけで、値を各文脈で読み直す。候補延べ数は新規6,175,840、局所6,295,854、共有6,567,879。短絡評価があるため物理読取回数とは異なる。共有方式の未識別191対はすべて新規長期。試験4〜6は追加探索で、一般的な未知世界への転用や自由な概念創造を証明しない。

## 照合と限界

LeanとPythonは32根×16条件、13,482経路、同じ読みの順序対190,790（自己対含む）について最初に異なる接頭辞長のヒストグラムを512行照合。異なる対134,408。全実行の逐点対応は未証明。Python各試験は二つの計算経路で結果JSONのSHA-256を照合した。生成器や仕様を共有するため、共通のモデル誤りは残る。長期試験は異なる未知シードを使った有限の模擬環境である。

局所試験1の初版で短い接頭辞の指定長を無視したため二経路が不一致（候補 37e668bba46caceb061cb0471e1795d51c6d34d0b47e1e4a1cf4892047735c51）。指定長を検査して再計算した。サイトS2は roster の書換え失敗をS3で同値の明示的合成に修復。失敗版は合格に含めない。

真正Five F1・F2では Mathlib.CategoryTheory.Sites.Grothendieck の olean 欠落で停止。F3は依存取得を補い両内容をまとめて検証。Lean v4.30.0-rc2、mathlib 5450b53e5ddc75d46418fabb605edbf36bd0beb6。M6はPhysicalの既存定義を抽出、F3は原本F112依存192モジュールを構築して接続。S3のV126参照は 8619787f25cc0b83b4b19483877c4aad0c1cf67c。K5監査器でM6の34定理、S3の12定理、F3の7定理と3定義を起点に推移依存を照合。閉包はそれぞれ4,598、10,928、3,213宣言（重複あり）。監視モジュールとGrayGrade該当名は各0、検査した公理の和集合は propext、Classical.choice、Quot.sound。広いimportグラフ全体の不在証明ではない。既存のstrict空やC60定義は変更していない。哲学的な空・縁起そのものの証明を主張しない。

m6・s3・f3はSandboxと独立ジョブによる同一ソース再構築、e1はLean/Python照合、t1〜t6は候補計算と参照計算。K6対象10実行20ジョブが成功。外部第三者による査読を意味しない。同時起動の既存R58ワークフローは失敗しておりブランチ全体の合格ではない。

|検査|検証コミット|実行|
|---|---|---|
|m6|[1de4b41dd98dabcecab3dfe4f8f8f2360efdf250](https://github.com/itakura-hidetoshi/KuuOS/commit/1de4b41dd98dabcecab3dfe4f8f8f2360efdf250)|[52004254013](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52004254013)|
|s3|[0b2dfa284f3f8b370bd5fb22348e3c8601714cd8](https://github.com/itakura-hidetoshi/KuuOS/commit/0b2dfa284f3f8b370bd5fb22348e3c8601714cd8)|[52003894658](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52003894658)|
|f3|[069d47646d4ac6f8bbb4f791509f63adb353760d](https://github.com/itakura-hidetoshi/KuuOS/commit/069d47646d4ac6f8bbb4f791509f63adb353760d)|[52005319312](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52005319312)|
|e1|[287f2287db926d576b63fd33c3ae645709cd1175](https://github.com/itakura-hidetoshi/KuuOS/commit/287f2287db926d576b63fd33c3ae645709cd1175)|[52003274141](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52003274141)|
|t1|[28545de34718fdeafefabbb53c35c22ae4b7cf2a](https://github.com/itakura-hidetoshi/KuuOS/commit/28545de34718fdeafefabbb53c35c22ae4b7cf2a)|[52002860800](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52002860800)|
|t2|[607de3e55668230722d0af188c6f922fb911092f](https://github.com/itakura-hidetoshi/KuuOS/commit/607de3e55668230722d0af188c6f922fb911092f)|[52002875441](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52002875441)|
|t3|[3262e30c7b2af7d016ffacee673a8bdf477ab69c](https://github.com/itakura-hidetoshi/KuuOS/commit/3262e30c7b2af7d016ffacee673a8bdf477ab69c)|[52003120086](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52003120086)|
|t4|[29875fa6b68a15c5c5cd56af49a699743f11e2ed](https://github.com/itakura-hidetoshi/KuuOS/commit/29875fa6b68a15c5c5cd56af49a699743f11e2ed)|[52003484955](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52003484955)|
|t5|[fe3b2f1e75ee850f5ccfc366d2fffa965392d041](https://github.com/itakura-hidetoshi/KuuOS/commit/fe3b2f1e75ee850f5ccfc366d2fffa965392d041)|[52003833148](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52003833148)|
|t6|[d1c2036e5def26d211dd0023413a13b8dbb25aef](https://github.com/itakura-hidetoshi/KuuOS/commit/d1c2036e5def26d211dd0023413a13b8dbb25aef)|[52004174026](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52004174026)|

[受領記録](KanshoK6_receipt.json)　[試験1](KanshoK6_trials.json)　[試験2](KanshoK6_repair.json)　[試験3](KanshoK6_memory.json)　[試験4](KanshoK6_matched.json)　[試験5](KanshoK6_positions.json)　[試験6](KanshoK6_feedback.json)

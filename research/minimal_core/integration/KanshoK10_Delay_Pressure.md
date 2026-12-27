# 空OS 観照 K10　世代判定・局所停止と異構造転用（2026-12-27 JST）

K9 42d79c2fc0b74f39c1ca34f3e1ba9142c263dc19 を継承。開始時の研究ブランチ research/minimal-core-v9-r17-native-cycle-20261208 は fa9988d65567674fed37699bcc6e0a699f788a8c で、K9から8コミット先。観測した main は d128002da0e581538a9a51448c1a7a61422c2153。研究のみ。既存の定義と証拠は変更していない。R58の別ワークフローの失敗は対象外。Governance・正式統合・本番採用なし。

## 継承した7課題と限界

1. K10Five の k10Bits は環境・許容条件・実経路を固定した有限ファイバーの可逆記憶条件を card ≤ 2^bits とする。復号するのは第13次証人そのもの。索引表や条件の記憶費は別。全ファイバーの有限性もサイズの非有界性も仮定なしには言えない。
2. K10.induced は状態別に実行可能だが同じ観測値で共通回答がない状況を、未来語の厳密回答についてK9の因子分解不能と結ぶ。実行不能な状態がある場合は obstacle で分離。許容行為関係の選定、目的の最終的な根拠、行為権限は導出しない。
3. oneSeat は一席での無限交代。識別子は外部入力であり、一席が固定ビットの全履歴保存を意味しない。staleAfterTwo の反例を下記で一般化。
4. restart の大域安定条件を下記で緩和。noFinal により、上限のない将来変化を有限履歴で排除できない。永続欠測は不在の証拠にしない。
5. K10Site.build は経路対の需要をキーとする部分集合の圏で Hom の局所座標を構成。generated と prestack は生成被覆での前スタック性、preserve は観測後の非同型性を示す。任意の真正高次証人全体の有効降下は含まない。
6. generatedOptimum は二状態、容量1、bill10 の六費用模型で最悪費用率6。budget は任意長 n について 6n + bias10 x 以下。一般の証明書探索の完全性や実験方策の最適性は未証明。
7. 深さ3以内の共通語彙で異なる骨格を比較。下記の集計は、学習後も更新するFIFOを基準とする。K9の学習後固定とは異なる。

## 追加した遅延模型

送信時刻 i を含む応答を t で受ける。0 ≤ t−i ≤ D。受信側は k 状態と i だけから i=t を判定する。追加の時計、任意の過去ログ、到着順の保証は使わない。

* capacity, sharp は、最初の D+1 世代の異なる二時点で同一状態になると、同じ送信時刻への判定が衝突することを利用。必要十分条件は k>D。window により t mod k が達成。有限の k に対し D=k で不可能。retire は一席の引退と期限内の旧応答排除を結ぶ。通信中の情報量や同一世代内の重複排除は対象外。
* transfer, localStop は N 時点で根から到達できる各点の全出辺だけが以後不変なら、到達領域外の変更を許す。有限到達領域、根の保持、観測の健全性、既確認の維持、公平な発見と各点への応答があれば、ある時点以降に毎回閉じる。停止時刻を事前には求めない。
* current は各確認に遅延上限・世代照合・発行時の全後続の受信記録が付く場合、現時点の閉鎖と健全性から到達集合の一致を導く。localStop の確認持続と current の鮮度は別条件。継続的な再発行を仮定なしには保証しない。

## 実験の再現

kansho_delay.py 30877444517eb189da82046bad9d06eae4627e96 と kansho_k10_trial3_replay.json 4f4dd637e752dc2548c8358708f1d78175f2a970。後者は trial 3 をローカル再実行して得た出力で、候補・参照CI双方の検査値と同一。SHA-256 15bc7525f28d5c77bca422752d2d0894ab6fe7dabca2803306fe59f2ffe8360b。

* D=0..5、k=1..6 の先頭 D+1 個の受信状態列82,200通り。無矛盾な列は2,365。D=0..64、時刻0..511、配送年齢0..min(t,2(D+1)) を試験。上限内1,052,480件で誤り0。上限外987,805件中60,125件は誤受理。意図的なストレス試験であり実環境での発生確率ではない。
* 12シード、格子・二分木・不規則の全6順を各2回、最後にC60復帰。各段階192周期×256対。識別率は深さ3で区別可能な2,015,115対を分母とする。全2,359,296対。保持上限48語、学習は評価後16対ごと。cold は事前学習なしの局所得点方式、blank は事前学習なしの反実仮想方式。記憶容量は語数であり、得点等を含む総ビット費用は揃えていない。

|方式|正答数|識別率|
|---|---:|---:|
|FIFO|1832753|90.950%|
|頻出12語保護|1838448|91.233%|
|局所得点|1848849|91.749%|
|事前学習なし局所得点|1852917|91.951%|
|唯一の識別語を加点|1833472|90.986%|
|事前学習なしで唯一の識別語を加点|1832421|90.934%|

頻出保護はFIFO比で格子12敗、不規則とC60復帰では各12勝。事前学習なしの局所得点が集計上首位。C60事前学習の一律な利得、普遍的最適性、異なる観測語彙への転用は示されていない。今後は同一総ビット予算の下で保持規則の切替費と局所再確認費を含める。

## 追加の転用比較

前試験とは別のシードを事前に分け、環境順を各6順×2回に固定。試験間の学習状態は引き継がない。各試験2,359,296対。環境は同じ生成規則を用いた模擬骨格。対象対は独立標本とは仮定しない。

### 120〜131　初期語彙と減点方法の分離

C60を16周期経験したFIFO語彙を得点1で全方式に与える群と、空で始める群を比較。識別可能2,016,003対。時刻による減点は各周期の先頭で全語を1減点、失敗時の減点は識別可能だが保持語で判別できなかった学習時だけ全語を1減点する。どちらも当たった語は2加点、範囲0〜7。最小得点・最古挿入から追い出す。

|方式|初期語彙なし|初期語彙あり|
|---|---:|---:|
|FIFO|90.8626%|90.9241%|
|定期減点|91.6618%|91.6353%|
|失敗時減点|91.2884%|91.3534%|

定期減点では初期語彙ありの方が7シードで勝つが、集計で534件少ない。失敗時減点は初期語彙なしで定期減点に比べ格子+572、C60復帰+2,818、不規則−10,662、木−257。この差を見て次の試験を設計した。後者の結果を設計用データへ遡及して適用していない。

### 240〜251　局所の失敗から減点規則を切り替える

初期語彙なし。各方式は1個の48語の記憶を使い、評価結果を出した後に16対に1回学習する。切替方式は6ビットの値を0で開始。直前までの値が32以上なら定期減点、未満なら失敗時減点。次回に向け、識別可能な対で失敗なら7加点、成功なら1減点し、0〜63に制限。識別不能な対で値は変化しない。逆切替は判定先だけを交換。環境名と将来情報は使用しない。失敗の認識には深さ3の比較語彙を調べる追加観測が要る。加点幅と閾値は設計者が設定した。切替の実行が自律的であり、目的や規則の完全な自発生成は主張しない。

|方式|正答 / 2,014,345|識別率|追い出し|
|---|---:|---:|---:|
|定期減点|1,840,639|91.3766%|10,430|
|失敗時減点|1,828,860|90.7918%|11,247|
|切替|1,845,289|91.6074%|10,178|
|逆切替|1,828,217|90.7599%|11,296|

定期減点との差は11勝1敗。格子+372、木−84、不規則+1,898、C60復帰+2,464。切替は格子で失敗時減点より292件少なく、木で同点。全環境の最善を保証しない。追加6ビット、語彙評価、通信、再取得を含む総費用の最適性は未確認。

初期語彙比較の出力 SHA-256 は c361305c3acb2fa40cd55a69546a01e43d0a7c47f6114232a5a3f739509b2100、切替比較は f426e519fdbe06090c2629d260586ad14017c139400273ff047d3337a30ffee6。両試験とも候補・参照はグラフ生成・言語列挙・命中判定等を別経路で計算する。更新ルールに共通コードがあり、独立実装での全仕様照合までは行っていない。

## 到着時刻・記憶・識別の関係

K10Delay.freshConflict は、発行世代が現在と確かに一致しても、C60の同一実経路が両方向に属する場合、時刻と経路だけで両方の方向に正答することはできないと示す。K10Pressure.sharedFeedback は共通の得点状態と同じフィードバックを与えてもこの制限が残ることを示す。異なる履歴や追加の方向証人がある場合へは一般化しない。

K10Pressure.lost は保持集合から語 w を取り除き q を加えたとき、対象対の識別を失う必要十分条件が「w が唯一の識別語で、q はこの対で一致する」であることを示す。unrecoverable はこのとき交換後の全読取から w の判定を全状態で復元できないことを R85CT.noGo で導く。頻度の低さは削除の安全性を意味しない。

six, three は保持値の範囲、misses, hits と switchBounds は連続する失敗5回、成功32回で次の選択がそれぞれ定期減点、失敗時減点になることと最悪例で4回、31回では足りないことを示す。対象は学習に使った識別可能な対。全周期の時間上限ではない。

LeanとPythonの照合は 64 状態 × 8 得点 × 周期先頭か否か × 4種の観測（差なし、失敗、自語命中、他語のみ命中）。追い出されない既存語の得点と制御値の全4,096行を比較。Python側で制御値の式を再記述し、語得点は実装の update を実行した。両workerの両表は SHA-256 a4e121aa902aacd8fda3c36bbd60058663d71ae3e4598ad46a81dae89fc5ad9b。全シミュレーションのLean形式検証ではない。

## 検証の範囲

Delay d1 は8根でプロジェクト宣言数0のため監査失敗。d2は実経路の競合定理を追加して同じ監査を通した。Pressure p1 は不要な戦術連結の警告で不採用。p2で修正して照合を追加。Site s1 の失敗は s2 に置き換えた。旧試行は重複計上していない。前スレッドからのK10 Five、一般理論、Siteと今回の追加分を区別する。監査は各検証SHAでの根からの推移的依存に対するものであり、リポジトリ全体の独立性を主張しない。

|検証対象|検証SHA|実行|定理|
|---|---|---|---:|
|K10 r2|fa9988d65567674fed37699bcc6e0a699f788a8c|[52033505706](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52033505706)|26|
|K10 Site s2|c6eb3f8f5700e80969ac282ca0d585c901dc7a50|[52033449904](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52033449904)|6|
|Trial 3|997062536530ab9ee3866e188f534edde1a6caa2|[52033457243](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52033457243)|0|
|Delay d2|615835d09149fd9f3668e3d2ac9a18fafbfdddd7|[52034636947](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52034636947)|9|
|Delay replay|dca5d3e841635aeb20b05c2cc2af2cfd7ec9f47c|[52034413432](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52034413432)|0|
|Factorial|83189fd02b6856deb05d5f570b1fd3108d1dcaa5|[52034870007](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52034870007)|0|
|Pressure simulation|f10955f35e787b1a7b7aecd43e8563c180044533|[52035041696](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52035041696)|0|
|Pressure p2|de016a0c76f4054936d67e56c93ec8bc3aae0ca7|[52035541797](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52035541797)|8|

この記録時点の両worker成功分は49定理、16ジョブ。今回の追加はDelayとPressureの17定理。K10 Five r1 は [独立検査](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52032702150/job/160882739194) で7定理成功、Sandboxは進行中で上表の集計外。確定結果は後続の検査記録を参照。

## 検査ログ抜粋

```json
[
  {
    "title": "K10 r2",
    "sha": "fa9988d65567674fed37699bcc6e0a699f788a8c",
    "r": 52033505706,
    "n": 26,
    "distinct_workers": true,
    "jobs": [
      {
        "id": 160885322010,
        "name": "check (sandbox)",
        "walk": "K5CLOSURE roots=26 declarations=4144 modules=154 project=251 watched=0 GrayGrade=0",
        "declarations": [
          "'KanshoK10.excludes' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.mustRefine' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.obstacle' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.induced' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.newlyRequired' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.oneSeat' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.escapesStock' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.finiteDecoderImpossible' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.recurrentBit' depends on axioms: [propext, Quot.sound]",
          "'KanshoK10.validate' does not depend on any axioms",
          "'KanshoK10.reopen' does not depend on any axioms",
          "'KanshoK10.restart' depends on axioms: [propext, Quot.sound]",
          "'KanshoK10.silence' does not depend on any axioms",
          "'KanshoK10.routeConflict' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.checkHi' does not depend on any axioms",
          "'KanshoK10.checkLo' does not depend on any axioms",
          "'KanshoK10.generatedOptimum' depends on axioms: [propext, Quot.sound]",
          "'KanshoK10.budget' depends on axioms: [propext, Quot.sound]",
          "'KanshoK10.deletion' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.storageBound' depends on axioms: [propext, Quot.sound]",
          "'KanshoK10.eviction' depends on axioms: [propext]",
          "'KanshoK10.conditionalNoGo' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.alternating' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.stream' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.staleAfterTwo' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.noFinal' depends on axioms: [propext, Classical.choice, Quot.sound]"
        ],
        "digests": [
          "d0fbd3836427e16912c537ca194540eb8c25ead6f0ab23af6ec93c7d8ddd9586  sandbox/inputs",
          "8cafd55cc6672c9218f5c00073636df5c95a3a171e15d119a417c762104798f4  sandbox/audit"
        ]
      },
      {
        "id": 160885322410,
        "name": "check (independent)",
        "walk": "K5CLOSURE roots=26 declarations=4144 modules=154 project=251 watched=0 GrayGrade=0",
        "declarations": [
          "'KanshoK10.excludes' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.mustRefine' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.obstacle' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.induced' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.newlyRequired' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.oneSeat' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.escapesStock' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.finiteDecoderImpossible' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.recurrentBit' depends on axioms: [propext, Quot.sound]",
          "'KanshoK10.validate' does not depend on any axioms",
          "'KanshoK10.reopen' does not depend on any axioms",
          "'KanshoK10.restart' depends on axioms: [propext, Quot.sound]",
          "'KanshoK10.silence' does not depend on any axioms",
          "'KanshoK10.routeConflict' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.checkHi' does not depend on any axioms",
          "'KanshoK10.checkLo' does not depend on any axioms",
          "'KanshoK10.generatedOptimum' depends on axioms: [propext, Quot.sound]",
          "'KanshoK10.budget' depends on axioms: [propext, Quot.sound]",
          "'KanshoK10.deletion' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.storageBound' depends on axioms: [propext, Quot.sound]",
          "'KanshoK10.eviction' depends on axioms: [propext]",
          "'KanshoK10.conditionalNoGo' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.alternating' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.stream' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.staleAfterTwo' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'KanshoK10.noFinal' depends on axioms: [propext, Classical.choice, Quot.sound]"
        ],
        "digests": [
          "d0fbd3836427e16912c537ca194540eb8c25ead6f0ab23af6ec93c7d8ddd9586  independent/inputs",
          "8cafd55cc6672c9218f5c00073636df5c95a3a171e15d119a417c762104798f4  independent/audit"
        ]
      }
    ]
  },
  {
    "title": "K10 Site s2",
    "sha": "c6eb3f8f5700e80969ac282ca0d585c901dc7a50",
    "r": 52033449904,
    "n": 6,
    "distinct_workers": true,
    "jobs": [
      {
        "id": 160885142634,
        "name": "binding (independent)",
        "walk": "K5CLOSURE roots=6 declarations=10811 modules=403 project=724 watched=0 GrayGrade=0",
        "declarations": [
          "'K10Site.generated' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'K10Site.prestack' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'K10Site.preserve' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'K10Site.noReturn' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'K10Site.actualKey' depends on axioms: [propext, Quot.sound]",
          "'K10Site.strictExtension' depends on axioms: [propext, Classical.choice, Quot.sound]"
        ],
        "digests": []
      },
      {
        "id": 160885142828,
        "name": "binding (sandbox)",
        "walk": "K5CLOSURE roots=6 declarations=10811 modules=403 project=724 watched=0 GrayGrade=0",
        "declarations": [
          "'K10Site.generated' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'K10Site.prestack' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'K10Site.preserve' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'K10Site.noReturn' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'K10Site.actualKey' depends on axioms: [propext, Quot.sound]",
          "'K10Site.strictExtension' depends on axioms: [propext, Classical.choice, Quot.sound]"
        ],
        "digests": []
      }
    ]
  },
  {
    "title": "Trial 3",
    "sha": "997062536530ab9ee3866e188f534edde1a6caa2",
    "r": 52033457243,
    "n": 0,
    "distinct_workers": true,
    "jobs": [
      {
        "id": 160885166144,
        "name": "trial (reference)",
        "declarations": [],
        "digests": [
          "15bc7525f28d5c77bca422752d2d0894ab6fe7dabca2803306fe59f2ffe8360b  reference/result.json"
        ]
      },
      {
        "id": 160885166434,
        "name": "trial (candidate)",
        "declarations": [],
        "digests": [
          "15bc7525f28d5c77bca422752d2d0894ab6fe7dabca2803306fe59f2ffe8360b  candidate/result.json"
        ]
      }
    ]
  },
  {
    "title": "Delay d2",
    "sha": "615835d09149fd9f3668e3d2ac9a18fafbfdddd7",
    "r": 52034636947,
    "n": 9,
    "distinct_workers": true,
    "jobs": [
      {
        "id": 160889000304,
        "name": "check (independent)",
        "walk": "K5CLOSURE roots=9 declarations=3775 modules=140 project=251 watched=0 GrayGrade=0",
        "declarations": [
          "'K10Delay.capacity' depends on axioms: [propext, Quot.sound]",
          "'K10Delay.window' depends on axioms: [propext, Quot.sound]",
          "'K10Delay.sharp' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'K10Delay.finiteLimit' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'K10Delay.retire' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'K10Delay.transfer' does not depend on any axioms",
          "'K10Delay.localStop' depends on axioms: [propext, Quot.sound]",
          "'K10Delay.current' depends on axioms: [propext, Quot.sound]",
          "'K10Delay.freshConflict' depends on axioms: [propext, Classical.choice, Quot.sound]"
        ],
        "digests": [
          "29408c3887ddb78a674386484f5e824cca0c0d127b1b7001640b7052d9ba3125  independent/inputs",
          "d6b3b045dd410d9d9b46399d5dcfb6bd6d37587f6351b903490acfe009f49e12  independent/audit"
        ]
      },
      {
        "id": 160889000545,
        "name": "check (sandbox)",
        "walk": "K5CLOSURE roots=9 declarations=3775 modules=140 project=251 watched=0 GrayGrade=0",
        "declarations": [
          "'K10Delay.capacity' depends on axioms: [propext, Quot.sound]",
          "'K10Delay.window' depends on axioms: [propext, Quot.sound]",
          "'K10Delay.sharp' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'K10Delay.finiteLimit' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'K10Delay.retire' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'K10Delay.transfer' does not depend on any axioms",
          "'K10Delay.localStop' depends on axioms: [propext, Quot.sound]",
          "'K10Delay.current' depends on axioms: [propext, Quot.sound]",
          "'K10Delay.freshConflict' depends on axioms: [propext, Classical.choice, Quot.sound]"
        ],
        "digests": [
          "29408c3887ddb78a674386484f5e824cca0c0d127b1b7001640b7052d9ba3125  sandbox/inputs",
          "d6b3b045dd410d9d9b46399d5dcfb6bd6d37587f6351b903490acfe009f49e12  sandbox/audit"
        ]
      }
    ]
  },
  {
    "title": "Delay replay",
    "sha": "dca5d3e841635aeb20b05c2cc2af2cfd7ec9f47c",
    "r": 52034413432,
    "n": 0,
    "distinct_workers": true,
    "jobs": [
      {
        "id": 160888284923,
        "name": "replay (counting)",
        "declarations": [],
        "digests": []
      },
      {
        "id": 160888285100,
        "name": "replay (simulation)",
        "declarations": [],
        "digests": []
      }
    ]
  },
  {
    "title": "Factorial",
    "sha": "83189fd02b6856deb05d5f570b1fd3108d1dcaa5",
    "r": 52034870007,
    "n": 0,
    "distinct_workers": true,
    "jobs": [
      {
        "id": 160889795059,
        "name": "trial (reference)",
        "declarations": [],
        "digests": [
          "c361305c3acb2fa40cd55a69546a01e43d0a7c47f6114232a5a3f739509b2100  reference/result.json"
        ]
      },
      {
        "id": 160889795328,
        "name": "trial (candidate)",
        "declarations": [],
        "digests": [
          "c361305c3acb2fa40cd55a69546a01e43d0a7c47f6114232a5a3f739509b2100  candidate/result.json"
        ]
      }
    ]
  },
  {
    "title": "Pressure simulation",
    "sha": "f10955f35e787b1a7b7aecd43e8563c180044533",
    "r": 52035041696,
    "n": 0,
    "distinct_workers": true,
    "jobs": [
      {
        "id": 160890360441,
        "name": "trial (candidate)",
        "declarations": [],
        "digests": [
          "f426e519fdbe06090c2629d260586ad14017c139400273ff047d3337a30ffee6  candidate/result.json"
        ]
      },
      {
        "id": 160890360698,
        "name": "trial (reference)",
        "declarations": [],
        "digests": [
          "f426e519fdbe06090c2629d260586ad14017c139400273ff047d3337a30ffee6  reference/result.json"
        ]
      }
    ]
  },
  {
    "title": "Pressure p2",
    "sha": "de016a0c76f4054936d67e56c93ec8bc3aae0ca7",
    "r": 52035541797,
    "n": 8,
    "distinct_workers": true,
    "jobs": [
      {
        "id": 160891968549,
        "name": "check (sandbox)",
        "walk": "K5CLOSURE roots=8 declarations=3817 modules=146 project=251 watched=0 GrayGrade=0",
        "declarations": [
          "'K10Pressure.six' depends on axioms: [propext, Quot.sound]",
          "'K10Pressure.three' depends on axioms: [propext, Quot.sound]",
          "'K10Pressure.misses' depends on axioms: [propext, Quot.sound]",
          "'K10Pressure.hits' depends on axioms: [propext, Quot.sound]",
          "'K10Pressure.switchBounds' depends on axioms: [propext, Quot.sound]",
          "'K10Pressure.lost' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'K10Pressure.unrecoverable' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'K10Pressure.sharedFeedback' depends on axioms: [propext, Classical.choice, Quot.sound]"
        ],
        "digests": [
          "bc789c7c0e8e950e87e4b842d999fea95739b77aba73c2f5a210544e75460e55  sandbox/inputs",
          "127722d21f92afe26cef0221be14eb3380a166b3aeaa704a5747fa22d562705e  sandbox/audit",
          "a4e121aa902aacd8fda3c36bbd60058663d71ae3e4598ad46a81dae89fc5ad9b  sandbox/lean-table",
          "a4e121aa902aacd8fda3c36bbd60058663d71ae3e4598ad46a81dae89fc5ad9b  sandbox/py-table"
        ]
      },
      {
        "id": 160891968846,
        "name": "check (independent)",
        "walk": "K5CLOSURE roots=8 declarations=3817 modules=146 project=251 watched=0 GrayGrade=0",
        "declarations": [
          "'K10Pressure.six' depends on axioms: [propext, Quot.sound]",
          "'K10Pressure.three' depends on axioms: [propext, Quot.sound]",
          "'K10Pressure.misses' depends on axioms: [propext, Quot.sound]",
          "'K10Pressure.hits' depends on axioms: [propext, Quot.sound]",
          "'K10Pressure.switchBounds' depends on axioms: [propext, Quot.sound]",
          "'K10Pressure.lost' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'K10Pressure.unrecoverable' depends on axioms: [propext, Classical.choice, Quot.sound]",
          "'K10Pressure.sharedFeedback' depends on axioms: [propext, Classical.choice, Quot.sound]"
        ],
        "digests": [
          "bc789c7c0e8e950e87e4b842d999fea95739b77aba73c2f5a210544e75460e55  independent/inputs",
          "127722d21f92afe26cef0221be14eb3380a166b3aeaa704a5747fa22d562705e  independent/audit",
          "a4e121aa902aacd8fda3c36bbd60058663d71ae3e4598ad46a81dae89fc5ad9b  independent/lean-table",
          "a4e121aa902aacd8fda3c36bbd60058663d71ae3e4598ad46a81dae89fc5ad9b  independent/py-table"
        ]
      }
    ]
  }
]
```

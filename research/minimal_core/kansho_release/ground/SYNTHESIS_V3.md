# 観照 V3　証明候補・保護集合・実行順序

2026-12-30 JST。研究基点 a561958d97ca283cf58e38d48c252a57024178fb。
既存C60、strict空、公開root、GRAVE、報酬、本番権限の変更なし。
KanshoGroundV1/V2 は #4316 の同一blobを使用。既証明の包摂、二諦、観照、No-Go と Kan v7.202 を再利用。DO ηはV1の全射移送とV2取得の実証明グラフの範囲。一般被覆の有効降下は仮定しない。直接作成。新規性の全ライブラリ網羅やCodeAIプロバイダ利用を主張しない。

## 検証記録

- [形式R1](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52689525533) は selectedV7120Nerve の名前空間不足で失敗。[形式R2](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52689722093) a54cea35b9b8acde5b1bb3449d0b3827e3901627 は SharedEdge を明示。Lean blob 8d37ed4f995d2a61a722ba90b602a07e3ea3f019。14定理。直接Lean、独立runner、実Lean MCP、証拠照合成功。依存閉包23840宣言、禁止依存パターン検出0。標準公理3種の範囲。
- [探索R1](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52689672001) はゴール内クロージャからの変数更新で失敗。R2 d292f787f5439fbdc651f2ba6b94984421b7b7f7 はトリガー名不一致で未実行。[R3](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52690678957) の単一要素パターンエラーを件数検査で修復。[R4](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52691437719) ea98d0eb2f6639a530d4e4e1de03161364f7d961 成功。探索5例中4例は閉じ、連言からの射影を除いた例は both202 が残り手動射影で完結。独立した未証明目標の試験でも UNPROVED [both202]。
- [文法と比較](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52689960836) 9b0a82c9fb68344dae95de4ca04f4b38a20bf4b0。2ジョブ。
- [支えの列挙](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52690773831) eb7024bc6977086a4ec58d8ef9cb9f769d5a122e。2ジョブ。V2の固定トレースを再利用。

## 7課題

1. SearchV3.lean は固定した補題群に対し深さ5で探索し、成功しないとき最初の適用可能な一手に戻る。方法が見つからないことは反証ではない。未証明対象を新しいメタ変数で検査後、元の状態に復元する。外側の True は観測ハーネスだけであり対象の証明ではない。replayLearned は V1 の保守拡張を V2 の前提置換と自動合成した定理。
2. replaceContext は非単調な更新の各段で存続分と新生分の確認を分離。eraseNoGo は補集合の非単調性。負の例外のある4ビット対照256遷移中、旧事実を無条件に残すと127不一致。指定した依存範囲の再評価は0。任意の非単調な論理の意味論を定めたわけではない。
3. deadlines と fillSlot は旧操作が単調で、置換側が既得事実を保存し、各段で旧操作の結果が既得又は次段で包含される場合、全時点の包含を証明。前処理を含めて同時間に終わる保証にはV2のpaidReplay等の費用仮定が別に必要。
4. protectBoth, irreducible, faithful。外部で指定された判断関数の必要入力を座標反転で作る。全Boolean立方体上で同時保護の最小集合は和集合。6ビット4096遷移で部分再計算を照合。実証明の依存を使う再生模型では、利用可能な宣言があればその前提を省略し、範囲外は利用可能、葉の欠落は保留とする。目標自身を初期入力にしない。66グラフ延べ193候補のうち178座標が必要。2316世界で独立の部分集合全探索と一致。全同時喪失・全同時在庫だけを許す別模型では46グラフで極小集合が非一意。不完全な観測を制約と混同しない。何を守るべきかという価値判断は入力である。
5. synthesis と preserveProgram は新記号の導入と旧プログラムの意味保存に必要な条件を区別。Pは前提、Cは後続、既存の二記号を結合可能。各ラウンドで未分離の隣接対を最も多く分ける生成規則を追加し、同じ訓練起点で符号を決める。深さに相当する展開語長12、最大8回。C60の五角形12起点から -CC, +PP を生成。17点鎖の別試験で再帰的な既得記号の再利用が起きた。二文字全候補で12対、8追加後で7対が未分離。予算や候補数は同じではない。対称な2点閉路は追加不能。生成器と基本演算自体は固定。
6. pair_contract の匿名化20課題、同じグラフと32手で候補を決定的に再生。延べ640節点で匿名番号順108、旧固定特徴623、新文法640。空き枠利用後はすべて640。11回のプロセスCPU中央値、20課題一括、単純0.696/0.875 ms、固定2.496/3.308 ms、生成2.486/3.258 ms。学習単独11.672/15.564 ms。時間測定は匿名化前の別順序を含む同じ20起点。GPTの独立セッション呼出し、トークン、電力量は NO_DATA。プロバイダーの受領書を作っていない。
7. 訓練後の規則をV2の66グラフに固定転用。延べ259節点で無作為142、固定175、生成199。生成で旧期限より遅い7件。空き枠利用で各259、全325予算点で旧成功を保持。実行順の実験と以下の新規証明は別。sampledRank, sampledStop, sampledFinite, sampledCollision はラベルの全安定点上の保存を、各標本Gの y∈G と同じラベルを持つ点の被覆条件に絞る。未被覆点の追加ごとに未出ラベル数が減る。非零障害なら有限ラベルごとに標本済み点と未被覆点の衝突がある。有限支持・全標本のready等の仮定は残る。both202 の無条件証明は未達。

## 再現

Python 3.12。このディレクトリで以下を実行する。Leanの再現環境と正確な親参照は上記各workflowに保存。

```sh
p=../../integration/kansho_k2.py
base64 -d trace.txt.gz.b64 | gzip -dc > trace.tsv
python adaptive_v3.py "$p" trace.tsv | cmp - adapt.json
python controls_v3.py "$p" | cmp - controls.json
python controls_v3.py "$p" time
python scope_v3.py trace.tsv | cmp - scope.json
```

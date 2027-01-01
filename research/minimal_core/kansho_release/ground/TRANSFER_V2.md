# 観照・証明項と予算制約下の転用 v2

2026-12-30 JST · 研究候補。基点 76403040c1ab9424f676b5ca36ef7500eac672fe。前回のGround v1のLean blob 70b6c7022823b922c4b775ec261cca07a5987c80 をそのまま使用した。外部実行資格、GRAVE、報酬、本番、公開rootは変更しない。

## 形式成果

[Sandbox・別runner・直接Lean・MCP](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52687489942)
e5c9463e6c40cf2d7acb6d68ef9aac34fb17a9d3。KanshoGroundV2.lean blob ce547d4e547787dbec958930df72282165e3376e。14定理、推移閉包5226、禁止依存パターン検出0。直接作成。既存の構成をGround v1経由で再利用し、包摂のuniquePairとhalfObstructionを直接使用。DO ηの無条件降下や証明の一意性を仮定しない。

1. splice と mustTouch は検査済み導出の前提の再利用と欠落の必要条件。removedCause は根拠の喪失を逆に追う。
2. outside と patchExact。固定正規則、入力減少、削除をすべて含み依存下流へ閉じた領域を仮定。領域外の旧結果を残し、領域内を新入力から再導出すれば全再計算に等しい。最小領域は不要。証拠そのものを等置しない。Python側は同時削除729条件照合。
3. allBudgets は全予算での成功保存と各旧成功費用以下の新成功の存在が同値。paidReplay と noSlack は追加費用を含めた条件と余裕ゼロの障害。suffixMono と replacePrefix は単調な共通後続、前置部の事実包含と課金上限の下で成功を保存。失敗による事実削除や非単調な世界操作には適用しない。
4. exactObservation と generateFeature は必要座標内の差異と分離閾値。特徴の生成は有限文法内の実装であり、文法自体の自律創造は未証明。
5. localFrame と aliasNoGo は局所座標変更下の合同条件と、観測だけから元の時刻の半分の読みを復元できない反例。
6. 同一GPT比較の実測はNO_DATA。下記の対照は外部の再生系のみ。
7. DO η、Kan、二諦等へ転用した対象は処理順序。数学的命題の移送や新定理の自動証明ではない。

## 観測と再生

[失敗記録](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52687584873) の観測専用タクティクは未変更ゴールに対する警告で失敗。
[修正版](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52688072502) 8eb9a1781ffd538839f44c1c85844a81cc40c21e は ground_snapshot の後続タクティクを実行。警告を抑制せず、q ∈ Ground r t と、Block r b u および q ∈ u の2例3ゴールを取得後に閉じた。任意の途中状態を完成項から復元するものではない。
ProofTrace.lean は7名前空間から内部名を除く127定理宣言（自動生成を含む）を走査。型直接参照2681、証明本体4867、うち型に現れないもの2487。1辺ずつ伏せた4867/4867は記録済み経路の集合差の検査であり最小前提や新しい証明の発見ではない。
[実験2ジョブ](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52688566157) 152c26495b60cf0b9590aa4d706cdb4d16fefb55。Python 3.12でこのディレクトリから実行する。

```sh
p=../../integration/kansho_k2.py
base64 -d trace.txt.gz.b64 | gzip -dc > trace.tsv
echo 'e86e44f55129b0fb421a5765938d286e1b2768c76947c63c6f535665e3a1b088  trace.tsv' | sha256sum -c -
python replay_v2.py "$p" trace.tsv | cmp - replay.json
python domains_v2.py "$p" | cmp - phases.json
python paired_v2.py "$p" trace.tsv | cmp - paired.json
python splice_v2.py "$p" trace.tsv | cmp - splice.json
python contract_checks.py "$p"
python pair_contract.py "$p"
```

## 実験設計と限界

C60の32面90辺は既存physicalとtrianglesで照合。根からの距離が小さい隣接面を前提とする派生タスクで元入射は変更しない。五角形12起点で親P・子Cを4段まで合成する60通りの符号付き特徴と無作為順を比較。得られた -CCPC は子、子、親、子と辿った集合の要素数の降順。六角形20起点の320設定は同じ入射の再利用。別の局所座標5×六爻64×12起点実験は訓練起点上の感度分析。全体保護では3840/3840棄却。事後に根と先頭二隣接だけを保護すると全採用されるが、他の判断22080件が遅れる。保護範囲の事後変更を採用根拠としない。

証明本体が使う抽出対象内の直接参照だけを前提とし、範囲外は利用可能と仮定。66依存グラフの延べ259節点で一巡到達数は無作為138、転用175、全期限保護166、採用費1込み150、全前提既知の順序259。控えの旧経路には切替費ゼロと仮定。別seedによる325のグラフ・予算対は363→517、獲得184、喪失30、同一予算で旧成功を全保持できるときだけ採用すると504。これは両側を観測済みの事後比較。未知の実行に対する無償の判定器ではない。
追加実験splice_v2は旧順で成功する手順を優先し、無効な枠に実行可能な操作を入れる。単純順と学習順の両方で259。前処理の候補照合は878と805、C60別20起点で10684と8969。特徴生成、選択、集合サイズ、壁時計の総費用は含まない。Pythonの精緻化証明は未完。
異分野の補助実験は domains_v2.py の第2引数に対応ソースを指定。指定ハッシュ以外は棄却。9定理間6参照の字句近似であり、Lean検査した辺とは区別する。
pair_contract.py は匿名化した20課題×2、差分は経験ヒント。前提関係を同じにし、同一スナップショット、設定、入出力上限、32手、相異なるセッションを照合。受領書の真正性は外部で要検証。contract_checks.py の合成データを実測に含めない。実行手段のないプロバイダー呼び出し、鍵作成、追加課金は行っていない。

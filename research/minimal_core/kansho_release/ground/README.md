# 観照と根拠に基づく推論再開 v1

2026-12-30 JST. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
研究用。外部作用、報酬最適化、GRAVE、本番権限を変更しない。

## 証明の範囲

基点 042c6ffe3b5601df5469f484da297e8de47233d9。
[形式検証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52683744329)
5faa8d6b585bf6d441537094a9344ac7db30e508、Lean blob 70b6c7022823b922c4b775ec261cca07a5987c80。
KanshoGroundV1.lean の14定理を直接Lean、別runner、Lean MCPと照合。ステップの表示名に前版の17が残る。実際の列挙と検証は14。
依存閉包5954、禁止依存パターン検出なし。独立認証成果物のSHA256は
564c803d3cfcb061d737f6cc816857dd33d374f062797241a9190fb095a663c9。
検証用workflowのみ別ブランチ。公開rootは変更しない。

正の規則 r と基礎入力 b に対し Ground は b を含む全閉集合の共通部分。
seed, closed, grow で閉包を構成し、blockExcludes, residual, unsupported は非導出と、入力を含まず全導出候補に内部の欠落前提を持つ集合への所属が同値と示す。
frontier は一段の欠落条件。未導出は偽を意味しない。
conservative と necessity は任意の入力に対する導出集合の保存と、追加規則の前提だけからの元規則による結論の導出が同値と示す。証拠の同一性、実行時間や予算内成功の保存は含まない。
slice は二諦 v12 の determinesIff による全Boolean立方体上の十分性。
blind と refineAxis は観照の langNoGo と langWitness を再利用する。
terminate は langProgress を通じて包摂を使う。未分離対が厳密に減る場合に限る。
transport は二諦の viaEtaEq を両側に適用。同一packet、群oid条件、各局所添字非空、二つの全射という仮定下で検査値を保つ。証拠や座標を同一視しない。
参照した実装は TwoTruthsReobservationV12, KanshoLanguageV2, KanshoBlindV1, MandalaInclusionV1。
検索は関連する正本ソースとF112/GK5の候補に限定。新規性や全ライブラリ網羅は主張しない。直接作成。CodeAI提供者実行なし。

## 再現と境界

[実験](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52684253169)
7508f52a1031b4b6d59e8e57402f7b35af100dc6。別々のハッシュseedで同じJSONを照合。
このディレクトリで Python 3.12 を使用。D は 5b0636c1c2076fb00cbb30656047b89c11c39b3a の research/minimal_core/integration へのパス。

```sh
python trial_ground.py | cmp - results.json
python recall_di.py "$D/R85DI_l1.lean" "$D/R85DI_r1.lean" | cmp - di_packet.json
python transfer_ground.py "$D/R85DI_l1.lean" "$D/R85DI_r1.lean" | cmp - transfer.json
```

1. 固定された有限正規則系。削除時は影響下流を一旦無効化し、影響外と残存入力から再構成する。独立全閉集合列挙と比較。R85DI抽象系80削除、ランダム100系1200削除の不一致0。旧局所支持法はそれぞれ21、132件で少なくとも一つの対象を誤保持。規則変更時は再構築する。記録する最初の経路は再生用であり他の規則を消去しない。
2. frontier は和集合と包含極小化の反復。許可された追加入力の全探索と3232照合。空リストは許可範囲で補完不能、空集合を要素に含めば導出済み。指数的に増え得る。recall_di は2ソースのハッシュ拘束と手書きの対応表による限定抽出。一般Leanの型推論は行わない。L は live []、E は escape 右辺、F は強制作動、C は crossingIff 右辺、M,A は同一基準点の全語marginとaccum。各前提を独立に観測できると仮定した最小候補は E、F+C、M+A。E,C を L から逆算して根拠に登録してはいけない。原系の無限性は未決。toy反例は別模型。
3. 教師付きで既存の二特徴から閾値を生成。長さ2〜5で学習し6〜10で試験。長さしか見えない対照は20保留。多数派15正解。外部入口数1以上という検査で20正解。この単純な環では入口が根拠そのものであり、一般図式への保証はない。
4. 成功した4段の経路から反復する前提位置と引数数を推定。5〜12段へ転用。明示前提と元規則だけで再生し、版・プログラム・証明を確認する。JSON候補7件は本セッションで直接用意し1採用、6棄却。モデル比較ではない。提案は証拠に昇格しない。元規則と入力の真正性は呼び出し側が担う。

## 反例と費用

一巡分の規則検査予算で学習規則の無条件先行は256件の別解を落とした。目標の規則が一つで境界が外部入力の時だけ先行すると同対照で退行0。一般保証はない。
別の160系×4入力は経路候補を与え、選択と順序復元を分離。正例240件中、無作為順83、条件付き162、証明からの順序再生240、生成順の対照240。全体の規則検査数8437、7411、8494。後者は57増。順序再生はこの比較を見て追加した事後解析。検査回数は規則長、候補作成・承認・整列費用を含まない。指数的な探索を一般化しない。
同一GPTの独立セッション対照、トークン、実電力量はNO_DATA。PythonとLeanの実装対応証明、汎用の宣言抽出、未知分野での改善は未完。

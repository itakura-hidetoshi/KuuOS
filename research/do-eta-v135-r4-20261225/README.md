# DO η v135　C60全辺の輸送と五行作用の普遍的解釈

板倉英俊（Hidetoshi Itakura）　2026年12月25日 JST

## 輸送と安定性

- `allEdgesCount`、`actual`、`different`、`completeDeck` で既存の物理辺90本を両方向に使い、異なる2面の入射と候補列の網羅性を確認する。五角形と六角形の間の60辺では `oldStep` によりv134の交換に一致する。六角形間の30辺も同じ保存則 `conserved` に従う。
- `selectPort` は送り手が満杯、受け手が空の向きを探す。同点では列の順に決める。これは全候補を走査する決定的な実行方式で、無調停の分散選挙や回転対称な同点解消を仮定していない。`trialResult` は上側六角形1面だけを満杯にした例で、六角形間の輸送を選んで1回で停止する。
- 各面の量を q ∈ {0,1,2} とし、E = Σ q²、S = Σ 1[q=1] と置く。区別できる2枠での占有配置数は 2^S となる。位相の縮退度を含めない。この意味でのエントロピーはビット単位である。
- `improves` と `stable` は、選択不能、単一辺でのEの局所最小、同じ近傍でのSの局所最大の同値を与える。`halts` は総量を保ち、初期の満杯面数以内で停止する。多段経路での大域最適性や位相同期は別問題である。

## 相互作用と修復

- `coupled` では北の五角形を共有する2つの往復運動で、順番を交換すると結果が変わり、一方の結果は非同期となる。`fullSync` で全辺の位相一致と全32面の同期が同値になる。
- `resync` は現存する任意の位相 p を選び、一致面から不一致面へ五行の作用語を適用する。外部から追加の攪乱が入らない修正区間では、各面の量を保ち、不一致面数以内にそろう。`afterInteraction` は32回の一様上界を与える。永続的な競合下での自然同期までは主張しない。
- `mixedDecode` はv133の勾配観測網で出力辺ごと、経路ごと、読取辺ごとに時刻を変えられる。5経路のうち少なくとも3経路で必要な全読値が対象時点の勾配に一致すれば `asyncDecode` が成立する。故障辺数だけでは古い読み取りの影響は決まらない。
- `overlap` は輸送列上の各時点で総量保存と位相復元を同時に示す。絶対位相の復元には対象時点の位相配置を collective に渡し、その集約値を利用する。勾配だけで平行移動の自由度は消えない。90輸送辺全てに冗長な観測路を新設する構成や、修復の書戻し競合は対象外である。

## ηへの接続

- 各受信面で実際に受理した作用語について `historyLaw` と `historyComp` が、最終位相と連結時の順序を与える。元の有向辺列は入力に保持し、語の評価が忠実とは仮定しない。
- 任意の小サイト J、Cat 値擬関手 F、スタック Z、解釈 `R : F ⟶ Z` に対し、v125の Hom 圏同値から `extend` と比較同型 `comparison` を取り出す。`uniqueLift` は制限後の修正の一意な持ち上げを示す。
- 局所ゲージと作用の解釈 L を与えると、`etaTransport` が作用語についてη経由の解釈と R の比較の自然性を示す。`etaCompose` は履歴連結を合成に送り、`etaDirected` は観測後の非可逆性を局所帰還の不存在と同値にする。これはスタック化単位に関する普遍性の適用であり、一般の重み付き双余極限の無条件存在は含まない。

## 認証記録

[PR #4092](https://github.com/itakura-hidetoshi/KuuOS/pull/4092) ｜ [Lean](https://github.com/itakura-hidetoshi/KuuOS/blob/093fd7f7d41db7c4bc28edb1ddd0050cc8097b3d/formal/KUOS/Architecture/DependentOriginationEtaV135.lean) ｜ [Sandbox・別runner独立認証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51798754090) ｜ [Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51800113687) ｜ [受領書](publication.json)

直接importは DependentOriginationEtaV134 のみ。71宣言、35定理。推移的依存 12585 件を検査。旧版の修復記録は受領書に収録。

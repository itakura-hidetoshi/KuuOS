# DO η v4 R4　検証結果と継承記録

2026年12月18日 JST　[PR #3811](https://github.com/itakura-hidetoshi/KuuOS/pull/3811)　[Lean 正本](https://github.com/itakura-hidetoshi/KuuOS/blob/8e8087401022f88094334acf96b644c1d3e9dbb2/formal/KUOS/Architecture/DependentOriginationEtaV4.lean)　[証明の解説](https://github.com/itakura-hidetoshi/KuuOS/blob/6766020c333684372303d82c42649f35c989d59a/research/do-eta-v4-r4-20261218/proof-ja.md)　[向きに関する紙上の系](https://github.com/itakura-hidetoshi/KuuOS/blob/6766020c333684372303d82c42649f35c989d59a/research/do-eta-v4-r4-20261218/yoneda-ja.md)

## 到達点

局所化 $L$ が亜群で各対象に少なくとも一つのチャートがある場合、$\eta(c)(t)=\mathrm{Disc}\,L(Qc,t)$ とし、射の作用に $Qf$ の逆を前合成することで共変擬関手を得た。さらに、同一のスタック $X$ から $R(c)\simeq\mathrm{DO}_2(\eta c,X)$ を全ての文脈で整合的に得るための必要十分条件を示した。元の共変作用は $\eta(f)$ の擬逆を前合成して復元する。$W$ 上の随伴同値を与えると、必要十分条件は生成2閉路のホロノミーが全て恒等となることである。

| 正本宣言 | 役割 |
|---|---|
| `generatedTopologyBotIffRetract` / `allStacksIffNonempty` | 生成位相の判定と亜群での自動降下の境界 |
| `etaWith_inverts` / `eta` / `etaMap` | 反変関手が与えられた場合の構成と、亜群での具体式 |
| `etaEvaluation` / `stackNerveEquivalence` | 個別の米田評価とサイト全体の随伴同値 |
| `representedCriterion` | 表現が降下する一般のサイトでの三条件 |
| `etaRepresentationIffFlat` / `nerveHomEquivalence` | 亜群での表示判定と、v5.11 の宇宙条件下での Hom 圏同値 |
| `physicalImageIsoIff` / `physicalFlagImage` | C60の局所化の核を可逆修正で検出。生の二経路の区別は保持 |
| `physicalRepresentationIff` | 全ての同端点ジグザグについて生成比較の評価が一意となることとの同値 |
| `twoPointObstruction` | 二点鎖では同じ対象式の共変化が不可能 |

## 来歴

| 段階 | SHA |
|---|---|
| Sandbox と独立認証の親 | [`e11ae44fff62043f74dd0d74571ebb9c74e590c8`](https://github.com/itakura-hidetoshi/KuuOS/commit/e11ae44fff62043f74dd0d74571ebb9c74e590c8) |
| R4 検証コミット | [`7e13b047add696d1312842834e7905bfa500eee6`](https://github.com/itakura-hidetoshi/KuuOS/commit/7e13b047add696d1312842834e7905bfa500eee6) |
| 初回 PR head | [`610c2e4c4abd1a19ce149390a2d2b3d4990e7967`](https://github.com/itakura-hidetoshi/KuuOS/commit/610c2e4c4abd1a19ce149390a2d2b3d4990e7967) |
| 初回合成テスト | [`84fa1df4729e146734ab511a6131a9739b23f89b`](https://github.com/itakura-hidetoshi/KuuOS/commit/84fa1df4729e146734ab511a6131a9739b23f89b) |
| 最終 PR 基準 | [`310c5f25a8b825a9ee3e3f8ac21c8e1deb3c495b`](https://github.com/itakura-hidetoshi/KuuOS/commit/310c5f25a8b825a9ee3e3f8ac21c8e1deb3c495b) |
| 最終 PR head | [`f7f07ecec3d51431acf9470ae1fcb92369c49ab0`](https://github.com/itakura-hidetoshi/KuuOS/commit/f7f07ecec3d51431acf9470ae1fcb92369c49ab0) |
| 最終合成テスト | [`846f11ba1297c9ec70599979758c84c8c6b0a681`](https://github.com/itakura-hidetoshi/KuuOS/commit/846f11ba1297c9ec70599979758c84c8c6b0a681) |
| 正式統合 | [`8e8087401022f88094334acf96b644c1d3e9dbb2`](https://github.com/itakura-hidetoshi/KuuOS/commit/8e8087401022f88094334acf96b644c1d3e9dbb2) |
| 統合と最終検査に共通のツリー | `0b5d1d743c9e6c3d57933bbfdef5bbd57eddc6b8` |
| Lean blob | `1e67d789a2259b3b587985b3020db0a810cc79a3` |
| 独立受領書の digest | `b14862135abc74494a950fb213a4fc664bcfba5b1c058b8a9294da7029568f35` |
| 集計時の main | [`8e8087401022f88094334acf96b644c1d3e9dbb2`](https://github.com/itakura-hidetoshi/KuuOS/commit/8e8087401022f88094334acf96b644c1d3e9dbb2) |

## 認証

R1 は左合成の引数が未導入、R2 は修復と米田評価の拡張に成功した。R2 独立認証の受領書は `83488d139d8fca8fc5961fa0b9eed2c92477b65a2f4181e39af275de0f751194`。R3 は全体の評価を組み立てる時に始点と終点を取り違え、R4 で始点に修正した。[以前のログ・各版との差分・公理と依存一覧](https://github.com/itakura-hidetoshi/KuuOS/tree/6766020c333684372303d82c42649f35c989d59a/research/do-eta-v4-r4-20261218) を保存した。

R4 の [50251795066](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50251795066) では runner 1000451897 と 1000451898 を用い、147宣言の Lean 評価と73定理の Lean MCP 検証が成功。公理の和集合は Classical.choice、Quot.sound、propext。推移的依存は 7,703 件、禁止名称の一致は 0 件。候補を含む指定 11 項目が一致し、独立受領書の digest と保管したアーカイブの SHA-256、サイズ、CRC を再検査した。

初回の [50252551739](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50252551739) は5件成功。その間に Qi v7.25 の Lean 一件が main に加わった。元の head とこの main を両親とする追記コミットを作り、最終 PR の差分が同じ V4 一件であることを確認した。[50253882426](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50253882426) は検証済みの初回 head からの増分で Qi 側を選び、4件成功。これとは別に [50254223934](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50254223934) で合成ツリーの EtaV4 を直接ビルド。公理、推移的依存、固定ライブラリが独立認証とバイト単位で一致した。

正本カタログには既存の 2,940 件を全て保持し、Qi と今回の V4 が追加された。全 2,942 件。カタログの照合は字句検査である。公開キャッシュの照合は [50258638056](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50258638056) で ZIP 17208954636 の SHA-256、サイズ、CRC、manifest、内部アーカイブ、strict.log を検査した。内部 17,023 エントリの一覧には EtaV4 の .olean が含まれない。次に import するときは、固定した正本で `lake build KUOS.Architecture.DependentOriginationEtaV4` を実行する。Lean 証明は上記の直接ビルドと独立検証記録で確認できる。

### 統合コミットの CI


- KuuOS Runtime Full Check (push) [50257993778](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50257993778) — success
- CodeAI repository-wide prior-proof library index v0.3 (push) [50257993780](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50257993780) — success
- Sharded Full Governance Audit v0.2 (push) [50257993856](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50257993856) — success
- KuuOS Lean Formal Validation (push) [50257994052](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50257994052) — success
- KuuOS canonical certified Lean project cache v1 (push) [50257994353](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50257994353) — success
- KuuOS GitHub CI Completion Reentry v1.1 (workflow_run) [50258670031](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50258670031) — success

## 次の証明課題

現段階で形式化した普遍性は、同一スタックによる元の系の表示と Hom 圏の復元である。任意の重み付き双余極限を保存する擬関手からの制限については、v3 の紙上の議論を Lean に移す必要がある。次に証明すべき関係は、重み $X$ と図式 $G$ に対する $\mathbf{Cat}(X\star G,B)\simeq\mathrm{Ps}(L,\mathbf{Cat})(X,\mathbf{Cat}(G-,B))$ の存在と擬自然性である。個々の米田評価、単位と合成、修正との交換には今回の宣言を再利用できる。任意の位相への拡張には表現の降下またはスタック化が必要になる。局所化前の面位相に対する v1 の不可能性は維持する。

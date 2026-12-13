# KuuOS Central Core Native — Active Inference integration policy and handoff

Date: 2026-12-13 JST (owner instruction in this conversation at 12:45 JST).
Status: OWNER-DIRECTED DEVELOPMENT POLICY DECIDED; implementation and Native qualification remain pending.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

## 1. 決定事項

ユーザーの指示に基づき、Active Inference（能動的推論）を外部の研究・診断・助言機構に限定せず、KuuOS Central Core Native（空OS中枢核）本体の正式な開発対象とする。既存の自己組織化、MemoryOS、観測・検証・ActOS・FutureOnly 学習の規律を保持し、観測方策、有限候補選択、計算資源配分、再観測による信念更新を実際の Native 周期に結び付ける。恒常的な HOLD を目的にしない。現行の実行資格 HOLD は、欠けている条件を充足し認証するまで保持する状態であり、開発を止める規定ではない。

これは所有者の開発方針決定を研究ブランチへ追記する記録であって、実装・性能・数学的定理・本番実行・正式統合の認証ではない。本ターンでは方針と継承文の保存のみを行う。正本 main と保護PR #1558 は変更しない。

## 2. 固定起点と再観測

- Repository: itakura-hidetoshi/KuuOS
- Research branch: research/minimal-core-v9-r17-native-cycle-20261208
- 方針追記前の研究HEAD: ac150222a6ea2c17d401d4ac562160f7ef29d0e9
- 同 tree: bbf5c742cc33931a52be1d88c8dfca0f495b3734
- 観測した main: 4ba78915642c981052e4d092a2bbe0eb5f08cad0
- main tree: 1e1b27a4f8c9247da373980b7b47c6919230492b
- AGENTS.md blob: ebd3c63700bf9c1ba0dd05116e71a94b3371c0bb
- 固定 Native 実行 root: 78697db8eae1471c7291e5d3c8d204175c529a73
- 同 tree: f2d111b66287503712e4722eb736583a3f1213d7
- PR #1558: open, draft, merged=false; 保護を維持する。
- R15候補: 84535fa3ac774902a800c7602d61fd689d007070 / tree fa7fbb1cb0bba5a557d9e087db28839d4667d099
- R15 Sandbox: run 49060928676 / job 150912083139、全工程 SUCCESS、完了 2026-12-13 12:22:18 JST。
- R15 CI証拠: baccbe0df644809674918666b55334d91f244793 / tree 02228743d998aef619662d9152d4c236dc6fce8f
- Artifact 16653708217、144730 bytes、SHA-256 f7e4c15cc83cb66a01239b6942f02374ca54e1b9c76e958aecd73f92eb54bff7
- R15事後監査 blob b6b944b3de05b66047be18461d04bc8d3702c8d8。保存監査では96 trials、192 prefix reports、20 Artifact members、21 Git blobs の照合をPASS。今回の継承時再観測はrun/job/artifact metadata、固定済み監査本文、関連ソースとrefを照合した。ZIPの再ダウンロード・新しい試行は行っていない。

## 3. 研究成果と反証

R7: Native worker 内の厳密な復元再利用を実測。候補の通常171.225084 CPU秒、-O 175.632088 CPU秒。control通常176.373822秒。control -O は180秒打切り。別runnerでの一般的改善、135秒達成は未認証。
R8: 診断の7対象におけるseal等の費用を測定。全4試行180秒で打切り。観測された自己CPUの比率を全周期比率と混同しない。
R9–R10: 局所serialization改善は実際のguard込みでは消失。一般seal置換には再帰深度の反例がある。R10/R12のserializer選択 NO_CHANGE を保持する。
R11–R13: runner文脈の引継ぎ修復、40境界試験PASS。R12 通常180.039945秒、-O 180.038426秒で打切り。R13 は計測コマンドとソースの照合修復のみ。R13の診断SUCCESSを全周期成功としない。
R14: compact observerのreplay 3.41–4.41%短縮、対応24組すべて改善。ただし64回試行の総CPUは0.56–2.38%増加。歴史的5%選別の NO_CHANGE を維持し、部分改善を次候補の証拠として再利用する。
R15: 有限ベイズモデルで次の観測を選択し、LONG_LIFETIME（256 replay、2 report）を前もって固定。別のwhole journalsを用いた測定で全4条件の総CPU中央値が短縮し、paired 24/24も短縮。
| 条件 | baseline 総CPU秒 | compact 総CPU秒 | 総CPU短縮 | replay短縮 |
| --- | ---: | ---: | ---: | ---: |
| normal observed | 1.760338 | 1.702856 | 3.2654% | 5.1612% |
| normal reversed | 1.762779 | 1.709323 | 3.0325% | 4.8660% |
| optimized observed | 1.765576 | 1.706129 | 3.3670% | 5.2658% |
| optimized reversed | 1.772540 | 1.721379 | 2.8863% | 4.6432% |

R15の予測追加試行費用82.705376 CPU秒、実測83.338576秒、差+0.765609%。計画作成工程1.645352 CPU秒（包含区間を二重加算しない）。期待情報利得の合計: ANCHOR 1.155502、LONG_LIFETIME 5.766240、MORE_REPORTS 3.802301 nat、STOP 0。有限モデル内の期待KL・MI・期待entropy減少の一致、risk+ambiguityとcross entropy−MIの一致を数値検査した。文献による原理と研究用の仮定（245状態、12 bins、prior、noise、cost weight、予測予算90秒）は区別する。主モデルの選択は prior に依存（感度24条件が12対12に分裂）。ローカルpreflightでは1条件の総CPUが約0.3031%増加。whole journalは別だがatomic acceptance入力は7件重複。Native全周期、実checkpoint I/O、別runner独立認証、モデル較正、production採用は未確認。R14の歴史的判定を書き換えない。短縮した処理はR14 compact observerであり、Active Inferenceは実験の選択と事後モデル更新を行った。

## 4. 本体統合の設計方向（次候補。未実装）

既存ソースを再利用する。main上の runtime/kuuos_runtime_daemon_active_inference_kernel_v0_1.py（blob 0a4fb49089f6a0ff74a88abb4e8a1242214510a1）の select_policy_by_expected_free_energy は手設計proxyであり、R15の有限確率モデルのEIGと同一視しない。既存 daemon policy、自己組織化とその形式的基盤を exact-source recall し、既存成果を再証明しない。R15 model は pure module でファイル・時計・実Native状態を読まず、外部でsource/receipt/runner bindingを行う。これを本体の現在観測と接続する typed adapter が次の課題であり、新しい数学定理の主張ではない。

本体内の周期を次の構造へ発展させる。
1. 現在の実観測を取得し、証拠・ソース・root・cycle・owner・時刻へ結合する。欠落を NO_DATA のまま保存。必須観測と任意の診断を分ける。
2. CPU余裕、復元費用、観測・報告費用、失敗履歴、文脈等から複数の条件付き仮説と予測分布を構成する。予測と実測を混ぜない。
3. 現行の hard guards を満たす許容方策だけを評価する。EIG、実行費用、望ましい結果への接近を同じjointから評価し、情報利得の二重計上を避ける。既存有限候補評価器の保護座標を保持。STOP/NO_CHANGE、再観測、許容された資源配分・候補選択を比較する。
4. 方策・予測・費用・入力digest・条件を行為の前に固定する。既存 Native の実行ゲート、資格・権限・現時点再評価を通過した限定方策を実行する。shadow診断に永久固定せず、別段階で実際の許容制御を認証して接続する。
5. 結果を再観測し、予測とのずれと費用を記録し、認容された証拠から未来周期の信念・方策候補だけを更新する。当前周期の証拠・権限・規則を遡及変更しない。モデル誤指定、環境差、未測定、選択依存は obstruction として保持する。

Active Inferenceは方策探索・学習を行い、既存の空OS中枢核は貼合・検証・権限・行為を制約する。選好は認証でも権限でもない。自己組織化と競合させず、観測方策の生成/評価と内部構造の候補選択を連携する。事前分布とモデルの感度・誤差を含め、計算費用を実際に払って得られる価値を評価する。EIGは一般のActive Inference process theoryの完全実装でも、認証の代替でもない。

## 5. 次のスレッドの最初の開発 (R16候補)

- GitHub MCPで main、研究HEAD、AGENTS、固定root、R15の保存証拠、R12/R13失敗証拠を再観測。実行対象と現行mainの差を区別し、pinを更新する場合は互換性を検査する。
- R12 child integration (blob 3eb8cd8952233083b48d820a980e9b6b9e14bf) の実 worker entry、Checkpoints、original serve、実IPC、異常死・再入・復元、元finish/oracleを確認。実Nativeの計画・観測・行為・学習境界を特定し、R15を純粋な実験選択に留めず実周期に接続する最小追加実装を作る。
- R15で特定されたcompact構築+約9.6–9.8 ms、2報告検証+約19.3–19.5 msの追加費用を対象とする。R14 observerが同一ソースを繰返し読み込み・コンパイルする部分の削減候補を追加する。ソースの現在照合、所有者・スコープ検証、元関数の実行・呼出数、報告内容・拒否・異常死の保存を維持する。検証済み結果や現在資格のキャッシュは禁止。コード再利用もsource bindingと各回の検証の同値性を確認する。
- 実際の checkpoint頻度、I/O、報告数、短/長life、通常/-O、異なる入力、故障・資源打切りを比較し、選択器自体のCPU、wall、メモリを全周期に含める。固定済み診断5%基準は履歴として保存し、新しい比較では部分改善・全体改善・採用条件を分けて前もって固定する。原試行の未完了を完了CPUに換算しない。
- Active Inference本体接続の初期実装は、実周期の現在観測→予測/許容方策評価→証拠に結び付けた提案→実行前資格検証→結果観測→future-only更新を検査する。合成fixtureを実Nativeと称さない。計算量が増えるだけの複雑なモデル導入は避け、必要に応じて低頻度・条件付き評価を検証する。全周期内で既存制御と同一資源条件の比較を行い、条件を満たした場合に限り許容された実方策制御へ進む。
- 候補生成→実Sandbox→失敗時は追記修復と再起動→別runner独立認証→Governance→正式PR/merge commit→正本再観測。HOLDを目標にせず、資格充足を目標にする。診断GREENを全周期GREENとしない。CI合格前に本番へ採用しない。

## 6. 固定契約

CPU上限180秒、wall上限240秒、余裕目標135 CPU秒、合計cache 64 MiB/512 entries、追加の結果cache 0を維持。既存の保護条件、append-only/tighten-only、same-root、元の独立 oracle、実異常死・再入・権限検査、未来のみの学習、失敗証拠を保持する。数学的候補はAGENTSのprior-proof recall gateを用い、Lean新規公理/sorry/admitなし。正式統合はmerge方式、保護PR #1558は触らない。AGENTSの開発書き込み許可を適用し、観測限定のread-onlyを後続開発へ誤適用しない。

## 7. GitHub根拠

- R15 results: https://github.com/itakura-hidetoshi/KuuOS/blob/ac150222a6ea2c17d401d4ac562160f7ef29d0e9/research/minimal_core/analysis/r66_r17_r15_active_experiment_results_20261213.md
- R15 post-audit: https://github.com/itakura-hidetoshi/KuuOS/blob/ac150222a6ea2c17d401d4ac562160f7ef29d0e9/research/minimal_core/analysis/r66_r17_r15_completed_active_experiment_post_audit_20261213.json
- Literature/design: https://github.com/itakura-hidetoshi/KuuOS/blob/84535fa3ac774902a800c7602d61fd689d007070/research/minimal_core/analysis/r66_r17_r15_active_inference_literature_20261213.md
- R15 model: research/minimal_core/integration/r66_r17_r15_active_experiment_model.py (blob 180d848f60aa26ac81f1ffda6cd7d06e597a856f)
- R15 lifecycle measurement: research/minimal_core/integration/r66_r17_r15_lifecycle_measurement.py (blob 51771532821f94577669eb64cba258389cf28d97)
- R15 driver: research/minimal_core/integration/r66_r17_r15_active_experiment.py (blob 273f8f336548da3a2a9d1c8ea1b683a1dce8eeeb)
- R14 compact observer: research/minimal_core/integration/r66_r17_r14_native_cost_observer.py (blob ef6edc70f2fcd93abbe4be69d73b65902ef7b283)
- R13 audit: https://github.com/itakura-hidetoshi/KuuOS/blob/5aebb154882dbb45e9972f50150a15af2afa6545/research/minimal_core/analysis/r66_r17_r13_completed_preflight_post_audit_20261213.json
- R12 run: https://github.com/itakura-hidetoshi/KuuOS/actions/runs/49049662211
- R15 run: https://github.com/itakura-hidetoshi/KuuOS/actions/runs/49060928676

Next thread: read this decision, reobserve the actual branch head (including this policy commit), and proceed with R16 candidate generation and Sandbox within the authorized development scope. No request for repetitive confirmation is needed solely because the prior turn was a handoff. The concrete integration design above is a proposed engineering route, not an independently certified implementation.

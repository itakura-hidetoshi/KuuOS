# R66 R17 R8 Native CPU Post Audit — 2026-12-13

## 結果

**SANDBOX FAILURE。保存された費用観測の監査はPASS。** 候補・対照の通常実行と最適化実行は全4条件で180 CPU秒に到達し、未完了のまま打ち切られた。監査処理はこの未完了を拒否した。採用・別runner独立認証・現行mainでの実行資格は成立していない。

[Sandbox run](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/49010524025) · [保存証拠](https://github.com/itakura-hidetoshi/KuuOS/tree/4ab017693add2117133e29dbfe50fa5fa1cf2d38/research/minimal_core/evidence/integration/central-core-native-r66-r17-r8-inner-cost-observation-49010524025-1) · [候補commit](https://github.com/itakura-hidetoshi/KuuOS/commit/16d5fd81d36e1b5f37ffd37a9955d3bec754c8e1)

最終CI更新：2026-12-13 03:53:42 JST。1406ファイルのSHA-256・Git blob・容量・展開後実バイト照合とZIP CRCは全件PASS。receiptを含むGit側は1407ファイル。

実バイト監査の入力は証拠保存後・CI終端反映前に取得した。監査ファイルのCI in_progress/nullを上書きせず、別のGitHub MCP再観測にcompleted/failureを保存した。

## 固定値

| 項目 | 固定値 |
| --- | --- |
| candidate | `16d5fd81d36e1b5f37ffd37a9955d3bec754c8e1` |
| candidate tree | `e6a8f62fb4650ffb21050a4d13460c16a7066c45` |
| evidence commit | `4ab017693add2117133e29dbfe50fa5fa1cf2d38` |
| evidence subtree | `e5b8279ff28ba11672cad3cfec3a5f3291dcdd63` |
| Native root | `78697db8eae1471c7291e5d3c8d204175c529a73` |
| observed main | `6ba7288aae9eec6727efaa905d28cbab7125fe8a` |
| Runner | `GitHub Actions 1000449289` |
| Run / Job | 49010524025 / 150748302890 |
| Artifact | 16632962847 / 7,042,103 bytes |
| Artifact SHA-256 | `fad85f71f642f04e1f7ad2df3266abf145c4718aa496505f1ad1b103c9478d96` |
| Receipt blob | `4f77a369b7f9504446ecffd2bd750e2528ba02f9` |

固定Native rootとmainは異なる。ソース互換性・観測成功・現在資格は別の条件である。mainは今回の再観測でも維持され、保護PR #1558はOpen・Draft。

## 周期全体の資源結果

| 条件 | 打切り時CPU秒 | 経過秒 | 結果 |
| --- | ---: | ---: | --- |
| control / normal | 180.032432 | 173.997172968 | CPU_BUDGET |
| candidate / normal | 180.024357 | 173.829797249 | CPU_BUDGET |
| candidate / optimized | 180.026830 | 172.419828827 | CPU_BUDGET |
| control / optimized | 180.032795 | 172.407574130 | CPU_BUDGET |

全条件でkillとdrainを記録した。これらは打切りまでの費用であり、完成した同一処理量の比較ではない。候補の通常・最適化がともに完了していないため、元のNative検証一式は実行されていない。135 CPU秒の追加目標も未達であり、上限の緩和はしていない。

## Native内部の費用

8組の親子PID・thread・boot・source・plan・元のNative文脈との結合を確認した。親226記録、child236記録。Nativeの7対象とsealの4文脈は、保存prefix内で区間の入れ子を除いて集計した。

| 候補childの観測prefix | seal呼出数 | seal自己CPU秒 | 7対象自己CPU中の割合 |
| --- | ---: | ---: | ---: |
| 旧Service・通常 | 332,059 | 10.987582994 | 53.60% |
| 旧Service・最適化 | 331,975 | 10.996310477 | 53.65% |
| 新Service・通常 | 127,939 | 4.308650348 | 54.27% |
| 新Service・最適化 | 112,399 | 3.798402894 | 54.23% |

約54%という割合の分母は観測した7対象の自己CPU合計であり、Nativeプロセス全体や周期全体ではない。旧Serviceは意図的異常終了、新Serviceは資源打切り前のprefixである。seal内の4文脈はseal合計の内訳であり、再加算しない。

sealは型検査後の固定JSON設定による直列化である。入力はmutableなdict/listを含み得る。R8は入力値も重複数も記録していないため、呼出数からcache hit数や削減可能CPUを推定しない。各呼出のguard・観測器bookkeeping全費用も独立には計測していない。

## Wrapper側と自己組織化の選択

R15 parse候補は通常heldoutの2順序で5%改善を満たさず、ROLLED_BACK / NO_CHANGEとなった。parse memo CPUは0ではなくNO_DATA（無効化されたmemoのCPUがNone）。直接JSON解析とmutable copyの費用は未帰属である。

| 通常heldout | 候補CPU ns | 元処理CPU ns | 5%条件 |
| --- | ---: | ---: | --- |
| 観測順 | 18,595,533 | 19,511,397 | 不成立 |
| 逆順 | 19,479,046 | 19,760,066 | 不成立 |

R15 heldoutはイベントの分割であり、input_disjointはfalse。Native Archive候補のkeyに基づく分離（14 train / 11 heldout）とは区別する。Native候補は4 MiB・32 entries・16 hitごとの元処理再確認が選ばれた。ただし評価は正確なR23原本と明示的な反復スケジュールを使っており、実Native時系列そのものではない。

| 旧Service候補Wrapper | 通常CPU秒 | 最適化CPU秒 |
| --- | ---: | ---: |
| restore memo | 0.618275429 | 0.621350170 |
| Shared inclusive | 17.692352255 | 17.761091355 |
| process since install | 77.455045351 | 77.929247735 |

復元memoは各660回、654 hit、6 miss。Sharedとauxは観測区間が重なり得るため加算しない。Wrapperはprocess CPU、Nativeはowner-thread CPUであり、同一時計の排他的測定とは扱わない。processからSharedを引いた差もJSON費用と認定しない。

R7とR8ではrunnerもparseの採否も異なる。周期差を観測器の因果的な退行またはNativeの高速化として認証しない。共通予算は64 MiB / 512 entriesを維持する。

## 周期後検証CPU

waited finish側1.027946 CPU秒と計測中launcher SELF 0.000379 CPU秒を計上し、合計1.028325 CPU秒、経過1.040159437秒を観測した。wait4とRUSAGE_CHILDRENは同じ範囲として照合し、二重計上しない。元のexit 1を保持した。

これは費用prefix監査と候補未完了の検出までの費用であり、未実行の元のNative検証一式の費用ではない。元の周期180 CPU秒に付け替えず、CI全体CPUとも呼ばない。訓練・heldout・起動前source検査・記録write・台帳公開等は別範囲。

## 保持した障害

- 全4条件のCPU_BUDGETと候補未完了。R7以前の失敗・135秒未達も撤回しない。
- R15の当該runnerでのNO_CHANGE。不採用を強制解除しない。
- 保存報告reader準備版が旧R6のcost filenameを参照していた。実R8読取前に固定R8 OUTPUTへ修正し、旧source実バイト・無効化理由・修正sourceを併せて保存した。CI候補や測定結果の書換えはない。
- ローカルcombined harnessのassertが-Oで省略される問題は候補作成時に既に無効化・修正済み。旧・修正版を保持する。

ログ内のHOLD:r57_message_domainは、実読取後・完了前の旧Service異常終了試験と整合する。実checkpoint10834 bytes/9行、intentのみ、completionと成功返信なし、Service -9、旧worker WORKER_NONZEROを4条件で限定照合した。この照合をNative検証一式の成功に昇格させない。

## 次の候補に必要な条件

高費用の純粋seal部分を、既存のR66 R9/R8 Sharedと固定R65 R6 fast_keyを参照して検討する。replay_rows・authenticate・現在資格判定そのものは再利用しない。正確なR23からの実constructor呼出や保存replay入力を使い、反復スケジュールと実時系列を区別する。

Native child自身のPID/thread、厳密key bytes、入力の前後一致、固定source/codec/JSON設定、定期完全再計算、非対応・例外時の元処理へのfallbackを保持する。Wrapperとchildの有限配分候補は共通64 MiB/512 entries内で評価し、NO_CHANGEを残す。未使用入力で再評価した後、同一runnerの通常・最適化の完成周期で比較する。180 CPU/240経過秒と135 CPU秒目標、元のNative意味検証が成立して初めて採用へ進む。

次候補はこの監査保存時点ではsource review中であり、未実装・未認証。R8の失敗監査を成功認証として引き継がない。

[詳細JSON](r66_r17_r8_native_cost_post_audit_20261213.json)と[r66_r17_r8_post_audit_20261213](r66_r17_r8_post_audit_20261213/)に、読取器・全バイト監査・MCP固定応答・実ログ・限定照合・無効化した準備版を保存する。

Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

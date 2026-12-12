# R66 R17 R7 Native Cost Post Audit — 2026-12-13 JST

## 到達点と適用範囲

**SANDBOX GREEN — 診断限定。** R17 R7 の候補は、通常・最適化の両周期が180 CPU秒・240経過秒以内に完了し、その保存証拠に対する元の Native 検証一式も完了した。保存証拠は 1,576 / 1,576 ファイルの実バイト照合に合格した。

一方、control の `-O` 実行は CPU 上限で打ち切られ、両モードの完了周期比較は成立していない。候補の135 CPU秒目標も未達である。`candidate_certified`、`performance_certified`、`full_adoption_gate_satisfied`、`current_main_certified`、`independent_runner_certified` はすべて false を保持する。診断成功だけを理由に独立認証・正式採用へ進めない。

- [R7 Sandbox run 49004925079](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/49004925079)
- [保存 result](https://github.com/itakura-hidetoshi/KuuOS/blob/1e40a98406db0f775e34c2e0cb3cd6df111600c2/research/minimal_core/evidence/integration/central-core-native-r66-r17-r7-main-bound-cost-observation-49004925079-1/r66-r17-result.json)
- [保存 receipt](https://github.com/itakura-hidetoshi/KuuOS/blob/1e40a98406db0f775e34c2e0cb3cd6df111600c2/research/minimal_core/evidence/integration/central-core-native-r66-r17-r7-main-bound-cost-observation-49004925079-1/receipt.json)

CI最終更新は **2026-12-13 02:56:58 JST**。今回の事後監査は保存データの再計算・照合であり、追加の Native 再実行ではない。

## 1. 固定 root と現在の main

| 対象 | Commit | Tree |
|---|---|---|
| 固定 Native 実行 root | `78697db8eae1471c7291e5d3c8d204175c529a73` | `f2d111b66287503712e4722eb736583a3f1213d7` |
| R7候補 | `4a23e6c96bf8f21b2b25533032a7eb1d185839b0` | `b92ca187337e39e4a94b0696ce4e54edfbb898a6` |
| R7証拠保存 | `1e40a98406db0f775e34c2e0cb3cd6df111600c2` | `84b80e6ec1e2f47a8460ab2e47c20fdacea51c39` |
| 観測した main | `6ba7288aae9eec6727efaa905d28cbab7125fe8a` | `f0baa0e62b510d38c47a91c415c259fd613aab38` |

研究ブランチは `research/minimal-core-v9-r17-native-cycle-20261208`。固定実行 root と現在の main は異なる。main のソース互換性確認と、その root での現在の実行資格の成立を区別する。保護 PR #1558 は Open・Draft を再確認し、この作業では変更していない。

### R6からR7への修復

R6 の測定開始前に main が `0f1bc92f4460aec84d1265eb9a298633069d36a9` から上表の main へ更新された。R6 は新しい main を検出し、最初の実周期を起動する前に停止した。R6 の実周期 CPU は **NO_DATA_NOT_STARTED** であり、CPU上限超過と再分類しない。

R7では新mainのソース差分を確認し、観測mainの固定値と親証拠検査を更新した。Native実行root、元の検証条件、資源上限、候補選択構造、観測機構を保持した。R6 の失敗証拠235件も実バイト監査済みで、失敗状態のまま保存した。

[R7修復・互換性記録](https://github.com/itakura-hidetoshi/KuuOS/blob/4a23e6c96bf8f21b2b25533032a7eb1d185839b0/research/minimal_core/analysis/r66_r17_r7_main_binding_repair_20261213.json)

## 2. 実周期の測定

単位は秒。CPUには外側の周期監視と周期内の観測処理・checkpointを含む。学習・未使用入力評価、周期前後の境界記録、周期後のcost-prefix監査・元Native oracle監査、事後実バイト監査、台帳公開処理はこの周期値に含めない。周期後の監査CPUは別に計時しておらずNO_DATAであり、CI工程の経過時間をCPU時間へ変換しない。

R16 R2が別プロセスの観測器とlauncher内の記録検証まで加えたCPU上限値と、今回の周期値の計測境界を同一視しない。R7の観測器は実workerと周期内checkpointに含まれる一方、保存証拠の事後検証は別工程である。

| 試行 | CPU | 経過時間 | 保存状態 |
|---|---:|---:|---|
| control 通常 | 176.373822 | 176.562960 | 周期完了 |
| candidate 通常 | 171.225084 | 170.953267 | 周期完了・元Native oracle完了 |
| candidate `-O` | 175.632088 | 174.750592 | 周期完了・元Native oracle完了 |
| control `-O` | 180.035184 | 176.584642 | CPU_BUDGET・打切り |

実行順序は control通常 → candidate通常 → candidate`-O` → control`-O`。同一runner上の順次試行である。control`-O`の停止値を、完了した同量の仕事の費用として比較しない。両モードの完了比較は未成立で、`full_cycle_comparisons=null` を保持する。

| 候補の残条件 | 通常 | `-O` |
|---|---:|---:|
| 180 CPU秒までの余裕 | 8.774916 | 4.367912 |
| 135 CPU秒までに必要な追加削減 | 36.225084 | 40.632088 |

R16 R2やR5など異なるrunnerの測定との差を、候補による因果的な高速化として認証しない。

## 3. 元の Native 検証の保持

候補は固定rootに対する元の検証一式を通常・`-O`の両方で完了した。保存された生IPC記録を用いた監査では、次の条件が維持されている。

- 旧Serviceの実異常終了と、旧completionの未確認状態。
- 新規の有資格Service、新しい要求・intent・実read・completion。
- 新規Serviceによる旧要求の実通信拒否と、拒否が新intentに先行する順序。
- 実操作後の再観測。
- 実通信記録20行の監査、追加negative fixture拒否14件。
- CPU、経過時間、worker非ゼロ終了の故障注入と元の拒否理由。
- 現在のファイル再読、署名・時刻・親関係、SQLite、lock、Gate、実操作を省略しない構造。

old childの途中prefixは意図された異常終了に伴う観測範囲であり、完全lifetimeの記録ではない。candidateの元oracle完了は、そのprefixを完全記録へ変更する意味を持たない。

[候補の元Native oracle監査](https://github.com/itakura-hidetoshi/KuuOS/blob/1e40a98406db0f775e34c2e0cb3cd6df111600c2/research/minimal_core/evidence/integration/central-core-native-r66-r17-r7-main-bound-cost-observation-49004925079-1/r66-r17-trial-audit.json)

## 4. 自己組織化による選択

正本の `runtime/kuuos_self_organization_cycle_v0_78.py` による有限候補評価を保持した。R7 runner上で通常・`-O`の学習、選択の固定、未使用入力での再評価を実行し、**child_4mib_32entries** が選ばれた。NO_CHANGEは有効な結果として残した。

有限候補は child の4/8 MiB × 8/16/32 entriesの6構成。再計算照合間隔は16。学習14キーと未使用11キーは厳密な入力tupleで分離されている。

これは実R23原本を使った局所評価である。反復スケジュールは、以前のNative観測に基づく上限256回の**構成した反復**であり、実Nativeの時系列を再現したと称さない。元の起動時53呼出だけの評価で得られたNO_CHANGEも撤回していない。局所候補選好を周期全体の採用へ昇格させない。

| 同時使用の予約予算 | Bytes | Entries |
|---|---:|---:|
| Wrapper直列化再利用 | 46,137,344（44 MiB） | 448 |
| Wrapper厳密復元 | 8,388,608（8 MiB） | 16 |
| Wrapper JSON解析 | 8,388,608（8 MiB） | 16 |
| Native child厳密復元 | 4,194,304（4 MiB） | 32 |
| 合計 | 67,108,864（64 MiB） | 512 |

Wrapper解析は今回 `capacity16_min4096` が採用され、R15の設定を保持した。予算値は予約量であり、観測した実使用量とは別である。この予算はresident cacheを対象とし、すべてのtransient allocationを含む主張ではない。

[固定したchild plan](https://github.com/itakura-hidetoshi/KuuOS/blob/1e40a98406db0f775e34c2e0cb3cd6df111600c2/research/minimal_core/evidence/integration/central-core-native-r66-r17-r7-main-bound-cost-observation-49004925079-1/r66-r17-child-live-plan.json)

## 5. Native child内部で実際に得られた観測

以下は **candidateの新規Service内Native child** の保存prefix値。両モードでterminal checkpointまで記録されているが、観測器の設置前を含む完全lifetimeの主張ではない。

| 観測項目 | 通常 | `-O` |
|---|---:|---:|
| Archive.restore 呼出 | 5,999 | 5,999 |
| 実cache hit | 5,974 | 5,974 |
| miss | 25 | 25 |
| hitの完全再計算照合 | 374 | 374 |
| Archive復元経路のtotal CPU | 1.873709秒 | 1.961743秒 |
| うちguard CPU | 1.390574秒 | 1.442892秒 |
| うち元関数CPU（再照合を含む） | 0.381172秒 | 0.413938秒 |
| cache resident entries | 25 | 25 |
| cache実使用量 | 4,140,363 bytes | 4,140,363 bytes |

入力同一性は実bytesで判定し、出力は不変bytes。owner PID/thread、元関数、source、codec、JSON設定を確認し、missでは元関数を実行し、hitでも完全再計算を定期実施する。親からのcache継承、別プロセスへの復元結果転送、資格判定のcache化は行わない。

同じ新規childで観測した追加4境界のCPUは次の通り。

| 関数境界 | 通常 | `-O` |
|---|---:|---:|
| lifecycle_common.replay_rows | 7.372135秒 | 7.415512秒 |
| qualified memory_image.unpack | 2.162045秒 | 2.189342秒 |
| bare memory_image.affected | 0.784090秒 | 0.807611秒 |
| qualified memory_image.affected | 0.129794秒 | 0.131435秒 |

これらは同一child/threadの測定境界であり、`self_cpu_ns`は「inclusiveから測定済みnested境界を除いた値」。未観測の内部関数費用を含む。replay_rows内のseal、JSON解析、署名処理などへの内訳はNO_DATAである。各境界値を、Archive、Wrapper、process、周期CPUへ重複加算しない。

`replay_rows`は今回の4境界の中で最も大きかった。ただし、その全体は毎回の署名・受理・時刻・鎖・tip検査とSQLite cursor消費を含むため、関数全体をmemo化する候補にはしない。

## 6. Wrapper側の観測と未帰属部分

新規ServiceのWrapperでは、candidate通常のShared.encode inclusiveが12.095742秒、`-O`が12.175166秒だった。内包する初回typed key生成は約3.18／3.20秒、miss時encoderは約4.38／4.41秒である。これらのnested値をinclusiveへ足さない。

Wrapper自身のprocess CPU prefixは約54.15／55.02秒。Sharedの測定範囲以外の差を、JSON解析やcopyの費用と断定しない。それらは現時点でNO_DATAである。

Sharedの44 MiB予約に対する観測peakは6,303,759 bytes。entry上限448のもとで多くのevictionが記録された。bytes予算を増やすだけで改善するという結論は出さず、有限の共同配分候補を現在runner上で比較する条件として保存する。

全体では親childの8組を結合し、親234 records／child242 recordsを検証した。control`-O` freshの最終親reportは欠落しており、NO_DATAを保持した。

[保存費用記録の再導出](https://github.com/itakura-hidetoshi/KuuOS/blob/1e40a98406db0f775e34c2e0cb3cd6df111600c2/research/minimal_core/evidence/integration/central-core-native-r66-r17-r7-main-bound-cost-observation-49004925079-1/r66-r17-r6-cost-audit.json)

## 7. 証拠の実バイト監査

| 項目 | 固定値 |
|---|---|
| Run / Job | `49004925079` / `150730138636` |
| Runner | `GitHub Actions 1000449281` |
| Boot | `add7c362-5e88-411a-842e-26afd7a43eb9` |
| Artifact ID | `16630816161` |
| Artifact容量 | `7,352,528 bytes` |
| Artifact SHA-256 | `df6f073b3873720ef90ad4763d6c36d8687b482eccdad549b72607d6d5544bf3` |
| 証拠subtree | `73bc055ae52323f862e0aae760e237894b4baa91` |
| Receipt Git blob | `7b58a0095b67065cc2ea046aed89cdc97cd90f38` |
| Receipt SHA-256 | `206377e522d1ccf23b8385039403f8c704dea06e3d663a1aa6b83659005f63cf` |
| SHA-256 / Git blob / 展開bytes | `1,576 / 1,576`、全件一致 |
| Git保存ファイル数 | receiptを含む `1,577` |
| CRC・mode・容量・Git tree再計算 | PASS |

原本入力の固定SHA-256は引き続き次を用いた。

```text
memory-image.json
9f8287b34f42b3b8bbe21fed1efcd20d6eecb1d7f85048561d97e28542701e96
provenance-image.json
7f355b201c8f21baa22559d1ab893d0b1ac4bfd29c965e407919a745ae7ebc3e
root-inventory.json
f97b18a838c39b0f5f141060882c0a3ac2edc78b10babec7730027f60378d526
```

## 8. 次の研究条件

次の候補はまだ実装・認証していない。R7の実測を前提として、次を構成する。

1. Nativeのreplay_rows内部で、純粋なseal等の実費用と実入力の厳密な重複を観測する。replay_rows全体、署名判定、受理判定、SQLite、Gateを再利用しない。
2. 純粋部分の入力を実bytes・型・関数契約・実行文脈へ結び付け、例外・未対応入力・容量超過時の元処理を保持する。qualified codecとbare codecを混同しない。
3. Wrapperとchildの共同予算64 MiB／512 entriesから有限候補を構成する。NO_CHANGE、通常／`-O`、未使用入力、future-only、改善不成立時のrollbackを維持する。
4. Wrapperの未帰属費用は、必要な狭い関数観測を追加してから候補選択へ使う。
5. 同一runnerで両比較対象が完了した周期全体の効果と135秒目標を確認する。元の180 CPU秒・240経過秒を緩和しない。
6. 採用条件を満たすSandboxと証拠実バイト照合の後に、別runner独立認証、現行mainでのsame-root資格構成、Governance、merge方式の正式統合へ進む。

現在資格の未成立は、現在の証拠に対する状態である。恒久的にHOLDを維持する方針ではなく、欠けた条件を実際に満たすために研究を進める。

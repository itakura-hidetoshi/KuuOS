# R66 R17 R7 — Wrapper実費用と次の有限候補

## この分析が扱う条件

固定Native root `78697db8eae1471c7291e5d3c8d204175c529a73`、run `49004925079`、候補 `4a23e6c96bf8f21b2b25533032a7eb1d185839b0` の保存証拠を対象とする。candidateは通常・`-O`とも元Native oracleを完了した。controlの`-O`はCPU上限で途中終了しており、両試行の全体比較、135 CPU秒目標、独立runner認証、現行main資格は未成立である。

[固定保存証拠](https://github.com/itakura-hidetoshi/KuuOS/tree/1e40a98406db0f775e34c2e0cb3cd6df111600c2/research/minimal_core/evidence/integration/central-core-native-r66-r17-r7-main-bound-cost-observation-49004925079-1)。receipt SHA-256は `206377e522d1ccf23b8385039403f8c704dea06e3d663a1aa6b83659005f63cf`。全1576件のSHA-256／Git blob／CRC監査は保存済み。本分析では利用したファイルをreceiptと再照合し、8組のWrapper prefixをPID・thread・boot・source・plan・元Native contextへ結合した。7組は親finalあり、control `-O` freshだけは途中prefixである。

| 試行 | 通常 CPU秒 | -O CPU秒 | 意味 |
|---|---:|---:|---|
| candidate | 171.225084 | 175.632088 | 両モード元oracle完了 |
| control | 176.373822 | 180.035184 | -OはCPU_BUDGET、完了比較不可 |

通常の終端CPU記録の差はそのまま全体採用には使わない。保存結果の `candidate_certified=false`、`full_adoption_gate_satisfied=false`、`rollback_required=true` を保持する。

## CPUの測定境界

上表の171／175秒およびcontrolの176／180秒は、`r65-cycle-*.json` の `total_cpu_usec`、すなわち **R65 outer周期のcgroup CPU＋outer monitor CPU** である。周期内で動いたWrapper／Nativeの関数観測器とsparse checkpoint処理は、この値に含まれる。

**step31の保存prefix監査・元Native oracle監査、前後のboundary scripts、training／heldout、publicationは含まれない。** step31の監査CPUは別計時されておらず、`NO_DATA`である。約9秒という経過時間をCPU秒へ変換しない。したがって171／175秒を、CI全体または観測・検証の全工程を含むCPUとは表現しない。

R16 R2の観測込みupperは、external process observerとlauncherの記録検証までのCPUを含む。今回のR65 outer周期CPUとは計測境界が異なるため、同じ境界の値として直接比較しない。この文書の135秒までの差と「Sharedだけを0にする」表も、今回のR65 outer周期内に限った算術であり、除外工程を含む全CI CPUの計算ではない。

## candidateの観測費用

単位はCPU秒。Sharedはinclusiveであり、その内側の初回key、miss後key、encoderをさらに加算しない。Shared外keyも別列とする。表は親自身の計測で、同名ソースを使うNative childの費用ではない。

| モード・親 | 親自身 | Shared inclusive | 初回key | miss後key | miss encoder | bypass encoder | Shared外key |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 通常・旧 | 52.846014 | 12.127579 | 3.166060 | 0.696291 | 4.367810 | 0.045798 | 0.308159 |
| 通常・新 | 54.014162 | 12.095742 | 3.175728 | 0.697823 | 4.379752 | 0.044926 | 0.307792 |
| -O・旧 | 52.748424 | 12.126448 | 3.170452 | 0.694604 | 4.380696 | 0.046682 | 0.316234 |
| -O・新 | 54.733293 | 12.175166 | 3.201073 | 0.706131 | 4.412653 | 0.046696 | 0.337305 |

観測されたShared内のnamed境界では、miss encoder、初回key、miss後key、bypass encoderの順にCPUが大きい。これは次に測定を細分化する順序の根拠であり、同じ順に削減できるという主張ではない。miss encoderは約6.94万回、初回keyは約67〜68万回で、回数と1回費用の両方が異なる。

Shared呼出siteでは、bound_archive.pyが約6.80〜6.84秒、memory_image.pyが約4.75〜4.80秒、typed_handoff_adapter.pyが約0.523〜0.542秒/親である。この値はShared.encodeへ入った呼出siteの集計であり、そのモジュールの全関数CPUではない。site別miss／key費用と入力別可避性は未観測である。

親自身とShared inclusiveの差は約40.6〜42.6秒/親になる。この未帰属区間をparse、copy、hash、SQLiteなどへ割り当てない。Shared内部にも約3.80〜3.85秒/親の算術残差があり、元serializerの定期再計算、lookup/LRU、accounting、観測器費用などの内訳は分離されていない。copy CPUとparse CPUはNO_DATAのままである。

## byte枠とentry枠

| 対象 | Shared予約 | entry上限 | peak実bytes | peak MiB |
|---|---:|---:|---:|---:|
| candidate | 44 MiB | 448 | 6,303,759 | 6.011733 |
| control | 48 MiB | 480 | 6,547,553 | 6.244233 |

6,303,759 bytesは約6.3 MB、約6.012 MiBである。byte単位を混同しない。保存prefixでは上記entry上限への到達も確認できる。

固定Shared実装は、追加entryのcostがbyte上限以下なら、entry数または既存bytes＋costが上限を超えるとLRUをevictし、追加後のpeakを保存する。今回のpeakをPとすると、正のentry costと追加前bytesはいずれもP以下で、`2P < CAP` が成立する。このsourceと計数契約を前提に、観測したsequenceのevictionはentry側の条件によると導ける。byte予約だけを増やしても同じevictionは解消しない。将来入力や別実装についてbyte上限が不要だという主張ではない。

| 記述比較 | Shared呼出数 control/candidate | 追加miss | 追加eviction |
|---|---:|---:|---:|
| 旧・通常 | 671,626 / 671,626 | 824 | 856 |
| 旧・-O | 671,626 / 671,626 | 824 | 856 |
| 新・通常 | 683,757 / 683,757 | 825 | 857 |

追加missの個別CPUは未観測である。全missの平均CPUを824／825に掛けて因果費用としない。旧miss encoderのcandidate-control差は通常約+0.011秒、`-O`約-0.007秒で、同じ追加call数でも総CPUの差は一定ではない。新・`-O`のcontrolはShared呼出がcandidateより25,325回少ない途中prefixなので、そこから同じ仕事量のcache損失を出さない。

親finalのentries=0は元のcache.clear後の値である。元reportのbytes meterはこのclearで減算されない。entries=0／bytes非0を、新cacheの存在やleakと推論しない。

## 次の観測と有限候補

未帰属の大きい区間を分解するため、次の診断では固定R15のPureJsonParseMemo.parse、固定R10のRestoreMemo.__call__、必要なら固定R9 dispatchの外側inclusiveを個別に測る価値がある。これらのどれが高費用かはまだ不明である。global json.loads／pickle.loads／decoderを無条件に包むと元identity guardへ干渉するため、計測方法の透明性を先に確認する。元例外・戻り値・可変出力のfreshness・現在の読み取りを保持する。

既存仮説の更新は次のとおり。

| 仮説 | 今回得られた根拠 | 次に必要な条件 |
|---|---|---|
| F1 親子共同配分 | entry圧迫と824/825追加missを観測 | 親と子の共同費用を目的値に含む有限評価。8/16/32を手動指定しない |
| F2 厳密key構成 | 初回key約3.17秒、再検査約0.70秒/親 | 元bytes・型区別・例外・buffer予算の同値性。全global fast_keyへ流用しない |
| F3 文脈と重なり | 3 siteのinclusiveとcross-site hitを観測 | site別miss/key内訳とaggregate効果。key生成後の閾値変更をfirst-key削減と扱わない |
| F4 residency/eviction | miss encoder費用と高いentry eviction | 個別keyのreuse距離・費用をboundedに観測。頻度だけでpinしない |

F1の候補集合は、既存のchild 4/8 MiB × 8/16/32 entriesとNO_CHANGEを、親子全体の構成として再利用できる。parse8 MiB/16、restore8 MiB/16を維持すると、sharedは `(48 MiB−child bytes, 480−child entries)` で、64 MiB/512 entriesを保つ。ただし現在の局所child評価だけでは共同目的を評価できず、新しい共同観測が必要である。

有限集合、source/input pins、計測の包含範囲、保護文脈、5%条件、train／heldout境界、rollbackを観測前に固定する。元のcanonical `StructureState`／`ObservationContext`／`FiniteStructureCandidate`／`evaluate_finite_candidates`／`select_internal_candidate`へ測定値を接続する。選択を凍結後、同一runnerの未使用futureイベント／周期で再評価する。入力tupleのdisjoint性と、イベントが未使用であることを混同しない。局所改善だけでは採用せず、元Native検証一式・両モード完了比較・5%・135 CPU秒・180 CPU秒/240経過秒を維持する。

## 135 CPU秒目標との関係

| candidate | 135秒までの追加削減 | 観測Shared合計 | Sharedだけを0にする限定算術仮定の残り |
|---|---:|---:|---:|
| 通常 | 36.225084 | 24.223321 | 147.001763 |
| -O | 40.632088 | 24.301614 | 151.330474 |

この表だけは、同じ周期の別PIDである旧／新親の同じShared計測項目を合計している。Shared内側のkey/encoder、親全体、子、周期CPUを二重に加算していない。「Sharedだけ0」は実装可能性を主張するものではなく、他の全費用が変わらないという限定仮定である。その条件でも135秒には達しないため、現在のShared範囲だけを全費用の説明にせず、未帰属区間の観測を進める必要がある。

## 証拠と未確認

- [R7結果](https://github.com/itakura-hidetoshi/KuuOS/tree/1e40a98406db0f775e34c2e0cb3cd6df111600c2/research/minimal_core/evidence/integration/central-core-native-r66-r17-r7-main-bound-cost-observation-49004925079-1/r66-r17-result.json)
- [元Native候補監査](https://github.com/itakura-hidetoshi/KuuOS/tree/1e40a98406db0f775e34c2e0cb3cd6df111600c2/research/minimal_core/evidence/integration/central-core-native-r66-r17-r7-main-bound-cost-observation-49004925079-1/r66-r17-trial-audit.json)
- [親子費用prefix監査](https://github.com/itakura-hidetoshi/KuuOS/tree/1e40a98406db0f775e34c2e0cb3cd6df111600c2/research/minimal_core/evidence/integration/central-core-native-r66-r17-r7-main-bound-cost-observation-49004925079-1/r66-r17-r6-cost-audit.json)
- [固定Shared source](https://github.com/itakura-hidetoshi/KuuOS/blob/4a23e6c96bf8f21b2b25533032a7eb1d185839b0/research/minimal_core/integration/r66_r8_overlap_aware_self_organization.py)
- 本Markdownの全数値・source SHA・使用証拠SHA・8組の全費用・仮説条件は同名JSONに保存した。
- 次候補の実装、追加benchmark、追加CI、正式採用、別runner認証、現行mainへのNative適用認証は、この分析では行っていない。

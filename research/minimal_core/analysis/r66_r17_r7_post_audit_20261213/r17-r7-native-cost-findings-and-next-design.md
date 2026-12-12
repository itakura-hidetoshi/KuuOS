# R66 R17 R7 — Native 費用観測と次の研究設計

## 1. 今回成立した範囲

固定実行 root `78697db8eae1471c7291e5d3c8d204175c529a73`、同じ runner `GitHub Actions 1000449281`、boot `add7c362-5e88-411a-842e-26afd7a43eb9` の保存記録に限定する。候補は通常と `-O` の両方で元の制限内に周期を完了し、その保存証拠に対する元の Native oracle 監査も、後続のworkflow step 31で完了した。周期実行と保存証拠監査は別の段階である。control の `-O` は180 CPU秒上限で打ち切られたため、両モードを揃えた採用比較は成立していない。診断完了は認められるが、候補採用、135秒目標、独立runner認証、現行mainのNative資格は未成立である。

[保存結果](https://github.com/itakura-hidetoshi/KuuOS/blob/1e40a98406db0f775e34c2e0cb3cd6df111600c2/research/minimal_core/evidence/integration/central-core-native-r66-r17-r7-main-bound-cost-observation-49004925079-1/r66-r17-result.json) の `oracle_scope` は `candidate_against_original_fixed_root_oracle`。`full_original_native_oracle_completed=true` を control に広げない。


**CPUの測定境界。** 表の171.225084秒／175.632088秒は、R65 outerの周期CPU（周期cgroupのCPU＋外側monitorのCPU）である。周期内のNative処理、Wrapper／Native観測器、sparse checkpointsとその周期内処理を含む。一方、step 31 `finish()` のcost-prefix監査・元oracle監査、周期前後のboundary scripts、training／heldout、publicationは含まない。

step 31監査のCPUは別計時しておらず **NO_DATA**。約9秒というstep経過時間をCPU秒へ変換せず、周期CPUへ足した上限とも扱わない。これらを含めた全pipelineのCPUもNO_DATAである。また、R16 R2のexternal observer＋launcher検証費用upperとは測定境界が異なるため、同じ指標として前後差や高速化率を認証しない。

[測定段階を分けたR7 workflow](https://github.com/itakura-hidetoshi/KuuOS/blob/4a23e6c96bf8f21b2b25533032a7eb1d185839b0/.github/workflows/central-core-native-r66-r17-r7-main-bound-cost-observation.yml)／[後続finish監査の入口](https://github.com/itakura-hidetoshi/KuuOS/blob/4a23e6c96bf8f21b2b25533032a7eb1d185839b0/research/minimal_core/integration/r66_r17_r7_native_child_restoration.py)

| 試行 | outer周期CPU秒 | 周期経過秒 | 周期分類 |
|---|---:|---:|---|
| control-normal | 176.373822 | 176.562960 | FULL_CYCLE_RECORD |
| candidate-normal | 171.225084 | 170.953267 | FULL_CYCLE_RECORD |
| candidate-optimized | 175.632088 | 174.750592 | FULL_CYCLE_RECORD |
| control-optimized | 180.035184 | 176.584642 | CENSORED_CPU_BUDGET |

このouter周期の180 CPU秒までの余裕は通常 **8.774916秒**、`-O` **4.367912秒**。135秒まで必要な追加削減は、それぞれ **36.225084秒**、**40.632088秒**。通常だけの算術差は 5.148738秒（control比 2.919219%）だが、完了した両モードの原oracle比較や因果的高速化の認証にはしない。

実証拠1576ファイルは別の実バイト監査で SHA-256・Git blob・展開bytes が1576/1576、CRC PASS。その監査を今回繰り返したとは称さない。本解析では、使用したファイルを固定receiptのSHA-256と再照合し、8/8のparent/child・source・PID/thread・boot・cgroup・original context・保存周期の結合を検証した。費用観測のobstructionはゼロ。control `-O` freshの最終親report一件だけは欠落としてNO_DATAを保持する。

[保存費用監査](https://github.com/itakura-hidetoshi/KuuOS/blob/1e40a98406db0f775e34c2e0cb3cd6df111600c2/research/minimal_core/evidence/integration/central-core-native-r66-r17-r7-main-bound-cost-observation-49004925079-1/r66-r17-r6-cost-audit.json)／[trial outcomes](https://github.com/itakura-hidetoshi/KuuOS/blob/1e40a98406db0f775e34c2e0cb3cd6df111600c2/research/minimal_core/evidence/integration/central-core-native-r66-r17-r7-main-bound-cost-observation-49004925079-1/r66-r17-r4-trial-outcomes.json)

## 2. Native childで実際に観測した費用

以下は各childの最後の保存checkpointまでの値。関数欄は `thread_time_ns` のself費用であり、他の計測済み境界のnested費用だけを除く。未計測のcalleeは含む。「child CPU」は同checkpointのprocess CPU値で、関数欄と異なる計測範囲である。差分を未観測関数へ割り当てず、ArchiveやWrapperの費用も足さない。

| 試行・役割 | PID | replay_rows 秒 | qualified unpack 秒 | bare affected 秒 | qualified affected 秒 | 4境界self計 秒 | child CPU 秒 | terminal |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| control-normal-old | 25506 | 7.245176 | 2.112061 | 0.735440 | 0.131026 | 10.223703 | 30.147910 | なし・prefix |
| control-normal-fresh | 25552 | 7.393001 | 2.167452 | 0.739971 | 0.132578 | 10.433003 | 30.835969 | 観測 |
| candidate-normal-old | 26105 | 7.320203 | 2.151836 | 0.792029 | 0.129876 | 10.393943 | 27.405030 | なし・prefix |
| candidate-normal-fresh | 26130 | 7.372135 | 2.162045 | 0.784090 | 0.129794 | 10.448064 | 27.638502 | 観測 |
| candidate-optimized-old | 26688 | 7.139191 | 2.108760 | 0.757869 | 0.130936 | 10.136756 | 27.020465 | なし・prefix |
| candidate-optimized-fresh | 26705 | 7.415512 | 2.189342 | 0.807611 | 0.131435 | 10.543900 | 28.244696 | 観測 |
| control-optimized-old | 27257 | 7.358844 | 2.197038 | 0.736694 | 0.137118 | 10.429694 | 31.148089 | なし・prefix |
| control-optimized-fresh | 27272 | 7.114574 | 2.115603 | 0.711466 | 0.133491 | 10.075134 | 30.133465 | なし・prefix |

`replay_rows` は8範囲すべてで今回の4境界中最大で、約7.1〜7.4秒／child。`qualified_unpack` は約2.1〜2.2秒、bare/qualified `affected` 合計は約0.845〜0.939秒。これは観測対象間の順位であり、Native全関数の順位ではない。`scope_complete=true` も4対象と14aliasの成立を示すだけである。今回は4境界のnested計測値はいずれもゼロだったが、inclusive費用を一般に加算してよいという根拠にはしない。

旧childは元の故障注入・復旧検証により途中で切られるため、候補を含めterminal無しのprefixである。これを候補Native oracleの失敗と混同しない。新childのterminalはcandidate通常／`-O`とcontrol通常で観測され、control `-O`の新childは周期CPU打切りによるprefix。pre-send checkpointには未完了IPCが1件含まれうるため、送達証拠にしない。

全8範囲で `distill.restore` はboundされたcalls=0、すなわちUNUSED。`seal`単独の費用、入力一致回数、署名確認と状態コピーの内訳はNO_DATAである。

## 3. Archive再利用は実動作している

今回の自己組織化はNative childに4 MiB／32 entriesを選択した。各候補childの実residentは25 entries、peak 4,140,363 bytes。hitと完全再計算のrecheckを実際に記録している。

| 候補child | calls | hits | misses | rechecks | original CPU秒 | guard CPU秒 | total CPU秒 |
|---|---:|---:|---:|---:|---:|---:|---:|
| candidate-normal-old | 5927 | 5902 | 25 | 369 | 0.380395 | 1.388479 | 1.870558 |
| candidate-normal-fresh | 5999 | 5974 | 25 | 374 | 0.381172 | 1.390574 | 1.873709 |
| candidate-optimized-old | 5802 | 5777 | 25 | 362 | 0.389599 | 1.366049 | 1.854975 |
| candidate-optimized-fresh | 5999 | 5974 | 25 | 374 | 0.413938 | 1.442892 | 1.961743 |

originalにはrecheckが含まれ、originalはtotalに含まれる。これらを重ねて加算しない。候補Archiveのguardはtotalの約73.55〜74.23%を占めるが、source・関数・JSON設定の確認や完全再計算を省略する理由にはならない。guard内訳の追加観測は別の候補研究となる。

通常freshのcontrolとcandidateは両方5999 callsとserve terminalを持ち、Archive totalは5.121254秒と1.873709秒。この局所差は観測できる。一方、旧childやcontrol `-O` freshのcallsは異なるため、最後のprefix値の単純差を同じ全workloadの節約量にしない。

## 4. 次はreplay内部の狭い観測から始める

次の研究対象は、`lifecycle_common.replay_rows` 内の `seal`、`step`、`authenticate` の内訳である。固定ソースでは `core.seal` は `typed_handoff_adapter.seal` のaliasで、元のsealは型検査の後に指定されたJSON設定で不変bytesを作る。replayには署名・acceptance HMAC・sequence/parent/time・expected_tip検査、SQLite cursorの消費、mutable state/seenの構成が含まれる。したがってreplay_rows全体のmemo化は候補にしない。

[元sealと型検査](https://github.com/itakura-hidetoshi/KuuOS/blob/78697db8eae1471c7291e5d3c8d204175c529a73/research/minimal_core/r3/typed_handoff_adapter.py)／[replay・認証・遷移・SQLite](https://github.com/itakura-hidetoshi/KuuOS/blob/78697db8eae1471c7291e5d3c8d204175c529a73/research/minimal_core/r22/lifecycle_common.py)

観測器は元の各関数を毎回実行し、同一owner threadのbounded stackでinclusive/selfを区別する。sealをstep内、authenticate内、replay直下、replay外に分類する場合も引数や鍵を保存しない。module/file/blob、元のcode/globals/defaults、codec/JSON設定を結び付ける。coreとtypedのseal aliasを保ち、別のcopied aliasの未観測範囲を残す。global `json.dumps/loads` やbare `memory_image.unpack/render` は変更せず、現在のChildRestoreMemo guardと競合させない。

独自の高頻度I/Oは追加しない。既存の3秒間隔checkpointへ集計を載せ、周期内の計時・記録・確認の費用を元の180 CPU秒／240経過秒へ含める。後続の保存証拠監査CPUは別の測定項目として残し、周期CPUへ含まれたと称さない。追加観測自体の費用は未測定で、特に `-O` の余裕4.367912秒を超える可能性を結果として保持する。

## 5. sealの再利用は、入力契約と採算が成立した場合だけ候補にする

元sealの出力は不変bytesだが、入力のdict/listはmutableである。Archive.restoreのbytes-key方式をそのまま移植できない。object id、通常のPython `==`、同じdigest、同じ形だけでhitとしない。

候補の初期契約は、正確なbuiltin JSON treeを上限付きの完全な型付き不変snapshotへ写し、その全bytesと型構造を照合すること。list順序、完全なstr key、bool/int等の型差を保持する。最初の限定候補ではfloat、特殊文字、巨大整数、深すぎる構造等を原処理へ戻してよい。対応範囲を暗黙に広げず、例外を元関数へ戻す。callerのmutable containerを保持しない。原 `_json_type` の毎回検査を維持する保守的候補から始め、その費用も測る。

missは元sealを実行し、成功したbytesだけを保存する。最初のhitと少なくとも16 hitごとに元sealを完全実行して全bytesを照合する。入力変化、PID/thread変化、source/settings変化、不一致、容量超過、未対応入力では再利用しない。例外の種類・優先順、元のstate/receipt alias、stepの毎回freshな `json.loads` 結果を保つ。

`authenticate` は現在rawのparse、canonical image照合、policy/role/time、HMAC計算・比較を毎回実行する。再利用できる可能性があるのは厳密に同じ現在入力の表現bytesだけで、認証済みという判定、鍵、署名結果、Gate、資格、現在のcheckpointをcacheしない。snapshot・型検査・全bytes比較が直列化と同程度に高価ならNO_CHANGEで終える。

現在の未観測項目は、sealのCPU／呼出数／入力容量／厳密重複数、snapshot/guard/recheck費用、local hit率、Shared displacement、周期全体の改善量である。高いreplay集計費用だけから、sealが主因だとは判断しない。

## 6. 既存の自己組織化へ接続する

既存の `StructureState`、`ObservationContext`、`FiniteStructureCandidate` と `observe_structure → diagnose_structure → evaluate_finite_candidates → select_internal_candidate` を再利用する。R17の選択器と同様に、normal／`-O`・観測順／逆順の実費用を座標にし、source・exact bytes・現在観測・PID/thread・共通予算・資源上限をprotectedにする。これは既存評価器の接続であり、新しい数学結果ではない。

[既存cycle](https://github.com/itakura-hidetoshi/KuuOS/blob/78697db8eae1471c7291e5d3c8d204175c529a73/runtime/kuuos_self_organization_cycle_v0_78.py)／[既存types](https://github.com/itakura-hidetoshi/KuuOS/blob/78697db8eae1471c7291e5d3c8d204175c529a73/runtime/kuuos_self_organization_types_v0_78.py)

入力・費用調査後、NO_CHANGEを含む有限の支持入力／cache配分候補を宣言し、training前に固定する。都合のよい結果まで再試行しない。未使用の実入力／イベントで再評価し、入力分離とイベントだけの分離を区別する。元の正確な出力、例外、source契約と、全必須文脈の厳密5%以上の局所marginを要求する。局所gate通過後も、独立runnerへ進む前に、同一runnerで元の制限を維持したcontrol/candidate両モードの全周期を完了させ、その保存証拠を元の全Native／故障oracleで監査する。後続監査のCPUはouter周期CPUとは別である。

採用条件は両モードの完了比較で5%以上の改善と135 outer周期CPU秒目標。heldoutや全周期が不成立ならNO_CHANGE／rollbackと障害を保存する。候補の成功だけでcontrolの打切りを補完しない。

共通予算は64 MiB／512 entriesを維持する。R7の配分はrestore 8 MiB/16、parse予約8 MiB/16、child Archive 4 MiB/32、Shared 44 MiB/448。追加sealを設けるなら `Shared = 48 MiB − Archive − seal`、`Shared entries = 480 − Archive entries − seal entries` として同時使用を含めて評価する。snapshot・値・key・entry管理費を含め、予算外cacheを足さない。parseがNO_CHANGEになっても既存予約を勝手に再配分しない。

qualified unpackの次の内訳観測は既存lazy/dependency residencyへ接続し、全object/root hash確認とCyclePointに結ばれたplanを保つ。affectedは完全なgraph/revocation snapshotとfresh set出力が成立する場合の二次候補。いずれも実入力再利用性と採算は未認証である。

## 7. 保存物と未実施事項

今回作成した解析は `r17-r7-native-cost-analysis.json`、研究設計の全詳細は同名の `r17-r7-native-cost-findings-and-next-design.json`。固定source4件は読み取り専用GitHub MCPで再取得し、content bytesからGit blobを再計算した。既存hypotheses、R7候補、R7証拠は変更していない。

**追加最適化候補は未実装・未認証。新規benchmark、Native実行、CI起動、GitHub書込みはこの解析では行っていない。**

# DO η v3 R4　検証と次段階

2026年12月18日 JST　[PR #3809](https://github.com/itakura-hidetoshi/KuuOS/pull/3809) で [DependentOriginationEtaV3.lean](https://github.com/itakura-hidetoshi/KuuOS/blob/e11ae44fff62043f74dd0d74571ebb9c74e590c8/formal/KUOS/Architecture/DependentOriginationEtaV3.lean) を正式統合。差分は Lean 一件。検証基準から正式 PR 親までの変更は、別系列 Qi v7.24 の Lean 一件の追加である。

| 対象 | 値 |
|---|---|
| 検証基準 | b150a2d2e9ec61662032dc485940e4d4253bd5f5 |
| R4 検証コミット | 42b2fb164b5a1703e31b7fbeeacb2e7b2c79a9de |
| 正式 PR 親 | 6326e3ff627187a8b9658af103bf8d9122270d2f |
| 正式 PR head | 7e4199ba26282670a2c9fee06926bf4e677c00d6 |
| 検査時の合成コミット | 5ed4f73c1607f46afb194e74ad19a1509b82724b |
| 統合コミット | e11ae44fff62043f74dd0d74571ebb9c74e590c8 |
| 共通ツリー | 8f6f941cc1f43679600872367dd51ecde6de6794 |
| Lean blob | 6200c3ee7e954e0ae90af0193122c1a9e600bfbe |
| 独立認証受領書 digest | 748ebfa32ff62162798165bda689dbbd8a3bbb21776c7770c7ff73ac43ed0146 |

## 認証範囲

[Sandbox・独立認証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50245260561) は runner 1000451855 と 1000451858。86宣言の直接公理監査、63定理の実 Lean MCP 検証が成功。宣言の公理の和集合は Classical.choice、Quot.sound、propext。推移的依存9,168件の一覧が両方で一致し、禁止名称の一致は0件。指定11項目のバイトが一致し、受領書 digest を再計算した。R1〜R3 の失敗ログ・R4 への修復差分、両 runner の公理集合と依存一覧を [研究記録](https://github.com/itakura-hidetoshi/KuuOS/tree/a91685d803cbc9e8fc1c2340235bae6ccd7066d5/research/do-eta-v3-r4-20261218) に保存した。

[PR 検査](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50245905461) は5件成功。Strict Lean は今回のモジュールを指定。正本のファイルを読み戻して候補と比較した。[正本カタログ](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50247059916) は字句レベルで86宣言と公理照会86件の名前が一致。検証基準にあった2,938件のファイルは全て同じ blob のまま。旧失敗3件、Sandbox、独立認証、Strict Lean、正本カタログの7つの ZIP を実バイトで SHA-256、サイズ、CRC について再検査した。

## 数学的な到達点

[証明の解説](https://github.com/itakura-hidetoshi/KuuOS/blob/a91685d803cbc9e8fc1c2340235bae6ccd7066d5/research/do-eta-v3-r4-20261218/proof-ja.md)

- factorizationIffFlat と factorizationIffPathIndependent は、随伴同値の一組を固定すれば、局所化可能性、生成 2 閉路の自明性、平行な導出の評価の一致が同値であることを示す。flatChoiceIndependent で判定の選択独立性が従う。octahedralWitness は八面体の反例に非自明な生成閉路が存在することを示す。
- stackOfPointwise と stackLiftIndependent は全被覆篩についてスタック性を移す。exactPresentationCriterion で、実際の DO₂ 表現の存在を、W 上の同値性、生成ホロノミーの自明性、代表経路から作る持ち上げのスタック性で判定できる。
- physicalKernelCriterion、physicalFlagComparison、physicalExactPresentation は F112 の元の C60 入射のジグザグ、二段経路と対角経路に接続した。個別の旗の検査で全生成関係が尽くされるとはしていない。

## 紙上の追加定理と次の課題

[共変な単位の構成と普遍性](https://github.com/itakura-hidetoshi/KuuOS/blob/a91685d803cbc9e8fc1c2340235bae6ccd7066d5/research/do-eta-v3-r4-20261218/eta-ja.md)

v3 の Lean は局所化に沿う制限の本質像を判定する。文脈から DO₂ へ直接向かう共変な単位は別稿の紙上証明である。次は局所化が亜群になる場合に、逆射による共変な米田構成と、空でない生成被覆から最大篩だけの位相になることを Lean で実装する。C60 の全入射を可逆化し、元の面アトラスを局所化後に送った場合を具体例とする。その後に重み付き延長の双圏普遍性を検査する。v1 の局所化前の面位相の反例と v4.01 の八面体の障害は維持する。

## 統合後

統合コミットの push 5件と workflow_run 1件が成功。[キャッシュ公開](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50247059850) の ZIP 17205176083 は GitHub 連携による直接の取得が失敗したため [読み戻し専用 CI](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50248046982) で SHA-256、サイズ、CRC、manifest、内部アーカイブのハッシュ、17,023エントリを照合した。strict.log の SHA-256 は別途取得した診断 ZIP のログと一致する。

正本キャッシュの対象は KuuOSFormal であり、DependentOriginationEtaV3.olean は収録されていない。今回の Lean 証明には Sandbox と独立認証、PR の Strict Lean からの直接の証拠を使う。両 runner の candidate.olean は 3,199,552 バイト、SHA-256 はいずれも 2e3afbfea04116f781bffb0aa9cdaf28fe281de5d7156c05c19f215bf1bb824d。次回 EtaV3 を import するときは固定した正本で KUOS.Architecture.DependentOriginationEtaV3 を明示的にビルドすればよい。

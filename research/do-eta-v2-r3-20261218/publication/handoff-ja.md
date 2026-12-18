# DO η v2 R3　継承用メモ

2026年12月18日 JST。正本 [PR #3807](https://github.com/itakura-hidetoshi/KuuOS/pull/3807) で [DependentOriginationEtaV2.lean](https://github.com/itakura-hidetoshi/KuuOS/blob/b150a2d2e9ec61662032dc485940e4d4253bd5f5/formal/KUOS/Architecture/DependentOriginationEtaV2.lean) を追加。今回の正本差分は v2 の一件だけ。

| 対象 | 固定した値 |
| --- | --- |
| 検証基準 | `1c4878ffce6d263c6225729b0e277cad58188c80` |
| 検証コミット | `fc8e18f68848f7e3149f5bb99abcc0bb92dd2742` |
| 正式 PR head | `33423ead4cd6fb7ea15507c6b36efe099a603526` |
| 検査時の合成コミット | `cfe99d19fa7a518af61579c857b9f8c3bf82cbdc` |
| 統合コミット | `b150a2d2e9ec61662032dc485940e4d4253bd5f5` |
| 検査時と統合後で同一のツリー | `4c79b1713a4de0a8e12c8a48f51da6c893d81469` |
| Lean blob | `7057280b2f30e66bdbb1c1c34ff12b95535dc403` |
| 独立認証受領書 digest | `781ce431aa4d03032a6583450085db20cdcd3c5e4f29d4bd9a0835e93e06c06f` |

[Sandbox と独立認証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50235915615) は runner 1000451801 と 1000451805。44宣言の直接公理監査、21定理の実 Lean MCP 検証、推移的依存9362件の照合、禁止語一致0件。公理の和集合は Classical.choice、Quot.sound、propext。指定10項目が一致した。R1は想定した正本差分に Qi v7.23 の追加を含めておらず証明の評価前に停止。R2は強自然変換の Hom 圏の型推論で停止。R3では既存の scoped instance を使い、仮定を維持した。[証拠と修復履歴](https://github.com/itakura-hidetoshi/KuuOS/tree/cfedaccca4379db59f7d74ab31ce536cd97e1e8c/research/do-eta-v2-r3-20261218) に記録した。

[PR 検査](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50236526843) の Strict Lean は該当モジュールを明示して実行した。正本カタログは字句レベルの収録確認である。正本のキャッシュについては公開ジョブ・メタデータと個別モジュールの検証を区別する。

## 数学上の到達点

- `modificationDescent` は対象全単射と各 Hom 圏での本質的全射の下で、指定修正の一意復元を与える。
- `strongDescent` と `higherRepresentation` は各 Hom 圏の同値を用い、固定した二系の間について強自然変換と全修正の圏同値を与える。
- `physicalHigherRepresentation` と `physicalStackCriterion` は C60 v7.17 の比較へ適用し、DO₂ 値の系で指定された生の修正の族を復元する必要十分条件を与える。
- `stackRestrictionEquivalence` と `actualRestrictionEquivalence` はスタックの制限とラベル付き実持ち上げを接続する。

## 次に形式化する論証

[生成ホロノミーの紙上証明](https://github.com/itakura-hidetoshi/KuuOS/blob/cfedaccca4379db59f7d74ab31ce536cd97e1e8c/research/do-eta-v2-r3-20261218/holonomy-ja.md) を参照。v2.68 の `hasHigherLocalizationFactorization_of_generatedHolonomyTrivial` は十分性に使える。逆向きの Lean 形式化から着手する。

1. v2.56 の任意の随伴同値と、局所化の逆射から得る随伴同値について、同じ逆辺の比較で v2.58 の二つの消去則を証明する。
2. 始点における比較の成分を前合成して各経路を正規化し、v2.68 の四生成子、経路の両側付加、反転、縦合成で可換性を証明する。
3. 閉路ではその前合成の忠実性を使い、任意の持ち上げから `GeneratedHolonomyTrivial` を得る。既証明の十分性と合成して選択独立性を示す。
4. 代表経路による持ち上げへスタック条件を移す。v5.08 の一般の強自然変換の延長も検討できる。両側のスタック性を要する v5.11 を先に使うと循環する。
5. v5.18 の `ExactLiftabilityCriterion` と同値にする。v4.01 の有限反例と v1 の `physicalNoGo` を残す。

このメモの後半は未形式化の論証である。W、J、H が任意の無制限な普遍性を主張しない。局所化への射、スタックの制限、文脈から DO への単位を区別する。

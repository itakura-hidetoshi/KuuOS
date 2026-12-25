# DO η v128 — C60 の五行で観測履歴を比較する

板倉英俊（Hidetoshi Itakura）　2026年12月25日 JST

## 観測の選択

既存の C60PhaseObservationV1 と DO η v127 を直接 import する。五角形 v ごとに局所基準 g を選び、別の基準 h へは p ↦ p + g(v) − h(v) で移す。全体に原点を固定しない。phaseMark は移動後の頂点だけを 1 にする切断。markFrame が基準変更前後の切断の一致を与え、probeShift は既存の切断スタックでの同型が移動量の一致と同値であることを示す。

| 履歴の組 | 終点標識 | 追加観測 |
|---|---|---|
| 相生→相剋 と 相剋→相生 | ともに +3 | 一手目の +1 と +2 が区別する。手数はともに2 |
| 相剋 と 相生→相生 | ともに +2 | 手数が1と2 |

mixedProbe と controlProbe は元の型付き経路の差異も保持する。可換な移動量を使っても履歴の交換は強制されない。任意の観測先での区別には符号化と観測の仮定が要る。phaseOrderTest と historyKernelAt がその判定を与える。次に別のシステムを加える際は、既存観測で一致する具体的な履歴対を選び、局所基準変更と制限に整合する追加観測で分離できるかを調べる。

## 再利用と適用範囲

- actionIff と actionCriterion、actionCoherent はスタック化単位の分裂を備えた対象と基礎の射・2射で誘導した双圏を扱う。actionProduct と cellUnique で積の比較と単位に整合する比較の一意性を扱う。全擬代数公理と全擬射の整合性を独立に課した Eilenberg–Moore 双圏との比較は未完。
- reflectBicolimit は一般添字双圏で周囲の双圏の重み付き普遍錐を仮定し、スタックでの Hom 圏同値を得る。その普遍錐の無条件存在は含まない。
- greatestIff は安全な広部分圏のいずれかに含まれる射の全体が合成閉であることと最大元の存在を同値にする。maximalLocal は除外射を加えたときの局所逆の障害で極大性を判定する。
- uniqueSearchExact と sameSearch は Five の等号判定を仮定し、同じ深さの重複候補を除いた探索を既存の6射判定と接続する。uniqueDepth が異なる深さでの再訪を排除する。workBound は深さ n までの生成候補数を Σ（j = 1,…,n）nodes(s)^j で抑える。リスト上の等号比較時間は含まない。探索状態の重複だけを除き、証拠を商にしない。
- fiveOverlaps は3規則の左辺の非変数位置での真部分重なりを5形に分類する。結合どうしは合流し、混合4形には型付き非合流例がある。全代入での非合流は主張しない。confluentIff と separatedIff が終端の一意性と到達可能な終端集合の交わりで判定する。異なる境界を同一視せず、有向9射は追加しない。


## 認証記録

[PR #4076](https://github.com/itakura-hidetoshi/KuuOS/pull/4076) ｜ [Lean](https://github.com/itakura-hidetoshi/KuuOS/blob/c297f495285e6d469cefe1775bf07a1edc129d68/formal/KUOS/Architecture/DependentOriginationEtaV128.lean) ｜ [独立認証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51761428349) ｜ [Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51762929650) ｜ [受領書](publication.json)

101宣言、55定理。推移的依存の検査は15067件。失敗記録と修復内容は受領書に併記した。

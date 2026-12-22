## DO η v55 補足　米田制限の明示的な逆関手と三角恒等式

v55 R5 の仮定を維持する。P と Q は Cat 値擬前層の双圏から同じ標的双圏 E への擬関手。既定のサイズで P の PresheafCocont だけを仮定する。Q の余連続性、亜群性、位相の指定を必要としない。

### 復元の作用

R を v6 の probeRestriction、Sγ を v55 の restore、εγ : R(Sγ) ≅ γ を restoreIso とする。修正 m : γ → δ の像 S(m) は

    R(S(m)) ≫ εδ.hom = εγ.hom ≫ m

を満たす一意な修正。v55 uniqueModification に εγ.hom ≫ m ≫ εδ.inv を渡して選ぶ。境界を変える同型だけを反転する。任意の m に対して restoreMap_id と restoreMap_comp が恒等射と垂直合成の保存を示す。invertibleIff は米田制限が修正の可逆性を保存・反映することを示す。

### 同値の選択と整合性

単位の成分は ε(Rα) の逆を R の充満忠実性により持ち上げる。余単位は ε 自身を用いる。restrictionTriangle と restoreTriangle が両側の三角恒等式を証明する。explicitEquivalence の順方向は R、逆方向は restoreFunctor と定義上等しい。inverseComparison によって従来の homEquivalence の逆関手との自然同型も与える。これらは各 Hom 圏内の主張であり、双圏全域の水平合成の整合性や DO η の最終普遍性はここでは主張しない。

### 来歴

v55 R5 の正本 6406f99f37f36813ef604a6a2d363983497130f6 を基点に検証した。正式候補の基点 8c5eb1cd68a79ade4443f5cdcafefd958804ef09 との差は TwoTruthsReobservationV9.lean の追加のみ。v55 本体と C60 は変更しない。補足 R1 の局所記法の展開エラーは型を直接記述して修復し、失敗 ZIP と差分を保存した。

Sandbox と別 runner の独立認証で指定証拠11件が一致した。全23宣言の公理は Classical.choice、Quot.sound、propext と完全一致。Lean MCP で15定理を検査した。推移的依存2,058件に strict空禁止名称なし。直接実行と Lake 版の olean は別の digest を記録し、公開キャッシュは Lake 版と照合する。

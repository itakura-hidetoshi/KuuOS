## DO η v57　スタック上の余連続擬関手と許容生成子の双圏同値

K は亜群、J は空被覆を含み得る任意の Grothendieck 位相、標的 E と重みのサイズは v51・v56 に従う。始域は NativeCocont を満たすスタック上の擬関手、終域は admissible F J と HasWeights F をそれぞれ満たす生成子の充満部分双圏。

### 順方向と復元

stackRestriction は v51 cocontPullback と v56 admRestriction の実際の合成。スタック化 a と米田 y に対して、R は R ∘ a ∘ y に移る。stackLocal は両 Hom 関手の圏同値を合成する。stackExtension は v56 admExtension に v51 canonicalObject を施し、stackRecovery は canonicalLift を米田制限で移して admLift と合成する。これで本質的全射性を具体的な原像つきで示した。stackEmptyCover は空篩が x を被覆するとき、任意の標的 z に対して E(R(a(yx)), z) が Discrete Unit と圏同値になる制約を保持する。

### 逆擬関手の区別

pastedReverse は admReverse と cocontReverse の逆順合成。pastedCriterion で局所同値・本質的全射性を示し、既存の単位・余単位から pastedUnitAt と pastedCounitAt を得る。

restrictionUniversal は順方向の合成に v23〜27 の Whitehead 構成を適用する。restrictionReverse との実際の往復上で単位・余単位同値と両 swallowtail 条件が成り立つ。inverseComparisonAt で二つの逆を対象ごとに比較した。この比較の擬自然性や、逆順合成そのものへの整合性の移送は今回の主張に含めない。

生成子と元の文脈系の同定、DO η 自身の普遍性、亜群条件の除去は未証明。新しい同一視や商は導入せず、既存の strict空および C60 の基盤を変更しない。

### 認証と基点

[Sandbox と独立認証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51068092315) は R1 で成功。全26宣言で公理集合 Classical.choice、Quot.sound、propext が完全一致。Lean MCP 12定理。推移的依存5,579件、禁止名称0件。指定証拠11件一致。

検証基点 a9cdc2f074f0efed2e6bdfc958591bee1ce69d5e から正式基点 6f7a98b1b08a92d47f3b6356d75159e7448510d3 までの変更は TwoTruthsReobservationV11.lean の追加のみ。

検証対象 3f2886e2e8fd9b71ce5d803feb25c08d38210c39

Lean blob 28343fa9f1878f07a48e0e03edfaa4fc49260a98

独立受領書 1f2d663b7e40c52aec32a52c8a5402018b9a3ec8c3a6e35d61dcf2f7dcbac686

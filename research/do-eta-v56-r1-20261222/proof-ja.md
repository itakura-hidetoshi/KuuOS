## DO η v56 R1　許容生成子への米田制限

亜群サイト K、任意の Grothendieck 位相 J、既定のサイズの標的双圏 E を仮定する。始域は v51 の右辺そのもの。終域は admissible F J と HasWeights F を別々に持つ充満部分双圏。

* admRestriction は (diagram Kᵒᵖ).comp P を対象とし、強自然変換と修正に v6 probeRestriction を作用させる。v51 cocontPullback の構成形式を再利用し、比較同型と双圏公理をこの制限について検査した。v51 と本制限の合成はこの段階では行わない。
* restrictionAdmissible は v52 の unitsIffNerves、restrictionWeights は v54 の restrictedHasWeights による。emptyCoverConstraint は空篩が x を覆うとき、全 y で E(P(yx), y) が Discrete Unit と圏同値になる条件を残す。
* admLocal は v22 forgetHom と v55補足 explicitEquivalence の順方向の一致を使う。非可逆な修正を含む Hom 圏を扱う。
* admExtension は v53 の admissibleIff と extensionPreserves による。yonedaRecovery を逆に向けて持ち上げた admLift から admEssential を得る。逆側の対象別復元は v54 reextension による admReextension。
* admCriterion から v23〜27 の構成を使い、admUniversal で両方向の局所同値と本質的全射性、実際の合成上の単位・余単位同値、両 swallowtail 条件を得る。Whitehead で選んだ逆擬関手と対象別拡張の定義的同一性は主張しない。

スタック化単位 u と DO η を区別する。元の文脈系との対応と DO η の最終普遍性は未証明。既存の C60 と strict空の基盤は変更しない。

[Sandbox・別runner独立認証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51062043562) で全19宣言の公理集合は Classical.choice、Quot.sound、propext と完全一致。Lean MCP 8定理、依存閉包5,262件、禁止名称0件。指定証拠11件が一致。親 V55Recovery は両 runner で明示ビルドした。

基点 bd420a5a22cf6c11ea5b9d9382c314ac7f51e3ae

検証対象 c3bf1bb7f4fcbffaa36e62c0ba823f79c22b11b1

Lean blob 9884e3b179c0c1d1759c15807c4ef99ce09b698b

独立受領書 5789055029e2099a4abc7d7f2d3616874d7522170a41806dcd45db8c809f7726

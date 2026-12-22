## DO η v59　サイトの反転と元のηによる制限の比較

既定のサイズで L = C[W⁻¹] は亜群、J は L 上の Grothendieck 位相。A の生成位相は Lᵒᵖ 上にある。既存の文脈系に合わせ標的は Cat。

### サイトの比較

matchesAtlas は x と op x で空篩が被覆となる条件の一致を表す。matchesIff はこれをチャートのない対象からの射で判定する。reverseStack と forwardStack はこの一致のもとで反転によるスタック条件の保存・反映を与える。これらの補題はチャートの空性を許す。全チャート族が非空のとき、matchesNonempty は J に空被覆がないこととの同値を与える。

### 二つの制限

siteEta は局所化表示、米田、スタック化を合成した射。siteRestriction は余連続 T に対し、T と siteEta の合成が v58 の stackToRaw の値に等しいことを比較同型を含む擬関手の等式で示す。

従来の v4 の η では全チャート族非空を仮定する。etaDomain は PreservesAllInternal V と rawAdmissible (V ∘ η) の連言。rawMove は境界条件と重みを持つ持ち上げを同値に沿って移す。v22 の etaLocal と essentialImage を再利用し、originalRestriction の局所同値と本質的全射性を証明した。matchesAtlas と各持ち上げの重みの存在のもとでは etaDomainIff により追加条件が自動的に成り立つ。

### 比較の範囲

任意の J に対し comparisonFunctor は stackToRaw と originalReverse の合成。comparisonCriterion はその局所同値・本質的全射性を示す。etaSquare は比較擬関手の後で元の η に制限する合成と stackToRaw の擬関手双圏内の同値。余単位同値の前合成と v5 の合成結合則を使う。両側の対象を同一視しない。

この比較は許容文脈系を経由する。二つのスタック双圏自体の同値、空のチャート族を許す従来の η の構成、任意の標的双圏に対する普遍性は主張しない。既存の独立空と C60 に変更なし。

### 認証

[Sandbox と独立認証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51080257797) は R1 で成功。全28宣言で公理集合 Classical.choice、Quot.sound、propext が完全一致。Lean MCP 13定理。推移的依存6,883件、禁止名称0件。指定証拠11件一致。

基点 ccb3625cc15c3043e308d88d2dcc93a7219acaee

検証対象 5662eab30024cea1eaee32e8467ec561671df796

Lean blob e5196aee307b714c124417e972b84797aa9cf694

独立受領書 1f7b3b619242f70ece4c0dfe41e887e092935d7d94f4a2b75c7ff1a208221d0c

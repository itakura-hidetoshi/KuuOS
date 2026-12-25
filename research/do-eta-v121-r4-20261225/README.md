# DO η v121 R4 — 被覆細分と比較履歴の交換条件

2026年12月25日 JST ｜ [正式PR](https://github.com/itakura-hidetoshi/KuuOS/pull/4059) ｜ [Lean正本](https://github.com/itakura-hidetoshi/KuuOS/blob/999ca92e4dd51d0669b218569998fedec15eb2a4/formal/KUOS/Architecture/DependentOriginationEtaV121.lean) ｜ [認証記録](publication.json)

## 何が仮定から外れたか

同じ宇宙の小圏 C に Grothendieck 位相 J を入れる。F を Cat 値前スタックとする。被覆篩 S とこれを含む篩 R に対し、降下データの制限 Desc(F,R) → Desc(F,S) は充満忠実である（`refinementFull`）。基底射の可逆性、対象の有効降下、被覆の非空性は仮定しない。

R 上の二つのデータ D, E を固定する。S 上の比較射を R の各脚 i に戻すため、i に沿う引戻し被覆で比較射を降下同型により移送する。`independent` が表示への非依存性を、`samplePull` が引戻しとの整合性を与える。前スタックの Hom 層条件で各脚に貼り合わせ、共通の制限で可換性を示す。`restores` と `recovers` が制限と復元の両向きの逆性を与える。空篩が被覆なら Hom の一意性もこの層条件に含まれる。

`effective` は v120 の `effectiveOnRefinement` から細分制限の充満忠実性という入力を除いた。残る条件は、各チャートについて、ある被覆細分上でそのデータが**元の基点の対象**の制限と同型になること。細分の各脚で対象が存在するだけではこの条件を満たさない。

## チャートの圏と引戻し

v120 の Chart は被覆篩とその全脚に沿った降下データを持つ。射を二つの篩の交わりで定め、三重交叉で合成してから両端の交わりへ一意に復元する。四重交叉に制限して結合律を検査し、忠実性で戻す。これが `chartCategory` である。基点変更を全ての流入射への作用として記述し、`changeId` と `changeChain` を使って `chartDiagram` の単位と合成を示した。`chartSystem` はこれから得た大域的な擬関手であり、入力 F には前スタック性が必要である。

一方、一般の F に対する層化 Hom の比較では、固定した基点変更 f について `changeIdentity` と `changeComposition` により切片上の `baseFunctor` を得た。合成は二つの局所代表の共通細分で検査した。連続した二つの基点変更の比較と F の合成同型との整合性は別の課題である。

## 適応方策の比較履歴

`horizontal` は左の縮約列を右の履歴で拡張した後、右の縮約列を左の結果で拡張する。`oppositeOrder` は逆順に進める。`ordersEqual` は二順序が等しい必要十分条件を、少なくとも一方の縮約が零ステップであることと特定する。両方が非空なら最初の縮約の文脈を読み出すと区別できる。

`exchangeWhen` は中央のどちらかが零ステップの場合の交換律である。`exchangeFails` は両端に恒等縮約を置き、中央二列が非空のときの不等式である。`exchangeWitness` は両経路と総費用の保存を記録する。両経路を同一視する商を加えていない。全ての交換を整合させる4射は未構成。

## v118 に渡すための残る証明

1. 切片の層化 Hom から一般の F の大域前スタック P(F) と単位を作る。二段の基点変更について局所代表上の合成同型の自然性を層の分離性で延長する。
2. chartSystem(P(F)) の Hom 層条件を示す。外側の被覆の各脚で内側のチャートを選び、合成被覆上の異なる分解どうしを外側の降下同型で比較する。比較の三重整合性と実現を示して初めて effective を適用できる。
3. v118 の Arrows.out にそのスタックを入れ、単位を edge とし、任意の標的スタックへの前合成が圏同値であることを test に供給する。これが stackDUniversal と stackToRawCriterion の共通入力となる。一般サイトでのこの入力は未構成である。

strict空と既存 C60 の定義に変更を加えず v120 のみを直接 import した。真正 Five の充填や非可逆性の一般保存を新たに結論していない。

## 検証と統合

- [Sandbox・独立認証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51703135244) は基準 f0c62488b7d0eccffb25494ab7a49d2b75632d6a、候補 df9f4a4da68e1bc859e19a752acec86fc31b2888。runner 1000462773 と 1000462776 で成功。64宣言、独立MCP検査29定理、依存閉包 9033 件。公理の和集合は propext、Classical.choice、Quot.sound。
- R1 の未使用束縛と型・書換えの不一致、R2 の自己比較の添字、R3 の恒等関手の忠実性と脚の等式を順に修復。各失敗の実行IDと証拠識別子は publication.json に保存した。
- 基準以降に QiC60ManyOmegaV7_103.lean が追加された。親 28237d9d140cf7b42d2f0b18e38cd765cf608fb5 に認証済みの単一 Lean ファイルを追加し、[Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51704206725) 全5件が成功。統合 999ca92e4dd51d0669b218569998fedec15eb2a4 でソースと Git blob を再照合した。
- ソース SHA-256 は 802109ef64a2fdf892642ec245daf13b98ad64b733409f1cbb9dabbb17e3fc3c。受領書 digest は 11e4db92ad73a498cab6a800e0ea6371af0de996fa4d86b316dd29783313ce8f。

### 統合コミットのCI

- [CodeAI repository-wide prior-proof library index v0.3](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51705134635) success
- [Sharded Full Governance Audit v0.2](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51705134643) success
- [KuuOS Runtime Full Check](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51705134561) success
- [KuuOS canonical certified Lean project cache v1](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51705134585) success
- [KuuOS Lean Formal Validation](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51705134523) success

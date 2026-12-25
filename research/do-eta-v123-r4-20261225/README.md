# DO η v123 R4 — 合成被覆での対象の実現と有向5射

2026年12月25日 JST ｜ [正式PR](https://github.com/itakura-hidetoshi/KuuOS/pull/4064) ｜ [Lean正本](https://github.com/itakura-hidetoshi/KuuOS/blob/267456d6824f80abb4fc549188ca3693ce72712c/formal/KUOS/Architecture/DependentOriginationEtaV123.lean) ｜ [認証記録](publication.json) ｜ [二段の普遍射の構成案（未形式化）](extension.md)

## 認証した主張

対象と射が同じ宇宙に入る小圏 C に任意の Grothendieck 位相 J を与える。F は Cat 値擬関手とする。v123 の `complete` と `chartStack` は F が前スタックなら Assembles J F が成立し、chartSystem J F がスタックとなることを示す。C が亜群であること、引戻し対象の存在、被覆篩の非空性を仮定しない。対象の実現を構成した。任意の入力からの普遍射については下の未形式化の節と区別する。

### 1　局所対象をどこから取るか

外側の降下データ D の各脚 i には内側のチャート row D i が付く。合成被覆は v122 の compositeCover である。q の分解を表す `Place D q` は外側の脚 i、内側の脚 k、被覆への所属証明、k ≫ i = q の証明を保持する。対象 `carried` は内側の脚にある実際の対象である。

`available` は合成被覆の各脚に分解が存在することをその所属証明から取り出す。`chosen` は Classical.choice で一つ選ぶ。空被覆では選択すべき脚がない。選択の標準性は主張しない。

### 2　分解変更と三重交叉

`component` は引戻したチャート間の射を指定した脚で評価する。二重の基点変更での移送を componentPull、降下射の可換性を componentComm で制御する。外側の降下射を恒等脚で評価したものが bridge である。

- bridgeId は同じ分解での恒等性を与える。
- bridgeSeq は三つの分解 a, b, c で bridge(a,b) ≫ bridge(b,c) = bridge(a,c) を与える。
- bridgeIso は逆順の比較を逆射に使う。
- bridgeNatural は脚の引戻しに伴う内側の降下同型を挟んだ自然性である。

`transit` は内側の比較、引戻した bridge、反対側の内側の逆比較を順に合成する。transitId と transitSeq が降下の恒等律とコサイクル条件、transitSquare が分解を取り替えた場合の可換性である。sameRow で同じ内側のチャートに戻し、sandwich と pullSeq、pullMap により transitPull を得る。

### 3　大域チャートの実現

`flat` は合成被覆に chosen の対象と transit を載せたチャートである。`localIso` は各外側の脚で内側の降下データに比較する。逆方向の射では二篩の交わりの順序が入れ替わるため trim を挟む。seeFaithful と seeSeq により localChart が同型であることを証明した。

spreadAt はさらに制限した局所比較の成分を bridge に帰着する。spreadComm で異なる脚間の整合性を示し、`realization` は**外側の元の被覆上で直接**、flat の降下データと D の同型を与える。さらに finerIso で合成被覆に移すと v122 の Assembles が得られる。v122 の chartStackIff を適用した結果が chartStack である。

### 4　一段引戻しと二段引戻し

baseObject は (g ≫ f) による一段の引戻しから、f, g の順での二段の引戻しへの比較同型である。conjugate と rawComparison により二段側の射が一段側の射をこの対象比較で共役したものに等しいことを示した。comparisonHom は層化 Hom の比較、comparisonCoherent は一段と二段の合成整合性、comparisonUnit は層化単位に沿った上の共役公式である。

### 5　縮約履歴の高次比較

v122 の Four を、縮約列の連結 joinRed に沿って左右に延長する pushLeft と pushRight を定めた。pushLeftPaste と pushRightPaste は4射の合成を保存する。horizontalFour と reverseFour は二つの実行順序を保持する。fourOrders は両順序が等しいことと少なくとも一方の4射が零ステップであることの同値である。

Five は恒等、向き付き交換、連鎖、前後の合成に関する文脈を持つ帰納型である。fifthExchange は順序間の5射、fifthInterchange は4射の水平合成と貼り合わせの交換を実現する5射である。fiveSize が保存するのは4射を作る交換の回数である。連鎖を表す構文上の結合律、高次元の全方向の交換、5射の一意性は結論していない。strict空と既存C60の定義には手を加えず、比較履歴を潰す商も導入していない。

## 検証と統合

- [Sandbox・独立認証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51721722681) は基準 af0bc6b0146202a9624480de5b8a79380836078b、候補 4c82c4bae3524a76717a99e14715818626ab15da。runner 1000462930 と 1000462936 で成功。63宣言、独立MCP検査31定理、依存閉包9,241件。公理の和集合は propext、Classical.choice、Quot.sound。
- R1 の照合先は診断ファイル 17823075236 だった。認証済みキャッシュ 17822835828 に修正し、R2 で Lean 検査に進んだ。R2 の分解の順序、逆向きの交叉の制限と型付きの書換え、R3 の恒等射と局所同型の逆性を修復した。各実行と証拠の識別子を publication.json に収めた。
- 検証基準以降の差分は QiC60RootedRecognitionV7_106.lean の追加。親 6b55df3f3154117c46eeb38670d8ca11fd680e6e に認証した Lean ファイル1件を追加し、[Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51723028143) 全5件が成功。統合 267456d6824f80abb4fc549188ca3693ce72712c でソースと Git blob を再照合した。
- ソース SHA-256 は 6b51cc996f6840c26a557e490808e6ba51eb6ddb0e5fd24e6140bc8976e21c90。受領書 digest は fdd65d3a0d19cf252da186fbaf4e85cea2a8f8819e47cf4b01aee833e4944a69。

### 統合コミットのCI

- [Sharded Full Governance Audit v0.2](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51723872848) success
- [CodeAI repository-wide prior-proof library index v0.3](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51723872950) success
- [KuuOS Runtime Full Check](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51723872907) success
- [KuuOS Lean Formal Validation](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51723872873) success
- [KuuOS canonical certified Lean project cache v1](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51723872947) success

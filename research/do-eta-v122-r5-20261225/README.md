# DO η v122 R5 — チャート間の射の降下と有向4射

2026年12月25日 JST ｜ [正式PR](https://github.com/itakura-hidetoshi/KuuOS/pull/4062) ｜ [Lean正本](https://github.com/itakura-hidetoshi/KuuOS/blob/af0bc6b0146202a9624480de5b8a79380836078b/formal/KUOS/Architecture/DependentOriginationEtaV122.lean) ｜ [認証記録](publication.json)

## 任意の被覆篩での射の貼り合わせ

対象と射が同じ宇宙にある小圏 C と任意の Grothendieck 位相 J を取る。`chartPrestack` は F が前スタックなら v121 の chartSystem J F も前スタックであることを証明した。亜群性、引戻し対象の存在、被覆の非空性は要求しない。

1. 篩 R 上の二つの降下データ D, E と被覆篩 S を固定する。各 f ∈ S に沿って D, E を引き戻し、その間の射を取る。`Matching.agree` は p でさらに制限した成分と、合成脚での恒等成分の一致を表す。
2. 同じ q の二つの分解を共通の恒等成分に比較する（`overlap`）。三つの分解でもこの共通値から比較の推移性が従う。対象の降下同型の構成は別の問題として残る。
3. R ∩ S の各脚で恒等成分を取る（`diagonal`）。共通の脚への二つの可換性と降下同型の合成則から二脚を結ぶ可換性を得る（`collect`）。R も被覆なら v121 の `trimBijective` で R へ一意に復元できる（`glueParts`）。
4. `mapped`、`pieceLaw`、`readLaw` は切片上の引戻しとこの比較の整合性を与える。`chartAmalgamation` が切片上の貼り合わせ条件への移送を担う。

## 二段の基点変更

f と g に沿う層化前の比較同型を切片圏の合成同型と合わせたものが `twiceIso` である。`twiceBase` はこれを層化したものと各段を層化して合成したものが等しいことを層化単位上で証明する。`twiceHom` は Hom 前層への適用である。終点は二段引戻しであり、一段引戻しの対象へ移す F の合成同型との照合が残る。

## 合成被覆と対象の有効降下

外側の降下データ D の各脚に内側のチャートがある。全ての分解を許す Sieve.bind で `compositeCover` を定めた。この篩は被覆であり、外側の篩を細分する。

`chartStackIff` は chartSystem のスタック性と、各 D がこの合成被覆上で元の基点の一つのチャートにより実現されること（`Assembles`）の同値である。順方向は v120 の onFiner、逆方向は今回の chartPrestack と v121 の effective を使う。一般の D から実現チャートを作る証明は残っている。

## v118への接続条件

`Stages` は一般の擬関手に対する前スタック化、上の実現条件、二段の単位、各段の標的スタックへの前合成同値を入力とする。`fromStages` は chartStackIff から out を作り、単位を合成して edge を作る。test には二つの同値と双圏の結合同型を使う（`edgePair`）。この入力の下で `stageGenerators` が v118 の stackDUniversal の順逆の局所同値・本質的全射性を、`stageRaw` が局所化 W に対する stackToRawCriterion を与える。一般サイトでの Stages の無条件の構成は未証明。

## 比較履歴の有向4射

`Switch.cross` は両列が非空のとき、左先行から右先行へ進む。向きは今回の構成で選んだ。前後に縮約を付ける操作で閉じる。`Four` は交換証拠を保持する有限列であり、`fourthCategory` は固定した境界ごとの恒等・合成・結合律を与える。`fourSteps` は縮約ステップ数を保存する。

`interchange` は中央二列の一方が空なら v121 の等式を利用し、両方が非空なら前後の文脈の中で交換する4射を与える。全方向の合成と高次整合性、異なる交換経路の一意性は未証明。既存 C60 に追加の同一視や商を導入していない。

## 検証と統合

- [Sandbox・独立認証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51716072902) は基準 a6723b47646ed2cab728fb4a4b3644b47f94f345、候補 a619bd555fb23c080e7b6482e100794315be4b47。runner 1000462857 と 1000462859 で成功。60宣言、独立MCP検査33定理、依存閉包11,229件。公理の和集合は propext、Classical.choice、Quot.sound。
- R1 の降下同型の書換え、R2 の依存する証明引数と反対圏への移送、R3 の関数適用と結合同型、R4 の型推論と暗黙引数を順に修復。各失敗の識別子と診断を publication.json に保存した。
- 検証開始以降の差分は QiC60InfiniteNerveV7_105.lean の追加。親 e9dbe9fc515d660a40b4150afebbba1dd26bfb8e に認証済みの単一 Lean ファイルを追加し、[Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51717408306) 全5件が成功。統合 af0bc6b0146202a9624480de5b8a79380836078b でソースと Git blob を再照合した。
- ソース SHA-256 は 7dc7a8fabab583cd9c306936084435da25591d3c054982b8b73f43feda8936d6。受領書 digest は 12e4d9027d41d2b40ec0fb3c03e019dc83f8e16a3f6cae189c2ba72bafec3750。

### 統合コミットのCI

- [CodeAI repository-wide prior-proof library index v0.3](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51718313188) success
- [Sharded Full Governance Audit v0.2](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51718313077) success
- [KuuOS Runtime Full Check](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51718313083) success
- [KuuOS Lean Formal Validation](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51718313068) success
- [KuuOS canonical certified Lean project cache v1](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51718313133) success

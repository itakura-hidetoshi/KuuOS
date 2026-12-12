# Qi v6.77 R2 — 既存証明との事後照合

## 条件と結論

この照合はR1候補生成・失敗後、R2 Sandbox Run 48995602163の開始後に実施した。生成前の認容受領書ではない。対象は既存R1の定理文を保持したR2修復であり、数学的新規性、Lean認証、統合権限を認定しない。

固定正本は `0f1bc92f4460aec84d1265eb9a298633069d36a9`、treeは `d1f9303f564da69af3b3d9681952a47230fe4779`。R2ソースSHA-256は `9149553405491f7ace2d1870dd9f001e447eedd01fb32181de54f9aec5edd9d0`。12宣言・11定理の宣言ヘッダーはR1と一致する。

v6.77は、既に構成されたv6.76の帰納原理・重み観測子・双関手を、任意の商射に対するNat値APIへ接続する型付き補助層として位置づけられる。新しい置換関係、別の双関手、一般的忠実性を導入していない。

## 照合範囲

正本と同一treeに固定されたCodeAI索引Artifact 16614889137を使用した。ZIP SHA-256と全6メンバーのCRCを再確認した。索引は2,893 Leanファイル・35,228宣言プレビューを含む。観測子・重み・商、文脈・分離・障害、双関手・交換・合成という概念群で全ファイルを走査した。

3検索の一致は165件、1,187件、465件、重複除外後1,749件。KUOS/Architecture、Kuu/F112、GK5を含む。他の系列を検索対象から除外していない。実際にGitHub MCPで固定ソースを読み、重点比較した範囲は11ファイル・62宣言である。検索一致のうち1,709件は宣言単位の比較を完了しておらず、その一覧を保持した。したがって全ライブラリの意味的一意性、検索の完全性、新規性は未確認である。

## v6.77の12宣言の位置づけ

| 宣言 | 既存成果との関係 |
|---|---|
| Weight | v6.76 Observerの値をNatへ取り出す型付き接続 |
| WeightId / WeightComp | 既存関手のmap_id / map_compの再利用 |
| WeightStep | v6.76 ObserverStepの再利用 |
| Transport | v6.76 Inductionを観測保存命題へ適用する型付き接続。生成射での保存条件は明示された仮定 |
| PreWeight / PostWeight / LeftWeight / RightWeight | v6.75の既存関手・Step補題と、v6.76のraw文脈不変性を商上の任意射へ接続 |
| BifunctorWeight | 既存v6.76双関手のmap定義に対する加法性。双関手や交換律の再構成ではない |
| ContextSeparated | 保存された観測の不等式とcongrArgによる分離の移送 |
| BifunctorSeparated | 重みの和が異なる場合に限定した前項の帰結 |

## 過去の障害が制限する主張

Kuu.Presentationは、宣言された置換への適合条件Respectsを満たす観測子の降下と一意性を既に与える。v6.74とv6.76では重みの数え方と商の関係が異なるため、両者を同一視しない。

FiniteStrictKuuには、群値holonomyと明示的な適合条件のもとでの降下がある。そこで宣言される逆元関係を、v6.77のNat観測子とNativeV621/v6.75の商へ移すことはできない。

v5.26では文脈作用が商上のtrace長を1増やし、単位法則が成立しない例がある。v5.42は完全なtraceが同じでも商類が異なり、長さによる境界が単射でないことを構成している。GK5BFも、同じ観測条件を満たす二つの類でseam存在が異なる。これらは「観測値が一致すれば証拠が等しい」という逆向きの推論を認めない。

ContextualPeifferMiddleFourは別の提示に対して明示的なcongruence・equivariance・全文脈置換条件を必要とする。GaugeHolonomyUniversalDescentは別の高次carrier上で、全商類に対するwhiskeringと観測を既に扱う。いずれもv6.77の対象との型・関係の一致は主張しない。

## 来歴上の未充足事項

固定AGENTS.mdは新しい数学候補の生成前にv0.1–v0.5の先行証明認容手続きを要求する。R1の固定Sandboxスクリプト（blob `b99e4648295d4da8f84a487fb8848b44c9ba6a08`）は汎用 `build_codeai_autonomous_structured_edit_synthesis` を呼び、combined research gateを呼んでいない。保存されたsynthesis-inputもbounded authored strategyであり、外部モデルによる新しい生成実行ではない。この事後照合によって、過去に生成前gateを実行したことにはできない。

MemoryOSのv0.4/v0.5 packetは計13件の歴史的観測を保持するが、本検索群と一致するkernel観測は0件。packetのformal subtreeも現行正本と異なる。この歴史的認証の現行scopeへの再利用はHOLD_REOBSERVE_KERNELである。packetをv6.76/v6.77の実認証の代わりにしない。

正本research subtreeの208項目、MemoryOS3資料、R1保存CodeAI記録、v6.76のGit保存公開受領書を参照した。追加の外部workbench履歴は取得していない。未来の新しい数学候補生成は、必要なsource-reviewed gateを通す必要がある。

## 保存資料

- `scope-review.json`: 固定値、12宣言の比較、来歴上の不足、source/blob/SHA-256一覧。
- `reviewed-signatures.json`: 固定ソースから取り出した62宣言。構文上の取り出しでありkernel型観測ではない。
- `lexical-hits.json.gz`: 3検索の全一致。意味検索の完全性を主張しない。
- `unreviewed-lexical-hits.json.gz`: 宣言単位の比較を完了していない一致一覧。
- `mcp-sources.json`: GitHub MCP取得本文。各本文のGit blob一致を確認。

このレビュー内ではLeanを実行していない。R2 Sandbox、独立runner認証、Governanceはそれぞれ別に確認する。

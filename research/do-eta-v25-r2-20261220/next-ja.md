# DO η v25 R2 正本公開と次の検証境界

2026年12月20日 JST

## 統合の来歴

[PR #3856](https://github.com/itakura-hidetoshi/KuuOS/pull/3856) で v24 R4 を a92dda2807fd2235f07acc21fc7e95b7a22b65ea に統合し、[証拠と公開履歴](https://github.com/itakura-hidetoshi/KuuOS/tree/ae51b5147598d0d3a12cdfa93fd3608030fd5aa5/research/do-eta-v24-r4-20261220)を追記した。v25はこの正本を検証baseとした。

[R1](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50579927491) は9件のLeanエラーで停止。恒等擬関手の比較、同型の順射、交換法則の型、定義上同じ二つの射の表記を修復した。[失敗ZIP・修復差分](https://github.com/itakura-hidetoshi/KuuOS/tree/e1d93c3e1f0b53db3003dd7402682759e5fac765/research/do-eta-v25-r2-20261220/r1)を保存し、差分をR1に再適用した結果がR2とバイト単位で一致した。

[R2](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50580479166) は候補 e1d93c3e1f0b53db3003dd7402682759e5fac765、Lean blob 4a64156109e3d78d8ab81895380f6ef8e27b1b8e。Sandbox と独立認証の runner ID は 1000454308、1000454313 である。58宣言の公理集合が全て Classical.choice、Quot.sound、propext と一致。Lean MCP 0.30.0 で26定理、推移的依存8,024件、禁止名0件、指定証拠11件一致。受領書の再計算値は cdfdc4287bd67dedc75ec3e7bb13fb069909ddbb52d6481cd75effc7f7586ebf。独立認証時点の canonical_publication=false はそのまま保持する。

[PR #3858](https://github.com/itakura-hidetoshi/KuuOS/pull/3858) の [初回Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50581388270) がテストマージ c9ffdac4aa206141dde734fdcd92e3cf9a55ab1b で KUOS.Architecture.DependentOriginationEtaV25 をビルドし、5ジョブが成功した。Qi #3857 統合後の 7895d8c1f3489abf07cfafb3a75e3d8b6791eee7 において、検証baseの2,981件のLeanソースが全て維持され、QiC60AtomicSupportLocalizationV7_45.lean のみ追加された。このmainを同じPRにマージし、HEAD b57ef60a71f8d41c328d0b6577201477ccca921a とした。

[更新後Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50582027013) は検証済みの前HEADからの増分である Qi v7.45 を選択し、4ジョブが成功した。初回と更新後の両方の選択記録と実ビルド受領書を保存した。更新後のテストマージ 78ddddfdead9af02ae764008355f504470209a67 と統合コミット ec4b10a5a55c40ad0edc09fb078f7f92f7afc2ca の内容差分は空である。

## 正本

[統合したLeanソース](https://github.com/itakura-hidetoshi/KuuOS/blob/ec4b10a5a55c40ad0edc09fb078f7f92f7afc2ca/formal/KUOS/Architecture/DependentOriginationEtaV25.lean) のblobは独立認証時と一致。tree は cc8b349a1c309ec886c9e57ecce97f9fe2ad252b。正本カタログは2,983ファイル、37,104宣言プレビュー、解析漏れ0。旧2,982ファイルの全blobが維持され、v24・v25の宣言名と監査一覧がそれぞれ48件・58件一致した。プレビューは型検査の代用には用いない。

main の5ワークフローは全て成功した。通常の集約検証の範囲と、追加モジュールの個別検査を区別した。[認証キャッシュ生成](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50582595194)の certified-strict.log に v25 の実ビルドと58宣言の標準3公理一致を確認した。[別ジョブでの読戻し](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50583138981)で GitHub Artifact 17347738837 のサイズ・digest・対象SHAを照合し、復元した v25 の .olean の SHA-256 は ebdb56719980f155d978ec7019f09a5685772b3c6cb24aaf2ffb0418bb051595 だった。v24・v25ともに直接Leanの出力は両runner間で、Lakeの出力は独立認証と正本キャッシュ読戻しの間で一致した。直接LeanとLakeの出力同士は異なるため、ビルド方式ごとの比較を olean-comparison.json に記録した。大容量の認証キャッシュ本体はActionsで検証し、GitHub研究記録にはメタデータと読戻し証拠を保存した。

## 今回成立したこと

η制限 F と v24 の R について、実合成上の単位と余単位を構成した。forwardRepresentative と reverseRepresentative により、証明書内の三角代表が実際の単位・余単位を用いた vcomp に一致する。forwardModification と reverseModification はそれぞれの恒等強自然変換への可逆修正である。η の特殊化は etaTriangles、C60 は physicalTriangles を参照する。適用範囲は Cat 値、局所化亜群、各対象のチャート族非空、PreservesAllInternal と HasHigherLocalizationFactorization による誘導双圏である。

## 次段階の設計と未証明事項

v5.59 の Generic.IncoherentBiadjunctionDatum.ofTriangleCertificate は v5.31 の証明書を引数に取る。v25の triangles を渡し、両三角と修正の射影が保存されることを検査する。その上で v5.65 と v5.66 の二つの interchanger を単位・余単位の自然性から独立に構成し、両 swallowtail 条件を検証する。v5.101 の具体例は別の双圏・擬関手に対するものである。今回の三角修正から直ちにこれらの高次整合性を主張しない。一般サイトでのスタック化、任意の値域双圏、別定義による許容システムとの同値も未証明である。
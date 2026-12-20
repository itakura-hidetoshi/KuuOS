# DO η v26 R3　両方向のswallowtail条件

2026年12月20日 JST

## 認証と修復

[独立認証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50585322250) は v25 正本 ec4b10a5a55c40ad0edc09fb078f7f92f7afc2ca を親とする候補 08a7db9f38fc22d8ac8f3ee00f6bfb655950c188 で行った。Sandbox runner 1000454424 と独立 runner 1000454426 は異なる。宣言33件とLean MCPの定理21件、推移的依存8,118件、禁止名称0件。全宣言の公理は Classical.choice、Quot.sound、propext と完全に一致した。ZIP 17349815806 と 17350085205 について実バイトのSHA-256・サイズ・CRC、後者の内部のSandbox、指定証拠11件を照合した。独立受領書の再計算値は e2066f840718900368981e6217b9196c217ea3d274a2dd11ce1d36445dedcceb。

R1 は強自然変換の修正圏のインスタンス解決で失敗した。R2 でMathlibの homCategory を局所登録し、R3 で2定義に reducible 属性を付けた。全21定理の文はR1から同じである。両失敗の実ログを含むZIPと修復差分を後続の各検証ブランチに保存した。追跡先は verification.json の history を参照。

## 正式統合

[正式PR #3861](https://github.com/itakura-hidetoshi/KuuOS/pull/3861) の[初回Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50586317069)は Qi #3859 後の 99ee8397ff918b3f315704c3ddee536f9861424c を基準に、テストマージ 58884672c88165d22e9b6ede2ffe4ff6a3a1b69d で KUOS.Architecture.DependentOriginationEtaV26 をビルドした。5ジョブが成功。

Qi #3860 後の 9adb875573f1304d11a39b9a10549abca967c7c9 を同じPRに合流し、HEAD を 5ac21ee6d1fed3a07c665833ca6b0899ef7517b0 とした。Qiの両更新による変更は各1ファイルの追加で、v25正本の全2,983ファイルを維持した。[更新後Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50586940906) は前HEADからの増分 KUOS.Architecture.QiC60DisjointConfluenceV7_47 をビルドし、4ジョブが成功した。テストマージ d3e52d27045ac23501d9e18e69ea1ad126af95b1 と統合コミット 59b648b6b9adbc61f57883ce868a48351aac3477 のファイル差分は空。

## 正本公開

[Lean正本](https://github.com/itakura-hidetoshi/KuuOS/blob/59b648b6b9adbc61f57883ce868a48351aac3477/formal/KUOS/Architecture/DependentOriginationEtaV26.lean) のblob f9915e383b66223dba270d1e2c62836da7a5e971 は独立認証時と同一。tree 772c33a3fdada9f4a3752d703a85d517ad6d58a4。[正本カタログ](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50587481914) は2,986ファイル、37,163宣言プレビュー、解析漏れ0。親の全2,985ファイルのblobは維持され、v25・v26の宣言一覧と監査名は各58・33件一致した。

main の5ワークフローが全て成功した。[認証キャッシュ生成](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50587481922)の certified-strict.log で v26 のビルドと公理集合を確認した。[キャッシュ読戻し](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50588000002)では本体 17350241954 の対象SHA・サイズ・digestをActionsで検証した。v26 の .olean は直接Lean同士、Lake同士でそれぞれ一致し、後者のSHA-256は 899ae01e3d54c2f1ad63daacb9bda32158565ffab8157201c0742d5077a280d1。生成方法間のバイナリ差を olean-comparison.json に記録した。大容量キャッシュ本体はActionsに置き、読戻し結果とメタデータを研究記録に収めた。

## 数学的範囲と次の課題

v26 では v25 の単位・余単位・両三角の可逆修正を保つ。同じ二つの強自然変換の自己自然性から各比較射を作り、三角修正の貼り合わせとの一致を証明した。v5.65、v5.66 の大域等式と v5.101 の構造が etaCoherent および physicalCoherent に与えられる。適用範囲と証明方法は proof-ja.md に記載した。

次のv27は単位・余単位それぞれを擬関手双圏における随伴同値に昇格させる。v5.102〜108 および Mathlib の mateEquiv を用い、各成分の随伴における単位と余単位が可逆であることから、逆向きの強自然変換と修正を導くのが課題である。v26 の認証はこの次段階を含まない。一般サイトでのスタック化、任意の値域双圏についての普遍性、別定義の許容システム全体との同値は未証明である。

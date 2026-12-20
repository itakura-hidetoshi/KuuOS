# DO η v27 R2　両方の実合成に対する随伴同値

2026年12月20日 JST

## 独立認証

[認証Run](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50588404361) の検証baseは 59b648b6b9adbc61f57883ce868a48351aac3477。候補 4400693c32ab67634916d76db9d50e3faaa64f78 の Lean SHA-256 は 415357263519af3e53f2ee35a6ea1c77fd492f7b056b1543f9b8a0e379611fc4。R1 の失敗記録と R2 の修復差分を後者の検証ブランチに保存した。R1 で衝突した mateEquiv_apply を双圏の補題に限定し、可逆な射の消去箇所で同じ式を明示した。C60 の physicalMarks は v3 の定義を参照する。22件の定理文をすべて維持した。

Sandbox runner 1000454501 と独立 runner 1000454503 を使用し、直接Lean 33宣言・実Lean MCP 22定理の全てで標準3公理が一致した。依存8,203件で禁止名称0。両ZIP 17351140809 と 17351295839 は実バイト・SHA-256・サイズ・CRC・内部Sandbox・指定証拠11件が一致。受領書digest c736229d739d255b17b10a44f3048a00d6c49402aabfe84d2b42d8ef895a37dd を再計算した。v26の両swallowtail、v5.102、v5.108、Mathlibの mateEquiv_vcomp、C60の依存を確認した。

## 正式統合・正本公開

[PR #3862](https://github.com/itakura-hidetoshi/KuuOS/pull/3862) のHEADは 09d8011adb3d61060ea591ca1d792fa3095e3743。[Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50589387959) はテストマージ a9d410f25780e229ff653d380d59ec11851f2858 で KUOS.Architecture.DependentOriginationEtaV27 を実際にビルドし、5ジョブが成功した。統合後の [Lean正本](https://github.com/itakura-hidetoshi/KuuOS/blob/2d2899283862b2158a970e386b0f41cb78236c8b/formal/KUOS/Architecture/DependentOriginationEtaV27.lean) とテストマージのファイル差分は空。main 2d2899283862b2158a970e386b0f41cb78236c8b、tree 75673022697865e56a201b14d9f761809b92efda、blob 4ea635b9ec7bdd7662ab936b8a54c23b70ad2dd6。認証候補・正式PR・統合後のソースが一致する。

main 5件は全て成功した。[カタログ](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50589848306) は 2987 ファイル、37196 宣言プレビュー、解析漏れ0。旧2,986ファイルの全blobとv26・v27の各33宣言の一覧を照合した。追加モジュールの実ビルドと公理集合は[認証キャッシュ生成](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50589848374)の certified-strict.log で確認した。

[読戻し](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50590414877)でActions上のキャッシュ 17350874900 の対象・サイズ・digestを照合した。直接Leanの .olean は両runner間で、Lakeの .olean は独立認証と正本読戻しの間で一致した。後者のSHA-256は 1d9fa6b7135f9b716d4db66b40238a32dd0c699ea971fa543776c235d7cf30fb。二つの生成方法の違いを olean-comparison.json に記録した。大容量キャッシュ本体はActionsで保持し、読戻し結果・メタデータを追記した。

## 到達点

etaRoundtrips と physicalRoundtrips はそれぞれ、実合成 RF と恒等擬関手、実合成 FR と恒等擬関手の間の随伴同値を与える。これらは v26 の証明書にある元の単位・余単位を順方向の射とする。v27 の新しい修正は各変換自身が随伴同値であることに使う。v25の両三角の修正およびv26のswallowtail条件とは役割が異なる。詳しい構成と仮定は proof-ja.md を参照。

## 次の範囲

v4.50 に IsHigherDependentOriginationAdmissible と HasExactHigherDependentOriginationPresentation という二つの定義がある。どちらも既存のスタック局所化因子化と同値であり、v4 の exactOnGroupoid と v3 の factorizationCriterion に接続できる。v28 は前者を対象条件とする誘導双圏へ移し、忘却後の制限擬関手の一致と、弱い許容性だけでは足りない障害を検査する。v27 はこの輸送の認証を含まない。任意の値域双圏や一般サイトでのスタック化は未証明。
# 22.11 Lean Web 単体検査

- 実施日：2026-12-21 JST。
- 環境：Lean Web / v4.38.0-rc2 / MathlibDemo.lean / All Messages。
- 最終ソースをエディタから読戻し、UTF-8 2,458 bytes、blob `33c64d8d867c8bf9ddd953963b0b480e428adef2`、SHA-256 `f7f9b4852bbd9ef459982010ae6a3cce67158de34c9bf755097308272d3de8f8` と照合。
- 最終結果：8件の公理診断のみ。エラー・警告なし。全宣言について公理依存なし。初稿の命題値パターンマッチを依存のない添字付き帰納述語に置き換え、修正後全体を再検査した。
- 確認宣言：`noFixedWithoutGround`、`noPedagogyWithoutFit`、`noPedagogyWithoutPurpose`、`sameLabelDifferentMode`、`noFixedDoesNotDeterminePedagogy`、`supportedDoesNotLicenseAll`、`permittedNotEffective`、`nonAssertionNotContentNegation`。
- ブラウザ単体検査のため、CLI終了コード・リポジトリ全体のビルド・独立CIは対象外。哲学的読解そのものを認証していない。

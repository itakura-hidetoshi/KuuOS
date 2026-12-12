# 08.04 単体型検査 — 2026-12-12 JST

- `passed_lean_web`。[Lean Web](https://live.lean-lang.org/)、Latest Mathlib with Lean v4.37.0-rc2。仮想ファイル `MathlibDemo.lean` EOF 88:0。All Messages は情報5、警告0、エラー0。CLI・終了コード・独立CIは観測せず。
- 講評前の三定理を型検査した後、失敗した試みと別実行の受領書による二反例を追加し、全体を再検査。
- 以下の五定理は公理依存なし：`noSupportedRoles`、`missingOneLinkDoesNotRemoveRoles`、`listedDoesNotCertifyRole`、`failedAttemptStillObserved`、`separateReceiptsDoNotJoin`。
- 最終入力とエディタ全選択コピーは完全一致。UTF-8 2,689バイト、LF 87、SHA-256 `9515c8311f07707eb95407e6d048a2bf554f0b157c10675cddd69d70956ba82c`、Git blob `3f796000227c5363c55f144b477976e96c2ed618`。
- [対象ソース](../lean/Ch08V04ScopedCoverage.lean)。閉じた合成証拠関係の範囲のみ。現実の因果、哲学的結論、本番接続は対象外。

# 10.06-lean-web-01：実Lean単体検査

- 対象：[Ch10V06AnalogyScope.lean](../lean/Ch10V06AnalogyScope.lean)、UTF-8 2,440 B、LF 68、Git blob `af4c255b8c4d2c3364d5d711ccdebe6742804872`、SHA-256 `335b15c29b649c0cd93c9d73d1937d399c0fe35b0c3559948f165b6f22d847cb`。
- 2026-12-13 JST、Lean Web の Lean v4.37.0-rc2。エディタからのコピーで入力本文と一致。EOF MathlibDemo.lean:69:0、All Messages は情報6・警告0・エラー0。CLI終了コードは非該当。
- 増補稿で自動の決定可能性の合成に失敗したので、存在表の真偽を明示証人で証明して再検査した。失敗した稿を合格としない。

`#print axioms`（名前空間 `Ch10V06AnalogyScope`）：

- `preservationDoesNotTransferAbsence`: 公理依存なし
- `distinctWithBothDirections`: 公理依存なし
- `forwardTransfer`: 公理依存なし
- `sameMapDifferentTargets`: 公理依存なし
- `forwardBridgeNotReverse`: 公理依存なし
- `independentPresenceDoesNotForceReach`: 公理依存なし

合成例に限定。原典の校合や哲学の証明、空OS本体の認証、CI実行ではない。

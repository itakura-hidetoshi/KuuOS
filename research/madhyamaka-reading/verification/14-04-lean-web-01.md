# 14.04 Lean 単体検査 01

2026-12-15 JST。Lean Web / Latest Mathlib / Lean v4.37.0-rc2。初版4件は公理依存なし。講評後、二項化し、否定の全域化から排中律の追加前提を除いて再検査。入力全体のコピーと候補が一致、All Messages 情報4・警告0・エラー0。CLI終了コードは取得せず。

- [最終ソース](../lean/Ch14V4Scope.lean) 1231 bytes、Git blob `24e0070e5621b31be73920352c8ff809a7c2b1ba`、SHA-256 `36838f481b9779fd304065152c5833bd45f2e04bc75774069f7cd28040d15291`。
- `#print axioms` 全4件：`narrow`、`extend_with_complement`、`locally_absent_globally_possible`、`denial_not_identity` はすべて公理依存なし。
- 合成模型の単体検査であり、哲学命題や実環境の証明ではない。

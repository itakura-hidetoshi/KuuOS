# 07.07 実行記録 — Lean Web 01

[検査対象](../lean/Ch07V07FormingEvidence.lean)：2562 bytes、80 LF。ブラウザエディターの全コピーが投入文字列と一致。Git blob `9b0a7db6a73967d0676ef8ebc4fcb661e7d361f0`、SHA-256 `5cbeb84e673263cd61e57d607d4789774268e554d698641922567fb45800bd25`。

Lean Web Latest Mathlib v4.37.0-rc2。初版は情報8件のみで通過。講評を受け2定理を追加した最終版は EOF 81:0、All Messages は情報10件のみ（エラー・警告0）。全宣言を `#print axioms` で検査し、下記10定理に公理依存なし。

- `Ch07V07FormingEvidence.formingMayBeChecked`
- `Ch07V07FormingEvidence.formingDoesNotAuthorizeRelease`
- `Ch07V07FormingEvidence.noCheckOfUnborn`
- `Ch07V07FormingEvidence.ownResultNoCheck`
- `Ch07V07FormingEvidence.sameTickDifferentEligibility`
- `Ch07V07FormingEvidence.checkDoesNotProveRelease`
- `Ch07V07FormingEvidence.releaseRequiresCompletion`
- `Ch07V07FormingEvidence.seededMayActWithinStage`
- `Ch07V07FormingEvidence.noActIfBasisAbsent`
- `Ch07V07FormingEvidence.necessaryBasisIsNotSufficient`

Web 検査のためプロセス終了値は観測していない。直接 Lean・独立CI・本番統合なし。形式化は権限と証拠についての合成模型で、原典の証明ではない。

# 21.20 — Lean Web 検査 01

- 2026-12-20 JST、Lean Web / MathlibDemo.lean / All Messages、Latest Mathlib with Lean v4.38.0-rc2。
- [検査対象](../lean/Ch21V20.lean) の最終エディタ読戻しが投入内容と一致。2802 UTF-8 bytes、Git blob `861d78f0026640efc30a8fe1487ca93d2a8d32d8`、SHA-256 `81c709254b360493d3e3cce5d901a440cf53acdd45d39bdcd324a8a412490ec9`。
- 下記8件とも依存公理なし。独立CIおよびCLI終了コードは取得していない。

- `MMK.Ch21V20.sameSubject_of_sharedScope`
- `MMK.Ch21V20.uniquePerScope_notAcrossScopes`
- `MMK.Ch21V20.sameActor_partsOnlyWithBridge`
- `MMK.Ch21V20.timeActorLineage_notParts`
- `MMK.Ch21V20.composition_notPhase`
- `MMK.Ch21V20.matchingComposition_notLineage`
- `MMK.Ch21V20.scopedConflict`
- `MMK.Ch21V20.distinctMarks_canCarryBoth`

離散的な状態と証拠の合成模型に限定する。原典・哲学・本番動作の検証ではない。

# 21-18-lean-web-01｜合成Lean検査

- 2026-12-20 JST。Lean Web Latest Mathlib with Lean v4.38.0-rc2、MathlibDemo.lean / All Messages。
- 初稿6定理の検査後、講評に沿って版、残った条件、保留と不整合の区別を追加。最終版は情報11件、エラー・警告なし。
- 3222 UTF-8 bytes、SHA-256 `9f78af7cf6032baa416af12733285ffeb504e663778a43fa7610c98ffdb2398b`、Git blob `eda5fd1536beb40a4a09802be589e8c584d1d18e`。
- `#print axioms` で次の11定理が公理非依存：`endedButLinked`、`sameDelayDifferentLink`、`sameBoundaryDifferentSubjects`、`overlapCanHaveDifferentSubjects`、`endedExcludesLinkUnderAvailability`、`overlapConflictsWithScopedExclusion`、`sameLineageNotSameVersion`、`sameSystemCanOverlapWithoutExclusion`、`sameEndDifferentResidualCondition`、`missingWitnessIsHold`、`mismatchRejectsOnlyScopedLink`。
- 終了コードの採取、独立CI、実運用検査はしていない。原典の哲学的結論は認証しない。

# 21.19 — Lean Web 検査 01

- 実施日：2026-12-20 JST
- ソース：[Ch21V19.lean](../lean/Ch21V19.lean)
- 実行：Lean Web / MathlibDemo.lean / All Messages、Latest Mathlib with Lean v4.38.0-rc2
- SHA-256：`586933edcb3f120fdfd7874402fb67b6797d908f23a7a92ceebce9625efe4396`、Git blob：`601c65d65bab3850c2c0bb344320118ef6141a56`、2657 UTF-8 bytes。検査後にエディタから読戻した文字列と投入文字列を照合。
- 初稿は定義を展開せず Decidable の合成に失敗。命題は弱めず定義を明示的に展開し、講評後の橋と来歴の補助定理を加えた最終稿で再検査。
- 最終：以下9件で `does not depend on any axioms` を確認。Web UI のため CLI 終了コード・独立 CI は取得していない。

- `MMK.Ch21V19.exclusive_rejectsBoundaryWithBridge`
- `MMK.Ch21V19.lineage_notHandoff`
- `MMK.Ch21V19.halfOpen_noOverlap`
- `MMK.Ch21V19.sameBoundary_withoutOverlap`
- `MMK.Ch21V19.closedBoundary_overlap`
- `MMK.Ch21V19.exclusive_rejectsDistinctOverlap`
- `MMK.Ch21V19.sameBoundary_notSameLineage`
- `MMK.Ch21V19.sameBoundary_notAuthority`
- `MMK.Ch21V19.missingWitness_notImpossible`

離散時刻の合成模型のみ。原典の正しさや実システムの継承・権限認証は検査対象外。

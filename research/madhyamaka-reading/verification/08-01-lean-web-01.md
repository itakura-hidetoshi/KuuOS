# 08.01 単体型検査 — 2026-12-12 JST

- 状態：`passed_lean_web`。合成模型のみ。
- 実行面：[Lean Web](https://live.lean-lang.org/)、Latest Mathlib with Lean v4.37.0-rc2、仮想ファイル `MathlibDemo.lean`。CLI・独立CIの実行なし。終了コードは観測していない。
- EOF 65:0、All Messages 7件すべて情報メッセージ。警告0、エラー0。各 `#print axioms` は公理依存なし：`sameEffect`、`distinctActor`、`effectCannotRecoverActor`、`completedBlocksFresh`、`absentBlocksFresh`、`presentAndReadyNotEnough`、`conventionalWitness`。
- エディタの全選択・コピーは投入テキストと完全一致。UTF-8、1,898バイト、LF 64、SHA-256 `9aa2af4ba7966159fabaa9a7cb1e0750f2957dd8187ef012aed33d2415263c33`、Git blob `bd6382ef8a608c781768ef7b202cb08744dde61d`。
- [対象ソース](../lean/Ch08V01ScopedAction.lean)。合成記録における作者欄の回復不能と、独立に定めたガードの性質に限る。偈の解釈、実世界の責任認定、KuuOS全体の動作は検査対象外。

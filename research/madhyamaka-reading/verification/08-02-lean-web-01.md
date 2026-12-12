# 08.02 単体型検査 — 2026-12-12 JST

- 状態：`passed_lean_web`。合成模型のみ。
- [Lean Web](https://live.lean-lang.org/)、Latest Mathlib with Lean v4.37.0-rc2。仮想ファイル `MathlibDemo.lean` EOF 48:0。All Messages は情報5、警告0、エラー0。CLIの終了コード・独立CIは観測していない。
- `#print axioms linkedHasBothProjections` は標準公理 `propext` のみ。ほか4定理（`sameExposure`、`differentPair`、`bothSeenWithoutLink`、`noRecoveryOfPair`）は公理依存なし。
- エディタの全選択・コピーが投入ソースと一致。UTF-8 1,657バイト、LF 47、SHA-256 `f3278da2a1a6dd7d172269ad1ae5a53979f46030754a4d96ecd3da4e78533ca0`、Git blob `36006ca4c407daeedb9c7a43025caccdcf3532d8`。
- [ソース](../lean/Ch08V02ReciprocalRoles.lean)。固定証拠関係での射影と指定組の回復不能のみ。原典の哲学的結論、現実の非発生・実行権限、KuuOS全体の実行は評価対象外。

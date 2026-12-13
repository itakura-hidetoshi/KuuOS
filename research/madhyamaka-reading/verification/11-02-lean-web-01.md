# 11.02 Lean Web 単体型検査

2026-12-14 JST、Lean Web の Latest Mathlib with Lean v4.37.0-rc2。仮想ファイル MathlibDemo.lean の末尾 59:0。All Messages: 情報6件、警告0、エラー0。CLIの終了コードは取得していない。ブラウザのエディタから全内容をコピーし、投入したLFソースと一致を確かめた。

- 対象：[Ch11V2AnchoredMiddle.lean](../lean/Ch11V2AnchoredMiddle.lean)、1847 UTF-8 bytes / 58 LF
- Git blob：fbeb74ad0afaebb0972d0eab234d92862c22a26a
- SHA-256：6dce2ea293d14936092237107cb8e84dc7aafc057038e804eb1a676d433fee1a

| 宣言 | #print axioms |
|---|---|
| `anchoredLocal` | なし |
| `noEndBlocks` | なし |
| `allNoFirst` | `propext`、`Classical.choice`、`Quot.sound` |
| `allNoLast` | `propext`、`Classical.choice`、`Quot.sound` |
| `allLocalNotAnchored` | `propext`、`Classical.choice`、`Quot.sound` |
| `windowAnchored` | なし |

このチェックは合成模型一ファイルのみ。新規公理・sorry・admit・native_decide は不使用。正本依存付きの実行、CI、別ランナー、原典の正しさの認証ではない。

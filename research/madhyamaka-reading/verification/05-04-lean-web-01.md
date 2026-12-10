# 05.04 Lean Web 検査記録（改訂版）

- 検査日：2026-12-10 JST。
- ソース：[Ch05V04MutualRoles.lean](../lean/Ch05V04MutualRoles.lean)、UTF-8、120行（末尾LF）、4,204 bytes。
- SHA-256: `b19374ba20ad39a58ad0665f77fbfa3dae07dfc2f590b1c89f52feb7715e5bbd`。
- Git blob: `80dce059f9cd696e2c4161a5867ad41dcbbefdac`。
- [Lean Web](https://live.lean-lang.org/) で入力全文をコピーして一致を照合。v4.37.0-rc2（Latest Mathlib）。文末位置 MathlibDemo.lean:121:0、All Messages 情報14件、警告0件、エラー0件。
- CLIの終了コード・Lake・独立CI・本番接続はいずれも未取得・未実行。以下は Lean Web 上の #print axioms の結果。

- `noTargetOfNoApplication`：公理依存なし。
- `noApplicationOfNoTarget`：公理依存なし。
- `bothRolesWithBothBridges`：公理依存なし。
- `neitherRoleWithBothBridges`：公理依存なし。
- `firstDirectionAloneDoesNotGiveReverse`：公理依存なし。
- `reverseAloneDoesNotGiveFirst`：公理依存なし。
- `unknownDoesNotChooseWorld`：公理依存なし。
- `refutedTransportsWithMatchedBridge`：公理依存なし。
- `refutationDoesNotCrossScopes`：公理依存なし。
- `noRoleWithAnAvailableObject`：公理依存なし。
- `preexistingRecognitionWithoutNewApplication`：公理依存なし。

- `noNewMarkButTraitAndFunction`：公理依存なし。
- `unconfirmedButCharacterizing`：公理依存なし。
- `traitNeedNotCharacterizeInScope`：公理依存なし。

初稿は11件。共同講評を受け、性質の保有・新規成立・特徴づけ・観測者の確認の分離を3件追加し、改訂版全体を再検査した。

# 07.22 Lean Web 検査

2026-12-11 JST。[検査入力](../lean/Ch07V22ScopedCessation.lean) を Lean Web Latest Mathlib（Lean v4.37.0-rc2）で検査し、エディタからコピーした入力の一致を確認。UTF-8 2179 bytes、LF 73、EOF 74:0。情報7件、警告0件、エラー0件。CLI終了コード・独立CI・空OS正本の固定環境は未観測。

- SHA-256: `199b22c93cf663a062fedc7aa8689f4ecb6e46d4ced4cbef35e6e223dbb304de`
- Git blob SHA-1: `2f163f39343871dc678ffcbfcd3c109addae86c2`
- `not_ending_not_beginning` は `propext` に依存。他の6宣言は公理依存なし。新規公理・`sorryAx` はなし。

この実行は記載の合成模型を対象とし、講評に提示された別コードを検査したものではない。

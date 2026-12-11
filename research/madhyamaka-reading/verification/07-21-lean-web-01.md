# 07.21 Lean Web 検査

2026-12-11 JST。[検査入力](../lean/Ch07V21ScopedStatus.lean) を Lean Web Latest Mathlib（Lean v4.37.0-rc2）で検査し、エディタからのコピー戻しで入力一致を確認した。UTF-8 1915 bytes、LF 60、EOF 61:0。情報6件、警告0件、エラー0件。CLI終了コード・独立CI・正本固定環境での再実行は未観測。

- SHA-256: `862db5635575ddee46111082c7e3388ef59661372422d5d516fe49825e04c212`
- Git blob SHA-1: `301c8d290a63f662ad9346faca2b84df8ed3d075`
- `#print axioms`：`scoped_exclusion`、`contextual_not_covered`、`three_fail_but_transition`、`scoped_change`、`no_same_scope_both`、`no_report_not_world_negation` の全6宣言、公理依存なし。

検査対象は合成模型のみ。講評中の別コードはこの検査対象ではない。

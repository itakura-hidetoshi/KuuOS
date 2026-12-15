# 16.01 — Lean Web 単体検査

2026-12-16 JST。Lean Web v4.37.0-rc2（MathlibDemo.lean）で [掲載ソース](../lean/Ch16V01.lean) の全文を投入し、エディタから読んだ文字列と完全一致を確認。UTF-8 1225 bytes。SHA-256 `bcc26fc1c2ec0b7d7583a1177de2bff088d15c401367aa85db7ea5b2d3543313`、Git blob `62dcbfc387303d5efe5d23feacd9ea3da6f9a0eb`。

初稿のパターン照合版は三宣言で公理依存が観測され、採用しなかった。等式版の途中診断も合格に含めない。最終版では All Messages が情報6件のみ、警告・エラー0件。以下6宣言はいずれも公理なし。

- `MMK161.lineage_without_identity`
- `MMK161.difference_without_lineage`
- `MMK161.same_carrier_not_derived`
- `MMK161.no_reverse_link`
- `MMK161.earlier_without_link`
- `MMK161.missing_blocks_certificate_not_link`

ブラウザ経由の単体型検査。CLIの終了コード、別環境再実行、GitHub CIはない。合成された関係と証拠の区別に限り、実因果や本文の証明ではない。

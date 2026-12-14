# 11.03 Lean Web 単体型検査

2026-12-14 JST。Latest Mathlib with Lean v4.37.0-rc2。MathlibDemo.lean EOF 49:0、All Messages 情報4、警告0、エラー0。CLI終了コードなし。エディタ全内容をコピーし、修正版LFソースと一致を確認。

- 対象：[Ch11V3ReportLink.lean](../lean/Ch11V3ReportLink.lean)、1520 UTF-8 bytes / 48 LF
- Git blob：835c5430228f8d3ab2666112df3b5f2c6865fd7a
- SHA-256：f1d7f5bd0882e7bbcc42d96689ada6e8b5e75873ce667f1c2f8df5d7467229b5

`#print axioms` は `earlierWithLink`、`earlierWithOtherSubject`、`earlierSameSubjectWrongReference`、`linkWithoutEarlier` の四件すべて依存公理なし。初回候補は `Earlier` のままでは Decidable が合成できず4件エラーだった。比較を `change` で具体化した修正版だけを認証対象にした。新規公理・sorry・admit・native_decide はソースにない。

これは合成例1ファイルの型検査であって、原典の主張、全リポジトリ、CIや別ランナーの検証ではない。

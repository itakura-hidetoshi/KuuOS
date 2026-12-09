# 04.08 Lean Web 検査記録

- 実行日：2026-12-10 JST
- 対象：[Ch04V08SameDoubt.lean](../lean/Ch04V08SameDoubt.lean)
- 環境：[Lean Web](https://live.lean-lang.org/) Latest Mathlib、Lean v4.37.0-rc2。mathlib SHA は未確認。
- 最終ソース：UTF-8 LF、112行、3,859 bytes。エディタ全体のコピー回読を照合し、別途 SHA-256 と Git blob で同一バイトを確認した。
- SHA-256：`97b9fd8feba9df320697bcc29855209418dec888da01c4734e0a8714f188bc40`
- Git blob：`2ad928fbad06b665188df4303ccd225e94320e12`
- 最終状態：`MathlibDemo.lean:113:0`（末尾改行後）；All Messages 情報12、警告0、エラー0。
- 公理監査：12件すべて公理に依存しないと表示された。[宣言ごとの台帳](index.jsonl) の 04-08 を参照。初期候補には標準公理への依存が表示されたため、最終版はパターン定義を明示した関係と直接証明に置き換えて再検査した。
- 状態：`passed_lean_web`。CLI終了コード、Lakeビルド、独立CI、実行環境への接続は確認していない。

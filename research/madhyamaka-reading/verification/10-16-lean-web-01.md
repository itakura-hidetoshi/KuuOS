# 10.16 Lean Web単体検査

- [Ch10V16ContextLabels.lean](../lean/Ch10V16ContextLabels.lean)、2026-12-14 JST、Lean Web Latest Mathlib / Lean v4.37.0-rc2。
- エディタから再取得した文字列が検査入力と一致。UTF-8 1333 B、LF 42、Git blob `439fa7685bdb4d277b507e8ba761db54ef849bfd`、SHA-256 `228ade72b461d42cf91142cf95a3b075c84264646d56d9c326b62a8908937ffd`。
- EOF `MathlibDemo.lean:43:0`、All Messages 情報5、警告0、エラー0。以下の5定理は `#print axioms` で全て公理依存なし。

- `Ch10V16ContextLabels.descentIffAgreement`
- `Ch10V16ContextLabels.incompatibleLocalValues`
- `Ch10V16ContextLabels.splitHasLocalLabels`
- `Ch10V16ContextLabels.splitHasNoSharedLabel`
- `Ch10V16ContextLabels.contextualFamilyCanAgree`

ブラウザ観測のためプロセス終了コードは未取得。合成模型の単体検査であり、独立CI、KuuOS全体、原典の哲学的命題を認証するものではない。

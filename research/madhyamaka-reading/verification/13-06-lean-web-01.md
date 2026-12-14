# 13.06 — Lean Web単体検査

2026-12-15 JST。[Lean Web](https://live.lean-lang.org/) MathlibDemo、Lean v4.37.0-rc2。ソースの貼付後にエディタからコピーし完全一致を確認。EOF 49:0、All Messages 5 info・0 warning・0 error。

- Source: `lean/Ch13V6DirectedChange.lean` (1682 UTF-8 bytes)
- Git blob: `98df309c231e4ae69f91c1d80d01c822de7d3e15`
- SHA-256: `feebb028cf5a227001217b36b372370954bba99422bf189f3e4afa04f35f05fb`
- `same_phase_no_forward`: `[propext, Classical.choice]`
- `different_phase_not_enough`: `[propext, Classical.choice]`
- `same_label_with_forward`: `[propext, Classical.choice]`
- `same_label_without_forward`: `[propext, Classical.choice]`
- `allowed_without_receipt`: `[propext, Classical.choice]`

ブラウザの単体検査で、終了コード・プロジェクト全体のCI・空OS本番への組込みは未観測。

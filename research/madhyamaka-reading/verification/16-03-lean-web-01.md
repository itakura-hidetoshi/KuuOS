# 16.03 — Lean Web 単体検査

2026-12-16 JST。Lean Web v4.37.0-rc2 の MathlibDemo.lean。途中で決定可能性の診断および公理依存・警告を観測し、途中版を採用せず、明示的な Bool の証明に置換した。最終版は All Messages 情報5件のみ、警告・エラーなし、5定理とも公理依存なし。エディタの実バイトを[掲載版](../lean/Ch16V03.lean)と照合、UTF-8 1414 bytes。SHA-256 `f55f4898df76ab657324dff34a02bd8efbe2ac3da60a9cad9a5dc0e1cfad8683`、Git blob `abd91cc8520b95518803df15ce7285bbfcfae1be`。

- `MMK163.endpoints_can_be_exclusive`
- `MMK163.gap_and_overlap_fail`
- `MMK163.same_endpoints_distinct_middle`
- `MMK163.view_cannot_certify_middle`
- `MMK163.complete_trace_requires_middle`

ブラウザ検査のみ。CLI終了コード、別runner、GitHub CIなし。合成状態の証明に限り、中論の哲学的結論の証明ではない。

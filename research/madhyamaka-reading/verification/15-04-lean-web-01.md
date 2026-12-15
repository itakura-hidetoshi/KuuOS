# 15.04 Lean Web 型検査 01

- 2026-12-15 JST。実ブラウザの Lean Web、Latest Mathlib with Lean v4.37.0-rc2、MathlibDemo.lean。
- 初回（講評前）：770 B、blob 5e46f1edf33e058b11c3ecaad003deb5253b413d、SHA-256 339e98e8d3c69856d5c480fc5b4494009b9e2d2993a1a9b997df6b434f728a61、3 info・0 warning・0 error、3定理に公理依存なし。
- 最終（講評後）：[検査対象](../lean/Ch15V4Coverage.lean)。エディタ全選択コピーが入力内容と完全一致。1,704 UTF-8 B、LF、最終LFあり。
- Git blob: `882caea4603d358b73dbe4ce7b653b6fa79cb808`。SHA-256: `77c15aafac9bcd6d2b36cf0ad78df845e62a7a2b101940e822be5bef04ed3100`。
- All Messages: 6 info、0 warning、0 error。各 `#print axioms` の依存公理は空。
- `MMK15V4.denyWithinCoverage`：公理依存なし。
- `MMK15V4.noCoverageCounterexample`：公理依存なし。
- `MMK15V4.conjunctionSufficiencyNotCoverage`：公理依存なし。
- `MMK15V4.disjunctionSufficiencyNotCoverage`：公理依存なし。
- `MMK15V4.denialIffDoubleNegatedCoverage`：公理依存なし。
- `MMK15V4.coverageWithDecidableCases`：公理依存なし。
- CLI終了コードなし。講評側の実行および別runner認証はなし。リポジトリ全体や原典の証明ではない。

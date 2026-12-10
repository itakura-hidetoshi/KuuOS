# 06.02 Lean Web 検査

- 2026-12-10 JST。公式 [Lean Web](https://live.lean-lang.org/) の Latest Mathlib / Lean v4.37.0-rc2。
- 対象 [Ch06V02SupportAndTrigger.lean](../lean/Ch06V02SupportAndTrigger.lean)、UTF-8、最終LF込み90行、2,839 bytes。エディタから読み戻した実バイトと照合。
- SHA-256: `c3d0489f126187a7cda5d81ffc28ac21314098be267003ed94f0eb48cd73936c`。Git blob: `3e28db375729a11bbc6f7e4401a987071c4cc46c`。
- EOF `MathlibDemo.lean:91:0`。All Messages は情報9、警告0、エラー0。実際に次の各宣言で出力された結果は `does not depend on any axioms`。
  - `Ch06V02.ascription_needs_support`
  - `Ch06V02.no_ascription_without_support`
  - `Ch06V02.trigger_without_support`
  - `Ch06V02.trigger_without_ascription`
  - `Ch06V02.support_not_sufficient`
  - `Ch06V02.person_before_role`
  - `Ch06V02.circular_precondition_requires_episode`
  - `Ch06V02.attribution_only_permits_unsupported_occurrence`
  - `Ch06V02.occurrence_impossible_under_explicit_support_rule`
- ブラウザ内の検査であり、OS終了コード・独立CIは取得していない。合成の支持条件と反例のみ。文献解釈・因果理論の認証ではない。

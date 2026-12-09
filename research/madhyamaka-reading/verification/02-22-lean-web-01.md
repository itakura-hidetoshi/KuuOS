# 02.22 合成模型の実Lean検査

- 日時：2026-12-09 09時台 JST。
- [Ch02V22AttributionProvenance.lean](../lean/Ch02V22AttributionProvenance.lean)、UTF-8、LF、77行 / 2768バイト。Git blob `9cc8f14b4e3da0cce96e0644b3e915999a21ef4d`、SHA-256 `b2ea0da960e6798492ec7938df93e4b0683f7950e2efa25c474f900ebba831d3`。
- [Lean Web](https://live.lean-lang.org/)、Latest Mathlib / Lean v4.37.0-rc2。エディタ全バッファをコピーし、掲載候補と実バイト照合。Infoview末尾は MathlibDemo.lean:78:0、All Messagesは情報8、警告0、エラー0。
- 初稿（blob `4be2e5facfc96f690fe4bcfc7bf88298c469f5e8`）は予約語の使用で構文エラー、依存宣言未成立。識別子だけ修正した次稿では来歴の六定理を検査成功（blob `b0df7c824c476a61bbaed5246666797c77fd734c`）。講評を反映し、別の二時点模型の二定理を追加して最終稿全体を再検査した。
- `#print axioms` は全八定理で公理非依存（名前空間 Madhyamaka.Ch02V22）：
  - `no_prior_role_but_ordinary_attribution`
  - `prior_role_requirement_excludes_this_case`
  - `same_event_and_root`
  - `return_adds_no_listed_root`
  - `same_event_not_second_root`
  - `mismatched_events_block`
  - `matching_different_listed_roots`
  - `different_roots_cannot_fix_wrong_event`
- ブラウザでの合成模型の型検査と公理表示。退出コード、正本固定ツールチェーン、別runner独立CIは未観測。古典の解釈、現実の因果、認証権限を証明したものではない。

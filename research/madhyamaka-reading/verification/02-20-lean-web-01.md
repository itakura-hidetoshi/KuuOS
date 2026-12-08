# 02.20 合成模型の実Lean検査

- 日時：2026-12-09 07時台 JST。
- 対象：[Ch02V20ScopedDependence.lean](../lean/Ch02V20ScopedDependence.lean)。UTF-8、LF、70行、2580バイト。
- Git blob `6f917ac4f98d4a6e44bc459ea825ebd35f350a2f`、SHA-256 `e8b656629dc248fca18b47c01943238c6f5e43b9950e44521164f2efcb5ae9bf`。
- [Lean Web](https://live.lean-lang.org/) の Latest Mathlib / Lean v4.37.0-rc2。入力後に全バッファをコピーして照合。Infoviewの末尾位置は MathlibDemo.lean:71:0。All Messagesは情報7、エラー0、警告0。
- 各 `#print axioms` の表示（Madhyamaka.Ch02V20 以下）は公理依存なし：
  - `cut_exact`
  - `cut_same_pair`
  - `cut_alternative`
  - `cut_other_actor`
  - `clear_no_current_role`
  - `clear_keeps_person_and_history`
  - `distinct_but_dependence_in_scope`
- ブラウザ上の型検査・公理表示であり、CLI終了コード、正本リポジトリ固定版での互換性、別runnerの独立CIは未確認。検査範囲は合成模型だけであり、原典の解釈や現実の権限には及ばない。

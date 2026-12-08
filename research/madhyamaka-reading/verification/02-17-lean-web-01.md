# 02.17 Lean Web 検査記録 01

- 実行日：2026-12-09 JST。環境：[Lean Web](https://live.lean-lang.org/)、Latest Mathlib、Lean v4.37.0-rc2。
- 対象：[Ch02V17Succession.lean](../lean/Ch02V17Succession.lean)、82行、2,936 UTF-8バイト、Git blob `06b665c3af19c86ed4a11464235bf0691e9077a7`。
- エディターから全量を読み戻した入力と掲載用ファイルの SHA-256 が一致：`6968dc68b4b3e04747bf65bb97ad1cafe0c261f71c1aaabaebe21eca8ab2dd4a`。
- 終端は `MathlibDemo.lean:83:0`。All Messages は情報7件のみ（74–80行、全7定理の `#print axioms` が依存なし）。エラー・警告は表示されなかった。プロセス終了コードはブラウザで観測不可。CI・別runner検査なし。
- 初版では三状態の判定をパターン照合で定義した一つの定理に `propext`・`Classical.choice` が表示された。最終版では報告構成子の等式に置き換えた。講評後に全候補経路を横切る切断条件を加え、七定理を再検査した。
- 検査対象は合成模型。史料解釈、実世界の因果、報告の真正性は認証していない。

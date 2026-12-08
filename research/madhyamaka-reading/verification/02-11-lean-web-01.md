# 02.11｜Lean Web 検査記録 01

- 検査日：2026-12-08 JST。
- 入力：[`lean/Ch02V11ScopedPriority.lean`](../lean/Ch02V11ScopedPriority.lean)。66行、2,513 bytes、UTF-8/LF、末尾改行あり。
- Git blob: `2253fea7adf1f4fcd543f85d97b18fa1bbb19d88`
- SHA-256: `370dc55f23dde4fa53bae5688f2a232c1828e9c99c8a8367cf70bff06ccb43d8`
- 入力照合：エディタへ貼り付けた後に全選択・コピーし直し、一致とSHA-256を確認。
- 実行：Lean Web の Latest Mathlib with Lean v4.37.0-rc2。エディタの型検査とInfoviewの All Messages を観測。CLI終了コードは取得していない（null）。
- 観測結果：情報メッセージ5、エラー・警告なし。次の全5宣言の `#print axioms` はいずれも依存公理なし。

- `Madhyamaka.Ch02V11.before_first_act_no_same_role`
- `Madhyamaka.Ch02V11.act_establishes_role_now`
- `Madhyamaka.Ch02V11.earlier_person_and_other_role_not_same_role`
- `Madhyamaka.Ch02V11.earlier_report_can_share_event`

- `Madhyamaka.Ch02V11.history_does_not_entail_current_activity`

初稿は4定理・公理依存なし（SHA-256 `1aec0fd736392898859f465c3b7c09dbaac4f0831a5e764f91e9a780d6c9cd7c`）。講評を受け、履歴的成立と現在の作用を分離し、反例を加えて再検査した。掲載入力は修正版。

この実行は単独の合成モデルのみ。リポジトリ固定Leanでのビルド、独立CI、原典の解釈、現実の事象・記録・権限を認証したものではない。

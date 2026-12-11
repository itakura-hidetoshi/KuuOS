# 07.27 合成Leanモデルの検査

- 実行：Lean Web、Latest Mathlib with Lean v4.37.0-rc2、単体ファイル。CLIの終了値なし。
- 先行草案では `EndsAt` の仮定全体への書き換えが2件失敗。連言から得た等式を直接合成する形に修正し再検査した。
- 修正版：EOF 69:0、All Messagesは情報7、警告0、エラー0。各 `#print axioms` は依存公理なし。
- エディタ実内容のコピーと提出ファイルの文字列を一致確認。UTF-8 2547バイト、LF 68個。SHA-256 `2f05283eb5f86cb86fcc144d5b634e6f85d50547f4ad9db6a6382a26a22818cd`、Git blob `9b3bdd6f28f79d7b2d72f65b72f2cebfbf1060ba`。
- 検査範囲：合成状態遷移。KuuOS本体、歴史資料の妥当性、青目の論証または形而上学の証明ではない。

- `ends_requires_source`
- `absent_through_blocks_end`
- `ended_and_no_restart_blocks_another_end`
- `same_snapshot_distinct_histories`
- `progress_before_end_can_overlap_unfinished`
- `same_target_distinct_episodes_can_end`
- `absence_of_stay_does_not_supply_end`

## 二諦 DO v6　限定調査から再判定へ

v7.12 の既存評価に v5 の probeIff・executionIff を適用。従来の execution_candidate は経路の候補として保持し、実行資格は execution_eligible で明示する。外部効果は実行しない。

- 行為の semantic_subject_id が移行先。代用の場合は substitute_for_subject_id に元の対象を指定する。相手の権限を流用しない。
- 既存の評価権限に加え、限定読取には two_truths_plan_read_allowed・source_choice_packet_read_allowed・samvrti_input_read_allowed の明示的な true が必要。入力の発行は上流の責務。調査は同じ runtime_root のローカル読取に限る。
- v7.11 の観測処理を共有し、元の二諦パケットと初回スナップショットを照合。対象の保留状態に応じ、呼出し全体で最大1回再読。非対象、既知世界、スキーマ、方針の変化を拒否する。既存の有限離散降下で局所被覆、重なり、全体の復元を検査。代用には両側の降下と再比較の許可が必要。
- 行為と方針を固定したまま権限を入力ファイルから再読し、fresh、失効、対象世界、行為範囲、リース、適合性を再検査。初回・再読のダイジェスト、試行数、結果を probe_reentry に記録する。権限発行元の真正性は上流の前提。資格判定はその時点の入力に限定する。
- 既存 Lean 正本・依存・ルートに変更なし。v5 R2 で認証した3,348件の Differential.lean と今回の Python 実測からの生成物が完全一致。追加の時系列テストは実行系の回帰検査。任意の Python 実行の形式証明は主張しない。
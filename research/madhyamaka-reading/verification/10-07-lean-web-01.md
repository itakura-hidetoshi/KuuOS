# 10.07 — Lean Web 単体検査 01

- 対象：[Ch10V07GroundingProfile.lean](../lean/Ch10V07GroundingProfile.lean)。UTF-8、1,809 B、LF 54。Git blob `52e58ba8d514e9975abb23f56683a8b8ade447e1`、SHA-256 `b65e8f90c230350867de7ce9f833ed2f629cd2c4bc5bbf2c75dcddc1ab61ebae`。
- 実行：Lean Web、Latest Mathlib、Lean `v4.37.0-rc2`。入力ソースをエディタからコピーして照合。 `Lean Web MathlibDemo.lean EOF 55:0; All Messages 6 info, 0 warning, 0 error`。
- 公理：以下の全6定理で `does not depend on any axioms` を個別観測。
- `Ch10V07GroundingProfile.reached_transport`
- `Ch10V07GroundingProfile.live_results_agree`
- `Ch10V07GroundingProfile.no_standalone_shared_bridge`
- `Ch10V07GroundingProfile.target_reached_directly`
- `Ch10V07GroundingProfile.shared_activation_not_delivery`
- `Ch10V07GroundingProfile.matching_live_link_without_bridge`

初回の合成ソースは予約語 `from` を束縛変数にしたため構文エラーが出て、後続エラーと `sorryAx` の表示を伴った（5エラー、初回入力SHA-256 `18ab86d3c2fd993afbfcfea3cc30df1bfb2b1b45b655da1c7e2f48594be6769a`、不採用）。束縛名を改め、上記の最終バイトで再実行・再照合した。明示的な `sorry` は追加していない。講評が別に例示したコードは今回の検査対象ではない。

判定はこのファイルのブラウザでの実行結果。CLI終了コード、別runner、正本toolchain、CIは未観測。原典の解釈、相互依存の生成機構、火の物理、空性の証明ではない。

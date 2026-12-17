# 17.23 Lean単体検査

2026-12-17 JST、Lean Web（Latest Mathlib with Lean v4.37.0）。講評反映後の最初の検査で積の証明構文に2エラー。修復後、エディタの読み戻し内容と入力が一致。最終診断は情報11件、エラー・警告なし。

- UTF-8、3,170 bytes、SHA-256: `97b3e66c78d982186ee3e7b67bc04b6bf2636a6ec8ba3540ea4fa6fe63b59955`、Git blob: `de9682e13f8dd8032b9edacb818a45f11d425b8b`。
- `missing_actor_holds`: `propext`、`Classical.choice`。
- `missing_link_holds`: `propext`、`Classical.choice`。
- `false_link_rejects`: `propext`、`Classical.choice`。
- `wrong_actor_rejects`: `propext`、`Classical.choice`。
- `direct_with_both`: `propext`、`Classical.choice`。
- `same_effect_different_direct`: `propext`、`Classical.choice`。
- `planned_not_executed`: 公理なし。
- `affected_without_performing`: `propext`。
- `no_record_compatible_with_performance`: 公理なし。
- `assumed_prior_existence_not_enough`: 公理なし。
- `preparation_requires_open_outcome`: 公理なし。

終了コードはブラウザで未観測。独立CI、正本環境ビルド、本番実行は未実施。

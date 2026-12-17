# 17.27 Lean単体検査

2026-12-17 JST。Lean Web（Latest Mathlib with Lean v4.37.0）で講評反映後のソースを検査。読み戻し内容と入力は一致。情報7件、エラー・警告なし。

- UTF-8、1,975 bytes、SHA-256: `355d0d8c54616b0562fcdabd24292400dee04e25e73ffa539d7ba1cd34ce2d67`、Git blob: `9a4a900e43c094b743c6a6b4bfcb665185c93997`。
- `same_effect_distinct_cause`: 公理なし。
- `infer_with_alternative_excluded`: 公理なし。
- `identifies_without_independence`: 公理なし。
- `missing_alternative_is_not_exclusion`: `propext`、`Classical.choice`。
- `missing_result_cannot_attribute`: `propext`、`Classical.choice`。
- `past_not_present`: 公理なし。
- `unlisted_route_defeats_inference`: 公理なし。

終了コード未観測。独立CI・正本環境ビルド・本番実行は未実施。

# 21.1 Lean Web 検査（2026-12-19 JST）

講評を反映したソースを Latest Mathlib with Lean v4.38.0-rc1 / MathlibDemo.lean で検査。エディタコピー一致、All Messages は情報8・エラー0・警告0。以下は公理依存なし。

- `exclude_under_coverage`
- `order_without_simultaneity`
- `simultaneity_without_same_subject`
- `same_subject_does_not_imply_forward_order`
- `same_key_and_order_without_certified_lineage`
- `non_simultaneity_without_same_subject`
- `present_conditions_need_not_match`
- `time_observation_does_not_supply_independent_ground`

対象 `lean/Ch21V01.lean`、2372 UTF-8 bytes、blob `f4b161b8df558e01a97239fbc393ab9e7c6d9ef2`、SHA-256 `60c25ddf401faed053e7bf6c85bc4f22847dc852555e053caf200894d2293e14`。ブラウザ単体検査。シェル終了コード、固定CI、実世界の因果認証なし。

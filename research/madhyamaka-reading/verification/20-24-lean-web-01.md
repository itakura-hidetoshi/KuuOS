# 20.24 Lean Web 検査（2026-12-19 JST）

講評前の7定理版に続き、講評後の8定理版を Lean Web Latest Mathlib with Lean v4.38.0-rc1 / MathlibDemo.lean で検査した。エディタコピーと投入ソースが一致。All Messages は情報8、エラー0、警告0。以下は公理依存なし。

- `no_scoped_fruit_under_coverage`
- `scoped_complement_exclusions_compatible`
- `unscoped_complement_exclusions_conflict`
- `no_attribution_of_no_fruit`
- `configuration_without_fruit`
- `unobserved_fruit_possible`
- `same_observation_different_fruit`
- `one_branch_failure_does_not_supply_other`

対象は `lean/Ch20V24.lean`、2040 UTF-8 bytes、blob `3ff22e8d1e2462161fb3e34514f19057d1918ddb`、SHA-256 `6c54271619e8bea4fa81c8e4f0e0e41efe6bc4b2c67416333eb779b061d90c33`。ブラウザ単体検査であり、シェル終了コード・固定CI・実世界因果の認証は取得していない。

# 20.23 Lean Web 検査（2026-12-19 JST）

講評後の改訂版を Lean Web の Latest Mathlib with Lean v4.38.0-rc1 / MathlibDemo.lean で検査。中間版では未知の補題名が1件あり、Boolean の場合分けと等式で置換。最終版のエディタコピーは投入ソースと一致。All Messages は情報8、エラー0、警告0。以下は公理依存なし。

- `unformed_cannot_act`
- `new_self_formation_excluded`
- `no_effect_with_self_formation_bridge`
- `conventional_effect_without_self_formation`
- `same_inputs_different_assembly`
- `role_requires_configuration`
- `assembly_does_not_enable_rule`
- `ordered_external_formation_witness`

対象は `lean/Ch20V23.lean`、2652 UTF-8 bytes、blob `245f6d702b256649decde0c86bd747791a47b907`、SHA-256 `77b48af1376680d7941ffe804a36fbf4dfd58d77d817a1b843e3617b9a91fdf0`。ブラウザ単体検査であり、シェル終了コード、固定プロジェクト版CI、教説や実世界の因果の認証は取得していない。

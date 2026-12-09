# T1564-04-01 実行検査

- 2026-12-09 JST。Lean Web (https://live.lean-lang.org/)、Latest Mathlib、Lean v4.37.0-rc2。
- 対象 [Ch04V01MaterialRole.lean](../lean/Ch04V01MaterialRole.lean)、UTF-8 2776 bytes、Git blob cc3763d3a074ddd66a511be9c85d879505425014、SHA-256 54a08fa04159af9e7db68f0ebc756b6b2ca3f9b2cb4f6112cd0c4befbdb72c69。エディタ全文のコピーと Git hash-object、SHA-256 を照合。
- 終点 MathlibDemo.lean:74:0、全メッセージは情報7・警告0・エラー0。CLI終了コードは観測なし。
- `no_cloth_without_material`：依存公理なし。
- `no_realized_role_without_whole`：依存公理なし。
- `role_iff_whole_here`：依存公理なし。
- `material_can_precede_role`：依存公理なし。
- `no_observation_can_coexist_with_whole`：依存公理なし。
- `role_requires_its_own_whole`：依存公理なし。
- `final_parts_do_not_determine_earlier_contribution`：依存公理なし。

最初の合成六定理を検査後、査読に従って時点・素材・布を索引とする二履歴の反例を追加し、全七定理を再検査した。検査は本合成ファイルのみで、KuuOS 本番の設定やCI、龍樹・青目の主張全体を認証していない。

# 18.6 Lean Web 検査（2026-12-18 JST）

- 実行：Lean Web editor / MathlibDemo.lean / All Messages。Lean v4.37.0。
- ソース：[Ch18V06.lean](../lean/Ch18V06.lean)、4,822 bytes。
- SHA-256: `845c0418d14e14e51b4e4b76ad2ac53214da8f15acd664c35a5a82a718e6b181`
- Git blob: `66432ed858f73ed05d22c53948c05ee2bf92c9e6`
- 最初の多分岐定義では propext と Classical.choice が出力された。直接再帰子ではコード生成診断が出たため、型検査専用の表と明示して noncomputable とした。その後に講評分を加えて再検査した。
- 最終エディタの再読取が入力と完全一致。All Messages は次の12件のみ。エラー・警告なし。CLI終了コード・独立CI・実運用は未取得／未実施。

- `MMK18V06.fit_does_not_check_both_commitment_flags`: 公理依存なし
- `MMK18V06.intrinsic_self_under_explicit_bridge`: 公理依存なし
- `MMK18V06.same_fit_and_wording_allow_different_effects`: 公理依存なし
- `MMK18V06.same_effect_and_wording_do_not_identify_speaker`: 公理依存なし
- `MMK18V06.fitting_effective_wording_need_not_entail_intrinsic_self`: 公理依存なし
- `MMK18V06.same_wording_can_fail_after_transfer`: 公理依存なし
- `MMK18V06.different_wordings_need_not_change_commitments`: 公理依存なし
- `MMK18V06.self_wording_does_not_force_intrinsic_self`: 公理依存なし
- `MMK18V06.nonself_wording_does_not_force_intrinsic_nonself`: 公理依存なし
- `MMK18V06.neither_wording_does_not_force_a_third_substrate`: 公理依存なし
- `MMK18V06.same_wording_fits_distinct_aims`: 公理依存なし
- `MMK18V06.matched_assertion_and_denial_conflict`: 公理依存なし

# 03.01 合成模型の実Lean検査

- 2026年12月9日 13時台 JST。[Leanソース](../lean/Ch03V01ChannelScope.lean) UTF-8/LF 109行・4288バイト、Git blob `28faed3b7ce581a83e40936f082187e4f68a4797`、SHA-256 `3a9dc8758537582cc56e1c4fb9eebd7fb67380e5f7b84f9c7bf837ca03114d34`。全バッファ再取得と独立の掲載用ソース指紋照合を実施。
- [Lean Web](https://live.lean-lang.org/) Latest Mathlib / Lean v4.37.0-rc2。四定理を検査した後、同一標本による循環の例を二定理追加。最後に同一個物の別側面と、直接観測・推論の併存を二定理追加。最終 EOF `MathlibDemo.lean:110:0`。All Messages は情報8、警告0、エラー0。
- 名前空間 `Madhyamaka.Ch03V01` の `#print axioms` は以下すべて公理非依存。
  - `same_availability_different_direct`
  - `no_direct_ear_form`
  - `mediated_report_not_direct`
  - `missing_record_compatible_with_both`
  - `sample_scope_accepts_its_own_sample`
  - `empty_sample_does_not_forbid_later_seeing`
  - `one_object_has_two_compatible_aspects`
  - `inference_and_direct_can_coexist`
- CLI終了コード、正本固定版、別runnerの独立CIは未観測。古典や実認識の検証ではない。

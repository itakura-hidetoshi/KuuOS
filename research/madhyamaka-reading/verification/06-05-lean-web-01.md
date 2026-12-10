# 06.05 — Lean Web 検査記録 01

- 観測日：2026-12-10 JST
- [Lean Web](https://live.lean-lang.org/) Latest Mathlib (Lean v4.37.0-rc2)。再コピーで入力と一致。
- [最終ソース](../lean/Ch06V05DifferenceAndConditions.lean) UTF-8 2072 バイト、LF 64、Git blob `2eb094632ee6c326caaf96027cb36fa31711dcc5`、SHA-256 `b6fcea8e3be265030c2845e7497a0c95b84faec7a6bee1e98eeb2de96a2b1c71`。
- 初回は二名称の反例の組の構文の誤りで行42にエラー2件、該当宣言に sorryAx 診断。証明項を括弧で囲んで修正し、以下は再検査した最終版のみ。末尾 65:0、情報8件、警告・エラー0件。

- `Madhyamaka.Ch06V05.join_requires_difference` — does not depend on any axioms
- `Madhyamaka.Ch06V05.join_requires_gate` — does not depend on any axioms
- `Madhyamaka.Ch06V05.same_endpoint_not_joined` — does not depend on any axioms
- `Madhyamaka.Ch06V05.difference_not_sufficient` — does not depend on any axioms
- `Madhyamaka.Ch06V05.far_with_gate_joins` — does not depend on any axioms
- `Madhyamaka.Ch06V05.near_without_gate_does_not_join` — does not depend on any axioms
- `Madhyamaka.Ch06V05.two_labels_do_not_force_two_referents` — does not depend on any axioms
- `Madhyamaka.Ch06V05.difference_suffices_without_partner_existence` — does not depend on any axioms

Lean Web の診断観測。CLI終了コード、独立CI、KuuOS固定ツールチェーンによる検証は取得していない。実世界や『中論』の主張の証明ではない。

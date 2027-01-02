# 27.22 実Lean検査（第435回）
2027-01-02 10:00 JST回。公式 Lean 4.30.0-rc2 (3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc)、配布アーカイブ SHA-256 照合成功。
- source commit: 6e7f7091c8329b4fec1b9cc4f08bdd96ef6b2f66
- blob: f1a0485f78be69abb811e286988b6dbd8897edb4
- SHA-256: cf71e147a969518f3b80e871d145daa3eddf6f1f5e931d7bc0e90fe452b1cd20
- invocation: lean -DwarningAsError=true Ch27V22.lean
- exit: 0; 48定理、{"none":19,"propext":18,"propext+Quot.sound":11}。新規公理・sorry・native_decide なし。
- 補助 JS 6時点全条件・点火列、初期状態の合成例：{"checks":180486,"fail":0,"traces":8192,"firstStop":4032,"restarts":7737,"recoverNoIgnite":10272,"tagAmbig":1,"diffRule":15474,"missingAmbig":3}。実灯火・輪廻・空OS本体の動作認証ではない。
```text
"4.30.0-rc2"
'Madhyamaka.Ch27V22.live_initial' does not depend on any axioms
'Madhyamaka.Ch27V22.live_succ' does not depend on any axioms
'Madhyamaka.Ch27V22.live_requires_previous' depends on axioms: [propext]
'Madhyamaka.Ch27V22.live_requires_condition' depends on axioms: [propext]
'Madhyamaka.Ch27V22.maintained' depends on axioms: [propext]
'Madhyamaka.Ch27V22.lack_stops' depends on axioms: [propext]
'Madhyamaka.Ch27V22.stopped_stays_stopped' depends on axioms: [propext]
'Madhyamaka.Ch27V22.live_prefix_iff' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V22.all_live' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V22.initial_false' depends on axioms: [propext]
'Madhyamaka.Ch27V22.earlier_stop' depends on axioms: [propext]
'Madhyamaka.Ch27V22.stopped_even_after_recovery' depends on axioms: [propext]
'Madhyamaka.Ch27V22.first_lack' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V22.two_conditions' depends on axioms: [propext]
'Madhyamaka.Ch27V22.fuel_not_enough' depends on axioms: [propext]
'Madhyamaka.Ch27V22.air_not_enough' depends on axioms: [propext]
'Madhyamaka.Ch27V22.joint_support_requires_initial' does not depend on any axioms
'Madhyamaka.Ch27V22.relight_without_ignition' does not depend on any axioms
'Madhyamaka.Ch27V22.relight_equiv' depends on axioms: [propext]
'Madhyamaka.Ch27V22.ignite_required_after_extinction' depends on axioms: [propext]
'Madhyamaka.Ch27V22.ignite_not_enough' does not depend on any axioms
'Madhyamaka.Ch27V22.support_without_ignition_not_restart' does not depend on any axioms
'Madhyamaka.Ch27V22.restart_possible' does not depend on any axioms
'Madhyamaka.Ch27V22.maintained_or_relight_same_result' does not depend on any axioms
'Madhyamaka.Ch27V22.maintained_restart_different_tag' does not depend on any axioms
'Madhyamaka.Ch27V22.tag_sound' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V22.sourceTag_maintenance' depends on axioms: [propext]
'Madhyamaka.Ch27V22.sourceTag_restart' depends on axioms: [propext]
'Madhyamaka.Ch27V22.missing_not_false' depends on axioms: [propext]
'Madhyamaka.Ch27V22.missing_both_possible' does not depend on any axioms
'Madhyamaka.Ch27V22.missing_forecast_conflict' does not depend on any axioms
'Madhyamaka.Ch27V22.shared_prefix' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V22.finite_window_same' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V22.future_diff' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V22.finite_history_both_futures' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V22.distinct_successive_token' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V22.same_role_all_tokens' does not depend on any axioms
'Madhyamaka.Ch27V22.every_token_new_but_function_stable' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V22.actual_allowed' depends on axioms: [propext]
'Madhyamaka.Ch27V22.allowed_not_actual' depends on axioms: [propext]
'Madhyamaka.Ch27V22.single_loss_not_joint_loss' does not depend on any axioms
'Madhyamaka.Ch27V22.both_loss' does not depend on any axioms
'Madhyamaka.Ch27V22.factorization_not_causal_identity' does not depend on any axioms
'Madhyamaka.Ch27V22.linked_tokens' does not depend on any axioms
'Madhyamaka.Ch27V22.equal_role_not_linked' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch27V22.same_tokens_different_relations' does not depend on any axioms
'Madhyamaka.Ch27V22.restart_rule_difference' does not depend on any axioms
'Madhyamaka.Ch27V22.rules_agree_without_ignition' does not depend on any axioms
EXIT=0
f1a0485f78be69abb811e286988b6dbd8897edb4
cf71e147a969518f3b80e871d145daa3eddf6f1f5e931d7bc0e90fe452b1cd20  Ch27V22.lean

```

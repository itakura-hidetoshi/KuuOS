# 25.9 復旧後直接Lean検査
2026-12-31 12:14 JST。環境再接続成功。固定Lean 4.30.0-rc2 (3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc)、公式アーカイブSHA256一致。候補の初回実行はquiet_implies_no_seed の Nat.add_succ rewrite不一致で失敗。結合律を用いた証明に修正し、命題・定義は不変。再実行 exit0 49定理（30公理なし、17 propext、2 propext/Quot.sound）、sorryAxなし。commit 55cb4fae345f4be139966fc466dc4ed94c97e4be、blob 7e2ebc5475c83d0c53911af2651eb955d52f8571、SHA256 af2ec1195f441cc1ed65519a987e2495750b835be4944ba5237ec5435f41a512。初回候補と障害記録は保持。

```text
"4.30.0-rc2"
'Madhyamaka.Ch25V09.step_seed' depends on axioms: [propext]
'Madhyamaka.Ch25V09.step_no_seed' depends on axioms: [propext]
'Madhyamaka.Ch25V09.step_cut' depends on axioms: [propext]
'Madhyamaka.Ch25V09.step_inactive' depends on axioms: [propext]
'Madhyamaka.Ch25V09.step_persist' depends on axioms: [propext]
'Madhyamaka.Ch25V09.step_support_not_necessary' does not depend on any axioms
'Madhyamaka.Ch25V09.step_support_not_sufficient' does not depend on any axioms
'Madhyamaka.Ch25V09.cut_no_seed' depends on axioms: [propext]
'Madhyamaka.Ch25V09.cut_seed_survives' depends on axioms: [propext]
'Madhyamaka.Ch25V09.no_seed_support_persists' does not depend on any axioms
'Madhyamaka.Ch25V09.inactive_reopen_no_seed' does not depend on any axioms
'Madhyamaka.Ch25V09.inactive_new_seed' does not depend on any axioms
'Madhyamaka.Ch25V09.step_false_iff' does not depend on any axioms
'Madhyamaka.Ch25V09.step_true_iff' does not depend on any axioms
'Madhyamaka.Ch25V09.quiet_seed_false' does not depend on any axioms
'Madhyamaka.Ch25V09.quiet_active_support_false' does not depend on any axioms
'Madhyamaka.Ch25V09.run_zero' does not depend on any axioms
'Madhyamaka.Ch25V09.run_succ' does not depend on any axioms
'Madhyamaka.Ch25V09.run_cut' depends on axioms: [propext]
'Madhyamaka.Ch25V09.run_seed' depends on axioms: [propext]
'Madhyamaka.Ch25V09.run_absent_next' depends on axioms: [propext]
'Madhyamaka.Ch25V09.cut_one' depends on axioms: [propext]
'Madhyamaka.Ch25V09.quiet_from_absence' depends on axioms: [propext]
'Madhyamaka.Ch25V09.quiet_implies_absence' does not depend on any axioms
'Madhyamaka.Ch25V09.quiet_implies_no_seed' does not depend on any axioms
'Madhyamaka.Ch25V09.quiet_iff' depends on axioms: [propext]
'Madhyamaka.Ch25V09.cut_stable' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V09.seed_prevents_quiet' does not depend on any axioms
'Madhyamaka.Ch25V09.no_seed_no_initial' depends on axioms: [propext]
'Madhyamaka.Ch25V09.stopped' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch25V09.cut_then_relapse0' does not depend on any axioms
'Madhyamaka.Ch25V09.cut_then_relapse1' does not depend on any axioms
'Madhyamaka.Ch25V09.cut_then_relapse_not_quiet' does not depend on any axioms
'Madhyamaka.Ch25V09.quiet_with_support_reopen' depends on axioms: [propext]
'Madhyamaka.Ch25V09.no_seed_from_active_not_quiet' does not depend on any axioms
'Madhyamaka.Ch25V09.same_absence_two_histories' does not depend on any axioms
'Madhyamaka.Ch25V09.different_initial_histories' does not depend on any axioms
'Madhyamaka.Ch25V09.same_next_different_support' does not depend on any axioms
'Madhyamaka.Ch25V09.no_next_classifier' does not depend on any axioms
'Madhyamaka.Ch25V09.obs_absent_actual' does not depend on any axioms
'Madhyamaka.Ch25V09.obs_absent_hidden' does not depend on any axioms
'Madhyamaka.Ch25V09.obs_faithful' depends on axioms: [propext]
'Madhyamaka.Ch25V09.obs_not_faithful' does not depend on any axioms
'Madhyamaka.Ch25V09.no_observation_classifier' does not depend on any axioms
'Madhyamaka.Ch25V09.visible_absence' depends on axioms: [propext]
'Madhyamaka.Ch25V09.attempt_without_cut' does not depend on any axioms
'Madhyamaka.Ch25V09.cut_without_attempt' does not depend on any axioms
'Madhyamaka.Ch25V09.real_cut_not_sufficient_for_stop' does not depend on any axioms
'Madhyamaka.Ch25V09.real_cut_no_seed' does not depend on any axioms
EXIT=0
7e2ebc5475c83d0c53911af2651eb955d52f8571
af2ec1195f441cc1ed65519a987e2495750b835be4944ba5237ec5435f41a512  Ch25V09.lean
```

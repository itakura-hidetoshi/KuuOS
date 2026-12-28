# 23.23 Lean CLI 01

- 2026-12-29 JST; Lean official v4.30.0-rc2, build 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc. Official linux tar.zst SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 verified OK.
- Source commit `f4a69338d49509f3d60101dd5f311a913db018af`, blob `584ffddc143730194aa51593c551b0d4a9ea7c2b`, SHA256 `ca185cfb2a738f2fb86832a699e682b2172d3573fd3d5c0dd8a7e8e3cf264436`.
- Initial compile exit 0, one unnecessarySimpa warning at line58; changed simpa to simp and recompiled. Final actual exit 0; no warnings or errors. 47 theorem declarations, 42 axiom-free, 2 propext, 3 propext+Quot.sound. No sorry/admit/native_decide/new axioms. CI not invoked; no separate runner certification claimed.
- Independent finite enumeration (JS, not Lean proof/production runtime): `{"states":8,"chains":2046,"checks":24572,"schedules":4088,"over":3056,"under":1032,"alt":16,"latch":8,"restart":64,"missing":64,"errors":0}`. For each length 1–10 all initial words, t=0..n+2, compare shifted zero-prefix formula. 3-bit state, all schedules of length 0–8, actual enabled update count; alternative, latch, restart and mask tests. Scope as reading.

Final output:
```text
"4.30.0-rc2"
'Madhyamaka.Ch23V23.root_update' does not depend on any axioms
'Madhyamaka.Ch23V23.mid_update' does not depend on any axioms
'Madhyamaka.Ch23V23.tail_update' does not depend on any axioms
'Madhyamaka.Ch23V23.stop_one' does not depend on any axioms
'Madhyamaka.Ch23V23.stop_two' does not depend on any axioms
'Madhyamaka.Ch23V23.stop_three' does not depend on any axioms
'Madhyamaka.Ch23V23.zero_fixed' does not depend on any axioms
'Madhyamaka.Ch23V23.full_fixed' does not depend on any axioms
'Madhyamaka.Ch23V23.distinct_residual' does not depend on any axioms
'Madhyamaka.Ch23V23.second_residual' does not depend on any axioms
'Madhyamaka.Ch23V23.eventual_zero' does not depend on any axioms
'Madhyamaka.Ch23V23.zero_after_restart' does not depend on any axioms
'Madhyamaka.Ch23V23.restart_three' does not depend on any axioms
'Madhyamaka.Ch23V23.stop_not_invertible' does not depend on any axioms
'Madhyamaka.Ch23V23.no_previous_decoder' does not depend on any axioms
'Madhyamaka.Ch23V23.alternative_survives' does not depend on any axioms
'Madhyamaka.Ch23V23.alternative_creates' does not depend on any axioms
'Madhyamaka.Ch23V23.same_snapshot_different_intervention' does not depend on any axioms
'Madhyamaka.Ch23V23.no_alternative_needed' depends on axioms: [propext]
'Madhyamaka.Ch23V23.latch_survives' does not depend on any axioms
'Madhyamaka.Ch23V23.latch_zero_fixed' does not depend on any axioms
'Madhyamaka.Ch23V23.skip_retains' does not depend on any axioms
'Madhyamaka.Ch23V23.no_update_not_cleared' does not depend on any axioms
'Madhyamaka.Ch23V23.root_zero_not_tail_zero' does not depend on any axioms
'Madhyamaka.Ch23V23.tail_zero_not_root_zero' does not depend on any axioms
'Madhyamaka.Ch23V23.chain_after' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch23V23.chain_finite_clear' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch23V23.chain_delay' does not depend on any axioms
'Madhyamaka.Ch23V23.chain_sharp' does not depend on any axioms
'Madhyamaka.Ch23V23.seen_false' does not depend on any axioms
'Madhyamaka.Ch23V23.unknown_not_false' does not depend on any axioms
'Madhyamaka.Ch23V23.missing_equal' does not depend on any axioms
'Madhyamaka.Ch23V23.missing_no_decoder' does not depend on any axioms
'Madhyamaka.Ch23V23.observed_tail_not_determining_root' does not depend on any axioms
'Madhyamaka.Ch23V23.no_root_decoder' does not depend on any axioms
'Madhyamaka.Ch23V23.gated_enabled' does not depend on any axioms
'Madhyamaka.Ch23V23.gated_blocked' does not depend on any axioms
'Madhyamaka.Ch23V23.run_step_commute' does not depend on any axioms
'Madhyamaka.Ch23V23.scheduled_equals_enabled' depends on axioms: [propext]
'Madhyamaka.Ch23V23.three_enabled_stop' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Ch23V23.three_ticks_not_enough' does not depend on any axioms
'Madhyamaka.Ch23V23.same_endpoints_hidden_enabled' does not depend on any axioms
'Madhyamaka.Ch23V23.distinct_enabled_histories' does not depend on any axioms
'Madhyamaka.Ch23V23.no_schedule_count_decoder' does not depend on any axioms
'Madhyamaka.Ch23V23.already_clamped_two' does not depend on any axioms
'Madhyamaka.Ch23V23.same_initial_distinct_stop' does not depend on any axioms
'Madhyamaka.Ch23V23.no_universal_response_from_snapshot' does not depend on any axioms
EXIT=0
584ffddc143730194aa51593c551b0d4a9ea7c2b
ca185cfb2a738f2fb86832a699e682b2172d3573fd3d5c0dd8a7e8e3cf264436  Ch23V23.lean
```

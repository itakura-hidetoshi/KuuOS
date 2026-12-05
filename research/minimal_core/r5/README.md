# KuuOS Minimal Core R5 — original store ledger trace boundary

Research-only additive candidate, 2026-12-05 JST. Parent R4: `bee2ddbf74ab071d0d3dd311fcd0a3e567826288`; fixed upstream runtime source: `20bff292bf132a629ebcb754409552e14dbb9aa6`, tree `5a2ece3fc3c556c5e0387e015ef69db4539d5d07`. The independently observed main was `b9471d869fe43c46b0ebbc3715fe7123f0ee9206` at the start of this turn. No change to canonical runtime, Lean bodies, pins or public import roots.

## Scope

Use R3's exact constructor-image check, then the full original store ledger entries (not digest-only history). R5 generalizes the non-effect ObserveOS audit to the original ObserveOS, VerifyOS and LearnOS stores. Verify original event constructor image, application result, predecessor and result digests, commit index, append-only state history, immutable source bindings, and the full snapshot image. Independently detectable errors in records after a missing prefix remain BLOCKED; incomplete material is NO_DATA and must not discharge unresolved debt. Accepted paths are single committed cycles of these three fixed kernels, not arbitrary missions. Keep historical source corrective/reobservation debts open even when LearnOS records HOLD. There is no automatic execution, current-cycle activation, R2 receipt issuance, authority upgrade, truth claim, or Lean refinement theorem. Authentic issuer, external evidence, and store tip/capture remain distinct unresolved obligations. This is a stricter structural audit profile, not a claim of general semantic impossibility or completeness.

## Original-source observations

At the fixed source, each store writes full `event` in `*-ledger.jsonl`. Native `_recover_unlocked` checks row digest, predecessor chain, and replayed state digest. `recover(require_snapshot_match=True)` compares the snapshot's digest field against the reconstructed state's digest, not all snapshot fields. Native recovery returns the reconstructed state; the proposed counterexample does NOT claim it returns forged snapshot content. The original store recovery loop also does not compare `commit_index` to the enumeration index. R5 tests the stronger snapshot/record correspondence without modifying the original store. `run_original_store_replay.py` checks the original runtime tree via the unchanged R3 Git-object copier, adds nine fixed entry-blob checks, executes only original local synthetic fixture executors, and audits Observe -> Verify -> Learn using actual original committed store packets. The audit itself never runs ActOS invoke. The runner probes both observations using copies of temporary stores, not live state. Original full checkout execution is separate from the local synthetic tests. No real host/network/clinical/legal authority is implied.

## Evidence before research publication

- R3 manifest: 31 entries rechecked; 113/113 unit tests passed (11.397 s). R4's 30 tests are prior recorded local results, not rerun in this local turn; the research CI is intended to rerun them.
- R5 first/second/final synthetic unit tests: 26, 27, 28 respectively, all passed. Original integration runner parses and refuses without opt-in or the fixed Git object database. Local DNS cannot resolve GitHub, and the original pinned Git object database is not present here. Native fixture observations and planned counts are NOT local measured successes.
- The dedicated branch-only, read-only GitHub Actions workflow is intended to run R3/R4/R5 regressions, the actual original six-edge constructor check, and original store trace replay in a network namespace without host/network credentials. Actual workflow result must be read from its exact-HEAD jobs; this README is a pre-run record. The fixture plan has 16 complete paths (4 Observe, 4 Verify, 8 Learn), 84 accepted transitions, 16 missing-suffix controls and six native recovery comparisons. A full pass would still be bounded to synthetic fixture evidence, not a production certification.

Run in the research checkout:

```sh
cd research/minimal_core/r5
sha256sum -c SHA256SUMS
python3 -W error::ResourceWarning -m unittest -v
python3 -I run_original_store_replay.py --repo /path/to/full/local/checkout --run-original-fixtures
```

The last command requires an already materialized exact pinned Git object tree, explicit fixture opt-in and a network-disabled environment. No new Lean theorem, direct Lean, actual Lean MCP, independent proof CI or merge is claimed. The prior unelaborated Lean candidates remain isolated. Further work: authenticated capture of externally anchored store tips and binding to the durable R2 admission layer, plus upstream Wa/replan path trace replay. Preserve the original separation of structural checks and semantic/formal certification.

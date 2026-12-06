# KuuOS Minimal Core — isolated R1 prototype with follow-up tightening

## Scope and status

- Source reading pinned to `itakura-hidetoshi/KuuOS@20bff292bf132a629ebcb754409552e14dbb9aa6` (tree `5a2ece3fc3c556c5e0387e015ef69db4539d5d07`), not a claim about later main.
- Original repository, Lean files, kernels, workflows, and configuration were not modified. No CI was started. No real host operation was dispatched.
- `minimal_core.py`: independent Python reference monitor (single cycle, selected candidate, at most one local effect reservation; non-effectful plan can be staged but is not executed). Not imported into KuuOS. `submit(expected_tip, receipt_ref)` admits only a trusted store's receipt. It distinguishes committed history and all attempts, keeps unresolved obligations and prior counterevidence, reserves single-use authorization before any hypothetical dispatch. It does not implement actual tool dispatch, durable storage, cross-process CAS, a production authentication system, actual license revocation, real receipt verification, full replan/repair/reobservation/activation, all Wa/Plan paths, or full KuuOS schema/refinement.
- `test_minimal_core.py`: synthetic fixtures. The exhaustive grids are finite checks of the prototype's specified conditions, not tests of original WaOS/VerifyOS or proofs. The capability reservation test runs 40 submissions in a single Python process; it does not guarantee distributed exactly-once effects. The clock and issuer roles are simulated. `license_valid`, `approval_valid` and evidence-quality/independence flags are trusted-adapter assertions, not external proofs. Python objects and private methods do not create a security boundary; deployable designs need a separate authenticated, access-controlled process and store. Receipt digest checks integrity, not authenticity; the resolver's authentic registration is assumed. `NO_DATA` and `BLOCKED` do not themselves produce external effects. Attempts are append-only in memory only. Unknown host outcomes cannot be retried as new effects. A definitive no-effect reconciliation path is outside this model.
- `source_probe.py`: manual transcription of the original ActOS validator body, type helpers and constants, and ObserveOS constructor precondition prefix (function name/return annotation adapted to the isolated prefix). The input is synthetic. Source fragment probe is not a complete original module import, and transcript bytes are not independently hash-verified against Git blob. It demonstrates the differing conditions within the transcribed source, not a production exploit or a measured pass of `audit_handoff`.
- `MinimalCoreCandidate.lean`: candidate formalization of abstract phase and trace rules, with proposed proof terms, not elaborated or kernel-checked. No Lean toolchain is installed here, and exact-HEAD CI is not executed. No claim of Lean certification, no proof of Python, no runtime refinement proof. The abstract model collapses non-endorsement routes and abstracts trusted Wa gate outputs and actual authority; its conclusions are scoped to generated `Edge` and `ValidTrace` objects. Neither the file nor the Python model is a certified replacement for any existing source.

## Reproduce (Python 3.10+; stdlib only)

```sh
python3 -m unittest -v
python3 source_probe.py
```

Original 31-test run: `initial_test_output.txt`.
Final run with 4 additional tests: `test_output.txt`.
Source fragment witness: `source_probe_output.json`.
The final source hashes in `SHA256SUMS` attest only to the local delivered files, not the GitHub source or formal proof certification.

## Pinned source references

- `docs/KUUOS_LEAN_PYTHON_LINEAGE_HANDOFF_v0_2.md`
- `runtime/kuuos_lean_python_contract_bridge_v0_1.py`
- `runtime/kuuos_lean_python_lineage_handoff_v0_2.py`
- `runtime/kuuos_act_os_kernel_v0_1.py` (156–205, 322–365, 610–653)
- `runtime/kuuos_act_os_types_v0_1.py`
- `runtime/kuuos_belief_os_types_v0_1.py`
- `runtime/kuuos_observe_os_kernel_v0_1.py` (164–190, 262–334)
- `runtime/kuuos_verify_os_kernel_v0_1.py` (55–257)
- `runtime/kuuos_learn_os_kernel_v0_1.py` (73–217, 462–541)
- `runtime/kuuos_decision_os_wa_kernel_v0_3.py` (148–381, 509–563)
- `runtime/kuuos_plan_os_state_v0_1.py` (33–147)
- `formal/KUOS/ObserveOS/EffectGroundedObservationV0_1.lean`
- `formal/KUOS/VerifyOS/EvidenceBoundVerificationV0_1.lean`
- `formal/KUOS/LearnOS/FutureOnlyEvidenceLearningV0_1.lean`
- `formal/KUOS/DecisionOS/WaRelationalHarmonyV0_3.lean`
- `formal/KUOS/PlanOS/ReplanBoundSynthesisV0_1.lean`

Next proof obligations: compile the independent Lean candidate with canonical pinned Lean/mathlib; strengthen scope-indexed receipt correspondence; connect the original constructors and validators, not reimplement their semantics; independently test real fixtures and self-consistent altered receipts; formalize revocation/freshness and atomic invocation/recovery separately from pure phase checking; prove refinement of accepted runtime transitions into the abstract model.

# KuuOS Minimal Core R3 — typed constructor-image adapter

2026-12-05 JST. Research candidate, read-only with respect to KuuOS.

## Source and evidence boundary

* Reference revision: `itakura-hidetoshi/KuuOS@20bff292bf132a629ebcb754409552e14dbb9aa6`, tree `5a2ece3fc3c556c5e0387e015ef69db4539d5d07` (R1 fixed reference, not a new assertion about main). R3 read pinned files by GitHub MCP. No GitHub mutation or CI launch; no real external host call.
* All R2 archive contents, including its README and manifest, are preserved. The 13 file hashes in `SHA256SUMS` were rechecked. R2 tests reran 69/69 in 8.582 seconds (`r2_replay.log`). New R3 final local tests: 113/113 in 12.591 seconds, i.e. R2 69 plus 44 new (31 synthetic adapter logic tests, 6 source-fragment tests, 7 runner tests). Warnings configured as errors for ResourceWarning. Finite tests are not a formal proof.
* The local environment has no pinned repository Git object database, cannot resolve raw.githubusercontent.com by DNS, and has no Lean/lake executable. Source bytes were obtained for a specific ObserveOS fragment and the original ObserveOS type file via MCP transfer. A raw web-access attempt failed; it was not used as source evidence. The full original repository integration is **NO_DATA**, not PASS. The previously proposed Lean candidates are preserved but not elaborated or certified. No new Lean certificate is claimed.

## R3 design: constructor image before durable admission

`audit_initial(InitRequest(...), backend)` is a separate read-only structural audit, not a signer or a replacement of R1/R2. It takes immutable canonical JSON bytes for the source and target states, independently supplied constructor arguments, and (only for Wa->Plan) activation receipt. In production the arguments, expected scope and source must be bound to a trusted request outside the LLM; the adapter does not establish authenticity by itself. Every result has `admission_status=NO_DATA` and `authority_granted=False`. PASS only describes the executed structural checks. No actual R2 signing/registration integration was performed.

Registered initial-state edges:

| Edge | Original target constructor |
|---|---|
| DecisionOS -> PluralDecisionOS | build_initial_plural_state |
| PluralDecisionOS -> WaOS | build_initial_wa_state |
| WaOS -> PlanOS | build_replan_wa_activation_receipt + build_initial_plan_state |
| ActOS -> ObserveOS | build_initial_observe_state |
| ObserveOS -> VerifyOS | build_initial_verify_state |
| VerifyOS -> LearnOS | build_initial_learn_state |

Direct DecisionOS->PlanOS stays unsupported NO_DATA; it is not a usable admission path. R2 still rejects attempts to bypass its required sequence. The adapter uses both original state validators (when run with a genuine original backend), validates source commitment and time order, reconstructs the exact initial target by invoking the original constructor with the independent arguments, and checks entire canonical bytes. It reuses the existing v0.2 bridge in its three registered directions when actually available. Without that bridge the fragment-only/synthetic scope is explicitly labeled and the missing check remains an obligation. Advanced targets are NO_DATA for this initial-image audit: they need actual transition replay from the initial state, not just matching lineage fields. Both validators run on freshly parsed independent objects; post-call mutation and target mismatch are checked. The wrapper's canonical encoding is an additional strict JSON serialization constraint (no duplicate keys, NaN, implicit tuple/object conversion); it is not a replacement for original state digests.

Wa->Plan: regenerate the whole activation receipt using the original Wa builder, then regenerate the whole initial Plan state. Source and activation timestamps must precede or equal the requested plan creation time. This catches an activation receipt with self-consistent digest but fields differing from the canonical constructor image (e.g. `route`), subject to the genuine backend. It DOES NOT authenticate actual mission-cycle state or replan receipt merely from supplied digest strings. Real replan/scoping evidence is an outstanding obligation. The synthetic adapter test does not establish that the existing original Plan constructor accepts a specific forged receipt; the original-source fixture runner includes a negative case, unexecuted here.

Why not translate straight into R1? The original Plural constructor accepts a separate lineage_id and copies admissible options, and its later adjudication can select based on the plural process; R1 fixed a single selected option across the abstract edge. Wa original evaluates float intervals; R1 used integer percentages. No rounding or forced equality is introduced in R3. This preserves the real constructor's domain better, but not a proof of global maximality; immutable JSON, initial-only scope and time checks are deliberate additional restrictions. The source and target provenance remain conditional on trusted storage. No new root, kernel or policy was installed.

## Observed local source-fragment execution

`source_fragments/observe_manifest.json` identifies actual source transfer from MCP:

* `runtime/kuuos_observe_os_types_v0_1.py` full file Git blob `2bed5ca44ad3de69daa0ac0d2cc3c462ea30c0c9`, byte SHA-1 `fa01da0779a0c128b031db3373382ec97965543a`. Recomputed Git blob SHA matches.
* `runtime/kuuos_observe_os_kernel_v0_1.py` lines 164–334 (complete build_initial_observe_state and validate_observe_state), parent blob `670b205f975149cacc3d6a82c3f27edcded8c4ca`, excerpt SHA-1 `cc8269e5734daac2631ddcdc5220cad8ae4306ac`. The excerpt hash was calculated from the full MCP response, then rechecked locally. It does not attest to the entire locally absent kernel.
* `source_fragment_backend.py` uses original type file with its dependency import replaced by R1-transcribed canonical_json/sha, original Observe functions unmodified, the R1 transcription of Act validator, and a shim for the host receipt digest/version/status. The host hash formula and version/status were inspected in the actual v0.17 host adapter type file and v0.11 dependency; the full dependency chain was not imported. The inputs are synthetic, not the repository's real fixture execution. The full original v0.2 audit is NOT executed in this fragment backend. No real host receipt/authenticity claim follows from a constructed state.

Six fragment tests passed:
1. Original complete Observe constructor generates a state both validators accept; new adapter reconstructs its full initial state.
2. Delete nested host receipt and recompute Act and Observe state digests; **both validators return []**, but reconstruction rejects `source_host_receipt_missing`.
3. Alter nested receipt and recompute its own digest plus Act digest, without updating the bound receipt digest; reconstruction rejects `source_host_receipt_binding_mismatch`.
4. Add a noninitial observation_scope to target and recompute its digest; original Observe validator returns [], but full reconstruction rejects `target_not_constructor_image`.
5. Remove verification debt and reseal target; rejected.
6. Even a structurally valid synthetic host receipt yields admission_status NO_DATA and no authority.

This improves on R1 prefix probe by executing the actual complete Observe constructor and validator in an isolated fragment namespace. No claim is made that arbitrary original bridge inputs would be accepted; original bridge has not been imported or run here. Source fragments were also read for other edges, but no local exact constructor execution for those five edges is asserted.

## Optional original integration runner (UNEXECUTED on canonical KuuOS)

`run_original_integration.py` prepares an isolated fresh runtime subtree from Git objects of the pinned commit, verifies tree and 18 MCP-observed entry blob SHAs and rehashes all copied tracked runtime blobs, excluding mutable working tree and untracked files. It refuses symlink/submodule entries, wrong tree, wrong entry blobs, existing destination. The copy procedure is tested with a *synthetic local Git repository*, not KuuOS. It then uses the original source fixtures and original backend for six initial-state directions, expecting 11 positive cases (four upstream/Act cases plus four observation verdicts plus three verification verdicts) and 13 negative cases. Original fixtures include `fixture.success` synthetic local host registry, not real host operations. This runner requires a complete local pinned Git object DB, and must be run in an explicitly isolated network-disabled environment; `-I` alone is not an OS sandbox. The runner has not been validated against the actual repository dependency closure; additional imports or fixture assumptions may require repair. No actual host dispatch can be authorized by the adapter.

Reproduction (from extracted archive):

```
sha256sum -c SHA256SUMS
sha256sum -c SHA256SUMS_R3
python3 -W error::ResourceWarning -m unittest -v
# ONLY in a separate network-disabled environment with a verified local repository:
python3 -I run_original_integration.py --repo /path/to/local/KuuOS --run-original-fixtures
```

Observed failure log `first_runner_isolated_failure.txt`: initial -I runner could not import its own adapter. Fixed explicit artifact import path and added two CLI regression tests. `original_runner_preflight.txt` records actual NO_DATA because local fixed checkout unavailable. `original_runner_no_optin.txt` records NO_DATA without explicit fixture execution. `r3_first_test_output.txt` is initial 37 added tests, `r3_test_output.txt` is final 113 tests. These logs are local evidence, not signed CI/Lean receipts.

## Next necessary work (R4)

1. Run all six edges in a genuine pinned original Python checkout, preserve all fixture outputs and failures; no claim of CI success until observed. Add replay from initial to committed state with original event payloads and source-store receipts, and check append-only history/parent bindings. Do not call an effectful invoke builder in replay.
2. Resolve trusted mission-cycle/replan and host receipt sources; connect authenticated adapter receipts to R2 without double-checking arbitrary scores or inferring authority from a digest. Guard time-of-check/time-of-use; require externally anchored history and exact runtime version.
3. Formally specify constructor-image relation plus transition replay and use actual proof-producing refinement evidence; distinguish source theorem facts from runtime and external fact claims. Direct Decision->Plan remains unsupported. No learning activation or external dispatch is included.

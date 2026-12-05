# KuuOS Minimal Core R4 — ObserveOS transition-image audit

2026-12-05 JST. Additive research candidate. Parent publication: `d880a95199150c9f39b5eb21094fcbf486181fb2` (R1–R3). Reference canonical source remains `20bff292bf132a629ebcb754409552e14dbb9aa6`, tree `5a2ece3fc3c556c5e0387e015ef69db4539d5d07`. Current main was separately observed at `b9471d869fe43c46b0ebbc3715fe7123f0ee9206` before the research branch publication; neither main nor existing public roots, runtime or formal sources were changed.

## Boundary

R4 checks the constructor image (R3), then exact canonical event packets, original application-result packets, and the final state image along the committed ObserveOS path. It binds the original state and event identity, version/schema, predecessor digest, monotone time, event index, history prefix, result digest, preserved ActOS/host/mission lineage, and outstanding verification debt. A missing original event payload is NO_DATA, even if a state history includes its digest. Known final-state validator errors or a contradiction in the observed prefix remain BLOCKED even when a suffix is missing. Rejected/replayed attempts are not new accepted-path events. The observed prefix and outstanding obligations are explicit.

This is NOT a production receipt issuer, and `admission_status=NO_DATA` and `authority_granted=False` are unconditional. It never calls ActOS invoke builders or host execution. Reconstructing an internally consistent path does not prove the external evidence is authentic, prove truth, establish source-store commitment, or confer execution authority. Event and result originals are assumed independently collected for any production use; synthetic test data are not external observations. The implementation deliberately checks one fixed ObserveOS path only; other OS trace edges are NO_DATA. No R2 signing or persistent integration was performed. No new Lean proof is claimed.

## Exact source and dependencies

`kuuos_observe_os_kernel_v0_1.py.source` is the entire unchanged 31,921-byte Python source obtained via GitHub MCP at the reference commit. Its recomputed Git blob SHA-1 equals `670b205f975149cacc3d6a82c3f27edcded8c4ca`. The original ObserveOS type module and constructor/validator excerpt are checked by the unchanged R3 loader in `../r3/`. The full kernel's runtime import nodes are omitted during execution; those names are supplied by that R3 loader (original Observe types, transcribed Act validator, JSON/hash and host receipt dependency shims). The actual original event constructor, payload normalization, transition and validator function bodies are executed. The entire original import/dependency graph, original persistent OS stores and v0.2 bridge were NOT executed. Local inputs are synthetic. This is an isolated source-derived regression, not canonical integration certification or independent CI. The `.source` extension keeps this read-only copy outside normal import/validation roots.

## Observed results

R3: 31 manifest entries rechecked; 113 local unit tests passed again (see `r3_hash_recheck_R4.txt`, `r3_replay_R4.log`). R4 first run: 25/25 local tests passed (0.852 s). R4 final run: 30/30 local tests passed (0.996 s). Total 143 local tests across R3 and R4, not one full-repository test invocation. Four observation verdicts each replay six transitions; comparison remains distinct from verification and the latter debt is preserved. Negative cases include missing originals, reordered/duplicate events, rehashed event payload substitution, stale predecessor, low-quality directional comparison, result substitution and resealed final state. A validator-accepted final state with an injected baseline fails full trace reconstruction; a known prefix contradiction remains blocked despite missing suffix. The initial and final logs are retained. No direct Lean, actual Lean MCP, independent CI, actual host operation, or formal refinement has run in this stage.

Run from the published tree:

```sh
cd research/minimal_core/r3
sha256sum -c SHA256SUMS_R3
python3 -W error::ResourceWarning -m unittest -v
cd ../r4
sha256sum -c SHA256SUMS
python3 -W error::ResourceWarning -m unittest -v
```

Next obligation: execute the exact original checkout's full fixture integration and replay all other eligible OS paths using original event/store evidence; preserve the Wa/replan boundary and never re-execute host effects. Connect trusted runtime receipt provenance to R2 without equating a structural audit to proof or permission. The prior R1/R2 Lean candidates remain unelaborated research candidates, outside public import roots. Any further formal work requires the existing prior-proof recall and certification process.

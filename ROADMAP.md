# KuuOS / 空OS — Research Roadmap

**Recorded canonical snapshot: 10 December 2026 (JST); formal native-series naming update: 11 December 2026 (JST).**

The native integration series is **KuuOS Central Core Native (空OS中枢核)**. [Central Core Native naming and compatibility](docs/KUUOS_CENTRAL_CORE_NATIVE_NAMING_v1.md) defines the name, relationship to Minimal Core, and retained source/receipt identities. The baseline and other research tracks below keep their original recorded scope.

[README](README.md) · [Fourfold Core](docs/KUOS_FOURFOLD_CORE_v0_1.md) · [Core Charter](docs/KUOS_CORE_CHARTER_v0_1.md) · [Previous roadmap](https://github.com/itakura-hidetoshi/KuuOS/blob/3e0bc24ba290fc0d199380ba114ad2d24d9914d9/ROADMAP.md)

This roadmap covers the independent mathematical foundation, concrete presentations, native operating architecture, CodeAI, VerifyOS and reproducible research. These are complementary tracks; the order does not suspend any ongoing work.

## 0. Baseline and evidence discipline

- Canonical main: [`3e0bc24ba290fc0d199380ba114ad2d24d9914d9`](https://github.com/itakura-hidetoshi/KuuOS/commit/3e0bc24ba290fc0d199380ba114ad2d24d9914d9), tree `4a1dd87de7f80854febcc8a648da2bb5f9e81de2`.
- Pinned Lean v4.30.0-rc2 and mathlib `5450b53e5ddc75d46418fabb605edbf36bd0beb6`.
- [Protected Lean 4.31 PR #1558](https://github.com/itakura-hidetoshi/KuuOS/pull/1558) remains Draft / Open and validation-only.
- At that recorded snapshot, Qi v6.63 R3 and Native v0.22 R36 (historical Minimal Core Native lineage, now named Central Core Native) were merged. CodeAI R117 R3 and VerifyOS v0.25 remain draft integration proposals.

| State | Meaning |
| --- | --- |
| Canonical / merged | Source is adopted at an identified revision, not a guarantee of all runtime behavior. |
| Checked in scope | The specified direct Lean, runtime or evidence checks succeeded. |
| Independently checked | A separate runner checked the specified source, environment and evidence. |
| Refuted in scope | The exact negation is proved or an explicit counterexample established; other routes are not automatically excluded. |
| HOLD / NO_DATA | Required evidence is missing or applicability has not been established. This is not a proof of impossibility. |

Philosophical interpretation, mathematical proof, empirical observation, implementation behavior and authorization are distinct. `Preference ⇏ Descent ⇏ Authority`. Preserve exact original values, conditions and histories. A certified result cannot silently move to a different context.

This revision re-observes source, merge and workflow metadata through GitHub MCP and reads selected implementation and theorem sources. It does not claim to rerun Lean, the full archive-byte audit, or all historical experiments.

## A. Fourfold foundations, independent strict Kuu and Living Engi Cycle

**Objective:** study explicit structures associated with emptiness, dependent origination, two truths and the middle way, without claiming a proof of philosophical doctrine.

| Source | Established mathematical scope | Research direction |
| --- | --- | --- |
| [Kuu.Presentation](formal/Kuu/Presentation.lean) | Quiver, parallel-path relations, exact quotient criterion and unique observer descent. | Preserve original source and distinguish replacement from observational agreement. |
| [Kuu.Strict](formal/Kuu/Strict.lean) | Genuine functors and natural transformations, strict two-dimensional interchange and descent. | Extend typed comparisons without assuming global strict 3- or n-category coherence. |
| [ScopedGluing](formal/Kuu/LivingEngi/ScopedGluing.lean) | Exact ordinary-function gluing and overlap obstruction. | Additional explicit covers, relative data and obstruction criteria. |
| [SourceAwareOverlapDescentCriterion](formal/Kuu/LivingEngi/SourceAwareOverlapDescentCriterion.lean) | Source gluing iff observed gluing plus overlap-fiber faithfulness. | Quantify exactly which original data and history an observer loses. |
| [FrameTransport](formal/Kuu/LivingEngi/FrameTransport.lean) | Supplied frames give transport in the stated trivializable model. | Genuine non-flat and higher compatibility obligations. |
| [ConditionedBhava](formal/Kuu/LivingEngi/ConditionedBhava.lean) | Source-retaining snapshots and future-only revision. | Context changes and revision lineage. |
| [BirthAuthorization](formal/Kuu/LivingEngi/BirthAuthorization.lean) | Typed separation of generation, admission, authorization and effect evidence. | Composition without manufacturing authorization witnesses. |
| [HistoryFeedbackRepair](formal/Kuu/LivingEngi/HistoryFeedbackRepair.lean) | Finite history-sensitive kernel and scoped future repair. | Qualified learning and feedback in larger explicit models. |

Strict Kuu starts from declared replacement, not prior Gray evaluation, exchange phase, charge or reconstruction conditions. Retained proved KUOS mathematics remains live with its original hypotheses; independence of Kuu is not retirement of prior proofs. The [public aggregate](formal/KuuOSFormal.lean) is canonical; [KuuOSStrict](formal/KuuOSStrict.lean) is an internal import aggregate. Public-root inclusion, source existence and dedicated module certification are distinct.

**Acceptance:** exact original types, source values, support and transformation history; explicit local compatibility, descent conditions and retained obstruction. Do not equate a representation with its receiver or infer general formal or empirical dynamics from a finite example.

## B. General dependent origination and higher mathematics

**Objective:** develop source-preserving relationships between presentations, actual endpoints, incidence, localization, transport, coherence and descent.

Higher dependent origination [draft #3555](https://github.com/itakura-hidetoshi/KuuOS/pull/3555) remains unmerged. Its historical [v1.35](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/45343467773) and [v1.70](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/45343469142) checks succeeded in scope; [v1.73](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/45343467763) failed. No whole-branch admission follows. [#3548](https://github.com/itakura-hidetoshi/KuuOS/pull/3548) remains a validation-only lineage in the prior record.

Next: review typed Duskin transport, whiskering, coherence, exact endpoints, Type-(A/B/C) scaling and right lifting properties. Reuse the independent strict Kuu calculus where its conditions apply, preserve genuine non-strict comparison witnesses where required, and investigate residual higher descent without identifying convenient shadows with original sources. Retrieve prior proofs across all relevant families before proposing a new result. General higher hyperdescent, arbitrary geometric higher-cell realization and global proof-relevant strictification remain open.

## C. Concrete presentations: Qi, Yin–Yang, five phases, mandala, C60 and F112

These are distinct typed mathematical presentations, not interchangeable names or the exclusive foundation of dependent origination. Qi development is part of KuuOS itself.

### C1. Historical bridges

The original sources retain their hypotheses and evidence:

- [Qi v5.99 original-source bridge](formal/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeOriginalSourceBridgeV5_99.lean) ([#3631](https://github.com/itakura-hidetoshi/KuuOS/pull/3631)).
- [North C60/K5 boundary bridge](formal/Kuu/F112/PolygonNativeC60NorthK5GaugeBoundaryBridge.lean) ([#3632](https://github.com/itakura-hidetoshi/KuuOS/pull/3632)), [triple-gauge bridge](formal/Kuu/F112/PolygonNativeC60NorthWuxingK5TripleGaugeBridge.lean) ([#3633](https://github.com/itakura-hidetoshi/KuuOS/pull/3633)), [original F45 five-stage construction](formal/Kuu/F112/PolygonNativeC60NorthWuxingK5ActualFiveStageGauge.lean) ([#3636](https://github.com/itakura-hidetoshi/KuuOS/pull/3636)).
- [Public-root #3635](https://github.com/itakura-hidetoshi/KuuOS/pull/3635) and [phase–sector #3637](https://github.com/itakura-hidetoshi/KuuOS/pull/3637) remain draft/open. A historical dedicated check does not certify a new test-merge tree.

### C2. Integrated C60/Qi frontier

| Stage | Source / admission | Scoped achievement |
| --- | --- | --- |
| v6.00–v6.07 | [#3672](https://github.com/itakura-hidetoshi/KuuOS/pull/3672), [#3681](https://github.com/itakura-hidetoshi/KuuOS/pull/3681) | Infinite-fiber and finite-recovery obstruction, residual coordinates, budget-constrained descent and minimum recovery observation. |
| v6.08–v6.15 | [#3682](https://github.com/itakura-hidetoshi/KuuOS/pull/3682), [v6.15 strict Kuu](formal/KUOS/Architecture/QiC60SharedEdgeStrictKuuCompletionV6_15.lean) ([#3691](https://github.com/itakura-hidetoshi/KuuOS/pull/3691)) | Actual incidence, shared-edge witnesses, typed path-category quotient, strict natural-transformation descent. Original unit/associativity obstruction retained. |
| v6.16–v6.24 | [#3692](https://github.com/itakura-hidetoshi/KuuOS/pull/3692)–[#3700](https://github.com/itakura-hidetoshi/KuuOS/pull/3700) | Typed four/five-cell comparison, whiskering, Peiffer pasting, associator obstruction, local bicategorical coherence. |
| v6.25–v6.42 | [#3701](https://github.com/itakura-hidetoshi/KuuOS/pull/3701)–[#3718](https://github.com/itakura-hidetoshi/KuuOS/pull/3718) | Selected incidence limits, strict cones, Hom descent, horizontal coherence and strict bicategory constructions. |
| v6.43–v6.53 | [v6.51 localization](formal/KUOS/Architecture/QiC60SharedEdgeNonStrictLocalizationV6_51.lean), [v6.53 Hom descent](formal/KUOS/Architecture/QiC60SharedEdgeArbitraryNonStrictHomDescentV6_53.lean) ([#3731](https://github.com/itakura-hidetoshi/KuuOS/pull/3731)) | Pseudofunctors, strong transformations, modifications and exact-compatible non-strict cone descent with explicit boundary transport. |
| v6.55H/W–v6.58 | [#3732](https://github.com/itakura-hidetoshi/KuuOS/pull/3732)–[#3736](https://github.com/itakura-hidetoshi/KuuOS/pull/3736), [v6.56N](formal/KUOS/Architecture/QiC60NativeWitnessedHigherTransportV6_56N.lean) | Raw recovery boundary, genuine incidence witness transport and finite witnessed holonomy. |
| v6.59–v6.62 | [v6.60](formal/KUOS/Architecture/QiC60RootedTreeHolonomyV6_60.lean), [v6.61](formal/KUOS/Architecture/QiC60PhysicalFaceHolonomyV6_61.lean), [v6.62](formal/KUOS/Architecture/QiC60ExpandedFaceBoundaryV6_62.lean) | Site anchors, 89 tree arms and 179 residual arms, actual face paths and 31-face boundary elimination. |
| v6.63 R3 | [Lean](formal/KUOS/Architecture/QiC60VertexFaceCornerCoherenceV6_63.lean), [#3741](https://github.com/itakura-hidetoshi/KuuOS/pull/3741) | 180 physical vertex-face corners, 179 retained oriented comparisons; site coherence plus corner check iff finite witnessed path independence at a fixed receiver. |

The v6.63 theorem `selectedV663CornerCoherence_iff` quantifies the edge-indexed typed input, supplied step data, receiver and Boolean indices. The companion `selectedV663CornerObstruction` preserves the negation route. The finite schedule is checked in the kernel; site-local coherence is still a premise. No unconditional flatness, commutativity, premise independence, minimum total obligations, arbitrary F47 lift, or geometric five-cell realization is asserted.

Evidence: [Sandbox 48535017644](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/48535017644) and [independent 48539346297](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/48539346297) completed successfully. The integration record reports 44 declarations, 22 theorems, standard-three-axiom audits, zero errors/warnings/sorryAx and retained R1/R2 failures. Main source blob: `742e9f71a83ca022b0567db0c89ac2fea9906640`. These are scoped recorded results, not fresh Lean runs for this documentation. Recent merged Qi modules have dedicated certification; no new public-root imports are made by this revision.

**Next gates:** use the strict Kuu foundation and exact prior-proof recall, preserve actual incidence and original higher witnesses, characterize remaining coherence and obstruction beyond the fixed-receiver result, and investigate genuinely new weak-transition and higher descent obligations. Do not re-prove established results or claim universal strictification. Yin–Yang, five-phase and mandala presentations retain their independent sources; this revision does not audit every model family.

## D. Native operational architecture and WORLD

**Objective:** integrate native KuuOS components while preserving observation, memory, belief, preference, verification, planning, separately authorized action, reflection, learning and renewed observation as distinct processes.

| Interface | Acceptance goal |
| --- | --- |
| ObserveOS → MemoryOS / Plural / Wa | Exact source, context, provenance and disagreement; not summary equality alone. |
| MemoryOS → BeliefOS → DecisionOS | Conditional revisions and alternative comparison, retaining rejected and unresolved candidates. |
| DecisionOS / VerifyOS → PlanOS | Typed goals, prerequisites and blockers; choice is not execution permission. |
| PlanOS → ActOS → ObserveOS | Distinguish authorization, execution, independently observed effect, verification and update. |
| ReflectionOS / ExplanationOS | Source-grounded reasons, re-observation and correction. |
| LearnOS / Self-EvolutionOS / WORLD | Bounded future-only revision, stopping/recovery and separately admitted adoption. |

Formal interfaces: [PlanOS external grant](formal/KUOS/PlanOS/ExternalCommitAuthorizationGrantV0_45.lean), [ObserveOS effect receipt](formal/KUOS/ObserveOS/WorldHostEffectObservationReceiptV0_4.lean), [WORLD bounded supervisor](formal/KUOS/WORLD/KuuOSBoundedSelfOrganizationSupervisorV0_78.lean). Prior Lean-to-Python work includes [#3622](https://github.com/itakura-hidetoshi/KuuOS/pull/3622), [#3626](https://github.com/itakura-hidetoshi/KuuOS/pull/3626) and [#3628](https://github.com/itakura-hidetoshi/KuuOS/pull/3628); [#3629](https://github.com/itakura-hidetoshi/KuuOS/pull/3629) remains a separate draft public-root proposal in the recorded lineage. A formal receipt type does not authenticate a real external effect.

### D1. KuuOS Central Core Native v0.22 — R36 formal integration complete in scope

Central Core Native builds on Minimal Core principles and reuses existing native kernels and store formats, without inventing another database or authority system. The formal name applies to the integration series, not to a new schema, theorem authority, or release.

| Stage | Scope |
| --- | --- |
| v0.1 | Merged [#3720](https://github.com/itakura-hidetoshi/KuuOS/pull/3720): opt-in checked native store boundary. |
| v0.2 | Historical eight-store and three upper initialization edges; [#3721](https://github.com/itakura-hidetoshi/KuuOS/pull/3721) remains draft. The historical runtime source is retained by R36, not a wholesale merge of that PR. |
| R30 | Strict append-only fresh-cycle persistence and cold recovery. |
| R31 | Path-dependent native route kernel and archived candidate cycles. |
| R32 | v0.21→v0.22 source-preserving migration and bounded research resource measurement. |
| R33 | Receipt-bound native store, exact recovery and actual process interruption tests. |
| R34 | Fresh source observation, belief update, future-only learning and non-effect next research cycle. |
| R35 | Certified segment store binding terminal history and resource evidence. |
| R36 | Independently checked integrated native observation and candidate preparation; merged [#3742](https://github.com/itakura-hidetoshi/KuuOS/pull/3742). |

Primary sources: [kernel](runtime/kuuos_autonomous_mission_cycle_kernel_v0_22.py), [migration](runtime/kuuos_autonomous_mission_cycle_migration_v0_22.py), [store](runtime/kuuos_autonomous_mission_cycle_store_v0_22.py), [live continuation](runtime/kuuos_autonomous_mission_cycle_live_v0_22_r34.py), [certified segment store](runtime/kuuos_autonomous_mission_cycle_certified_segment_store_v0_22_r35.py), [R36 inspection](runtime/kuuos_autonomous_mission_cycle_native_integration_v0_22_r36.py).

Recorded evidence: [R33 independent](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/48525489230), [R34 independent](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/48531958410), [R35 independent](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/48536371107), [R36 Sandbox](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/48540124434), [R36 independent](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/48541894465), [R4 preparation](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/48548883554), [Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/48552228781).

- [R36 manifest](docs/KUUOS_MINIMAL_CORE_NATIVE_V0_22_R36_CANDIDATE.json), blob `b7a58912858de5defc2ea70c95abb360ed9d39d0`.
- R36 independent receipt SHA-256: `49e621c1c6ecbb11079ac2433fbf8d66865d2fdfa4df73d2bce4492711cc5986`.
- R4 preparation receipt SHA-256: `222653467bbf31c83b6a3a2a30d766b8f30165921ba912bd5382d85197fc489d`.
- Recorded R4 scope: 240 evidence members, 2,100 existing runtime files preserved, 95 source members plus manifest, 24 historical v0.2 regression cases. Governance completed 168/168 jobs. All 96 additions were retained without changing/deleting existing source. Formal merge tree equals the certified prospective merge tree.
- Candidate native cycle 4 and research cycle 7 describe non-effect scoped histories, not activated production cycles.

### D2. Current Native eligibility — HOLD

The manifest explicitly keeps native promotion, current native execution eligibility and production resource policy at HOLD, and execution permission, authority and production activation false. Formal code integration does not confer permission to run or act.

| Proposed gate | Required conditions (not yet certified) |
| --- | --- |
| Whole-worker resource observation and qualification | Actual worker and descendant CPU measurement, exact scope and identity binding, start/end checks, fail closed on missing/ambiguous accounting or budget overflow. Historical usage is not current admission; cooperative meters are not hard preemption. |
| Production time and resource policy | Separate logical history, current wall-clock observation, expiry, clock authority and policy. Refuse stale, rolled-back and expired context. |
| Initial lock recovery and persistence | Recover an interrupted first lock creation without adopting unknown state or overwriting evidence; separate cooperative local-writer recovery from power-loss durability and mixed/hostile writers. |
| Runtime-to-formal refinement | Exact component, source and history correspondence; cross-store and descent obligations; preserve original assumptions and prior evidence. |
| Current qualification and effect authorization | Re-observe scope, revocation, actual worker identity and resources at use; require separately authorized action and independently observed effect evidence. No automatic activation. |

Use bounded non-effect trials, real fault injection and separate-runner reconstruction. Subsequent R37–R47 research is independently checked in scoped trials, not yet merged into the R36 canonical runtime. [R47 R3 independent CI](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/48745949476) checks a diagnostic condition gate using real cgroup observations of a non-effect fixture, not a positive Native execution qualification. Expiry of one diagnostic window is not global irrevocable revocation of other windows. Keep v0.1/v0.21/v0.22 compatibility and all historical counterevidence.

### D3. Central Core Native — next integration gates

Retain R37–R47 research sources and failures; construct exact source-bound integration candidates, then Sandbox, independent CI and Governance before adoption. Next work: persistent qualification-state and cancellation semantics; binding them to the actual Native owner/worker and evidence; explicit production policy and independently authorized effect boundaries. The canonical R36 runtime and the independently checked research frontier are distinct. The current production eligibility remains HOLD.

## E. CodeAI — contextual proof reuse and obstruction-aware research

Canonical [v0.5 prior-proof kernel memory](docs/CodeAI/PRIOR_PROOF_KERNEL_MEMORY_v0_5.md) retains the v0.1–v0.5 recall/review gates in [AGENTS](AGENTS.md). Prior-proof retrieval precedes generation; memory matches and misses do not prove novelty. Distinguish necessary typed bridges, known proofs, genuine residual obligations and HOLD.

Historical research includes R7 partial type inventory, R17–R28 recursive premise and obstruction-aware search, and R73 registry/recovery checks; their exact results and limitations remain in the [prior roadmap](https://github.com/itakura-hidetoshi/KuuOS/blob/3e0bc24ba290fc0d199380ba114ad2d24d9914d9/ROADMAP.md).

**R117 R3**: [draft #3671](https://github.com/itakura-hidetoshi/KuuOS/pull/3671), fixed historical research head `c32bb43ed7f5f7021f7a647e5f95b01b89c31115`, [workflow 46573750676](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/46573750676) succeeded. The PR records 967/967 audited declarations, 868/868 complete proof terms, 17 fresh actual MCP audits, 950 exact reused receipts and 30 retained failure/interruption records. The scoped trace receipt verifies end index, checkpoint, ordered remainder, trace and the typed result relative to fixed start/fuel. The larger draft contains research and diagnostic files; historic R117 certification does not certify every file or a new main integration tree.

Next: preserve existing gates and independent evidence; review current-main integration scope before admitting research machinery; improve proof retrieval, typed applications, repair and resource costs without weakening verification. Distinguish actual model inference, authored strategies and synthetic replay. Benchmark held-out valid reuse, formally blocked routes with alternatives, and insufficient evidence; measure false exclusions, Lean-checked success, HOLD and cost under controlled budgets. No general proof-search termination, novelty from a search miss, general performance improvement, or automatic registry/action authority is claimed.

## F. VerifyOS — evidence-bound publication

Canonical [v0.17](runtime/kuuos_verifyos_lean_egress_v0_17.py) checks bounded question interpretation, signed receipts, separate-key witnesses, diverse audit, pinned Lean claim projection and fresh display replay ([CI](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/46105861375)). Keep ambiguities and HOLD rather than manufacturing claims.

- **v0.24 R2:** merged synthetic diagnostic [#3668](https://github.com/itakura-hidetoshi/KuuOS/pull/3668); [manifest](research/verifyos_v024_integration/manifest.json) binds v0.17 inputs and v0.18–v0.24 research candidates. [Dedicated workflow](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/46110701573) succeeded.
- **v0.25:** [draft #3670](https://github.com/itakura-hidetoshi/KuuOS/pull/3670), Linux same-UID Unix socket, one-shot challenge-only request, host-owned inputs and signed synthetic receipt verification. [Dedicated workflow](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/46138832983) succeeded at the candidate head. This is not current production runtime replacement.

Next: broaden explicitly typed claims, source and host trust, freshness, independent execution provenance, replay and scoped refinement. Keep synthetic/public CI fixtures separate from private data and keys. No arbitrary natural-language completeness, external truth certification, production ChatGPT interception or action authority follows.

## G. Verification infrastructure, adoption and collaboration

Verified cross-PR Lean cache reuse ([#3643](https://github.com/itakura-hidetoshi/KuuOS/pull/3643), [#3644](https://github.com/itakura-hidetoshi/KuuOS/pull/3644)) and additive lineage fallback/overlay ([#3673](https://github.com/itakura-hidetoshi/KuuOS/pull/3673), [#3674](https://github.com/itakura-hidetoshi/KuuOS/pull/3674), [#3687](https://github.com/itakura-hidetoshi/KuuOS/pull/3687)) are integrated. First-parent inheritance is conditional on exact verified source/dependency scope and ordinary validation fallback. Faster certification is not weaker certification.

1. Fix exact source, conditions, dependencies and protected branches. Recall relevant proved and refuted results before generation.
2. Generate or repair only the residual obligation. Preserve assumptions, definitions, original sources and failure history.
3. For new proofs, separately check direct Lean, actual Lean MCP, declaration-level axiom sets and the specified build/import scope. No new axioms, `sorry` or `admit`; do not weaken statements.
4. After Sandbox success, require independent CI, audit the actual artifacts and applicable public-root coverage, then Governance and exact source/test-merge/merged tree equality. Use merge commits, not squash. Protect #1558.
5. Re-observe and retain append-only evidence. Changed scope or missing cache evidence returns to normal verification; do not re-run unchanged certified work unnecessarily.

Documentation changes do not confer theorem or runtime authority. Even docs-only changes to main can affect exact-HEAD workflows; coordinate new-HEAD adoption and maintain historical receipt scope. This roadmap does not publish or re-certify a new Lean cache.

## H. Cross-domain research and publication

The [4d-mass-gap](https://github.com/itakura-hidetoshi/4d-mass-gap) project has its own theorem authority. Its [10 December theorem-branch snapshot](https://github.com/itakura-hidetoshi/4d-mass-gap/commit/c6e1312352e71ec750bef3f4227c2a058d8983c8) records Wilson finite-support comparison ([AZE](https://github.com/itakura-hidetoshi/4d-mass-gap/pull/7661)), conditional refresh and covariance decay ([AZF](https://github.com/itakura-hidetoshi/4d-mass-gap/pull/7664)), geometric separation and clustering ([AZG](https://github.com/itakura-hidetoshi/4d-mass-gap/pull/7667)), cylinder DLR thermodynamic clustering ([AZH](https://github.com/itakura-hidetoshi/4d-mass-gap/pull/7669)) and uniqueness/thermodynamic weak convergence ([AZI](https://github.com/itakura-hidetoshi/4d-mass-gap/pull/7672)). These descriptions of its recorded lattice research do not re-certify its theorems.

Energy–entropy competition, information suppression, mixing and functional inequalities are research directions. The actual hypotheses matter: finite-volume, thermodynamic and continuum limits are distinct; strong-coupling estimates cannot be transferred to weak coupling without proof. The cited results do not solve the continuum Yang–Mills existence and mass gap problem. Define comparative criteria and held-out tasks before claiming general CodeAI performance.

**Itakura, Hidetoshi.** *KuuOS: Beyond Hallucination Mitigation — Lean-checked foundations for evidence-governed AI, with an ongoing Yang–Mills mass gap case study.* Zenodo preprint v1.2, 25 November 2026. [Record](https://zenodo.org/records/24521959) · [Reported DOI](https://doi.org/10.5281/zenodo.24521959). Bibliography follows the project record; live metadata was not rechecked. Later results are not retrospectively attributed to that publication.

The long-term aim is a coherent, source-preserving, condition-dependent architecture that supports responsible conventional knowledge and operation without reification. It is not a claim of philosophical proof, universal hallucination elimination, arbitrary automatic theorem proving or unrestricted autonomous action.

**Research, authorship and design: Hidetoshi Itakura (板倉英俊).** See [LICENSE](LICENSE) and attribution notices.

Historical evidence, detailed earlier milestones and exact receipt links remain available in the [previous roadmap](https://github.com/itakura-hidetoshi/KuuOS/blob/3e0bc24ba290fc0d199380ba114ad2d24d9914d9/ROADMAP.md), [previous README](https://github.com/itakura-hidetoshi/KuuOS/blob/3e0bc24ba290fc0d199380ba114ad2d24d9914d9/README.md), [22 November roadmap](docs/history/ROADMAP-SNAPSHOT-20261122.md) and the records linked there. Preserve all original evidence and counterevidence.

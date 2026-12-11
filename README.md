# KuuOS / 空OS

**An evidence-governed AI architecture grounded in emptiness, dependent origination, two truths, and the middle way.**

KuuOS develops mathematical foundations and native operating components for condition-dependent intelligence: observation, memory, reasoning, decision, planning, action, reflection and learning without treating a representation, model, proof or decision as self-authorizing. It does not seek to eliminate probabilistic generation. It makes the conditions under which generated candidates may be used, combined, revised or acted upon explicit.

The project includes an independent strict Kuu foundation in Lean 4, concrete higher mathematics, and formally integrated native runtime components. CodeAI and VerifyOS are parts of this larger architecture, not its definition or sole objective. KuuOS is under active development; production-wide autonomous operation is not established.

[Roadmap](ROADMAP.md) · [Fourfold Core](docs/KUOS_FOURFOLD_CORE_v0_1.md) · [Core Charter](docs/KUOS_CORE_CHARTER_v0_1.md) · [Formal library](formal/) · [Governance](GOVERNANCE.md)

## Recorded baseline — 10 December 2026 (JST)

**Naming update — 11 December 2026 (JST):** The formal name of the native integration series is **KuuOS Central Core Native (空OS中枢核)**. Minimal Core remains the foundational design and historical series name. See the [Central Core Native naming and compatibility](docs/KUUOS_CENTRAL_CORE_NATIVE_NAMING_v1.md). The baseline below retains its original source scope; the rename is not a runtime promotion.

Fixed source snapshot: [canonical main `3e0bc24ba290fc0d199380ba114ad2d24d9914d9`](https://github.com/itakura-hidetoshi/KuuOS/commit/3e0bc24ba290fc0d199380ba114ad2d24d9914d9), following the integration of Native v0.22 R36. This is a recorded source-bound observation, not a live dashboard.

| Area | Recorded status |
| --- | --- |
| Strict Kuu (空) | Independent boundary-typed path presentation, exact quotient relations, strict two-dimensional comparison and descent. [Presentation](formal/Kuu/Presentation.lean), [Strict](formal/Kuu/Strict.lean). |
| Qi / C60 / F112 | Merged through v6.63 R3: selected strict and non-strict descent, bicategorical constructions, genuine native witnessed higher transport, incidence and conditional path independence. [#3741](https://github.com/itakura-hidetoshi/KuuOS/pull/3741) |
| Central Core Native (historical Minimal Core lineage) | v0.1 opt-in native store boundary merged ([#3720](https://github.com/itakura-hidetoshi/KuuOS/pull/3720)); Native v0.22 R36 formally integrated ([#3742](https://github.com/itakura-hidetoshi/KuuOS/pull/3742)) within non-effect scope. |
| CodeAI | Canonical v0.5 prior-proof kernel memory; independently checked R117 R3 research lineage remains in draft integration review ([#3671](https://github.com/itakura-hidetoshi/KuuOS/pull/3671)). CodeAI-assisted Qi mathematics is a separate integrated series. |
| VerifyOS | v0.17 canonical runtime; v0.24 R2 synthetic diagnostic merged ([#3668](https://github.com/itakura-hidetoshi/KuuOS/pull/3668)); v0.25 synthetic IPC candidate checked but draft ([#3670](https://github.com/itakura-hidetoshi/KuuOS/pull/3670)). |
| CI | Source- and dependency-bound verified Lean cache reuse, including additive first-parent inheritance ([#3643](https://github.com/itakura-hidetoshi/KuuOS/pull/3643), [#3687](https://github.com/itakura-hidetoshi/KuuOS/pull/3687)). |

**Code integration does not activate a system in production.** The [Native v0.22 R36 manifest](docs/KUUOS_MINIMAL_CORE_NATIVE_V0_22_R36_CANDIDATE.json) retains HOLD for current native execution eligibility, native promotion and production resource policy, with authority and execution permission false.

## 1. The fourfold core

| Principle | Role in KuuOS |
| --- | --- |
| **Emptiness (空)** | A representation can be useful without being identical to what it represents or independently authoritative. |
| **Dependent origination (縁起)** | Preserve context, conditions, source values, relations, dependencies and transformation histories. |
| **Two truths (二諦)** | Preserve non-reification while allowing conventional, condition-bound knowledge and operation. Distinguish proof, observed effect and permission. |
| **Middle way (中道)** | Neither adopt an unsupported claim nor reject an unresolved possibility. Preserve uncertainty and obstruction while continuing within established conditions. |

These concepts are philosophical and interpretive vocabulary. Lean proves statements about explicitly defined structures, not Buddhist doctrine or metaphysical truth.

`Preference ⇏ Descent ⇏ Authority`

Preference does not establish compatibility or descent. A mathematical construction does not confer operational authorization. A checked proposition, a scoped refutation and HOLD / NO_DATA must remain distinct.

## 2. Independent strict Kuu and mathematical foundations

[Kuu.Presentation](formal/Kuu/Presentation.lean) starts with a quiver and declared relations between parallel paths. Replacement is their equivalence and composition closure. `project_exact` characterizes equality in the quotient and `observer_existsUnique` gives unique descent for a relation-respecting observer. With identity-only relations, distinct parallel paths survive.

[Kuu.Strict](formal/Kuu/Strict.lean) uses genuine functors and natural transformations with strict unit, associativity and interchange equalities and two-dimensional descent. These definitions require no prior Gray evaluation, phase or charge data. They do not assert a global proof-relevant strict 3-category. Retained KUOS mathematics remains part of the same library with its original statements and hypotheses.

Representative source-aware and Living Engi Cycle results:

| Source | Mathematical content |
| --- | --- |
| [ScopedGluing](formal/Kuu/LivingEngi/ScopedGluing.lean) | Exact overlap compatibility and ordinary function gluing on a cover; disagreement obstructs gluing. |
| [SourceAwareOverlapDescentCriterion](formal/Kuu/LivingEngi/SourceAwareOverlapDescentCriterion.lean) | Source gluing iff observed gluing plus relative overlap-fiber faithfulness. |
| [FrameTransport](formal/Kuu/LivingEngi/FrameTransport.lean) | Transport and coherence from supplied frames in a specified trivializable model. |
| [ConditionedBhava](formal/Kuu/LivingEngi/ConditionedBhava.lean) | Typed source-retaining snapshots and future-only revision. |
| [BirthAuthorization](formal/Kuu/LivingEngi/BirthAuthorization.lean) | Candidate generation, admission, external authorization and effect evidence are distinct. |
| [HistoryFeedbackRepair](formal/Kuu/LivingEngi/HistoryFeedbackRepair.lean) | History-sensitive finite kernel and source-preserving future repair. |

These are specific constructions, not a proof of arbitrary higher descent or general empirical dynamics.

## 3. Concrete presentations: Qi, Yin–Yang, five phases, mandala, C60 and F112

The models are related but not interchangeable. Agreement of selected gauges or finite shadows does not identify the original source. Qi development is part of KuuOS itself, not merely an external demonstration of CodeAI.

| Selected integrated milestone | Scope |
| --- | --- |
| [v6.15 strict Kuu completion](formal/KUOS/Architecture/QiC60SharedEdgeStrictKuuCompletionV6_15.lean) | Genuine shared-edge path quotient and strict descent; original witness-quotient obstruction retained. |
| [v6.51](formal/KUOS/Architecture/QiC60SharedEdgeNonStrictLocalizationV6_51.lean) / [v6.53](formal/KUOS/Architecture/QiC60SharedEdgeArbitraryNonStrictHomDescentV6_53.lean) | Localization pseudofunctor and Hom-category equivalence for exact-compatible non-strict cones under stated hypotheses. |
| [v6.56N](formal/KUOS/Architecture/QiC60NativeWitnessedHigherTransportV6_56N.lean) | Actual shared-site witnessed transport using supplied typed formal comparisons; noncommutative structure retained. |
| [v6.60](formal/KUOS/Architecture/QiC60RootedTreeHolonomyV6_60.lean)–[v6.62](formal/KUOS/Architecture/QiC60ExpandedFaceBoundaryV6_62.lean) | Rooted spanning-tree holonomy, physical face paths and expanded face-boundary elimination. |
| [v6.63 R3](formal/KUOS/Architecture/QiC60VertexFaceCornerCoherenceV6_63.lean) | At a fixed receiver, site coherence plus 179 retained oriented corner comparisons (of 180 physical corners) is equivalent to finite witnessed path independence. Failure of the corner check obstructs path independence. |

The last equivalence is `selectedV663CornerCoherence_iff`; its companion is `selectedV663CornerObstruction`. See [Sandbox](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/48535017644), [independent CI](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/48539346297) and [merged PR #3741](https://github.com/itakura-hidetoshi/KuuOS/pull/3741). This is not unconditional flatness, a geometric realization of arbitrary higher cells, or general hyperdescent. Merged source, dedicated certification and public-root import coverage are distinct.

## 4. Operational architecture

```text
Observe → Memory / Plural / Wa → Belief
                 ↓
Decision ↔ Verification ↔ Planning
                 ↓
Separate authorization → Action → Observe effects
                 ↓
Reflection / Explanation → Learn / Revise → Renewed observation
```

| Component | Responsibility |
| --- | --- |
| ObserveOS | Context-bound observations and actual effects, including uncertainty. |
| MemoryOS / Plural / Wa | Evidence, distinct presentations, provenance and history. |
| BeliefOS / DecisionOS | Conditional belief revision and preference among candidates. |
| VerifyOS / PlanOS | Evidence checks, typed plans, prerequisites and blockers. |
| ActOS | Separately authorized, scoped action. |
| ReflectionOS / ExplanationOS | Re-observation, reasons, disagreement and correction. |
| LearnOS / Self-EvolutionOS | History-sensitive future-only learning and separately admitted revisions. |
| WORLD / RuntimeGovernance | World interfaces, bounded self-organization, checkpoints and lifecycle governance. |
| CodeAI | Prior-proof recall, typed application, obstruction-aware repair and independent Lean verification. |

These names describe responsibilities, not uniform implementation maturity. See the formal [PlanOS grant](formal/KUOS/PlanOS/ExternalCommitAuthorizationGrantV0_45.lean), [ObserveOS receipt](formal/KUOS/ObserveOS/WorldHostEffectObservationReceiptV0_4.lean) and [WORLD supervisor](formal/KUOS/WORLD/KuuOSBoundedSelfOrganizationSupervisorV0_78.lean).

### KuuOS Central Core Native — v0.22 R36

Central Core Native is the condition-bound integration core of KuuOS: it coordinates observation, memory, reasoning, decision, planning, separately authorized action, reflection and future-only learning through existing native stores and kernels rather than creating a separate authority system. The Minimal Core principles remain its foundation. [v0.1](docs/KUUOS_MINIMAL_CORE_v0_1.md) provides the opt-in checked store boundary. R36 preserves the v0.21 legacy prefix and connects native migration, receipt-bound store recovery, current source observation, belief revision, future-only learning and non-effect candidate cycles.

Read the [kernel](runtime/kuuos_autonomous_mission_cycle_kernel_v0_22.py), [migration](runtime/kuuos_autonomous_mission_cycle_migration_v0_22.py), [store](runtime/kuuos_autonomous_mission_cycle_store_v0_22.py), [live continuation](runtime/kuuos_autonomous_mission_cycle_live_v0_22_r34.py), [certified segment store](runtime/kuuos_autonomous_mission_cycle_certified_segment_store_v0_22_r35.py) and [R36 inspection](runtime/kuuos_autonomous_mission_cycle_native_integration_v0_22_r36.py).

[R36 independent CI](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/48541894465), [R4 preparation](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/48548883554) and [Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/48552228781) succeeded within their scopes. The formal merge added 96 files without replacing or deleting existing sources. Certified candidates reached native cycle 4 and research cycle 7; historical recovery is not a fresh effect or active cycle.

The integrated runtime remains R36. Subsequent R37–R47 research has independently checked scoped whole-worker resource observations, time/context compatibility, reservations, recovery, checkpoint custody and non-effect condition assessment on the research branch. [R47 R3 independent CI](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/48745949476) is a recorded research result, not a main integration or execution grant. Production clock and resource policy, current execution authority, general formal refinement, automatic initial lock creation interruption recovery and power-loss durability remain unestablished. The separate [v0.2 draft #3721](https://github.com/itakura-hidetoshi/KuuOS/pull/3721) is not wholly merged; its historical runtime source is retained in R36.

## 5. Specialized implementations and cross-domain research

**CodeAI.** Canonical v0.5 [prior-proof memory](docs/CodeAI/PRIOR_PROOF_KERNEL_MEMORY_v0_5.md) and [research admission rules](AGENTS.md) precede candidate generation. The historical R117 R3 certificate reports 967 audited declarations and 868 complete proof terms within its research scope ([CI](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/46573750676), [draft #3671](https://github.com/itakura-hidetoshi/KuuOS/pull/3671)). A memory hit, miss, synthetic provider replay or failed search does not prove novelty or impossibility.

**VerifyOS.** [v0.17](runtime/kuuos_verifyos_lean_egress_v0_17.py) checks selected question-bound claims, signed evidence, pinned Lean projection and publication replay. [v0.24 R2](research/verifyos_v024_integration/manifest.json) is merged synthetic diagnostic integration ([CI](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/46110701573)); [v0.25](https://github.com/itakura-hidetoshi/KuuOS/pull/3670) is a separately checked synthetic local IPC candidate ([CI](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/46138832983)), not production ChatGPT interception or external truth certification.

**Yang–Mills research.** The separate [4d-mass-gap](https://github.com/itakura-hidetoshi/4d-mass-gap) theorem repository is an ongoing mathematical case study. Its [10 December snapshot](https://github.com/itakura-hidetoshi/4d-mass-gap/commit/c6e1312352e71ec750bef3f4227c2a058d8983c8) records work on Wilson lattice comparison, clustering and cylinder DLR uniqueness under specified hypotheses. These are not a solution of the four-dimensional continuum Yang–Mills existence and mass gap problem, nor evidence of general CodeAI performance.

## 6. Publication, reproducibility and collaboration

**Itakura, Hidetoshi.** *KuuOS: Beyond Hallucination Mitigation — Lean-checked foundations for evidence-governed AI, with an ongoing Yang–Mills mass gap case study.* Zenodo preprint v1.2, 25 November 2026. [Record](https://zenodo.org/records/24521959) · [Reported DOI: 10.5281/zenodo.24521959](https://doi.org/10.5281/zenodo.24521959).

Bibliographic details follow the recorded project citation; live Zenodo metadata was not rechecked for this revision. Later results are not attributed retrospectively to the preprint.

- Lean: `leanprover/lean4:v4.30.0-rc2` ([toolchain](lean-toolchain)).
- mathlib: `5450b53e5ddc75d46418fabb605edbf36bd0beb6` ([manifest](lake-manifest.json)).
- [KuuOSFormal](formal/KuuOSFormal.lean) is the canonical public aggregate. [KuuOSStrict](formal/KuuOSStrict.lean) is an internal import aggregate, not a second theorem authority.
- No new axioms, `sorry` or `admit` in new proofs. Preserve original statements, assumptions, source lineage and prior counterevidence.

```bash
lake -KleanArgs=-DwarningAsError=true -KleanArgs=-DsorryAsError=true build KuuOSFormal
```

The public build and dedicated module checks have distinct scopes. Consult exact theorem signatures, dependencies, workflow records and evidence. Verified cache reuse does not grant proof or action authority.

See [ROADMAP](ROADMAP.md), [AGENTS](AGENTS.md), [CONTRIBUTING](CONTRIBUTING.md) and [GOVERNANCE](GOVERNANCE.md). Collaboration is welcome in independent mathematical reconstruction, counterexamples, source-preserving architecture, reproducibility and controlled evaluations.

**Research, authorship and design: Hidetoshi Itakura (板倉英俊).** Copyright and licensing follow the relevant notices and [LICENSE](LICENSE) (Apache License 2.0).

Historical documentation: [previous README](https://github.com/itakura-hidetoshi/KuuOS/blob/3e0bc24ba290fc0d199380ba114ad2d24d9914d9/README.md) · [previous ROADMAP](https://github.com/itakura-hidetoshi/KuuOS/blob/3e0bc24ba290fc0d199380ba114ad2d24d9914d9/ROADMAP.md) · [22 November README](docs/history/README-SNAPSHOT-20261122.md) · [22 November roadmap](docs/history/ROADMAP-SNAPSHOT-20261122.md). Historical records retain their original scope and evidence.

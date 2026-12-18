# KuuOS / 空OS

**When do local observations justify a shared conclusion? What else must happen before a system can act on it?**

KuuOS studies these questions in Lean 4 and in experimental AI components. It keeps the source, context and transformation history of each observation. When two reports agree, a system can still need evidence that their underlying sources fit together. When they conflict, the conflict can identify exactly which step fails.

[Research roadmap](ROADMAP.md) · [Formal library](formal/) · [Fourfold core](docs/KUOS_FOURFOLD_CORE_v0_1.md) · [Core charter](docs/KUOS_CORE_CHARTER_v0_1.md) · [Governance](GOVERNANCE.md)

## What is on main?

[19 December 2026 (JST) · main `9eda00d353`](https://github.com/itakura-hidetoshi/KuuOS/commit/9eda00d353a854b46acade45581372b0bd6469a9)

| Area | Integrated result | Scope |
| --- | --- | --- |
| [DO η v9 R2](formal/KUOS/Architecture/DependentOriginationEtaV9.lean) | One unit gives both global and pointwise left pseudo-Kan extension comparisons. | Small categories with descent for representables. |
| [Qi v7.30 R2](formal/KUOS/Architecture/QiC60HorizontalReflectionV7_30.lean) | Face tests detect exactly which arrows become invertible under reflection. | Coherent C60 path descent at fixed endpoints. |
| [Central Core Native](docs/KUUOS_CENTRAL_CORE_NATIVE_NAMING_v1.md) | Research sources integrated through R65. | **Execution eligibility is HOLD.** The [R64–R65 manifest](docs/KUUOS_CENTRAL_CORE_NATIVE_R64_R65_CANDIDATE.json) grants no execution permission or production activation. |

The [roadmap](ROADMAP.md) separates these integrations from experiments on active inference, self-organization and resource limits. It also links the checks for each proof revision.

## How KuuOS treats evidence

| Principle | Role in KuuOS |
| --- | --- |
| **Emptiness (空)** | A representation can be useful without being identical to what it represents or independently authoritative. |
| **Dependent origination (縁起)** | Preserve context, conditions, source values, relations, dependencies and transformation histories. |
| **Two truths (二諦)** | Preserve non-reification while allowing conventional, condition-bound knowledge and operation. Distinguish proof, observed effect and permission. |
| **Middle way (中道)** | Neither adopt an unsupported claim nor reject an unresolved possibility. Preserve uncertainty and obstruction while continuing within established conditions. |

These concepts are philosophical and interpretive vocabulary. Lean proves statements about explicitly defined structures, not Buddhist doctrine or metaphysical truth.

`Preference ⇏ Descent ⇏ Authority`

Preference does not establish compatibility or descent. A mathematical construction does not confer operational authorization. A checked proposition, a scoped refutation and HOLD / NO_DATA must remain distinct.

## From paths to observations

[Kuu.Presentation](formal/Kuu/Presentation.lean) starts with a quiver and declared relations between parallel paths. Replacement is their equivalence and composition closure. `project_exact` characterizes equality in the quotient and `observer_existsUnique` gives unique descent for a relation-respecting observer. With identity-only relations, distinct parallel paths survive.

[Kuu.Strict](formal/Kuu/Strict.lean) uses genuine functors and natural transformations with strict unit, associativity and interchange equalities and two-dimensional descent. These definitions require no prior Gray evaluation, phase or charge data. They do not assert a global proof-relevant strict 3-category. Retained KUOS mathematics remains part of the same library with its original statements and hypotheses.

For example, two sensors may report the same value for different underlying states. To recover agreement of the sources from the reports, the observation must distinguish the relevant alternatives on their overlap. The first result below makes this condition precise.

| Source | Mathematical content |
| --- | --- |
| [ScopedGluing](formal/Kuu/LivingEngi/ScopedGluing.lean) | Exact overlap compatibility and ordinary function gluing on a cover; disagreement obstructs gluing. |
| [SourceAwareOverlapDescentCriterion](formal/Kuu/LivingEngi/SourceAwareOverlapDescentCriterion.lean) | Source gluing iff observed gluing plus relative overlap-fiber faithfulness. |
| [FrameTransport](formal/Kuu/LivingEngi/FrameTransport.lean) | Transport and coherence from supplied frames in a specified trivializable model. |
| [ConditionedBhava](formal/Kuu/LivingEngi/ConditionedBhava.lean) | Typed source-retaining snapshots and future-only revision. |
| [BirthAuthorization](formal/Kuu/LivingEngi/BirthAuthorization.lean) | Candidate generation, admission, external authorization and effect evidence are distinct. |
| [HistoryFeedbackRepair](formal/Kuu/LivingEngi/HistoryFeedbackRepair.lean) | History-sensitive finite kernel and source-preserving future repair. |

These are specific constructions, not a proof of arbitrary higher descent or general empirical dynamics.


## Two uses of descent

**Qi and C60.** Suppose a map between two descent objects is invertible on every face. The [reflection adjunction](formal/KUOS/Architecture/QiC60ReflectionV7_28.lean) explains why that test can miss an obstruction in the original object. The unit passes every face test, yet it is invertible globally exactly at zero obstruction. [The v7.30 theorem](formal/KUOS/Architecture/QiC60HorizontalReflectionV7_30.lean) identifies what the test does decide — invertibility *after reflection*. It also supplies natural comparison isomorphisms for horizontal composition and an isomorphism for the empty path.

**Dependent origination (DO η).** How much of a transformation can one recover by looking only at representables? [v8](formal/KUOS/Architecture/DependentOriginationEtaV8.lean) gives a restriction equivalence for weighted extensions. [v9](formal/KUOS/Architecture/DependentOriginationEtaV9.lean) uses the same unit to describe the extension globally and at each stack. The physical C60 application requires additional data, including a pointwise adjoint equivalence on marked arrows.

## From observation to action

A model can generate and rank several plans. Verification checks the evidence for a plan. An independent grant determines which action may run. The next observation records its actual effects, so later learning can change future decisions while preserving the original record.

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

### KuuOS Central Core Native / 空OS中枢核

The [Minimal Core store](docs/KUUOS_MINIMAL_CORE_v0_1.md) and [R36 integration](https://github.com/itakura-hidetoshi/KuuOS/pull/3742) established the earlier storage and non-effect cycle boundaries. [R37–R60](https://github.com/itakura-hidetoshi/KuuOS/pull/3753), [R61–R63](https://github.com/itakura-hidetoshi/KuuOS/pull/3755) and [R64–R65](https://github.com/itakura-hidetoshi/KuuOS/pull/3759) added scoped research sources. The last manifest leaves full live dependency closure uncertified. Later research tracks how to revise beliefs and retire memory safely under resource limits. For example, [R85BZ](https://github.com/itakura-hidetoshi/KuuOS/commit/03d4890f36d5bf9ba8e2271cec1b259cf87e8b57) kept production unchanged.

## Research tools and applications

**CodeAI.** Canonical v0.5 [prior-proof memory](docs/CodeAI/PRIOR_PROOF_KERNEL_MEMORY_v0_5.md) and [research admission rules](AGENTS.md) precede candidate generation. The historical R117 R3 certificate reports 967 audited declarations and 868 complete proof terms within its research scope ([CI](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/46573750676), [draft #3671](https://github.com/itakura-hidetoshi/KuuOS/pull/3671)). A memory hit, miss, synthetic provider replay or failed search does not prove novelty or impossibility.

**VerifyOS.** [v0.17](runtime/kuuos_verifyos_lean_egress_v0_17.py) checks selected question-bound claims, signed evidence, pinned Lean projection and publication replay. [v0.24 R2](research/verifyos_v024_integration/manifest.json) is merged synthetic diagnostic integration ([CI](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/46110701573)); [v0.25](https://github.com/itakura-hidetoshi/KuuOS/pull/3670) is a separately checked synthetic local IPC candidate ([CI](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/46138832983)), not production ChatGPT interception or external truth certification.

**Yang–Mills research.** The separate [4d-mass-gap project](https://github.com/itakura-hidetoshi/4d-mass-gap/commit/2c5b6e66e889148cb163d2f5f3fade02c47cbaa3) studies lattice gauge theory. BDF R2 treats self-adjoint time translation on the Osterwalder–Schrader Hilbert space, the vacuum complement and two-step positivity. The continuum Yang–Mills mass gap remains open.

## Reproduce the public build

- Lean: `leanprover/lean4:v4.30.0-rc2` ([toolchain](lean-toolchain)).
- mathlib: `5450b53e5ddc75d46418fabb605edbf36bd0beb6` ([manifest](lake-manifest.json)).
- [KuuOSFormal](formal/KuuOSFormal.lean) is the canonical public aggregate. [KuuOSStrict](formal/KuuOSStrict.lean) is an internal import aggregate, not a second theorem authority.
- No new axioms, `sorry` or `admit` in new proofs. Preserve original statements, assumptions, source lineage and prior counterevidence.

```bash
lake -KleanArgs=-DwarningAsError=true -KleanArgs=-DsorryAsError=true build KuuOSFormal
```

The public build and dedicated module checks have distinct scopes. Consult exact theorem signatures, dependencies, workflow records and evidence. Verified cache reuse does not grant proof or action authority.

See [ROADMAP](ROADMAP.md), [AGENTS](AGENTS.md), [CONTRIBUTING](CONTRIBUTING.md) and [GOVERNANCE](GOVERNANCE.md). Collaboration is welcome in independent mathematical reconstruction, counterexamples, source-preserving architecture, reproducibility and controlled evaluations.

## Publication and attribution

**Itakura, Hidetoshi.** *KuuOS: Beyond Hallucination Mitigation — Lean-checked foundations for evidence-governed AI, with an ongoing Yang–Mills mass gap case study.* Zenodo preprint v1.2, 25 November 2026. [Record](https://zenodo.org/records/24521959) · [Reported DOI: 10.5281/zenodo.24521959](https://doi.org/10.5281/zenodo.24521959).

Bibliographic details follow the recorded project citation; live Zenodo metadata was not rechecked for this revision. Later results are not attributed retrospectively to the preprint.

**Research, authorship and design: Hidetoshi Itakura (板倉英俊).** Copyright and licensing follow the relevant notices and [LICENSE](LICENSE) (Apache License 2.0).

[Earlier README](https://github.com/itakura-hidetoshi/KuuOS/blob/9eda00d353a854b46acade45581372b0bd6469a9/README.md) · [Earlier roadmap](https://github.com/itakura-hidetoshi/KuuOS/blob/9eda00d353a854b46acade45581372b0bd6469a9/ROADMAP.md)

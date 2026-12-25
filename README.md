# KuuOS / 空OS

**空・縁起・二諦・中道から、知性が成立する条件を探る。**

空OSは、AIが世界をどう捉え、何を根拠に判断し、どの条件で行為に移れるかを研究するプロジェクトです。自分が作った世界像も、自分の判断基準も、条件が変われば問い直せるようにする。その原則を、数学と実験の両面から探っています。

**How can an AI act on what it knows while remaining able to question how it knows it?**

KuuOS starts from four ideas in Buddhist philosophy. It explores their implications for AI through category theory, Lean 4 proofs and experimental systems. The central question applies to the system itself. Can it trace the conditions behind its own judgments and recognize when those conditions have changed?

[Fourfold core](docs/KUOS_FOURFOLD_CORE_v0_1.md) · [Core charter](docs/KUOS_CORE_CHARTER_v0_1.md) · [Research roadmap](ROADMAP.md) · [Lean sources](formal/) · [Build](#reproduce-the-public-build) · [Governance](GOVERNANCE.md)

## 空・縁起・二諦・中道

| 原理 | 空OSでの問い | Design principle |
| --- | --- | --- |
| **空 · Emptiness** | 自分のモデルを世界そのものと取り違えていないか。 | Keep every representation open to revision, including the system’s model of itself. |
| **縁起 · Dependent origination** | この判断は、誰のどの観測と、どの関係に支えられているか。 | Trace a judgment back to its sources, context and transformations. |
| **二諦 · Two truths** | 固定的な実体を置かずに、どの範囲でこの判断を使えるか。 | Use a model within its established scope while keeping its assumptions visible. |
| **中道 · Middle way** | 何を保留し、何を確かめ、どこまで進めるか。 | Preserve unresolved differences and continue where the evidence and authority suffice. |

These principles guide the research. Lean checks mathematical claims under stated hypotheses. The connection to Buddhist philosophy is an interpretation.

## From observation to judgment

Two reports agree. Did two people independently observe the same event, or did both quote a single source? Agreement alone cannot decide. A system that keeps the source links can check the difference. If the links are missing, it can retain the shared report while leaving independent corroboration unresolved.

This distinction motivates three connected questions.

1. **What counts as the same?** [Strict Kuu](formal/Kuu/Strict.lean) starts from [paths and declared relations](formal/Kuu/Presentation.lean) independently of Gray evaluation and phase reconstruction. [Source-aware descent](formal/Kuu/LivingEngi/SourceAwareOverlapDescentCriterion.lean) asks when agreement of observations supports agreement of the underlying sources.
2. **When can local accounts form a whole?** In [DO η](ROADMAP.md#2-dependent-origination), $C$ records contexts and their arrows, $W$ specifies which arrows to invert and $J$ specifies covers. The unit $\eta$ maps contexts into a setting where compatible local data can be assembled. This construction also lets us ask which differences survive the passage.
3. **How much of the path matters?** [Qi and C60](ROADMAP.md#3-qi-and-c60) use a finite geometry to study paths, comparisons between paths and higher comparisons. The research tracks both the evidence for a comparison and the obstacles to constructing one.

**Preference ⇏ Descent ⇏ Authority.** Ranking an explanation first leaves its compatibility with other evidence to be checked. Even a proof that the pieces fit gives no one permission to act.

## What is on main?

[25 December 2026 (JST) · reviewed main `c1771770b8`](https://github.com/itakura-hidetoshi/KuuOS/commit/c1771770b88179f09bc9c416fb62d6860d4d407d)

| Question | Integrated result | Evidence |
| --- | --- | --- |
| Can local data be assembled without reversing every arrow? | **DO η v126 R4** builds on two-stage stackification for arbitrary small sites. It supplies triangle comparisons and tests when histories agree after stackification. | [Lean](formal/KUOS/Architecture/DependentOriginationEtaV126.lean) · [#4071](https://github.com/itakura-hidetoshi/KuuOS/pull/4071) |
| Can a higher representation recover the original comparison witnesses? | **Qi v7.110 R4** recovers Five morphisms at arbitrary depth on fixed path slices and preserves examples of directed arrows and missing fillings. | [Lean](formal/KUOS/Architecture/QiC60RootPullbackV7_110.lean) · [#4072](https://github.com/itakura-hidetoshi/KuuOS/pull/4072) |
| Can algebraic laws miss a defect? | **C60 Phase v22 R2** classifies local defects under the stated distributivity laws and gives a counterexample without locality. | [Lean](formal/KUOS/Architecture/C60PhaseObservationV22.lean) · [#3903](https://github.com/itakura-hidetoshi/KuuOS/pull/3903) |
| Which changes can affect one action? | **Two Truths DO v12** identifies the least determining set of inputs for a finite Boolean decision record. | [Lean](formal/KUOS/Architecture/TwoTruthsReobservationV12.lean) · [#3945](https://github.com/itakura-hidetoshi/KuuOS/pull/3945) |
| Can the native core run in production? | The integrated **R64–R65** research manifest records **HOLD** for execution eligibility. Production activation remains off in that scope. | [Manifest](docs/KUUOS_CENTRAL_CORE_NATIVE_R64_R65_CANDIDATE.json) · [#3759](https://github.com/itakura-hidetoshi/KuuOS/pull/3759) |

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

Implementation maturity varies across these components. See the formal [PlanOS grant](formal/KUOS/PlanOS/ExternalCommitAuthorizationGrantV0_45.lean), [ObserveOS receipt](formal/KUOS/ObserveOS/WorldHostEffectObservationReceiptV0_4.lean) and [WORLD supervisor](formal/KUOS/WORLD/KuuOSBoundedSelfOrganizationSupervisorV0_78.lean).

### KuuOS Central Core Native / 空OS中枢核

The [Minimal Core store](docs/KUUOS_MINIMAL_CORE_v0_1.md) and [R36 integration](https://github.com/itakura-hidetoshi/KuuOS/pull/3742) established the earlier storage and non-effect cycle boundaries. [R37–R60](https://github.com/itakura-hidetoshi/KuuOS/pull/3753), [R61–R63](https://github.com/itakura-hidetoshi/KuuOS/pull/3755) and [R64–R65](https://github.com/itakura-hidetoshi/KuuOS/pull/3759) added scoped research sources. The last manifest leaves full live dependency closure uncertified. Later research tracks how to revise beliefs and retire memory safely under resource limits. For example, [R85BZ](https://github.com/itakura-hidetoshi/KuuOS/commit/03d4890f36d5bf9ba8e2271cec1b259cf87e8b57) kept production unchanged.

### One application of the core principles

A device resets both 0 and 1 to 0. The result tells us the current bit. To answer a question about the original bit, the device needs an independent record. The same operation can therefore be adequate for one purpose and destructive for another. [The read-and-erase model](formal/KUOS/Architecture/DependentOriginationEtaV109.lean) makes the distinction precise. The [roadmap](ROADMAP.md#4-central-core-native-and-world) describes how to test it in the native core.

## Research tools and applications

**CodeAI.** Canonical v0.5 [prior-proof memory](docs/CodeAI/PRIOR_PROOF_KERNEL_MEMORY_v0_5.md) and [research admission rules](AGENTS.md) precede candidate generation. The historical R117 R3 certificate reports 967 audited declarations and 868 complete proof terms within its research scope ([CI](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/46573750676), [draft #3671](https://github.com/itakura-hidetoshi/KuuOS/pull/3671)). A memory hit, miss, synthetic provider replay or failed search does not prove novelty or impossibility.

**VerifyOS.** [v0.17](runtime/kuuos_verifyos_lean_egress_v0_17.py) checks selected question-bound claims, signed evidence, pinned Lean projection and publication replay. [v0.24 R2](research/verifyos_v024_integration/manifest.json) is merged synthetic diagnostic integration ([CI](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/46110701573)). [v0.25](https://github.com/itakura-hidetoshi/KuuOS/pull/3670) is a separately checked synthetic local IPC candidate ([CI](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/46138832983)). Neither result establishes production ChatGPT interception or external truth certification.

**Yang–Mills research.** The [separate lattice gauge project](https://github.com/itakura-hidetoshi/4d-mass-gap/pull/8372) provides a case study in proof reuse. The continuum Yang–Mills mass gap remains open.

## Reproduce the public build

- Lean uses `leanprover/lean4:v4.30.0-rc2` ([toolchain](lean-toolchain)).
- mathlib is pinned to `5450b53e5ddc75d46418fabb605edbf36bd0beb6` ([manifest](lake-manifest.json)).
- [KuuOSFormal](formal/KuuOSFormal.lean) is the canonical public aggregate. [KuuOSStrict](formal/KuuOSStrict.lean) is an internal import aggregate, not a second theorem authority.
- No new axioms, `sorry`, `admit` or `native_decide` in new proofs. Preserve original statements, assumptions, source lineage and prior counterevidence.

```bash
lake -KleanArgs=-DwarningAsError=true -KleanArgs=-DsorryAsError=true build KuuOSFormal
```

The public build and dedicated module checks have distinct scopes. Consult exact theorem signatures, dependencies, workflow records and evidence. Verified cache reuse does not grant proof or action authority.

See [ROADMAP](ROADMAP.md), [AGENTS](AGENTS.md), [CONTRIBUTING](CONTRIBUTING.md) and [GOVERNANCE](GOVERNANCE.md). Collaboration is welcome in independent mathematical reconstruction, counterexamples, source-preserving architecture, reproducibility and controlled evaluations.

## Publication and attribution

**Itakura, Hidetoshi.** *KuuOS: Beyond Hallucination Mitigation — Lean-checked foundations for evidence-governed AI, with an ongoing Yang–Mills mass gap case study.* Zenodo preprint v1.2, 25 November 2026. [Record](https://zenodo.org/records/24521959) · [Reported DOI: 10.5281/zenodo.24521959](https://doi.org/10.5281/zenodo.24521959).

Bibliographic details follow the recorded project citation. Live Zenodo metadata was not rechecked for this revision. Later results are not attributed retrospectively to the preprint.

**Research, authorship and design — Hidetoshi Itakura (板倉英俊).** Copyright and licensing follow the relevant notices and [LICENSE](LICENSE) (Apache License 2.0).

[Previous README](https://github.com/itakura-hidetoshi/KuuOS/blob/c1771770b88179f09bc9c416fb62d6860d4d407d/README.md) · [Previous roadmap](https://github.com/itakura-hidetoshi/KuuOS/blob/c1771770b88179f09bc9c416fb62d6860d4d407d/ROADMAP.md)

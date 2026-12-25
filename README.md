# KuuOS / 空OS

**What can a system safely forget?** Suppose two histories produce the same memory today. They may still require different actions tomorrow. KuuOS studies how to detect that difference, recover it when possible and identify the conditions under which recovery fails.

KuuOS is a Lean 4 research project with experimental AI components. It studies how local observations support a shared conclusion, how transformations preserve or erase evidence, and when a separate grant permits an action.

空OSは、観測をまとめるときに何が失われ、何を残せば判断を再現できるかを研究しています。縁起の一般化では非可逆な行為を含む場での貼り合わせを、C60では高次の関係に移しても残る証拠と障害を扱います。Leanの定理、実験結果、実行権限を区別します。

[Research roadmap](ROADMAP.md) · [Formal library](formal/) · [Build](#reproduce-the-public-build) · [Core charter](docs/KUOS_CORE_CHARTER_v0_1.md) · [Governance](GOVERNANCE.md)

## What is on main?

[25 December 2026 (JST) · reviewed main `2708329ecf`](https://github.com/itakura-hidetoshi/KuuOS/commit/2708329ecf2b01c5b96f0b8b02595071a0599685)

| Question | Integrated result | Evidence |
| --- | --- | --- |
| Can we glue local data when arrows need not be reversible? | **DO η v125 R8** constructs two-stage stackification for arbitrary small sites. The restriction theorems retain admissibility and weight hypotheses. | [Lean](formal/KUOS/Architecture/DependentOriginationEtaV125.lean) · [#4068](https://github.com/itakura-hidetoshi/KuuOS/pull/4068) |
| Do higher representations preserve the original witnesses? | **Qi v7.109 R5** recovers Five morphisms at arbitrary depth in the specified C60 models and exhibits a pair with no filling in either direction. | [Lean](formal/KUOS/Architecture/QiC60IntrinsicRecoveryV7_109.lean) · [#4069](https://github.com/itakura-hidetoshi/KuuOS/pull/4069) |
| Can algebraic laws miss a defect? | **C60 Phase v22 R2** classifies local defects under the stated distributivity laws and gives a counterexample without locality. | [Lean](formal/KUOS/Architecture/C60PhaseObservationV22.lean) · [#3903](https://github.com/itakura-hidetoshi/KuuOS/pull/3903) |
| Which changes can affect one action? | **Two Truths DO v12** identifies the least determining set of inputs for a finite Boolean decision record. | [Lean](formal/KUOS/Architecture/TwoTruthsReobservationV12.lean) · [#3945](https://github.com/itakura-hidetoshi/KuuOS/pull/3945) |
| Can the native core run in production? | The integrated **R64–R65** research manifest records **HOLD** for execution eligibility. Production activation remains off in that scope. | [Manifest](docs/KUUOS_CENTRAL_CORE_NATIVE_R64_R65_CANDIDATE.json) · [#3759](https://github.com/itakura-hidetoshi/KuuOS/pull/3759) |

## A worked example · read before erasing

A device holds one bit. A reset maps both 0 and 1 to 0. If the task is to report the **original** bit, reading it first and keeping the answer works. Resetting first destroys the distinction unless another record survives. If the task is to report the **current** bit, the reset result suffices.

| Step | What Lean establishes in the model |
| --- | --- |
| [Choose a memory](formal/KUOS/Architecture/DependentOriginationEtaV107.lean) | `controllerIff` characterizes when compression preserves the current action and the compressed update for every next input. |
| [Check the order](formal/KUOS/Architecture/DependentOriginationEtaV109.lean) | `eraseFirstIff` tests injectivity on the candidate states. `protectionIff` tests whether the saved code together with the erased state distinguishes the originals. |
| [Find the first loss](formal/KUOS/Architecture/DependentOriginationEtaV110.lean) | `firstLoss` locates the unique first unsafe prefix of an unsafe finite action sequence starting outside the loss set. |

These statements concern specified observations, goals and transitions. Applying them to a running agent requires a model of its actual inputs and updates.

## Two ways to study what survives

**Dependent origination (縁起).** Start with a category of contexts $C$. Localize the designated arrows $W$, then use a topology $J$ to specify which families count as covers. Descent asks whether matching local objects and maps come from global ones. A stack satisfies that requirement for every cover. The unit $\eta$ sends an original context into this setting.

[The two-stage construction](formal/KUOS/Architecture/DependentOriginationEtaV125.lean) first builds a prestack and then a stack. The generator comparison allows a general target bicategory. The comparison all the way back to raw contextual systems uses **Cat**. See [the precise scope](ROADMAP.md#2-dependent-origination).

**Qi and C60.** A path records a sequence. A construction history also records how it was grouped. [Bracketing rigidity](formal/KUOS/Architecture/QiC60BracketingRigidityV7_99.lean) shows when that extra information matters. [Higher recovery](formal/KUOS/Architecture/QiC60IntrinsicRecoveryV7_109.lean) asks whether the original comparison witnesses, called Five morphisms here, remain accessible after encoding. The result recovers them from connected components of specified mapping objects. Comparing entire derived mapping spaces remains open.

## How KuuOS treats evidence

[Strict Kuu](formal/Kuu/Strict.lean) builds on [paths and declared relations](formal/Kuu/Presentation.lean) independently of Gray evaluation and phase reconstruction. The [Fourfold Core](docs/KUOS_FOURFOLD_CORE_v0_1.md) explains the design vocabulary.

| Principle | Role in KuuOS |
| --- | --- |
| **Emptiness (空)** | A representation can be useful without being identical to what it represents or independently authoritative. |
| **Dependent origination (縁起)** | Preserve context, conditions, source values, relations, dependencies and transformation histories. |
| **Two truths (二諦)** | Preserve non-reification while allowing conventional, condition-bound knowledge and operation. Distinguish proof, observed effect and permission. |
| **Middle way (中道)** | Neither adopt an unsupported claim nor reject an unresolved possibility. Preserve uncertainty and obstruction while continuing within established conditions. |

These concepts are philosophical and interpretive vocabulary. Lean checks propositions about explicit mathematical structures. The philosophical interpretation remains open to discussion.

`Preference ⇏ Descent ⇏ Authority`

Preference does not establish compatibility or descent. A mathematical construction does not confer operational authorization. A checked proposition, a scoped refutation and HOLD / NO_DATA must remain distinct.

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

[Previous README](https://github.com/itakura-hidetoshi/KuuOS/blob/2708329ecf2b01c5b96f0b8b02595071a0599685/README.md) · [Previous roadmap](https://github.com/itakura-hidetoshi/KuuOS/blob/2708329ecf2b01c5b96f0b8b02595071a0599685/ROADMAP.md)

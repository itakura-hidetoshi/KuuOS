# KuuOS / 空OS research roadmap

[19 December 2026 (JST) · main `9eda00d353`](https://github.com/itakura-hidetoshi/KuuOS/commit/9eda00d353a854b46acade45581372b0bd6469a9) · [Project overview](README.md) · [Research rules](AGENTS.md)

This roadmap records what has reached main, what a research run found, and which questions remain open. The next steps below are proposed tests. Their order expresses dependencies, without committing to release dates.

| Track | Evidence in hand | Next decision |
| --- | --- | --- |
| Strict Kuu | Exact path replacement and observer descent | Which observations preserve enough information to glue sources? |
| DO η | Global and pointwise universality for a specified extension | Which hypotheses can be weakened while retaining the comparison equivalences? |
| Qi | Reflection, its monad and horizontal comparisons | Do the comparisons satisfy the pseudofunctor laws? |
| Central Core Native | Bounded research sources through R65 | Can a full live cycle meet its limits and recover safely? |
| Active inference and memory | Separate experiments on change detection and filtering | When can a reversible update improve decisions within budget? |
| CodeAI and VerifyOS | Typed proof reuse and bounded claim checks | Can independent trials reproduce the result and expose false acceptance? |

## 1. Strict Kuu and the Living Engi Cycle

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

## 2. Dependent origination and the Yoneda unit

The construction starts with a category C and marked arrows W. Localization makes those arrows invertible. The atlas specifies the descent problem. Keep the map from C through localization distinct from the stack Yoneda map on the localized category.

| Milestone | What the construction supplies |
| --- | --- |
| [v4](https://github.com/itakura-hidetoshi/KuuOS/pull/3811) | A covariant unit and Yoneda evaluation under groupoid and nonempty chart hypotheses, with a C60 specialization. |
| [v5](https://github.com/itakura-hidetoshi/KuuOS/pull/3813)–[v6](https://github.com/itakura-hidetoshi/KuuOS/pull/3814)–[v7](https://github.com/itakura-hidetoshi/KuuOS/pull/3816) | Weighted bicolimits and co-Yoneda, then density, reflection of isomorphisms and unique lifting of modifications. |
| [v8](formal/KUOS/Architecture/DependentOriginationEtaV8.lean) | Restriction gives an equivalence of categories for the specified weighted extensions. |
| [DO η v9 R2](formal/KUOS/Architecture/DependentOriginationEtaV9.lean) · [#3821](https://github.com/itakura-hidetoshi/KuuOS/pull/3821) | `globalLan` compares transformations by restriction along the unit. `pointwiseLan` compares functors out of the value at a stack with cones over its localized nerve. |

**Why the comparisons agree.** The cone induced by `lanUnit` realizes to nerve evaluation via `lanRealization`. The object and morphism formulas in `pointwiseLan_obj` and `pointwiseLan_map` identify the actual comparison. The general result assumes `RepresentablesDescend W A` and uses small Cat. The C60 theorem `physicalLanRealization` also takes marked-arrow adjoint equivalence data and `physicalCondition`.

**Next tests**

1. Trace each use of representable descent. For a proposed weaker atlas, construct the needed equivalence or exhibit a failed descent condition.
2. For another target bicategory, specify the required weighted bicolimits and prove the restriction and cone comparisons with their coherence data. General stackification and arbitrary-target cocompletion remain open here.
3. Separate observational agreement, intervention equivalence, transition congruence and bisimulation. Test each implication on the same source and retain counterexamples.

[v9 Sandbox](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50384071083) · [Independent run](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50396265830) · [Repair history and receipt](https://github.com/itakura-hidetoshi/KuuOS/tree/41e7bf12f967ad1fd4359afefadba604f7cbd036/research/do-eta-v9-r2-20261219)

## 3. Qi, C60 and the limits of face tests

Yin–Yang, the five phases, mandala, C60 and F112 have distinct source presentations. A shared observation alone cannot identify those sources. The [earlier roadmap](https://github.com/itakura-hidetoshi/KuuOS/blob/9eda00d353a854b46acade45581372b0bd6469a9/ROADMAP.md) records the original bridges and the v6.63 fixed-receiver corner criterion.

At fixed endpoints, consider the reflection of coherent descent data into the zero-obstruction part. The distinction between the unit and a reflected arrow matters for the next proof.

| Source | Established result |
| --- | --- |
| [v7.28](formal/KUOS/Architecture/QiC60ReflectionV7_28.lean) | The counit is invertible. The unit is invertible on every face and globally exactly at zero obstruction. A positive example separates the tests. |
| [v7.29](formal/KUOS/Architecture/QiC60ReflectionMonadV7_29.lean) | The monad multiplication is invertible. Fixed objects, objects admitting a return arrow and algebra carriers coincide with zero-obstruction objects. |
| [Qi v7.30 R2](formal/KUOS/Architecture/QiC60HorizontalReflectionV7_30.lean) · [#3820](https://github.com/itakura-hidetoshi/KuuOS/pull/3820) | `selectedV730Inverted` detects inversion by all faces. A horizontal composite is inverted exactly when both factors are. The module constructs horizontal and empty-path comparison isomorphisms. |

**Next tests**

1. Use the existing comparison maps to write both sides of each associativity and unit law with the same endpoints. Apply `selectedV730Unique` only where its isomorphism hypotheses hold.
2. Assemble the pseudofunctor only once those laws hold. A biadjunction would additionally require coherent unit, counit and triangle data.
3. Repeat the positive-obstruction test after each proposed transport. Preserve noninvertible comparisons and the original higher witnesses. Audit transitive dependencies for strict Kuu independence.

[v7.30 review](https://github.com/itakura-hidetoshi/KuuOS/blob/3f25d9c78f09bc6fb41144abe51c4b9962b8ecdd/docs/CodeAI/QiV730Review.md) · [Sandbox and independent verification](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50382740644)

## 4. Central Core Native and WORLD

**Execution eligibility remains HOLD in the [R64–R65 manifest](docs/KUUOS_CENTRAL_CORE_NATIVE_R64_R65_CANDIDATE.json).** The manifest sets authority, execution permission, production activation and certification of full live dependency closure to false. Candidate re-execution is required.

| Integrated source | Evidence boundary |
| --- | --- |
| [R36](https://github.com/itakura-hidetoshi/KuuOS/pull/3742) | Native storage, recovery, observation and non-effect candidate cycles under the historical Minimal Core name. |
| [R37–R60](docs/KUUOS_CENTRAL_CORE_NATIVE_R37_R60_CANDIDATE.json) · [#3753](https://github.com/itakura-hidetoshi/KuuOS/pull/3753) | Scoped research sources for resource accounting, reservations, recovery and qualification. |
| [R61–R63](docs/KUUOS_CENTRAL_CORE_NATIVE_R61_R63_CANDIDATE.json) · [#3755](https://github.com/itakura-hidetoshi/KuuOS/pull/3755) | An additional independently evaluated source set with bounded execution evidence. |
| [R64–R65](https://github.com/itakura-hidetoshi/KuuOS/pull/3759) | Nine source additions preserve 176 earlier source members. The R65 R1–R5 failures remain evidence. Historical fixtures are external inputs. |

### Live execution and recovery

The [R51AE2 research record](https://github.com/itakura-hidetoshi/KuuOS/commit/90ff986b872b6dae720daf3b6ef8e1235560e110) retains budget failures and withdraws the R51AD cross-clock differences. A diagnostic audit can explain a failure while the live test still fails.

- Bind the worker, supervisor, clock, resource policy and recovery inputs to the same candidate. Compare durations only on compatible clocks.
- Run the complete workload on independent runners. Record whole-cycle CPU, service, supervisor and wall time separately. Report actual overruns without extrapolating a pass.
- Test interrupted startup, cancellation, checkpoint custody and recovery. Replayed evidence must never count as a new effect. Keep deployment approval separate from technical qualification.

### Active inference, self-organization and memory

[R85BZ](https://github.com/itakura-hidetoshi/KuuOS/commit/03d4890f36d5bf9ba8e2271cec1b259cf87e8b57) records finite filter bounds, conditional retry and FADE decisions. Its production decision was `NO_CHANGE`, reward work was paused and GRAVE remained on hold. The [R85I-E3 preregistration](https://github.com/itakura-hidetoshi/KuuOS/commit/0e0ce6de622bfe1b93807addfbf593c8cd521388) fixes the observation policy to isolate inference under changes. A preregistration supplies the test design only.

- Measure prediction, decision quality and resource use separately. Include transient reversals and persistent changes with matching early histories.
- Compare reversible filtering with the exact baseline. Record false alarms, detection delay, recovery error, peak memory and computation under the same workload.
- Test joint retirement and order dependence before retiring several records together. Keep evidence for FADE, supersession, reconstruction and any proposed GRAVE transition. Require a separate decision for irreversible disposal.

## 5. CodeAI — contextual proof reuse and obstruction-aware research

Canonical [v0.5 prior-proof kernel memory](docs/CodeAI/PRIOR_PROOF_KERNEL_MEMORY_v0_5.md) records the historical recall gates. Follow the current [research rules](AGENTS.md). Prior-proof retrieval precedes generation; memory matches and misses do not prove novelty. Distinguish necessary typed bridges, known proofs, genuine residual obligations and HOLD.

Historical research includes R7 partial type inventory, R17–R28 recursive premise and obstruction-aware search, and R73 registry/recovery checks; their exact results and limitations remain in the [prior roadmap](https://github.com/itakura-hidetoshi/KuuOS/blob/3e0bc24ba290fc0d199380ba114ad2d24d9914d9/ROADMAP.md).

**R117 R3**: [draft #3671](https://github.com/itakura-hidetoshi/KuuOS/pull/3671), fixed historical research head `c32bb43ed7f5f7021f7a647e5f95b01b89c31115`, [workflow 46573750676](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/46573750676) succeeded. The PR records 967/967 audited declarations, 868/868 complete proof terms, 17 fresh actual MCP audits, 950 exact reused receipts and 30 retained failure/interruption records. The scoped trace receipt verifies end index, checkpoint, ordered remainder, trace and the typed result relative to fixed start/fuel. The larger draft contains research and diagnostic files; historic R117 certification does not certify every file or a new main integration tree.

Next: preserve existing gates and independent evidence; review current-main integration scope before admitting research machinery; improve proof retrieval, typed applications, repair and resource costs without weakening verification. Distinguish actual model inference, authored strategies and synthetic replay. Benchmark held-out valid reuse, formally blocked routes with alternatives, and insufficient evidence; measure false exclusions, Lean-checked success, HOLD and cost under controlled budgets. No general proof-search termination, novelty from a search miss, general performance improvement, or automatic registry/action authority is claimed.

## 6. VerifyOS — evidence-bound publication

Canonical [v0.17](runtime/kuuos_verifyos_lean_egress_v0_17.py) checks bounded question interpretation, signed receipts, separate-key witnesses, diverse audit, pinned Lean claim projection and fresh display replay ([CI](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/46105861375)). Keep ambiguities and HOLD rather than manufacturing claims.

- **v0.24 R2:** merged synthetic diagnostic [#3668](https://github.com/itakura-hidetoshi/KuuOS/pull/3668); [manifest](research/verifyos_v024_integration/manifest.json) binds v0.17 inputs and v0.18–v0.24 research candidates. [Dedicated workflow](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/46110701573) succeeded.
- **v0.25:** [draft #3670](https://github.com/itakura-hidetoshi/KuuOS/pull/3670), Linux same-UID Unix socket, one-shot challenge-only request, host-owned inputs and signed synthetic receipt verification. [Dedicated workflow](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/46138832983) succeeded at the candidate head. This is not current production runtime replacement.

Next: broaden explicitly typed claims, source and host trust, freshness, independent execution provenance, replay and scoped refinement. Keep synthetic/public CI fixtures separate from private data and keys. No arbitrary natural-language completeness, external truth certification, production ChatGPT interception or action authority follows.

## 7. Integration and reproducibility

1. Fix the source revision, dependencies and hypotheses. Search the existing proofs and counterexamples before generating a candidate.
2. For new proofs, check direct Lean, Lean MCP, declaration axioms and dependency scope. Preserve failed attempts. Require Sandbox and independent verification for the new scope.
3. Match certified files to the PR, check the current test merge with applicable Governance, then verify the merged sources and any required publication. A dedicated module check and the public aggregate build cover different imports.
4. For documentation alone, run applicable Governance. Retain the original SHA on historical results. See [GOVERNANCE](GOVERNANCE.md) and [build instructions](README.md#reproduce-the-public-build).

## 8. Cross-domain research

The separate [4d-mass-gap project](https://github.com/itakura-hidetoshi/4d-mass-gap/commit/2c5b6e66e889148cb163d2f5f3fade02c47cbaa3) studies lattice gauge theory. BDF R2 treats self-adjoint time translation on the Osterwalder–Schrader Hilbert space, the vacuum complement and two-step positivity. The continuum Yang–Mills mass gap remains open. Keep heat-bath time and Euclidean time distinct. Any proposed link needs a theorem with explicit hypotheses. Evaluate proof-search performance separately from the mathematical result.

[Earlier README](https://github.com/itakura-hidetoshi/KuuOS/blob/9eda00d353a854b46acade45581372b0bd6469a9/README.md) · [Earlier roadmap](https://github.com/itakura-hidetoshi/KuuOS/blob/9eda00d353a854b46acade45581372b0bd6469a9/ROADMAP.md) · [Publication and attribution](README.md#publication-and-attribution)

**Research, authorship and design — Hidetoshi Itakura (板倉英俊).** See [LICENSE](LICENSE).

# KuuOS / 空OS research roadmap

[25 December 2026 (JST) · reviewed main `2708329ecf`](https://github.com/itakura-hidetoshi/KuuOS/commit/2708329ecf2b01c5b96f0b8b02595071a0599685) · [Overview](README.md) · [Research rules](AGENTS.md)

The results below refer to the linked sources. **Next tests** are proposed research goals. Each includes a way to tell whether the construction works or where it fails.

縁起の一般化では任意の小さいサイト上の二段階スタック化、Qiでは任意の深さでの真正Five証拠の復元まで進みました。次の焦点は、元の文脈系から一般の双圏への拡張、完全化の前後での証拠の保存、そして中枢核での実測です。

| Track | What to read first | Next question |
| --- | --- | --- |
| [Strict Kuu](#1-strict-kuu-and-the-living-engi-cycle) | Source versus observer agreement | Which differences must survive a change of context? |
| [DO η](#2-dependent-origination) | Two-stage stackification and restriction | Which target bicategories admit the required lifts and weights? |
| [Qi and C60](#3-qi-and-c60) | Directed witnesses and component recovery | What survives simultaneous completion across directions? |
| [Central Core Native](#4-central-core-native-and-world) | Memory and observation policies | Can a bounded implementation reproduce the decisions of the reference model? |
| [CodeAI](#5-codeai) and [VerifyOS](#6-verifyos) | Reuse, provenance and claim checks | Can independent trials expose false acceptance? |

## 1. Strict Kuu and the Living Engi Cycle

We study explicit structures associated with emptiness, dependent origination, two truths and the middle way, without claiming a proof of philosophical doctrine.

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

Strict Kuu uses declared replacement independently of Gray evaluation, phase and charge. Check transitive dependencies when extending it. Earlier KUOS results retain their original hypotheses. The [public aggregate](formal/KuuOSFormal.lean) is canonical. [KuuOSStrict](formal/KuuOSStrict.lean) is an internal import aggregate. Public-root inclusion, source existence and dedicated module certification are distinct.

Tests must preserve exact original types, source values, support and transformation history. Record local compatibility, descent conditions and any obstruction. Do not equate a representation with its receiver or infer general formal or empirical dynamics from a finite example.

## 2. Dependent origination

**What must be supplied to extend a contextual system?** Let $L=C[W^{-1}]$ and let $J$ be a Grothendieck topology on $L$. The directed construction allows arrows of $L$ to remain noninvertible. In the project shorthand $DO(C,W,J,H)$, $H$ refers to the relevant higher comparison data. Check the declarations for the actual inputs of each theorem.

### From the groupoid case to arbitrary small sites

| Milestone | Result and boundary |
| --- | --- |
| [v4](formal/KUOS/Architecture/DependentOriginationEtaV4.lean) · [v64](formal/KUOS/Architecture/DependentOriginationEtaV64.lean) | `twoPointObstruction` rules out keeping the old representable assignment with the same variance on a one-way example. The groupoid case gives the coherent restriction comparison across compatible atlases. |
| [v83](formal/KUOS/Architecture/DependentOriginationEtaV83.lean) · [v84](formal/KUOS/Architecture/DependentOriginationEtaV84.lean) · [v88](formal/KUOS/Architecture/DependentOriginationEtaV88.lean) | With markings fixed, the extension image determines the site in the groupoid model. All factoring systems detect the saturation of $W$. Distinct presentations can give the same admissible systems. Preserve the original marking. |
| [v94](formal/KUOS/Architecture/DependentOriginationEtaV94.lean) · [v100](formal/KUOS/Architecture/DependentOriginationEtaV100.lean) | Visible central symmetries control independence of comparison choices. Repair composition raises a separate question of path dependence. |
| [v113](formal/KUOS/Architecture/DependentOriginationEtaV113.lean) · [v114](formal/KUOS/Architecture/DependentOriginationEtaV114.lean) | Directed localization separates the arrows to invert from the action words to protect. `etaOrder` detects order under explicit visibility, marking and site hypotheses. |
| [v117](formal/KUOS/Architecture/DependentOriginationEtaV117.lean) · [v118](formal/KUOS/Architecture/DependentOriginationEtaV118.lean) | Overlap and triple compatibility feed the nerve comparison. The generator and raw restriction theorems take universal arrows as input. |
| [v119](formal/KUOS/Architecture/DependentOriginationEtaV119.lean) → [v124](formal/KUOS/Architecture/DependentOriginationEtaV124.lean) | The construction proceeds through slice Hom sheafification, changes of base, chart descent, composite covers and identity legs. |
| [v125 R8](formal/KUOS/Architecture/DependentOriginationEtaV125.lean) · [#4068](https://github.com/itakura-hidetoshi/KuuOS/pull/4068) | `units` supplies the global prestack, both pseudonatural units and the two universal extension steps. `constructed` supplies the arrows required by v118. `universalHom` combines the Hom comparisons. |

### What the universality statements quantify over

- **Generators.** `arbitrarySite` gives local equivalence and essential surjectivity in both directions for the specified generator comparison with a general target bicategory $E$. See `stackDUniversal` in v118 for the coherence data.
- **Original contexts.** `arbitraryRaw` gives the criterion for `stackToRaw`, which specializes the target to **Cat**. The predicate `rawDirected` asks for a higher localization factorization with an admissible lift and the required weights. Constructing the site reflection discharges a different obligation.
- **Policy evidence.** The directed six-cell `exchangeObstruction` in v125 rules out a particular reverse comparison. Keep the two pasting histories separate even when their endpoints agree.

### Next tests

1. Assemble the objectwise stackification into a pseudofunctor. Exhibit its action on transformations and modifications, the biadjunction and both triangle comparisons. Connect these to the existing Hom equivalences.
2. Separate existence of weighted bicolimits from their preservation. For each extension to a wider target $E$, supply the raw localization lift, identify the restriction along $\eta$ and verify its local and essential image criteria.
3. Track a pair of distinct action histories before localization, after localization and after stackification. Give a condition for the first loss of distinguishability and a counterexample when it fails. Keep the v4 orientation obstruction as a regression case.
4. Test horizontal composition of directed policy witnesses. Compare parallel composites of six-cells with explicit higher evidence, preserving the one-way obstruction.

## 3. Qi and C60

**Can the encoding recover the original comparison?** In this series Five denotes a specific family of higher witnesses. Existence, uniqueness and invertibility of a comparison are different questions. A successful encoding should also reflect a missing filling.

| Milestone | Result and boundary |
| --- | --- |
| [v7.30](formal/KUOS/Architecture/QiC60HorizontalReflectionV7_30.lean) · [v7.72](formal/KUOS/Architecture/QiC60NormalFormsV7_72.lean) | Face tests characterize invertibility after reflection. In the entrance model, normal forms classify connected components under the stated hypotheses. |
| [v7.90](https://github.com/itakura-hidetoshi/KuuOS/pull/4031) · [v7.95](https://github.com/itakura-hidetoshi/KuuOS/pull/4042) | Coherent comparisons with global paths and the zero-obstruction sector lead to typed strings with strict interchange and directed obstructions. |
| [v7.99](formal/KUOS/Architecture/QiC60BracketingRigidityV7_99.lean) · [v7.100](formal/KUOS/Architecture/QiC60HistoryDescentV7_100.lean) | For the specified evaluations of the same word, an internal comparison exists exactly when the bracketings agree. Adding an external comparison leaves that internal obstruction intact. |
| [v7.103](formal/KUOS/Architecture/QiC60ManyOmegaV7_103.lean) · [v7.105](formal/KUOS/Architecture/QiC60InfiniteNerveV7_105.lean) | A many-object strict ω-category and compatible finite grids support Segal gluing and recover Five witnesses. Directed examples survive in every positive direction. |
| [v7.107](formal/KUOS/Architecture/QiC60FramedExtensionV7_107.lean) · [v7.108](formal/KUOS/Architecture/QiC60DirectedTowerV7_108.lean) | Framed extensions track variable boundaries. An auxiliary tower separates the specified inductive and coinductive inverse tests. |
| [v7.109 R5](formal/KUOS/Architecture/QiC60IntrinsicRecoveryV7_109.lean) · [#4069](https://github.com/itakura-hidetoshi/KuuOS/pull/4069) | `selectedV7109Coincide` proves agreement of those tests in the v7.103 model. `selectedV7109RezkFive` recovers Five morphisms from mapping components at every positive depth for suitable endpoints. `selectedV7109NoFill` exhibits a two-way obstruction. |

### Next tests

1. Integrate the intrinsic Five witnesses and variable-boundary operations in one model. Check units, boundaries, both compositions and interchange on the same witnesses. Keep the auxiliary tower distinct from the intrinsic example.
2. Construct simultaneous Rezk completion compatible with globular boundaries. Upgrade the connected-component comparison to a comparison of derived mapping spaces. A bijection on $\pi_0$ alone cannot certify this step.
3. For a proposed weak $(\infty,\infty)$-categorical target, give explicit transport and recovery maps. Test nonidentity, directionality and absence of fillings in both directions. State which hypotheses are needed for homotopy-coherent universality.

### Local observables and decision dependencies

[C60 Phase v22](formal/KUOS/Architecture/C60PhaseObservationV22.lean) tests the role of locality. The local two-sided defect is controlled by its value at the unit pair under the specified laws. `nonlocalExample` shows why the locality hypothesis matters. Test transport between charts without selecting a global phase origin.

[Two Truths DO v12](formal/KUOS/Architecture/TwoTruthsReobservationV12.lean) computes the least determining coordinates for a finite Boolean decision record and studies local convergence. Test whether a cheaper dependency analysis returns the same set or a provable upper bound. Preserve the witnesses showing why individual coordinates matter.

## 4. Central Core Native and WORLD

**Execution eligibility remains HOLD in the [R64–R65 manifest](docs/KUUOS_CENTRAL_CORE_NATIVE_R64_R65_CANDIDATE.json).** The manifest sets authority, execution permission, production activation and certification of full live dependency closure to false. The recorded scope requires candidate re-execution before a new qualification decision.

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

### Proposed bridge from DO to the core

Use a finite reference environment first. [v107](formal/KUOS/Architecture/DependentOriginationEtaV107.lean) gives an action-and-update criterion for compressed histories. [v108](formal/KUOS/Architecture/DependentOriginationEtaV108.lean) studies minimal observation depth and traps. [v109](formal/KUOS/Architecture/DependentOriginationEtaV109.lean) and [v110](formal/KUOS/Architecture/DependentOriginationEtaV110.lean) track loss under interventions. [v112](formal/KUOS/Architecture/DependentOriginationEtaV112.lean) relates safe actions to adaptive policies.

1. Replay identical event sequences against full and compressed histories. Compare the current action and the next compressed state for every allowed input. Save a distinguishing pair on failure.
2. Reverse the order of reading and erasing. Require recovery only for the specified target. Separate budget exhaustion, missing replies and a proved absence of any winning policy.
3. Compare full history, difference memory and adaptive re-observation under equal budgets. Report wrong actions, abstentions, reads, latency and memory. Include a task where the discarded information becomes necessary later.

A C60 world model, autonomous concept formation and improved AI performance remain experimental questions. Test each against a named baseline before attributing an effect to the formal construction.

## 5. CodeAI

Use the [prior-proof index](docs/CodeAI/PRIOR_PROOF_KERNEL_MEMORY_v0_5.md) and [research rules](AGENTS.md) to find an existing theorem, compare its type and assumptions with the target, and isolate the remaining obligation. A failed search leaves novelty unresolved.

The [R117 R3 research record](https://github.com/itakura-hidetoshi/KuuOS/pull/3671) reports 967 audited declarations and 868 complete proof terms at `c32bb43ed7f5f7021f7a647e5f95b01b89c31115` ([run 46573750676](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/46573750676)). This evidence covers that revision and scope.

**Next test.** Benchmark valid reuse, blocked routes with valid alternatives and insufficient evidence on held-out examples. Separate model inference, authored strategies and replay. Measure Lean-checked success, false exclusions, HOLD and computational cost.

## 6. VerifyOS

[The v0.17 checker](runtime/kuuos_verifyos_lean_egress_v0_17.py) binds selected claims to a question, signed evidence, Lean projection and publication replay. [v0.24 R2](research/verifyos_v024_integration/manifest.json) integrates synthetic diagnostics ([#3668](https://github.com/itakura-hidetoshi/KuuOS/pull/3668)). The [v0.25 local IPC candidate](https://github.com/itakura-hidetoshi/KuuOS/pull/3670) has a [separate test run](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/46138832983). These results establish neither production interception nor general truth certification.

**Next test.** Change one element at a time in a replay fixture, including question, evidence, execution identity and freshness. Record false acceptance and false rejection. Keep private inputs and keys outside public fixtures.

## 7. Integration and reproducibility

1. Fix the source revision, dependencies and hypotheses. Search the existing proofs and counterexamples before generating a candidate.
2. For new proofs, check direct Lean, Lean MCP, declaration axioms and dependency scope. Preserve failed attempts. Require Sandbox and independent verification for the new scope.
3. Match certified files to the PR, check the current test merge with applicable Governance, then verify the merged sources and any required publication. A dedicated module check and the public aggregate build cover different imports.
4. For documentation alone, run applicable Governance. Retain the original SHA on historical results. See [GOVERNANCE](GOVERNANCE.md) and [build instructions](README.md#reproduce-the-public-build).

## 8. Cross-domain research

The separate [4d-mass-gap theorem branch](https://github.com/itakura-hidetoshi/4d-mass-gap/tree/formal/real-hilbert-uniform-coercive-strong-limit) provides a test of long-range proof reuse. [BGX R3](https://github.com/itakura-hidetoshi/4d-mass-gap/pull/8372) studies pair blocks, Wilson pressure and local density costs. Keep heat-bath time distinct from Euclidean time. The continuum Yang–Mills mass gap remains open.

[Previous README](https://github.com/itakura-hidetoshi/KuuOS/blob/2708329ecf2b01c5b96f0b8b02595071a0599685/README.md) · [Previous roadmap](https://github.com/itakura-hidetoshi/KuuOS/blob/2708329ecf2b01c5b96f0b8b02595071a0599685/ROADMAP.md) · [Publication and attribution](README.md#publication-and-attribution)

**Research, authorship and design — Hidetoshi Itakura (板倉英俊).** See [LICENSE](LICENSE).
